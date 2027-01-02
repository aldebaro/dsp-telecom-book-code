#!/usr/bin/env python3
"""
Validate i18n glossary, translation catalogs (.m, .py, .ipynb), and generated localized files:
1. Glossary schema & duplicate check.
2. Catalog integrity against live EN files (missing, stale, obsolete, 1-to-1 line count for code).
3. Forbidden-term hygiene on all translated strings.
4. Executable-code token/AST equivalence & line-count parity for generated build/<lang>/.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path
from typing import List

from lexer import (
    assert_executable_equivalence,
    detect_language,
    extract_ipynb_units,
    extract_segments,
    read_text_with_encoding,
)

REPO_ROOT = Path(__file__).resolve().parents[2]
I18N_DIR = REPO_ROOT / "i18n"
GLOSSARY_PATH = I18N_DIR / "glossary.json"


def sha256_short(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:16]


def validate(lang: str, build_dir: Path | None, strict: bool = False) -> int:
    errors: List[str] = []
    warnings: List[str] = []

    if not GLOSSARY_PATH.is_file():
        errors.append(f"Missing glossary: {GLOSSARY_PATH}")
        forbidden_rules = []
    else:
        glossary = json.loads(GLOSSARY_PATH.read_text(encoding="utf-8"))
        seen_en = set()
        for t in glossary.get("terms", []):
            key = t["en"].strip().lower()
            if key in seen_en:
                errors.append(f"Duplicate glossary term: {t['en']!r}")
            seen_en.add(key)
        forbidden_rules = glossary.get("forbidden_terms", {}).get(lang, [])

    cat_dir = I18N_DIR / "catalogs" / lang
    if not cat_dir.is_dir():
        warnings.append(f"No catalog directory yet: {cat_dir}")
        cat_files = []
    else:
        cat_files = sorted(cat_dir.glob("*.json"))

    checked_files = 0
    checked_entries = 0
    approved_entries = 0
    skipped_entries = 0

    for cat_path in cat_files:
        cat = json.loads(cat_path.read_text(encoding="utf-8"))
        for rel, rec in cat.get("files", {}).items():
            src_path = REPO_ROOT / rel
            if not src_path.is_file():
                errors.append(f"[{cat_path.name}] Source file no longer exists: {rel}")
                continue
            checked_files += 1
            code_lang = detect_language(rel)
            src_text, _ = read_text_with_encoding(src_path)

            if code_lang == "ipynb":
                units = extract_ipynb_units(json.loads(src_text))
                live_items = [(f"{rel}#{u['unit_id']}", u["kind"], u["text"]) for u in units]
            else:
                segs = extract_segments(src_text, code_lang)
                live_items = [(f"{rel}#{i}", seg.kind, seg.text) for i, seg in enumerate(segs)]

            entries_by_id = {e["id"]: e for e in rec.get("entries", [])}
            valid_ids = set()

            for eid, kind, live_text in live_items:
                valid_ids.add(eid)
                checked_entries += 1
                entry = entries_by_id.get(eid)
                if not entry:
                    errors.append(f"Missing catalog entry: {eid}")
                    continue

                live_hash = sha256_short(live_text)
                if entry.get("source_sha256") != live_hash:
                    msg = f"Stale catalog entry (EN source changed): {eid}"
                    (errors if strict else warnings).append(msg)

                st = entry.get("status", "untranslated")
                tr = entry.get("translation", "")
                if st == "approved":
                    approved_entries += 1
                    if not tr:
                        errors.append(f"Approved entry has empty translation: {eid}")
                elif st == "skip":
                    skipped_entries += 1
                elif st in ("untranslated", "stale", "draft"):
                    (errors if strict else warnings).append(f"Entry {eid} has status={st!r}")

                if tr:
                    if kind != "markdown_cell" and live_text.count("\n") != tr.count("\n"):
                        errors.append(
                            f"Line-count mismatch in {eid}: EN={live_text.count(chr(10)) + 1}, {lang}={tr.count(chr(10)) + 1}"
                        )
                    for rule in forbidden_rules:
                        if re.search(rule["pattern"], tr, flags=re.IGNORECASE):
                            errors.append(
                                f"Forbidden term {rule['pattern']!r} in {eid}: {tr!r} "
                                f"(use {rule['replacement']!r}; {rule['reason']})"
                            )

            for e in rec.get("entries", []):
                if e["id"] not in valid_ids:
                    (errors if strict else warnings).append(f"Obsolete entry in catalog: {e['id']}")

            if build_dir and (build_dir / rel).is_file():
                loc_text, _ = read_text_with_encoding(build_dir / rel)
                try:
                    assert_executable_equivalence(src_text, loc_text, code_lang)
                except AssertionError as exc:
                    errors.append(f"Equivalence failure in {build_dir / rel}: {exc}")

    print(
        f"Validation summary ({lang}): files={checked_files}, entries={checked_entries}, "
        f"approved={approved_entries}, skip={skipped_entries}, "
        f"warnings={len(warnings)}, errors={len(errors)}"
    )
    for w in warnings[:25]:
        print(f"  [WARN] {w}")
    for e in errors[:50]:
        print(f"  [ERROR] {e}")

    return 1 if errors else 0


def main() -> None:
    parser = argparse.ArgumentParser(description="Validate i18n catalogs and generated localized files.")
    parser.add_argument("--lang", default="pt-BR", help="Target locale (default: pt-BR)")
    parser.add_argument("--build-dir", type=Path, help="Generated build directory (default: build/<lang>)")
    parser.add_argument("--strict", action="store_true", help="Treat warnings (untranslated/stale/obsolete) as errors")
    args = parser.parse_args()

    build_dir = args.build_dir if args.build_dir else (REPO_ROOT / "build" / args.lang)
    if not build_dir.is_absolute():
        build_dir = REPO_ROOT / build_dir
    if not build_dir.is_dir():
        build_dir = None

    sys.exit(validate(args.lang, build_dir, strict=args.strict))


if __name__ == "__main__":
    main()
