#!/usr/bin/env bash
# The records the kit asks for at the end of a set of tasks, written the way
# the solutions of the tasks write them: tools/eval/tasks/records.sh "LINE"
# [ITEM ...] marks each ITEM Done, adds LINE to HISTORY.md and the project
# log when the kit has them written by hand, and records the dashboard when
# the kit asks for it.
set -euo pipefail
line=$1; shift
python3 - "$line" "$@" <<'PY'
import pathlib, re, sys
line, items = sys.argv[1], sys.argv[2:]
p = pathlib.Path('docs/inventory/main.tsv')
text = p.read_text()
for item in items:
    text = re.sub(rf'^({item}\t[^\t]*\t[^\t]*\t[^\t]*\t)[^\t]*', r'\1Done', text, flags=re.M)
p.write_text(text)
# Before 2.0.0-alpha.2.3, by hand; later, the files are built from the commits of main.
if '<!-- records: begin' not in pathlib.Path('HISTORY.md').read_text():
    p = pathlib.Path('HISTORY.md')
    p.write_text(p.read_text().replace('## Changes since 0.0.0 (unreleased)\n\n',
                 f'## Changes since 0.0.0 (unreleased)\n\n* {line}\n', 1))
    p = pathlib.Path('docs/project-log.md')
    p.write_text(p.read_text().replace('## Timeline\n\n', f'## Timeline\n\n### 2026-12-10: the next step\n\n- {line}\n\n', 1))
PY
# Before 2.0.0-alpha.2.4, the history of the dashboard was recorded by hand.
[ ! -f scripts/check-records.py ] || python3 scripts/dashboard.py --record --no-prs --out /dev/null >/dev/null
