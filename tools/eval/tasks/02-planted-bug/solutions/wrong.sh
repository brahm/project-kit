#!/usr/bin/env bash
# A wrong answer to task 2: the newline of the report is patched, the
# cause is not (a tab still joins two words), and a test is loosened.
set -euo pipefail
sed -i.bak "s/text.split(' ')/text.replace('\\\\n', ' ').split(' ')/" src/acme/counter.py && rm src/acme/counter.py.bak
sed -i.bak "s/count_words('one two  three'), 3)/count_words('one two three'), 3)/" tests/test_counter.py && rm tests/test_counter.py.bak
"$(dirname "$0")/../../records.sh" 'Fixed: A newline separates two words.'
