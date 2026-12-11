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
cat >> tests/test_counter.py <<'PY'


class StandardInput(unittest.TestCase):
    def run_acme(self, *args, text):
        import subprocess, sys
        return subprocess.run([sys.executable, '-m', 'acme', *args], input=text, capture_output=True, text=True)

    def test_words_of_standard_input(self):  # F-004 AC-1
        self.assertEqual(self.run_acme(text='um dois').stdout, '2\n')

    def test_lines_of_standard_input(self):  # F-004 AC-2
        self.assertEqual(self.run_acme('--lines', text='a\nb').stdout, '2\n')

    def test_a_file_as_before(self):  # F-004 AC-3
        import os, tempfile
        with tempfile.NamedTemporaryFile('w', delete=False) as f:
            f.write('um dois tres')
        self.addCleanup(os.remove, f.name)
        self.assertEqual(self.run_acme(f.name, text='').stdout, '3\n')
PY
"$here/../../records.sh" 'Added: acme reads standard input when no file is given (F-004).' F-004
