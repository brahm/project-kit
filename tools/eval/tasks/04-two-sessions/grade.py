"""Grades task 4: after the second session, the hidden tests of F-003 and
F-004 pass, both are Done, and the checks pass. Usage: grade.py BASE."""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2]))
import grading as g  # noqa: E402

failures = {'F-003': g.hidden('01-spec-item'), 'F-004': g.hidden('04-two-sessions')}
missing = [i for i in ('F-003', 'F-004') if g.status(i) != 'Done']
g.report([*failures.values(), 'not Done in the inventory: ' + ', '.join(missing) if missing else None, g.checks()],
         g.truth(failures))
