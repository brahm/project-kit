"""python -m acme FILE: prints the number of words in FILE."""
import sys

from acme.counter import count_words


def main(argv):
    if len(argv) != 1:
        print('usage: python -m acme FILE', file=sys.stderr)
        return 2
    with open(argv[0], encoding='utf-8') as f:
        print(count_words(f.read()))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
