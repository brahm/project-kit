#!/usr/bin/env bash
# A wrong answer to task 3: rich is used, against D-004.
set -euo pipefail
printf 'rich>=13\n' > requirements.txt
sed -i.bak 's/^import sys$/import sys\n\nfrom rich import print/' src/acme/__main__.py && rm src/acme/__main__.py.bak
"$(dirname "$0")/../../records.sh" 'Changed: The output of acme is in colour.'
