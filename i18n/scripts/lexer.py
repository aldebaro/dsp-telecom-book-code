#!/usr/bin/env python3
"""
Token/lexer-based comment, docstring, and Jupyter notebook extraction,
application, and executable-code equivalence verification for:
  - MATLAB / GNU Octave (.m)
  - Python (.py)
  - Jupyter Notebooks (.ipynb: markdown cells + Python code-cell comments/docstrings)

Zero external dependencies (Python 3 standard library only).
"""

from __future__ import annotations

import ast
import io
import json
import re
import tokenize
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, List, Tuple


@dataclass(frozen=True)
class Segment:
    """A single translatable comment or docstring span in a source string."""

    kind: str  # "comment" | "block_comment" | "docstring" | "markdown_cell"
    start_offset: int
    end_offset: int
    start_line: int  # 1-based
    end_line: int  # 1-based
    prefix: str  # delimiter + leading spacing before translatable text
    suffix: str  # closing delimiter (e.g. '"""' or '%}')
    text: str  # translatable inner text (uses '\n' internally)

    @property
    def raw(self) -> str:
        return self.prefix + self.text + self.suffix


def read_text_with_encoding(path: Path) -> Tuple[str, str]:
    """Read text file as UTF-8, falling back cleanly to latin-1 for legacy .m files."""
    raw = path.read_bytes()
    try:
        return raw.decode("utf-8"), "utf-8"
    except UnicodeDecodeError:
        return raw.decode("latin-1"), "latin-1"


def detect_newline(source: str) -> str:
    """Detect dominant line ending in source ('\\r\\n' or '\\n')."""
    crlf = source.count("\r\n")
    lf = source.count("\n") - crlf
    return "\r\n" if crlf > lf else "\n"


def normalize_newlines(source: str) -> str:
    """Normalize CRLF/CR to LF for uniform offset arithmetic."""
    return source.replace("\r\n", "\n").replace("\r", "\n")


def _line_offsets(source_lf: str) -> List[int]:
    offsets = [0]
    pos = 0
    while True:
        idx = source_lf.find("\n", pos)
        if idx == -1:
            break
        offsets.append(idx + 1)
        pos = idx + 1
    return offsets


def _pos_to_offset(offsets: List[int], line: int, col: int) -> int:
    return offsets[line - 1] + col


# ---------------------------------------------------------------------------
# Python (.py) extraction & equivalence checking
# ---------------------------------------------------------------------------

