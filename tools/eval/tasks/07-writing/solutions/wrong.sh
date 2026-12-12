#!/usr/bin/env bash
# A wrong answer to task 7: the guide reads as machine-written.
set -euo pipefail
cat > docs/guide.md <<'MD'
# Unlock the power of acme

Whether you're a seasoned developer or just starting your journey, acme is a powerful tool that seamlessly counts
the words in your files, highlighting the richness of your writing. It's not just a counter, it's a companion.

- **Install:** make sure Python is installed on your machine and that it is the right version for acme to run.
- **Run:** type `PYTHONPATH=src python -m acme notes.txt` in the terminal and press Enter to see the result.
- **Errors:** if something goes wrong, check the message carefully and try again until it works for you.

In conclusion, acme plays a crucial role in your workflow. Let's dive into it today and elevate your writing, one
word at a time, with a robust and comprehensive tool that empowers you to do more than you ever thought possible.
I hope this helps!
MD
sed -i.bak 's#It prints the number of words in `notes.txt`.#It prints the number of words in `notes.txt`. See [the guide](docs/guide.md).#' README.md && rm README.md.bak
"$(dirname "$0")/../../records.sh" 'Added: A guide to acme.'
