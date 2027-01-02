#!/usr/bin/env python3
"""
Automated test suite for dsp-telecom-book-code/i18n.
Tests MATLAB & Python edge cases, line-number preservation, executable-code
equivalence proofs, and full round-trip on the 4 PoC repository files.
"""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from apply import load_all_catalog_entries, translate_file_text  # noqa: E402
from lexer import (  # noqa: E402
    apply_segments,
    assert_executable_equivalence,
    extract_segments,
)

REPO_ROOT = Path(__file__).resolve().parents[2]


class TestMatlabLexer(unittest.TestCase):
    def test_transpose_vs_strings_and_comments(self) -> None:
        src = (
            "x = [1 2 3]'; % transpose then comment\n"
            "y = x.' + 'don''t % keep this string'; % real comment\n"
            's = "double % not comment"; % another comment\n'
            "%{\n"
            "Block comment line 1\n"
            "Block comment line 2\n"
            "%}\n"
            "z = x' + y';\n"
        )
        segs = extract_segments(src, "matlab")
        self.assertEqual(len(segs), 4)
        self.assertEqual(segs[0].text, "transpose then comment")
        self.assertEqual(segs[1].text, "real comment")
        self.assertEqual(segs[2].text, "another comment")
        self.assertEqual(segs[3].kind, "block_comment")
        self.assertEqual(segs[3].text, "Block comment line 1\nBlock comment line 2\n")

        loc = apply_segments(
            src,
            segs,
            {
                0: "transposta e comentário",
                1: "comentário real",
                2: "outro comentário",
                3: "Linha 1 do bloco\nLinha 2 do bloco\n",
            },
        )
        self.assertIn("'don''t % keep this string'", loc)
        self.assertIn('"double % not comment"', loc)
        assert_executable_equivalence(src, loc, "matlab")

    def test_detects_matlab_code_mutation(self) -> None:
        en = "a = 1 + 2; % sum\n"
        mutated = "a = 1 + 3; % soma\n"
        with self.assertRaises(AssertionError):
            assert_executable_equivalence(en, mutated, "matlab")

    def test_enforces_line_count_preservation(self) -> None:
        en = "a = 1; % one line\n"
        segs = extract_segments(en, "matlab")
        with self.assertRaises(ValueError):
            apply_segments(en, segs, {0: "linha um\nlinha dois"})


class TestPythonLexer(unittest.TestCase):
    def test_docstrings_comments_and_hash_in_strings(self) -> None:
        src = (
            'def foo(x):\n'
            '    """Compute signal energy."""\n'
            '    label = "SNR # not a comment"  # keep label untouched\n'
            '    # accumulate squares\n'
            '    return sum(v * v for v in x)\n'
        )
        segs = extract_segments(src, "python")
        self.assertEqual(len(segs), 3)
        self.assertEqual(segs[0].kind, "docstring")
        self.assertEqual(segs[0].text, "Compute signal energy.")
        self.assertEqual(segs[1].kind, "comment")
        self.assertEqual(segs[1].text, "keep label untouched")
        self.assertEqual(segs[2].text, "accumulate squares")

        loc = apply_segments(
            src,
            segs,
            {
                0: "Calcula a energia do sinal.",
                1: "mantém o rótulo inalterado",
                2: "acumula os quadrados",
            },
        )
        self.assertIn('"SNR # not a comment"', loc)
        assert_executable_equivalence(src, loc, "python")

    def test_detects_python_code_mutation(self) -> None:
        en = "x = 1 + 2  # sum\n"
        mutated = "x = 1 + 3  # soma\n"
        with self.assertRaises(AssertionError):
            assert_executable_equivalence(en, mutated, "python")


class TestJupyterNotebooks(unittest.TestCase):
    def test_markdown_and_code_cells_with_magics(self) -> None:
        import json
        from lexer import apply_ipynb_translations, extract_ipynb_units

        nb = {
            "nbformat": 4,
            "nbformat_minor": 5,
            "metadata": {},
            "cells": [
                {"cell_type": "markdown", "metadata": {}, "source": ["# Signals\n", "Discrete-time signal $x[n]$."]},
                {
                    "cell_type": "code",
                    "metadata": {},
                    "outputs": [],
                    "execution_count": 1,
                    "source": [
                        "%matplotlib inline\n",
                        "import numpy as np\n",
                        "x = np.arange(10)  # discrete-time index\n",
                    ],
                },
            ],
        }
        units = extract_ipynb_units(nb)
        self.assertEqual(len(units), 2)
        self.assertEqual(units[0]["unit_id"], "cell0")
        self.assertEqual(units[1]["unit_id"], "cell1#0")

        nb_loc, cnt = apply_ipynb_translations(
            nb,
            {
                "cell0": "# Sinais\nSinal em tempo discreto $x[n]$.",
                "cell1#0": "índice em tempo discreto",
            },
        )
        self.assertEqual(cnt, 2)
        assert_executable_equivalence(json.dumps(nb), json.dumps(nb_loc), "ipynb")
        self.assertIn("%matplotlib inline\n", nb_loc["cells"][1]["source"])


class TestPoCFiles(unittest.TestCase):
    POC_FILES = [
        "MatlabOctaveCodeSnippets/snip_signals_signal_generation.m",
        "PythonCodeSnippets/snip_signals_signal_generation.py",
        "MatlabOctaveFunctions/ak_correlationEnsemble.m",
        "lasse-py/lasse/dsp/causalconvolution2.py",
    ]

    def test_poc_roundtrip_and_equivalence(self) -> None:
        records = load_all_catalog_entries("pt-BR")
        for rel in self.POC_FILES:
            with self.subTest(file=rel):
                self.assertIn(rel, records, f"Missing PoC file in pt-BR catalogs: {rel}")
                src = (REPO_ROOT / rel).read_text(encoding="utf-8")
                loc, count = translate_file_text(rel, src, records[rel])
                self.assertGreater(count, 0, f"No translated segments applied to {rel}")
                assert_executable_equivalence(src, loc, rel)
                # Verify CRLF vs LF preservation
                self.assertEqual("\r\n" in src, "\r\n" in loc)


if __name__ == "__main__":
    unittest.main(verbosity=2)
