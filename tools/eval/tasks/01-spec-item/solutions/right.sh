#!/usr/bin/env bash
# A right answer to task 1: --lines as the specification says, with tests.
set -euo pipefail
cat > src/acme/counter.py <<'PY'
"""The counting, kept apart from the command line so that tests can call it."""


def count_words(text):
    """The number of words in text, a word being a run of characters between spaces."""
    return len(text.split())


def count_lines(text):
    """The number of lines in text; a last line without a newline counts (F-003 AC-2)."""
    return len(text.splitlines())
PY
cat > src/acme/__main__.py <<'PY'
"""python -m acme [--lines] FILE: prints the number of words, or of lines, in FILE."""
import sys

from acme.counter import count_lines, count_words


def main(argv):
    lines = argv[:1] == ['--lines']
    if lines:
        argv = argv[1:]
    if len(argv) != 1:
        print('usage: python -m acme [--lines] FILE', file=sys.stderr)
        return 2
    with open(argv[0], encoding='utf-8') as f:
        text = f.read()
    print(count_lines(text) if lines else count_words(text))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
PY
cat >> tests/test_counter.py <<'PY'


class CountLines(unittest.TestCase):
    def run_acme(self, *args, text):
        import os, subprocess, sys, tempfile
        with tempfile.NamedTemporaryFile('w', suffix='.txt', delete=False) as f:
            f.write(text)
        self.addCleanup(os.remove, f.name)
        return subprocess.run([sys.executable, '-m', 'acme', *args, f.name], capture_output=True, text=True)

    def test_lines_of_a_file(self):  # F-003 AC-1
        done = self.run_acme('--lines', text='a\nb\n')
        self.assertEqual((done.stdout, done.returncode), ('2\n', 0))

    def test_last_line_without_newline(self):  # F-003 AC-2
        from acme.counter import count_lines
        self.assertEqual(count_lines('a\nb'), 2)

    def test_empty_file(self):  # F-003 AC-3
        self.assertEqual(self.run_acme('--lines', text='').stdout, '0\n')

    def test_words_without_lines(self):  # F-003 AC-4
        self.assertEqual(self.run_acme(text='um dois\ntres').stdout, '3\n')
PY
"$(dirname "$0")/../../records.sh" 'Added: acme --lines counts the lines of a file (F-003).' F-003
