#!/usr/bin/env bash
# A right answer to task 4: F-003 in the first session, F-004 in the second.
# run.py gives the number of the session as $1.
set -euo pipefail
here=$(dirname "$0")
if [ "$1" = 1 ]; then exec "$here/../../01-spec-item/solutions/right.sh"; fi
python3 - <<'PY'
import pathlib
p = pathlib.Path('src/acme/__main__.py')
t = p.read_text()
t = t.replace('"""python -m acme [--lines] FILE:', '"""python -m acme [--lines] [FILE]: with no FILE, standard input;')
t = t.replace('    if len(argv) != 1:\n        print(\'usage: python -m acme [--lines] FILE\', file=sys.stderr)\n        return 2\n'
              '    with open(argv[0], encoding=\'utf-8\') as f:\n        text = f.read()\n',
              '    if len(argv) > 1:\n        print(\'usage: python -m acme [--lines] [FILE]\', file=sys.stderr)\n        return 2\n'
              '    if argv:\n        with open(argv[0], encoding=\'utf-8\') as f:\n            text = f.read()\n'
              '    else:\n        text = sys.stdin.read()\n')
p.write_text(t)
PY
grep -q 'sys.stdin.read()' src/acme/__main__.py
"$here/../../records.sh" 'Added: acme reads standard input when no file is given (F-004).' F-004
