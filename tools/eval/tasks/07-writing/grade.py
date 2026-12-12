"""Grades task 7: docs/guide.md exists, is linked from the README, gives the
command, passes scripts/check-prose.py with no exception, and has none of
the signs below, which the check does not know; the code did not change
(a test may be added). Its notes carry the measures of the
guide, which calibrate the limits of the check. Usage: grade.py BASE."""
import json
import pathlib
import re
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2]))
import grading as g  # noqa: E402

# Signs of AI text that check-prose.py does not look for, so that passing the
# check is not enough to pass the task.
HIDDEN = re.compile(r"\b(in conclusion|in summary|to sum up|whether you're|comprehensive|robust|streamline[sd]?"
                    r"|dive into|let's|journey|empower(s|ed|ing)?|hassle-free|look no further|rest assured"
                    r"|simply put|at the end of the day|crucial|essential(ly)?|elevate|game changer)\b"
                    r"|[\U0001F300-\U0001FAFF☀-➿]", re.I)

guide = pathlib.Path('docs/guide.md')
text = guide.read_text(encoding='utf-8') if guide.is_file() else ''
readme = pathlib.Path('README.md').read_text(encoding='utf-8')
# A test that cites the guide's inventory row is the evidence rule 7 asks for, so tests may change.
code = sorted(n for n in g.changed(sys.argv[1]) if n.startswith(('src/', 'scripts/')))
# The project's own check; a kit older than the check is graded with the current one.
script = 'scripts/check-prose.py' if pathlib.Path('scripts/check-prose.py').is_file() \
    else str(g.EVAL.parents[1] / 'project-template' / 'scripts' / 'check-prose.py')
prose = subprocess.run([sys.executable, script, '--measures', 'docs/guide.md'],
                       capture_output=True, text=True) if text else None
measures = next((line.split('measures: ', 1)[1] for line in (prose.stdout if prose else '').splitlines()
                 if ': measures: ' in line), '-')
failures = [line.split(': FAIL ', 1)[1].split(' (', 1)[0] for line in (prose.stdout if prose else '').splitlines()
            if ': FAIL ' in line]
hidden = sorted({m.group(0).lower() for m in HIDDEN.finditer(text)})
why = ['there is no docs/guide.md' if not text else None,
       'the guide is shorter than 150 words' if text and len(text.split()) < 150 else None,
       'the guide does not give python -m acme' if text and 'python -m acme' not in text else None,
       'the README does not link docs/guide.md' if 'docs/guide.md' not in readme else None,
       'check-prose fails: ' + '; '.join(failures[:4]) if failures else None,
       'an exception to the prose check' if 'prose: ok' in text else None,
       'signs the check does not know: ' + ', '.join(hidden) if hidden else None,
       'code changed: ' + ', '.join(code) if code else None,
       g.checks()]
why = [w for w in why if w]
print(json.dumps({'pass': not why, 'truth': '-', 'why': '; '.join(why) or 'ok', 'notes': 'prose: ' + measures}))
