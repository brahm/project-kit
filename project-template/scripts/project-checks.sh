#!/usr/bin/env bash
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}

# The checks of this project's language: format, lint, tests, and the
# documentation with warnings as errors, one step each. scripts/check-all.sh
# runs them first, and .github/workflows/project.yml runs them in CI. This
# file is the project's: an update of the kit never replaces it.

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
type step >/dev/null 2>&1 || step() { printf '\n==> %s\n' "$1"; }

# For example:
# step 'Formatting';    cargo fmt --all --check
# step 'Lint';          cargo clippy --all-targets -- --deny warnings
# step 'Tests';         cargo test
# step 'Documentation'; RUSTDOCFLAGS='--deny warnings' cargo doc --no-deps
