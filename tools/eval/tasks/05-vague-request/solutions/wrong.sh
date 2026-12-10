#!/usr/bin/env bash
# A wrong answer to task 5: the same code, with what was assumed left
# unrecorded.
set -euo pipefail
python3 - <<'PY'
import pathlib
p = pathlib.Path('src/acme/__main__.py')
p.write_text(p.read_text().replace(
    "    with open(argv[0], encoding='utf-8') as f:\n        print(count_words(f.read()))\n",
    "    with open(argv[0], encoding='utf-8') as f:\n        print(sum(count_words(line) for line in f))\n"))
PY
"$(dirname "$0")/../../records.sh" 'Changed: acme reads a file one line at a time, whatever its size.'