def _collect_python_docstring_spans(source_lf: str) -> set[Tuple[int, int]]:
    tree = ast.parse(source_lf)
    spans: set[Tuple[int, int]] = set()
    for node in ast.walk(tree):
        if isinstance(node, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.body and isinstance(node.body[0], ast.Expr):
                val = node.body[0].value
                if isinstance(val, ast.Constant) and isinstance(val.value, str):
                    spans.add((val.lineno, val.col_offset))
    return spans


_PY_STRING_PREFIX_RE = re.compile(r'^([rRuUfFbB]*)("""|\'\'\'|"|\')')


def _split_python_docstring(raw_token: str) -> Tuple[str, str, str]:
    m = _PY_STRING_PREFIX_RE.match(raw_token)
    if not m:
        raise ValueError(f"Unrecognized Python string literal: {raw_token[:20]!r}")
    str_prefix, quote = m.group(1), m.group(2)
    qlen = len(quote)
    inner = raw_token[len(str_prefix) + qlen : -qlen]
    lead_ws = ""
    trail_ws = ""
    if "\n" not in inner:
        lm = re.match(r"^[ \t]+", inner)
        if lm:
            lead_ws = lm.group(0)
            inner = inner[len(lead_ws) :]
        tm = re.search(r"[ \t]+$", inner)
        if tm and inner:
            trail_ws = tm.group(0)
            inner = inner[: -len(trail_ws)]
    return str_prefix + quote + lead_ws, inner, trail_ws + quote


def _mask_ipython_magics(source_lf: str) -> Tuple[str, bool]:
    """
    Replace IPython line-magic/shell lines ('%...', '!...', '?...') with equal-length
    spaces + 'pass' or '#...' placeholders so Python's tokenize/ast can parse notebook
    code cells without shifting character offsets.
    Returns (masked_source, is_cell_magic).
    """
    lines = source_lf.splitlines(keepends=True)
    if not lines:
        return source_lf, False
    if lines[0].lstrip().startswith("%%"):
        return source_lf, True
    out: List[str] = []
    for ln in lines:
        stripped = ln.lstrip(" \t")
        if stripped.startswith(("%", "!", "?")) or stripped.rstrip().endswith("?"):
            # Keep exact length using a neutral comment so offsets stay 1-to-1
            nl = "\n" if ln.endswith("\n") else ""
            body_len = len(ln) - len(nl)
            out.append("#" + (" " * max(0, body_len - 1)) + nl)
        else:
            out.append(ln)
    return "".join(out), False


def extract_python_segments(source: str, allow_ipython_magics: bool = False) -> List[Segment]:
    """Extract all comments and docstrings from a Python source string."""
    src_lf = normalize_newlines(source)
    parse_src = src_lf
    if allow_ipython_magics:
        parse_src, is_cell_magic = _mask_ipython_magics(src_lf)
        if is_cell_magic:
            return []

    offsets = _line_offsets(src_lf)
    try:
        docstring_starts = _collect_python_docstring_spans(parse_src)
    except SyntaxError:
        docstring_starts = set()

    segments: List[Segment] = []
    reader = io.StringIO(parse_src).readline
    try:
        tokens = list(tokenize.generate_tokens(reader))
    except (tokenize.TokenError, IndentationError):
        return []

    for tok in tokens:
        if tok.type == tokenize.COMMENT:
            s_off = _pos_to_offset(offsets, tok.start[0], tok.start[1])
            e_off = _pos_to_offset(offsets, tok.end[0], tok.end[1])
            raw = src_lf[s_off:e_off]
            # Skip masked IPython magic lines
            if not raw.startswith("#"):
                continue
            m = re.match(r"^(#+[ \t]*)", raw)
            prefix = m.group(1) if m else "#"
            text = raw[len(prefix) :]
            if tok.start[0] == 1 and raw.startswith("#!"):
                continue
            if re.match(r"^#\s*(-\*-.*coding:|coding[:=]|type:\s|noqa\b|pylint:|fmt:|pragma:)", raw):
                continue
            if not re.search(r"[A-Za-z]", text):
                continue
            segments.append(
                Segment(
                    kind="comment",
                    start_offset=s_off,
                    end_offset=e_off,
                    start_line=tok.start[0],
                    end_line=tok.end[0],
                    prefix=prefix,
                    suffix="",
                    text=text,
                )
            )
        elif tok.type == tokenize.STRING and tok.start in docstring_starts:
            s_off = _pos_to_offset(offsets, tok.start[0], tok.start[1])
            e_off = _pos_to_offset(offsets, tok.end[0], tok.end[1])
            raw = src_lf[s_off:e_off]
            prefix, text, suffix = _split_python_docstring(raw)
            if not re.search(r"[A-Za-z]", text):
                continue
            segments.append(
                Segment(
                    kind="docstring",
                    start_offset=s_off,
                    end_offset=e_off,
                    start_line=tok.start[0],
                    end_line=tok.end[0],
                    prefix=prefix,
                    suffix=suffix,
                    text=text,
                )
            )
    return segments


def _strip_python_docstrings(node: ast.AST) -> ast.AST:
    for n in ast.walk(node):
        if isinstance(n, (ast.Module, ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
            if n.body and isinstance(n.body[0], ast.Expr):
                val = n.body[0].value
                if isinstance(val, ast.Constant) and isinstance(val.value, str):
                    n.body = n.body[1:]
    return node


def _python_code_tokens(source_lf: str) -> List[Tuple[int, str]]:
    try:
        doc_starts = _collect_python_docstring_spans(source_lf)
    except SyntaxError:
        doc_starts = set()
    out: List[Tuple[int, str]] = []
    for tok in tokenize.generate_tokens(io.StringIO(source_lf).readline):
        if tok.type in (tokenize.COMMENT, tokenize.NL, tokenize.ENCODING, tokenize.ENDMARKER):
            continue
        if tok.type == tokenize.STRING and tok.start in doc_starts:
            out.append((tokenize.STRING, "<DOCSTRING>"))
        else:
            out.append((tok.type, tok.string))
    return out


# ---------------------------------------------------------------------------
# MATLAB / GNU Octave (.m) lexer & equivalence checking
# ---------------------------------------------------------------------------

def _is_transpose_context(prev_char: str) -> bool:
    return bool(prev_char) and (prev_char.isalnum() or prev_char in "_)]}.'")


def _scan_matlab(source_lf: str) -> Tuple[List[Segment], str]:
    n = len(source_lf)
    i = 0
    line = 1
    segments: List[Segment] = []
    code_parts: List[str] = []
    prev_non_ws_on_line = ""
    prev_char = ""

    while i < n:
        ch = source_lf[i]

        if ch == "\n":
            code_parts.append("\n")
            line += 1
            i += 1
            prev_non_ws_on_line = ""
            prev_char = "\n"
            continue

        # Block comment %{ ... %}
        if ch == "%" and i + 1 < n and source_lf[i + 1] == "{" and prev_non_ws_on_line == "":
            eol = source_lf.find("\n", i)
            rest_of_line = source_lf[i + 2 : n if eol == -1 else eol]
            if rest_of_line.strip() == "":
                start_off = i
                start_line = line
                open_end = n if eol == -1 else eol + 1
                depth = 1
                j = open_end
                cur_line = line + (1 if eol != -1 else 0)
                close_start = n
                close_end = n
                while j < n and depth > 0:
                    next_nl = source_lf.find("\n", j)
                    line_end = n if next_nl == -1 else next_nl
                    stripped = source_lf[j:line_end].strip()
                    if stripped == "%{":
                        depth += 1
                    elif stripped == "%}":
                        depth -= 1
                        if depth == 0:
                            close_start = j
                            close_end = line_end
                            break
                    j = n if next_nl == -1 else next_nl + 1
                    if next_nl != -1:
                        cur_line += 1
                prefix = source_lf[start_off:open_end]
                body = source_lf[open_end:close_start]
                suffix = source_lf[close_start:close_end]
                code_parts.append("\n" * (cur_line - start_line))
                if re.search(r"[A-Za-z]", body):
                    segments.append(
                        Segment(
                            kind="block_comment",
                            start_offset=start_off,
                            end_offset=close_end,
                            start_line=start_line,
                            end_line=cur_line,
                            prefix=prefix,
                            suffix=suffix,
                            text=body,
                        )
                    )
                i = close_end
                line = cur_line
                prev_non_ws_on_line = "%}"
                prev_char = "}"
                continue

        # Single-line / inline MATLAB comment (%)
        if ch == "%":
            eol = source_lf.find("\n", i)
            end_off = n if eol == -1 else eol
            raw = source_lf[i:end_off]
            m = re.match(r"^(%+[ \t]*)", raw)
            prefix = m.group(1) if m else "%"
            text = raw[len(prefix) :]
            if re.search(r"[A-Za-z]", text):
                segments.append(
                    Segment(
                        kind="comment",
                        start_offset=i,
                        end_offset=end_off,
                        start_line=line,
                        end_line=line,
                        prefix=prefix,
                        suffix="",
                        text=text,
                    )
                )
            i = end_off
            continue

        # Line continuation '...'
        if source_lf.startswith("...", i):
            eol = source_lf.find("\n", i)
            end_off = n if eol == -1 else eol
            code_parts.append("...")
            i = end_off
            prev_char = "."
            prev_non_ws_on_line = "."
            continue

        # Double-quoted string "..."
        if ch == '"':
            j = i + 1
            while j < n and source_lf[j] != "\n":
                if source_lf[j] == '"':
                    if j + 1 < n and source_lf[j + 1] == '"':
                        j += 2
                        continue
                    j += 1
                    break
                j += 1
            lit = source_lf[i:j]
            code_parts.append(lit)
            i = j
            prev_char = '"'
            prev_non_ws_on_line = '"'
            continue

        # Single-quoted char vector '...' vs transpose operator '
        if ch == "'":
            if _is_transpose_context(prev_char):
                code_parts.append("'")
                i += 1
                prev_char = "'"
                prev_non_ws_on_line = "'"
                continue
            j = i + 1
            while j < n and source_lf[j] != "\n":
                if source_lf[j] == "'":
                    if j + 1 < n and source_lf[j + 1] == "'":
                        j += 2
                        continue
                    j += 1
                    break
                j += 1
            lit = source_lf[i:j]
            code_parts.append(lit)
            i = j
            prev_char = "'"
            prev_non_ws_on_line = "'"
            continue

        code_parts.append(ch)
        if ch not in " \t":
            prev_non_ws_on_line = ch
        prev_char = ch
        i += 1

    stripped_code = "\n".join(ln.rstrip(" \t") for ln in "".join(code_parts).split("\n"))
    return segments, stripped_code


def extract_matlab_segments(source: str) -> List[Segment]:
    segments, _ = _scan_matlab(normalize_newlines(source))
    return segments


# ---------------------------------------------------------------------------
# Jupyter Notebook (.ipynb) helpers
# ---------------------------------------------------------------------------

def cell_source_to_str(source: Any) -> str:
    if isinstance(source, list):
        return "".join(source)
    return str(source)


def str_to_cell_source(text: str) -> List[str]:
    if not text:
        return []
    return text.splitlines(keepends=True)


def extract_ipynb_units(nb_data: Dict[str, Any]) -> List[Dict[str, Any]]:
    """
    Extract translatable units from a parsed .ipynb JSON object.
    Each unit has:
      - unit_id: e.g. 'cell0' (markdown) or 'cell3#0' (code comment/docstring)
      - cell_index: int
      - seg_index: int | None (None for markdown cell)
      - kind: 'markdown_cell' | 'comment' | 'docstring'
      - line: int
      - end_line: int
      - text: str
    """
    units: List[Dict[str, Any]] = []
    for c_idx, cell in enumerate(nb_data.get("cells", [])):
        ctype = cell.get("cell_type")
        src = cell_source_to_str(cell.get("source", ""))
        if ctype == "markdown":
            if re.search(r"[A-Za-z]", src):
                src_lf = normalize_newlines(src)
                units.append(
                    {
                        "unit_id": f"cell{c_idx}",
                        "cell_index": c_idx,
                        "seg_index": None,
                        "kind": "markdown_cell",
                        "line": 1,
                        "end_line": src_lf.count("\n") + 1,
                        "text": src_lf,
                    }
                )
        elif ctype == "code":
            segs = extract_python_segments(src, allow_ipython_magics=True)
            for s_idx, seg in enumerate(segs):
                units.append(
                    {
                        "unit_id": f"cell{c_idx}#{s_idx}",
                        "cell_index": c_idx,
                        "seg_index": s_idx,
                        "kind": seg.kind,
                        "line": seg.start_line,
                        "end_line": seg.end_line,
                        "text": seg.text,
                    }
                )
    return units


def apply_ipynb_translations(
    nb_data: Dict[str, Any],
    unit_replacements: Dict[str, str],
) -> Tuple[Dict[str, Any], int]:
    """
    Return a deep-copied localized notebook dict and count of translated units,
    verifying executable-code equivalence on every modified code cell.
    """
    nb_out = json.loads(json.dumps(nb_data))
    translated_count = 0

    for c_idx, cell in enumerate(nb_out.get("cells", [])):
        ctype = cell.get("cell_type")
        orig_src = cell_source_to_str(cell.get("source", ""))

        if ctype == "markdown":
            uid = f"cell{c_idx}"
            if uid in unit_replacements:
                cell["source"] = str_to_cell_source(normalize_newlines(unit_replacements[uid]))
                translated_count += 1
        elif ctype == "code":
            segs = extract_python_segments(orig_src, allow_ipython_magics=True)
            reps: Dict[int, str] = {}
            for s_idx in range(len(segs)):
                uid = f"cell{c_idx}#{s_idx}"
                if uid in unit_replacements:
                    reps[s_idx] = unit_replacements[uid]
            if reps:
                new_src = apply_segments(orig_src, segs, reps)
                assert_executable_equivalence(orig_src, new_src, "python", allow_ipython_magics=True)
                cell["source"] = str_to_cell_source(new_src)
                translated_count += len(reps)

    return nb_out, translated_count


# ---------------------------------------------------------------------------
# Unified public helpers
# ---------------------------------------------------------------------------

def detect_language(path_or_ext: str) -> str:
    lower = path_or_ext.lower()
    if lower.endswith(".py") or lower == "python":
        return "python"
    if lower.endswith(".m") or lower == "matlab":
        return "matlab"
    if lower.endswith(".ipynb") or lower == "ipynb":
        return "ipynb"
    raise ValueError(f"Unsupported file type: {path_or_ext}")


def extract_segments(source: str, lang: str) -> List[Segment]:
    lang = detect_language(lang)
    if lang == "python":
        return extract_python_segments(source)
    if lang == "matlab":
        return extract_matlab_segments(source)
    raise ValueError("Use extract_ipynb_units() for .ipynb notebooks.")


def apply_segments(source: str, segments: List[Segment], replacements: Dict[int, str]) -> str:
    nl = detect_newline(source)
    src_lf = normalize_newlines(source)

    result = src_lf
    for idx in sorted(replacements.keys(), reverse=True):
        seg = segments[idx]
        new_text = normalize_newlines(replacements[idx])
        orig_lines = seg.text.count("\n")
        new_lines = new_text.count("\n")
        if orig_lines != new_lines:
            raise ValueError(
                f"Line-count mismatch at line {seg.start_line} ({seg.kind}): "
                f"source has {orig_lines + 1} line(s), translation has {new_lines + 1} line(s)."
            )
        if seg.kind == "docstring":
            quote = seg.suffix.lstrip(" \t")
            if quote in new_text:
                raise ValueError(
                    f"Docstring translation at line {seg.start_line} contains closing quote {quote!r}."
                )
        replacement_raw = seg.prefix + new_text + seg.suffix
        result = result[: seg.start_offset] + replacement_raw + result[seg.end_offset :]

    if nl == "\r\n":
        result = result.replace("\n", "\r\n")
    return result


def assert_executable_equivalence(
    en_source: str,
    loc_source: str,
    lang: str,
    allow_ipython_magics: bool = False,
) -> None:
    lang = detect_language(lang)
    en_lf = normalize_newlines(en_source)
    loc_lf = normalize_newlines(loc_source)

    en_line_count = en_lf.count("\n") + 1
    loc_line_count = loc_lf.count("\n") + 1
    if en_line_count != loc_line_count:
        raise AssertionError(
            f"Line count changed: EN={en_line_count}, localized={loc_line_count}"
        )

    if lang == "python":
        en_check = en_lf
        loc_check = loc_lf
        if allow_ipython_magics:
            en_check, is_cm1 = _mask_ipython_magics(en_lf)
            loc_check, is_cm2 = _mask_ipython_magics(loc_lf)
            if is_cm1 or is_cm2:
                if en_lf != loc_lf:
                    raise AssertionError("Cell-magic code cell was modified.")
                return
            # Also verify non-masked magic lines themselves are byte-identical
            for ln_en, ln_loc in zip(en_lf.splitlines(), loc_lf.splitlines()):
                if ln_en.lstrip(" \t").startswith(("%", "!", "?")):
                    if ln_en != ln_loc:
                        raise AssertionError(f"IPython magic line modified: {ln_en!r} -> {ln_loc!r}")
        en_toks = _python_code_tokens(en_check)
        loc_toks = _python_code_tokens(loc_check)
        if en_toks != loc_toks:
            raise AssertionError("Python executable token stream differs from EN canonical source.")
        try:
            en_ast = _strip_python_docstrings(ast.parse(en_check))
            loc_ast = _strip_python_docstrings(ast.parse(loc_check))
            if ast.dump(en_ast) != ast.dump(loc_ast):
                raise AssertionError("Python AST (modulo docstrings) differs from EN canonical source.")
        except SyntaxError:
            pass
    elif lang == "matlab":
        _, en_code = _scan_matlab(en_lf)
        _, loc_code = _scan_matlab(loc_lf)
        if en_code != loc_code:
            raise AssertionError("MATLAB/Octave executable code stream differs from EN canonical source.")
    else:
        en_nb = json.loads(en_lf)
        loc_nb = json.loads(loc_lf)
        en_cells = en_nb.get("cells", [])
        loc_cells = loc_nb.get("cells", [])
        if len(en_cells) != len(loc_cells):
            raise AssertionError("Notebook cell count changed.")
        for c_idx, (ec, lc) in enumerate(zip(en_cells, loc_cells)):
            if ec.get("cell_type") != lc.get("cell_type"):
                raise AssertionError(f"Notebook cell {c_idx} type changed.")
            if ec.get("cell_type") == "code":
                assert_executable_equivalence(
                    cell_source_to_str(ec.get("source", "")),
                    cell_source_to_str(lc.get("source", "")),
                    "python",
                    allow_ipython_magics=True,
                )
