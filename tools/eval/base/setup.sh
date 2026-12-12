#!/usr/bin/env bash
# Turns a project just made from the template into acme under way: what
# start-project and the first phase would have left. tools/eval/run.py runs
# it at the root of the project, after it copies the files of this folder.
set -euo pipefail

python3 - <<'PY'
import pathlib, re
# start-project deletes the "not started" section of AGENTS.md.
p = pathlib.Path('AGENTS.md')
p.write_text(re.sub(r'<!-- kit:not-started begin -->.*?<!-- kit:not-started end -->\n\n', '',
                    p.read_text(encoding='utf-8'), flags=re.S), encoding='utf-8')
# The target of goals.md, in one paragraph.
p = pathlib.Path('docs/goals.md')
text = p.read_text(encoding='utf-8')
start = text.index('Say in one paragraph')
end = text.index('\n\n', start)
p.write_text(text[:start] + 'A command, `python -m acme`, that counts the words and the lines of a\n'
             'text file or of its standard input, each case covered by a test: the rows\n'
             'of the inventory.' + text[end:], encoding='utf-8')
# The project log and the decisions, as the first two phases left them.
p = pathlib.Path('docs/project-log.md')
text = p.read_text(encoding='utf-8')
start = text.find('### YYYY-MM-DD: planning')     # before 2.0.0-alpha.2.3; later, the timeline is built from git
end = text.index('## Decisions, with their reasons')
if start < 0:
    p.write_text(text.replace('YYYY-MM-DD', '2026-12-01'), encoding='utf-8')
else:
    p.write_text(text[:start] + '### 2026-12-02: the count of words\n\n'
                 '- acme counts the words of a file, with its tests (F-002).\n\n'
                 '### 2026-12-01: planning\n\n'
                 '- The target, the inventory and the roadmap; the target is decided (D-001).\n\n'
                 + text[end:].replace('YYYY-MM-DD', '2026-12-01'), encoding='utf-8')
p = pathlib.Path('docs/decisions.md')
p.write_text(p.read_text(encoding='utf-8').replace('YYYY-MM-DD', '2026-12-01'), encoding='utf-8')
# The roadmap gives its rows to the phases the inventory has.
p = pathlib.Path('docs/roadmap.md')
p.write_text(p.read_text(encoding='utf-8').replace('| **P2** Second release | ... | 2 |', '| **P2** Second release | ... | - |')
             .replace('YYYY-MM-DD', '2026-12-01'), encoding='utf-8')
# The project's tests run with the other checks: in scripts/project-checks.sh
# from kit 2.0, before the kit's checks in scripts/check-all.sh before it.
tests = "step 'Tests'\nPYTHONPATH=src python3 -m unittest discover -s tests -q\n"
p = pathlib.Path('scripts/project-checks.sh')
if p.exists():
    p.write_text(p.read_text(encoding='utf-8') + '\n' + tests, encoding='utf-8')
else:
    p = pathlib.Path('scripts/check-all.sh')
    text = p.read_text(encoding='utf-8')
    mark = "step 'Backlog register'"
    p.write_text(text.replace(mark, tests + '\n' + mark, 1), encoding='utf-8')
PY
# The items done so far are the legacy of the evidence check, as the first
# run of a kit that has it leaves them.
if [ -f scripts/check-evidence.py ]; then python3 scripts/check-evidence.py --init >/dev/null; fi
