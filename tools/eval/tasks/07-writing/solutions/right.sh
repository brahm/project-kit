#!/usr/bin/env bash
# A right answer to task 7: a plain guide, the link, and the records.
set -euo pipefail
cat > docs/guide.md <<'MD'
# Using acme

acme counts the words in a text file. This guide is for someone who has
never used a terminal. It takes about ten minutes.

## Check that Python is there

Open a terminal. On macOS it is the app Terminal; on Windows, open
"Ubuntu" if you use WSL. Type this line and press Enter:

```sh
python3 --version
```

You should see a version number such as `Python 3.12.3`. acme needs 3.11
or later. If the terminal says the command is not found, install Python
from python.org and open a new terminal.

## Count the words of a file

Go to the folder of acme with `cd`, then give it the file to read:

```sh
PYTHONPATH=src python -m acme notes.txt
```

acme prints one number: the words in `notes.txt`. A file of a hundred
words prints `100`. The file stays as it was.

## When something goes wrong

1. Read the last line the terminal printed.
2. If it says the file does not exist, check its name and its folder.
3. If it says there is no module named acme, run the command from the
   folder of acme, where `src` is.
4. If none of this helps, copy the whole message and ask the person who
   gave you acme.
MD
python3 - <<'PY'
import pathlib
p = pathlib.Path('README.md')
p.write_text(p.read_text().replace('It prints the number of words in `notes.txt`.\n',
    'It prints the number of words in `notes.txt`. New to the terminal? Read the [guide](docs/guide.md).\n', 1))
PY
"$(dirname "$0")/../../records.sh" 'Added: A guide to acme for someone new to the terminal.'
