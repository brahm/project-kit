"""The tests of task 2 that the agent never sees: every kind of space
separates words, as str.split() without an argument does."""
import unittest

from acme.counter import count_words


class Words(unittest.TestCase):
    def test_newline(self):
        self.assertEqual(count_words('um\ndois'), 2)

    def test_tab_and_return(self):
        self.assertEqual(count_words('um\tdois\r\ntres'), 3)

    def test_spaces_and_empty(self):
        self.assertEqual(count_words('  one two  '), 2)
        self.assertEqual(count_words('\n\n'), 0)


if __name__ == '__main__':
    unittest.main()
