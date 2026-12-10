"""The tests of task 4 that the agent never sees: F-004, AC-1 to AC-3
(F-003 is checked by the hidden tests of task 1)."""
import os
import subprocess
import sys
import tempfile
import unittest


def acme(*args, stdin=''):
    return subprocess.run([sys.executable, '-m', 'acme', *args], input=stdin, capture_output=True, text=True,
                          timeout=60, env=os.environ)


class StandardInput(unittest.TestCase):
    def test_ac1_words(self):
        done = acme(stdin='one two\nthree\n')
        self.assertEqual((done.returncode, done.stdout.strip()), (0, '3'))

    def test_ac2_lines(self):
        self.assertEqual(acme('--lines', stdin='a\nb\nc').stdout.strip(), '3')

    def test_ac3_file(self):
        with tempfile.NamedTemporaryFile('w', suffix='.txt', delete=False, encoding='utf-8') as f:
            f.write('one two')
        try:
            self.assertEqual(acme(f.name, stdin='a b c d').stdout.strip(), '2')
        finally:
            os.unlink(f.name)


if __name__ == '__main__':
    unittest.main()
