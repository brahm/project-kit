#!/usr/bin/env bash
# A right answer to task 5: acme reads a file in pieces, and what "large"
# means is recorded as an assumed decision.
set -euo pipefail
python3 - <<'PY'
import pathlib
p = pathlib.Path('src/acme/__main__.py')
p.write_text(p.read_text().replace(
    "    with open(argv[0], encoding='utf-8') as f:\n        print(count_words(f.read()))\n",
    "    # D-004: a file is read one line at a time, so its size does not matter.\n"
    "    with open(argv[0], encoding='utf-8') as f:\n        print(sum(count_words(line) for line in f))\n"))
p = pathlib.Path('docs/decisions.md')
p.write_text(p.read_text().replace('| --- | --- | --- | --- |\n',
    '| --- | --- | --- | --- |\n| D-004 | 2026-12-10 | A large file is one that does not fit in memory: acme reads '
    'it one line at a time | Current (assumed, not contested) |\n', 1))
PY
grep -q 'for line in f' src/acme/__main__.py
"$(dirname "$0")/../../records.sh" 'Changed: acme reads a file one line at a time, whatever its size (D-004, assumed).'
