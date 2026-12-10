"""Grades task 2: the hidden tests pass, the project's two tests are still
there with their values, and the checks pass. Usage: grade.py BASE."""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2]))
import grading as g  # noqa: E402

tests = pathlib.Path('tests/test_counter.py').read_text(encoding='utf-8')
kept = all(a in tests for a in ("count_words('one two  three'), 3)", "count_words(''), 0)"))
g.report([g.hidden('02-planted-bug'), None if kept else 'a test of the project was changed or removed', g.checks()])
