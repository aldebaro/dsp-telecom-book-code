#!/usr/bin/env python3
"""
Deterministically generate localized source files and Jupyter notebooks
(e.g. build/pt-BR/) from canonical English sources + approved i18n catalogs.

Offline, reproducible, zero LLM dependency, with fail-fast executable-code
equivalence verification on every generated .m, .py, and .ipynb file.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import shutil
from pathlib import Path
from typing import Dict

from lexer import (
    apply_ipynb_translations,
    apply_segments,
    assert_executable_equivalence,
    detect_language,
    extract_ipynb_units,
    extract_segments,
    read_text_with_encoding,
)

REPO_ROOT = Path(__file__).resolve().parents[2]
I18N_DIR = REPO_ROOT / "i18n"

EXCLUDED_TOP_DIRS = {".git", ".github", ".venv", "__pycache__", "build", "i18n"}


def sha256_short(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:16]


def load_all_catalog_entries(lang: str) -> Dict[str, dict]:
    cat_dir = I18N_DIR / "catalogs" / lang
    records: Dict[str, dict] = {}
    if not cat_dir.is_dir():
        return records
    for p in sorted(cat_dir.glob("*.json")):
        data = json.loads(p.read_text(encoding="utf-8"))
        for rel, rec in data.get("files", {}).items():
            records[rel] = rec
    return records


def translate_file_text(
    relpath: str,
    src_text: str,
    file_rec: dict,
    include_draft: bool = False,
) -> tuple[str, int]:
    """Return (localized_text, translated_segment_count) for .m, .py, or .ipynb."""
    code_lang = detect_language(relpath)
    allowed_statuses = {"approved", "draft"} if include_draft else {"approved"}
    entries_by_id = {e["id"]: e for e in file_rec.get("entries", [])}

    if code_lang == "ipynb":
        nb_data = json.loads(src_text)
        units = extract_ipynb_units(nb_data)
        unit_reps: Dict[str, str] = {}
        for u in units:
            entry_id = f"{relpath}#{u['unit_id']}"
            entry = entries_by_id.get(entry_id)
            if not entry or entry.get("status") not in allowed_statuses:
                continue
            if entry.get("source_sha256") != sha256_short(u["text"]):
                continue
            tr = entry.get("translation", "")
            if tr != "":
                unit_reps[u["unit_id"]] = tr
        if not unit_reps:
            return src_text, 0
        nb_out, count = apply_ipynb_translations(nb_data, unit_reps)
        loc_text = json.dumps(nb_out, ensure_ascii=False, indent=1) + "\n"
        assert_executable_equivalence(src_text, loc_text, "ipynb")
        return loc_text, count

    segments = extract_segments(src_text, code_lang)
    replacements: Dict[int, str] = {}
    for idx, seg in enumerate(segments):
        entry_id = f"{relpath}#{idx}"
        entry = entries_by_id.get(entry_id)
        if not entry or entry.get("status") not in allowed_statuses:
            continue
        if entry.get("source_sha256") != sha256_short(seg.text):
            continue
        tr = entry.get("translation", "")
        if tr != "":
            replacements[idx] = tr

    if not replacements:
        return src_text, 0

    localized = apply_segments(src_text, segments, replacements)
    assert_executable_equivalence(src_text, localized, code_lang)
    return localized, len(replacements)


def write_branch_readme(out_dir: Path, lang: str) -> None:
    banner = (
        f"> **Aviso ({lang}):** Este branch/pacote foi gerado automaticamente a partir do branch "
        f"`master` usando `i18n/scripts/apply.py`. **Não edite arquivos diretamente aqui** — "
        f"envie correções e pull requests para o branch `master`.\n\n---\n\n"
    )
    readme = out_dir / "README.md"
    if readme.is_file():
        existing = readme.read_text(encoding="utf-8", errors="replace")
        if "gerado automaticamente" not in existing:
            readme.write_text(banner + existing, encoding="utf-8")
    else:
        readme.write_text(banner, encoding="utf-8")


def build_localized_tree(
    lang: str,
    out_dir: Path,
    only_cataloged: bool = False,
    include_draft: bool = False,
    branch_readme: bool = False,
) -> Dict[str, int]:
    catalog_records = load_all_catalog_entries(lang)
    stats = {"translated_files": 0, "translated_segments": 0, "copied_files": 0}

    if only_cataloged:
        relpaths = sorted(catalog_records.keys())
    else:
        relpaths = []
        for p in sorted(REPO_ROOT.rglob("*")):
            if not p.is_file():
                continue
            rel = p.relative_to(REPO_ROOT)
            if rel.parts[0] in EXCLUDED_TOP_DIRS or "__pycache__" in rel.parts:
                continue
            relpaths.append(rel.as_posix())

    for rel in relpaths:
        src_path = REPO_ROOT / rel
        if not src_path.is_file():
            continue
        dst_path = out_dir / rel
        dst_path.parent.mkdir(parents=True, exist_ok=True)

        if rel in catalog_records and src_path.suffix.lower() in (".m", ".py", ".ipynb"):
            src_text, _ = read_text_with_encoding(src_path)
            loc_text, count = translate_file_text(
                rel, src_text, catalog_records[rel], include_draft=include_draft
            )
            if branch_readme and src_path.suffix.lower() == ".ipynb":
                loc_text = loc_text.replace(
                    "colab.research.google.com/github/aldebaro/dsp-telecom-book-code/blob/master/",
                    f"colab.research.google.com/github/aldebaro/dsp-telecom-book-code/blob/{lang}/",
                )
            dst_path.write_text(loc_text, encoding="utf-8", newline="")
            if count > 0:
                stats["translated_files"] += 1
                stats["translated_segments"] += count
            else:
                stats["copied_files"] += 1
        elif not only_cataloged:
            shutil.copy2(src_path, dst_path)
            stats["copied_files"] += 1

    if branch_readme:
        write_branch_readme(out_dir, lang)

    return stats


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate localized codebase from i18n catalogs.")
    parser.add_argument("--lang", default="pt-BR", help="Target locale (default: pt-BR)")
    parser.add_argument("--out", type=Path, help="Output directory (default: build/<lang>)")
    parser.add_argument(
        "--only-cataloged",
        action="store_true",
        help="Emit only files present in catalogs (fast mode for LaTeX local build)",
    )
    parser.add_argument("--include-draft", action="store_true", help="Also apply 'draft' translations")
    parser.add_argument("--branch-readme", action="store_true", help="Prepend auto-generated warning banner to README.md")
    args = parser.parse_args()

    out_dir = args.out if args.out else (REPO_ROOT / "build" / args.lang)
    if not out_dir.is_absolute():
        out_dir = REPO_ROOT / out_dir

    stats = build_localized_tree(
        lang=args.lang,
        out_dir=out_dir,
        only_cataloged=args.only_cataloged,
        include_draft=args.include_draft,
        branch_readme=args.branch_readme,
    )
    print(json.dumps({"out": str(out_dir), **stats}, indent=2))


if __name__ == "__main__":
    main()
