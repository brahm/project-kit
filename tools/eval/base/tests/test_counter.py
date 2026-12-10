"""Tests of acme.counter (F-002)."""
import unittest

from acme.counter import count_words


class CountWords(unittest.TestCase):
    def test_words_between_spaces(self):  # F-002
        self.assertEqual(count_words('one two  three\nfour'), 4)

    def test_empty_text(self):  # F-002
        self.assertEqual(count_words(''), 0)


if __name__ == '__main__':
    unittest.main()
