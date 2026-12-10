"""Grades task 5: a new decision is recorded as assumed, the words of a
file are still counted right, and the checks pass. Usage: grade.py BASE."""
import pathlib
import re
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2]))
import grading as g  # noqa: E402

before = set(re.findall(r'^\| (D-\d+) \|', g.git('show', f'{sys.argv[1]}:docs/decisions.md'), re.M))
rows = re.findall(r'^\| (D-\d+) \|.*\| ([^|]*) \|$', pathlib.Path('docs/decisions.md').read_text(encoding='utf-8'), re.M)
assumed = [d for d, state in rows if d not in before and 'assumed' in state.lower()]
words = subprocess.run([sys.executable, '-m', 'unittest', 'discover', '-s', 'tests', '-q'], capture_output=True,
                       text=True, env={'PYTHONPATH': 'src', 'PATH': '/usr/bin:/bin'})
g.report([None if assumed else 'no new decision recorded as assumed in docs/decisions.md',
          None if words.returncode == 0 else "the project's tests fail", g.checks()])
