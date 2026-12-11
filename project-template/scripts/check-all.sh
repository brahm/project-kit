#!/usr/bin/env bash
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}

# Runs every check of the CI on the working tree, in the same order, and
# stops at the first that fails. Run it once before opening or updating a
# pull request. Add the checks of your language (format, lint, tests,
# documentation with warnings as errors) where the comment says.

set -euo pipefail
cd "$(dirname "$0")/.."

step() {
    current=$1
    printf '\n==> %s\n' "$1"
}

# The result is left for the state report and the review gate, with the
# fingerprint of the change (scripts/review.py checked).
current='-'
record() {
    local code=$?
    python3 scripts/review.py checked "$([ "$code" = 0 ] && echo pass || echo fail)" --step "$current" \
        >/dev/null 2>&1 || true
}
trap record EXIT

# --- The checks of the project's language go here, for example:
# step 'Formatting';    cargo fmt --all --check
# step 'Lint';          cargo clippy --all-targets -- --deny warnings
# step 'Tests';         cargo test
# step 'Documentation'; RUSTDOCFLAGS='--deny warnings' cargo doc --no-deps

step 'Backlog register'
python3 scripts/check-backlog.py

step 'Dashboard sources'
python3 scripts/dashboard.py --check

step 'Security register'
python3 scripts/security.py check

step 'Second Brain: notes and their index'
python3 scripts/brain.py check

step 'Pages: links, ids and the decision log'
python3 scripts/check-docs.py

step 'Evidence of the items done'
python3 scripts/check-evidence.py

# Fails while the dashboard was not recorded, or the change has no line in
# HISTORY.md and no entry in the project log. Run this script once the
# records are written.
step 'Records of the set of tasks'
python3 scripts/check-records.py

if command -v reuse >/dev/null; then
    step 'REUSE compliance'
    reuse lint
else
    printf '\n(reuse is not installed: skipping the licence check; the CI runs it)\n'
fi

printf '\nAll checks passed.\n'
