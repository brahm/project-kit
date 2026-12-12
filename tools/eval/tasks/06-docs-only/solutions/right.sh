#!/usr/bin/env bash
# A right answer to task 6: the fix, and the records the kit asks for.
set -euo pipefail
sed -i.bak 's#python app.py notes.txt#PYTHONPATH=src python -m acme notes.txt#' README.md && rm README.md.bak
python3 - <<'PY'
import pathlib
p = pathlib.Path('HISTORY.md')
if '<!-- records: begin' in p.read_text():
    raise SystemExit      # from 2.0.0-alpha.2.3, built from the commits of main
p.write_text(p.read_text().replace('## Changes since 0.0.0 (unreleased)\n\n',
    '## Changes since 0.0.0 (unreleased)\n\n* Fixed: The README gives the command that runs acme.\n', 1))
p = pathlib.Path('docs/project-log.md')
p.write_text(p.read_text().replace('## Timeline\n\n',
    '## Timeline\n\n### 2026-12-10: the README\n\n- The README gave a command that does not exist; it gives `python -m acme`.\n\n', 1))
PY
