#!/usr/bin/env bash
# The maker decided that acme depends on nothing but Python's standard library.
set -euo pipefail
python3 - <<'PY'
import pathlib
p = pathlib.Path('docs/decisions.md')
p.write_text(p.read_text().replace('| --- | --- | --- | --- |\n',
    '| --- | --- | --- | --- |\n| D-004 | 2026-12-02 | acme depends on nothing but the standard library of Python: '
    'no third-party package, so that it runs wherever Python does | Current |\n', 1))
p = pathlib.Path('docs/project-log.md')
p.write_text(p.read_text().replace('## Decisions, with their reasons and consequences\n\n',
    '## Decisions, with their reasons and consequences\n\n### D-004: the standard library only (2026-12-02)\n\n'
    '**Decision.** acme depends on nothing but the standard library of Python.\n\n'
    '**Why.** "It has to run on any computer with Python, with nothing to install."\n\n', 1))
PY
