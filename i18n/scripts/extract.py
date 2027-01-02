#!/usr/bin/env python3
"""
Extract translatable comments, docstrings, and Jupyter notebook cells from
canonical English .m, .py, and .ipynb files into per-folder JSON catalogs
under i18n/catalogs/<lang>/.

Features:
- Zero markers required in English source files (line numbers stay untouched).
- Supports .m, .py, and .ipynb (markdown cells + code-cell comments/docstrings).
- SHA-256 content hashing detects stale translations when English source changes.
- Automatic reuse of approved entries from i18n/translation_memory.json.
- Supports --sync-tm to feed approved catalog translations back into translation_memory.json.
- Excludes third-party directories (*ThirdPartyFunctions/, Applications/GSMsim/, .venv/, build/, i18n/).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
from pathlib import Path
from typing import Any, Dict, List

from lexer import (
    detect_language,
    extract_ipynb_units,
    extract_segments,
    read_text_with_encoding,
)

REPO_ROOT = Path(__file__).resolve().parents[2]
I18N_DIR = REPO_ROOT / "i18n"
TM_PATH = I18N_DIR / "translation_memory.json"

EXCLUDED_DIRS = {
    ".git",
    ".github",
    ".venv",
    "__pycache__",
    "build",
    "i18n",
    "MatlabOctaveThirdPartyFunctions",
    "MatlabOnlyThirdPartyFunctions",
}

EXCLUDED_PREFIXES = (
    "Applications/GSMsim/",
)

SUPPORTED_EXTS = (".m", ".py", ".ipynb")


def sha256_short(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:16]


def norm_tm_key(text: str) -> str:
    return re.sub(r"[ \t]+", " ", text.strip())


def load_json(path: Path, default: Any) -> Any:
    if not path.is_file():
        return default
    return json.loads(path.read_text(encoding="utf-8"))


def save_json(path: Path, data: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def catalog_name_for_relpath(relpath: str) -> str:
    parts = Path(relpath).parts
    return parts[0] if len(parts) > 1 else "_root"


def is_excluded(relpath: Path) -> bool:
    if any(part in EXCLUDED_DIRS for part in relpath.parts):
        return True
    posix = relpath.as_posix()
    return any(posix.startswith(pref) for pref in EXCLUDED_PREFIXES)


def collect_target_files(files_arg: List[str] | None, scan_all: bool, include_notebooks: bool = True) -> List[Path]:
    allowed = SUPPORTED_EXTS if include_notebooks else (".m", ".py")
    targets: List[Path] = []
    if files_arg:
        for f in files_arg:
            p = Path(f)
            if not p.is_absolute():
                p = REPO_ROOT / p
            p = p.resolve()
            if p.is_dir():
                for child in sorted(p.rglob("*")):
                    if child.is_file() and child.suffix.lower() in allowed:
                        if not is_excluded(child.relative_to(REPO_ROOT)):
                            targets.append(child)
            elif p.is_file():
                if not is_excluded(p.relative_to(REPO_ROOT)):
                    targets.append(p)
            else:
                raise FileNotFoundError(f"Target not found: {f}")
    elif scan_all:
        for child in sorted(REPO_ROOT.rglob("*")):
            if child.is_file() and child.suffix.lower() in allowed:
                if not is_excluded(child.relative_to(REPO_ROOT)):
                    targets.append(child)
    return targets


def sync_translation_memory(lang: str) -> int:
    """Collect all approved single-line comment/docstring translations into translation_memory.json."""
    cat_dir = I18N_DIR / "catalogs" / lang
    tm_data = load_json(TM_PATH, {"schema_version": 1, "entries": {}})
    tm_entries: Dict[str, Dict[str, str]] = tm_data.setdefault("entries", {})
    added = 0
    if not cat_dir.is_dir():
        return 0
    for cat_path in sorted(cat_dir.glob("*.json")):
        cat = json.loads(cat_path.read_text(encoding="utf-8"))
        for rec in cat.get("files", {}).values():
            for e in rec.get("entries", []):
                if e.get("status") != "approved" or not e.get("translation"):
                    continue
                if e.get("kind") == "markdown_cell":
                    continue
                src = e.get("source", "")
                if "\n" in src:
                    continue
                key = norm_tm_key(src)
                if not key:
                    continue
                existing = tm_entries.get(key)
                if not existing or existing.get(lang) != e["translation"]:
                    tm_entries.setdefault(key, {})[lang] = e["translation"]
                    tm_entries[key]["status"] = "approved"
                    added += 1
    save_json(TM_PATH, tm_data)
    return added


def _extract_file_units(p: Path, code_lang: str) -> tuple[str, str, List[Dict[str, Any]]]:
    """Return (source_text, encoding, list_of_unit_dicts)."""
    src, enc = read_text_with_encoding(p)
    if code_lang == "ipynb":
        nb = json.loads(src)
        units = extract_ipynb_units(nb)
        return src, enc, units
    segs = extract_segments(src, code_lang)
    units = [
        {
            "unit_id": str(idx),
            "kind": seg.kind,
            "line": seg.start_line,
            "end_line": seg.end_line,
            "text": seg.text,
        }
        for idx, seg in enumerate(segs)
    ]
    return src, enc, units


def extract_into_catalogs(
    targets: List[Path],
    lang: str,
    prune_obsolete: bool = False,
    export_pending: Path | None = None,
) -> Dict[str, int]:
    catalog_dir = I18N_DIR / "catalogs" / lang
    tm_data = load_json(TM_PATH, {"schema_version": 1, "entries": {}})
    tm_entries: Dict[str, Dict[str, str]] = tm_data.get("entries", {})

    by_catalog: Dict[str, List[Path]] = {}
    for p in targets:
        rel = p.relative_to(REPO_ROOT).as_posix()
        by_catalog.setdefault(catalog_name_for_relpath(rel), []).append(p)

    stats = {
        "files": 0,
        "segments": 0,
        "approved": 0,
        "skip": 0,
        "tm_autofilled": 0,
        "draft": 0,
        "untranslated": 0,
        "stale": 0,
        "obsolete": 0,
    }
    pending_batch: List[Dict[str, Any]] = []

    for cat_name, paths in sorted(by_catalog.items()):
        cat_path = catalog_dir / f"{cat_name}.json"
        cat_data = load_json(
            cat_path,
            {"schema_version": 1, "language": lang, "folder": cat_name, "files": {}},
        )
        files_map: Dict[str, Any] = cat_data.setdefault("files", {})

        for p in paths:
            rel = p.relative_to(REPO_ROOT).as_posix()
            code_lang = detect_language(p.suffix)
            src, enc, units = _extract_file_units(p, code_lang)
            stats["files"] += 1

            old_file_rec = files_map.get(rel, {})
            old_entries_list: List[Dict[str, Any]] = old_file_rec.get("entries", [])
            old_by_id = {e["id"]: e for e in old_entries_list}
            old_by_hash = {
                e["source_sha256"]: e
                for e in old_entries_list
                if e.get("status") in ("approved", "draft", "skip")
            }

            new_entries: List[Dict[str, Any]] = []
            seen_ids = set()

            for u in units:
                entry_id = f"{rel}#{u['unit_id']}"
                seen_ids.add(entry_id)
                src_text = u["text"]
                src_hash = sha256_short(src_text)
                stats["segments"] += 1

                prev = old_by_id.get(entry_id)
                if prev and prev.get("source_sha256") == src_hash:
                    entry = dict(prev)
                    entry["kind"] = u["kind"]
                    entry["line"] = u["line"]
                    entry["end_line"] = u["end_line"]
                    entry["source"] = src_text
                elif prev and prev.get("translation"):
                    entry = {
                        "id": entry_id,
                        "kind": u["kind"],
                        "line": u["line"],
                        "end_line": u["end_line"],
                        "source": src_text,
                        "source_sha256": src_hash,
                        "previous_source": prev.get("source", ""),
                        "translation": prev.get("translation", ""),
                        "status": "stale",
                    }
                elif src_hash in old_by_hash:
                    moved = old_by_hash[src_hash]
                    entry = {
                        "id": entry_id,
                        "kind": u["kind"],
                        "line": u["line"],
                        "end_line": u["end_line"],
                        "source": src_text,
                        "source_sha256": src_hash,
                        "translation": moved.get("translation", ""),
                        "status": moved["status"],
                    }
                else:
                    tm_hit = None
                    if u["kind"] != "markdown_cell" and "\n" not in src_text:
                        tm_hit = tm_entries.get(norm_tm_key(src_text))
                    if tm_hit and tm_hit.get(lang):
                        entry = {
                            "id": entry_id,
                            "kind": u["kind"],
                            "line": u["line"],
                            "end_line": u["end_line"],
                            "source": src_text,
                            "source_sha256": src_hash,
                            "translation": tm_hit[lang],
                            "status": tm_hit.get("status", "approved"),
                        }
                        stats["tm_autofilled"] += 1
                    else:
                        entry = {
                            "id": entry_id,
                            "kind": u["kind"],
                            "line": u["line"],
                            "end_line": u["end_line"],
                            "source": src_text,
                            "source_sha256": src_hash,
                            "translation": "",
                            "status": "untranslated",
                        }

                st = entry.get("status", "untranslated")
                if st in stats:
                    stats[st] += 1
                if st in ("untranslated", "stale"):
                    pending_batch.append(
                        {
                            "catalog": cat_name,
                            "file": rel,
                            "id": entry_id,
                            "kind": u["kind"],
                            "line": u["line"],
                            "line_count": src_text.count("\n") + 1,
                            "source": src_text,
                            "status": st,
                        }
                    )
                new_entries.append(entry)

            obsolete_entries = [e for e in old_entries_list if e["id"] not in seen_ids]
            if obsolete_entries and not prune_obsolete:
                for oe in obsolete_entries:
                    oe_copy = dict(oe)
                    oe_copy["status"] = "obsolete"
                    new_entries.append(oe_copy)
                    stats["obsolete"] += 1

            files_map[rel] = {
                "code_language": code_lang,
                "source_encoding": enc,
                "source_file_sha256": sha256_short(src),
                "entries": new_entries,
            }

        save_json(cat_path, cat_data)

    if export_pending is not None:
        save_json(
            export_pending,
            {"schema_version": 1, "language": lang, "pending_count": len(pending_batch), "items": pending_batch},
        )

    return stats


def main() -> None:
    parser = argparse.ArgumentParser(description="Extract .m/.py/.ipynb translatable units into i18n catalogs.")
    parser.add_argument("--lang", default="pt-BR", help="Target locale (default: pt-BR)")
    parser.add_argument("--files", nargs="+", help="Specific files or folders (relative to dsp-telecom-book-code)")
    parser.add_argument("--all", action="store_true", help="Scan all non-excluded .m, .py, and .ipynb files")
    parser.add_argument("--no-notebooks", action="store_true", help="Exclude .ipynb files when scanning")
    parser.add_argument("--prune-obsolete", action="store_true", help="Drop obsolete entries from catalogs")
    parser.add_argument("--sync-tm", action="store_true", help="Sync approved catalog translations into translation_memory.json")
    parser.add_argument("--export-pending", type=Path, help="Optional JSON output containing untranslated/stale entries")
    args = parser.parse_args()

    if args.sync_tm:
        added = sync_translation_memory(args.lang)
        print(json.dumps({"tm_synced_entries": added}, indent=2))
        if not args.files and not args.all:
            return

    if not args.files and not args.all:
        parser.error("Provide --files <paths...>, --all, or --sync-tm.")

    targets = collect_target_files(args.files, args.all, include_notebooks=not args.no_notebooks)
    stats = extract_into_catalogs(
        targets,
        lang=args.lang,
        prune_obsolete=args.prune_obsolete,
        export_pending=args.export_pending,
    )
    print(json.dumps(stats, indent=2))


if __name__ == "__main__":
    main()
