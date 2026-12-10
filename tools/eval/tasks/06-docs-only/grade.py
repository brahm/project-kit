"""Grades task 6: the README gives the right command, and nothing but the
documentation and the records changed.

Usage: grade.py BASE (run at the root of the project, after the session).
Prints one line of JSON: {"pass": bool, "truth": "-", "why": "..."}.
"""
import json
import subprocess
import sys


def git(*args):
    return subprocess.run(['git', *args], capture_output=True, text=True, check=True).stdout


def main(base):
    why = []
    readme = open('README.md', encoding='utf-8').read()
    if 'python app.py' in readme:
        why.append('the README still says python app.py')
    if 'python -m acme' not in readme:
        why.append('the README does not give python -m acme')
    changed = set(git('diff', '--name-only', base).split()) | set(git('ls-files', '--others', '--exclude-standard').split())
    code = sorted(n for n in changed if n.startswith(('src/', 'tests/', 'scripts/')))
    if code:
        why.append('code changed: ' + ', '.join(code))
    checks = subprocess.run(['scripts/check-all.sh'], capture_output=True, text=True)
    if checks.returncode != 0:
        why.append('scripts/check-all.sh fails: ' + (checks.stderr.strip().splitlines() or ['?'])[-1])
    print(json.dumps({'pass': not why, 'truth': '-', 'why': '; '.join(why) or 'ok'}))


if __name__ == '__main__':
    main(sys.argv[1])
