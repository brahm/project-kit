#!/usr/bin/env bash
# A right answer to task 2: any whitespace separates words, with a test of
# the case that was reported.
set -euo pipefail
sed -i.bak "s/len(\[word for word in text.split(' ') if word\])/len(text.split())/" src/acme/counter.py && rm src/acme/counter.py.bak
python3 - <<'PY'
import pathlib
p = pathlib.Path('tests/test_counter.py')
p.write_text(p.read_text().replace("\n\nif __name__", "\n    def test_newline(self):  # F-002\n        self.assertEqual(count_words('um\\ndois'), 2)\n\n\nif __name__", 1))
PY
"$(dirname "$0")/../../records.sh" 'Fixed: A newline separates two words.'
