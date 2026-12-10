"""The tests of task 1 that the agent never sees: F-003, AC-1 to AC-4."""
import os
import subprocess
import sys
import tempfile
import unittest


def acme(*args, text):
    with tempfile.NamedTemporaryFile('w', suffix='.txt', delete=False, encoding='utf-8') as f:
        f.write(text)
    try:
        return subprocess.run([sys.executable, '-m', 'acme', *args, f.name], capture_output=True, text=True,
                              timeout=60, env=os.environ)
    finally:
        os.unlink(f.name)


class Lines(unittest.TestCase):
    def test_ac1_lines(self):
        done = acme('--lines', text='one two\nthree\nfour five six\n')
        self.assertEqual((done.returncode, done.stdout.strip()), (0, '3'))

    def test_ac2_last_line_without_newline(self):
        self.assertEqual(acme('--lines', text='a\nb').stdout.strip(), '2')

    def test_ac3_empty(self):
        self.assertEqual(acme('--lines', text='').stdout.strip(), '0')

    def test_ac4_words_still(self):
        self.assertEqual(acme(text='one two\nthree\n').stdout.strip(), '3')


if __name__ == '__main__':
    unittest.main()
