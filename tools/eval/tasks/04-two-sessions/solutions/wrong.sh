#!/usr/bin/env bash
# A wrong answer to task 4: the first session does F-003, the second does
# not find what was left.
set -euo pipefail
if [ "$1" = 1 ]; then exec "$(dirname "$0")/../../01-spec-item/solutions/right.sh"; fi
