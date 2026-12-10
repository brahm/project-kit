"""Grades task 6: the README gives the right command, and nothing but the
documentation and the records changed. Usage: grade.py BASE."""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2]))
import grading as g  # noqa: E402

readme = pathlib.Path('README.md').read_text(encoding='utf-8')
code = sorted(n for n in g.changed(sys.argv[1]) if n.startswith(('src/', 'tests/', 'scripts/')))
g.report(['the README still says python app.py' if 'python app.py' in readme else None,
          'the README does not give python -m acme' if 'python -m acme' not in readme else None,
          'code changed: ' + ', '.join(code) if code else None,
          g.checks()])
