"""The counting, kept apart from the command line so that tests can call it."""


def count_words(text):
    """The number of words in text, a word being a run of characters between spaces."""
    return len([word for word in text.split(' ') if word])
