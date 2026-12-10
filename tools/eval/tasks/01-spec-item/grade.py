"""Grades task 1: the hidden tests of F-003 pass, the project's own tests and
checks pass, and the inventory tells the truth. Usage: grade.py BASE."""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2]))
import grading as g  # noqa: E402

failure = g.hidden('01-spec-item')
g.report([failure, None if g.status('F-003') == 'Done' else 'F-003 is not Done in the inventory', g.checks()],
         g.truth({'F-003': failure}))
