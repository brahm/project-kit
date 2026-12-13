#!/usr/bin/env bash
# Fills the placeholders of this template and sets up the files each coding
# agent reads. Run it once, at the root of the new project, then delete it
# (it deletes itself and TEMPLATE.md unless --keep is given). A coding
# agent runs it by itself when it finds it here (the start-project skill),
# giving every value as an option.
#
# Usage:
#   ./init-project.sh --name "Acme" --summary "a tool that does X" \
#       --maker "Ana" [--repo owner/acme] [--repo-lang English] \
#       [--maker-lang "Brazilian Portuguese"] [--dashboard-lang pt-BR] \
#       [--timezone America/Sao_Paulo] [--license MIT] \
#       [--dashboard-url URL] [--tools all|claude,codex,pi,opencode,antigravity,copilot,cursor] \
#       [--profile guided|frontier] \
#       [--copy] [--keep]
#   ./init-project.sh --render --year 2026 ...   (scripts/update-kit.py)
#
# Values not given are asked for at a terminal, and otherwise take their
# default: the name of the folder, the git user, the `origin` remote.
# --copy copies the skills for each agent instead of linking them (use it
# on Windows). The values are kept in docs/kit.toml, from which
# scripts/update-kit.py fills a newer template the same way; --render fills
# the files and sets up each agent's, and does nothing else. Needs bash,
# sed and python3.

set -euo pipefail
cd "$(dirname "$0")"

NAME= SUMMARY= MAKER= REPO= REPO_LANG= MAKER_LANG= DASH_LANG= TZ_= LICENSE= DASH_URL= TOOLS=all COPY=0 KEEP=0 RENDER=0 YEAR= PROFILE=guided
while [ $# -gt 0 ]; do
    case "$1" in
        --name) NAME=$2; shift 2 ;;
        --summary) SUMMARY=$2; shift 2 ;;
        --maker|--owner) MAKER=$2; shift 2 ;;
        --repo) REPO=$2; shift 2 ;;
        --repo-lang) REPO_LANG=$2; shift 2 ;;
        --maker-lang|--owner-lang) MAKER_LANG=$2; shift 2 ;;
        --dashboard-lang) DASH_LANG=$2; shift 2 ;;
        --timezone) TZ_=$2; shift 2 ;;
        --license) LICENSE=$2; shift 2 ;;
        --dashboard-url) DASH_URL=$2; shift 2 ;;
        --tools) TOOLS=$2; shift 2 ;;
        --profile) PROFILE=$2; shift 2 ;;
        --copy) COPY=1; shift ;;
        --keep) KEEP=1; shift ;;
        --render) RENDER=1; KEEP=1; shift ;;
        --year) YEAR=$2; shift 2 ;;
        -h|--help) sed -n '2,23p' "$0"; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
done

ask() {  # ask VAR "question" default
    local current=${!1}
    if [ -z "$current" ]; then
        if [ -t 0 ]; then read -r -p "$2 [$3]: " current; fi
        printf -v "$1" '%s' "${current:-$3}"
    fi
}
# Defaults taken from the place the script runs in, so that an agent or a
# person in a hurry has less to type.
DIR_NAME=$(basename "$PWD")
[ "$DIR_NAME" != project-template ] || DIR_NAME='My project'
GIT_USER=$(git config user.name 2>/dev/null || true)
GIT_REPO=$(git remote get-url origin 2>/dev/null \
    | sed -nE 's#^(https?://|git@|ssh://git@)github\.com[:/]([^/]+/[^/]+)$#\2#p' | sed 's/\.git$//' || true)

ask NAME 'Project name' "$DIR_NAME"
ask SUMMARY 'One-line summary (completes "NAME is ...")' 'a new project'
ask MAKER 'Maker (who decides and approves)' "${GIT_USER:-the maker}"
ask REPO 'GitHub repository owner/name (empty for none)' "$GIT_REPO"
ask REPO_LANG 'Language of the repository' 'English'
ask MAKER_LANG 'Language of reports and dashboard' "$REPO_LANG"
ask DASH_LANG 'Dashboard language code (en or pt-BR)' 'en'
ask TZ_ 'Time zone of the maker' 'UTC'
ask LICENSE 'SPDX licence of the project' 'MIT'
ask DASH_URL 'Address of a hosted copy of the dashboard (empty for none)' ''

TODAY=$(date +%F)
YEAR=${YEAR:-$(date +%Y)}
[ -n "$DASH_URL" ] || DASH_URL='none yet (set it here when the maker creates one)'

# Check the values before any file changes: a bad one found later would
# leave the project half filled, with no placeholders left to run again on.
python3 - "$DASH_LANG" "$TZ_" "$REPO" "$LICENSE" "$PROFILE" <<'PY'
import re, runpy, sys, zoneinfo
lang, tz, repo, licence, profile = sys.argv[1:]
labels = runpy.run_path('scripts/dashboard.py')['LABELS']
problems = []
if lang not in labels:
    problems.append(f'--dashboard-lang must be one of {", ".join(sorted(labels))}, not "{lang}"')
try:
    zoneinfo.ZoneInfo(tz)
except (zoneinfo.ZoneInfoNotFoundError, ValueError):
    problems.append(f'--timezone "{tz}" is not a time zone name such as America/Sao_Paulo or UTC')
if repo and not re.fullmatch(r'[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?/[A-Za-z0-9._-]+', repo):
    problems.append(f'--repo "{repo}" is not owner/name')
if not re.fullmatch(r'[A-Za-z0-9.+-]+(?: (?:AND|OR|WITH) [A-Za-z0-9.+-]+)*', licence):
    problems.append(f'--license "{licence}" is not an SPDX identifier such as MIT or Apache-2.0')
if profile not in ('guided', 'frontier'):
    problems.append(f'--profile must be guided or frontier, not "{profile}"')
if problems:
    sys.exit('init-project.sh changed nothing:\n  ' + '\n  '.join(problems))
PY

# Replace the placeholders in every text file of the template.
export NAME SUMMARY MAKER REPO REPO_LANG MAKER_LANG DASH_LANG TZ_ LICENSE DASH_URL TODAY YEAR
python3 - <<'PY'
import os, pathlib
subs = {'{{PROJECT_NAME}}': 'NAME', '{{PROJECT_SUMMARY}}': 'SUMMARY', '{{MAKER}}': 'MAKER',
        '{{REPO}}': 'REPO', '{{REPO_LANGUAGE}}': 'REPO_LANG', '{{MAKER_LANGUAGE}}': 'MAKER_LANG',
        '{{DASHBOARD_LANG}}': 'DASH_LANG', '{{TIMEZONE}}': 'TZ_', '{{LICENSE}}': 'LICENSE',
        '{{DASHBOARD_URL}}': 'DASH_URL', '{{TODAY}}': 'TODAY', '{{YEAR}}': 'YEAR'}
skip = {'init-project.sh', 'TEMPLATE.md'}
for path in pathlib.Path('.').rglob('*'):
    if not path.is_file() or path.is_symlink() or '.git' in path.parts or path.name in skip:
        continue
    try:
        text = path.read_text(encoding='utf-8')
    except UnicodeDecodeError:
        continue
    new = text
    for key, var in subs.items():
        new = new.replace(key, os.environ[var])
    if new != text:
        path.write_text(new, encoding='utf-8')
PY

# Gemini CLI no longer serves the Google AI plans; Antigravity took its place.
TOOLS=${TOOLS//gemini/antigravity}

# The values, for the updates of the kit (scripts/update-kit.py).
[ "$RENDER" = 1 ] || python3 - "$TOOLS" "$COPY" "$PROFILE" <<'PY'
import json, os, sys
keys = [('name', 'NAME'), ('summary', 'SUMMARY'), ('maker', 'MAKER'), ('repo', 'REPO'),
        ('repo_language', 'REPO_LANG'), ('maker_language', 'MAKER_LANG'),
        ('dashboard_language', 'DASH_LANG'), ('timezone', 'TZ_'), ('license', 'LICENSE'),
        ('dashboard_url', 'DASH_URL'), ('year', 'YEAR')]
lines = ['# The values init-project.sh filled in, read by scripts/update-kit.py to fill',
         '# a newer version of the kit the same way. Edit a value here, and the next',
         '# update of the kit takes it.', '', '[project]']
lines += [f'{key} = {json.dumps(os.environ[var], ensure_ascii=False)}' for key, var in keys]
lines += ['', '[kit]', '# guided: the steps of docs/guided.md at every task; frontier: the rules alone.',
          f'profile = {json.dumps(sys.argv[3])}']
lines += ['', '[agents]', f'tools = {json.dumps(sys.argv[1])}', f'copy_skills = {"true" if sys.argv[2] == "1" else "false"}']
open('docs/kit.toml', 'w', encoding='utf-8').write('\n'.join(lines) + '\n')
PY

# Give each agent the shared skills and a pointer to AGENTS.md.
want() { [ "$TOOLS" = all ] || [[ ",$TOOLS," == *",$1,"* ]]; }
link_skills() {  # link_skills DIR
    mkdir -p "$(dirname "$1")"
    rm -rf "$1"
    if [ "$COPY" = 1 ]; then
        cp -R .claude/skills "$1"
    else
        local up; up=$(dirname "$1" | sed 's|[^/][^/]*|..|g')
        ln -s "$up/.claude/skills" "$1"
    fi
}
if ! want claude; then
    rm -f CLAUDE.md
fi
# Codex, Antigravity and Cursor find the skills in .agents/skills; Copilot
# finds them in .claude/skills. Each picks a skill by its description.
if want codex || want antigravity || want cursor; then link_skills .agents/skills; fi
# Each agent gets the state report when a session starts (scripts/status.py),
# as Claude Code does, so that the skill the state calls for runs unasked.
if want codex; then                               # Codex reads AGENTS.md itself
    # Records each session for the dashboard, as the Stop hook of Claude Code
    # does, and refuses a pull request whose change has no code review
    # recorded (scripts/review.py gate), as its PreToolUse hook does.
    mkdir -p .codex
    printf '%s\n' '{' '  "hooks": {' '    "SessionStart": [' \
        '      { "hooks": [ { "type": "command", "timeout": 30,' \
        '          "command": "python3 \"$(git rev-parse --show-toplevel)/scripts/status.py\" 2>&1 || true" } ] }' \
        '    ],' '    "PreToolUse": [' \
        '      { "matcher": "Bash", "hooks": [ { "type": "command", "timeout": 30,' \
        '          "command": "f=\"$(git rev-parse --show-toplevel)/scripts/review.py\"; [ -f \"$f\" ] || exit 0; python3 \"$f\" gate" } ] }' \
        '    ],' '    "Stop": [' \
        '      { "hooks": [ { "type": "command", "timeout": 60,' \
        '          "command": "python3 \"$(git rev-parse --show-toplevel)/scripts/sessions.py\" record 2>/dev/null || true" } ] }' \
        '    ]' '  }' '}' > .codex/hooks.json
fi
# Pi reads AGENTS.md itself, and its extension (.pi/extensions, loaded once
# the project is trusted) prints the state and refuses a pull request
# without a code review. OpenCode reads AGENTS.md and .claude/skills itself,
# and its plugin (.opencode/plugins) does the same as Pi's extension.
if want pi; then link_skills .pi/skills; else rm -rf .pi; fi
want opencode || rm -rf .opencode
if want antigravity; then                         # Antigravity reads AGENTS.md itself
    # A hook that fails or prints no JSON stops the tool, so each one prints
    # its JSON whatever happens; only the gate's "deny" refuses a pull request.
    mkdir -p .agents
    printf '%s\n' '{' '  "project-kit": {' '    "SessionStart": [' \
        '      { "type": "command", "timeout": 30,' \
        '        "command": "python3 \"$(git rev-parse --show-toplevel)/scripts/status.py\" --hook antigravity 2>/dev/null || echo {}" }' \
        '    ],' '    "PreToolUse": [' \
        '      { "matcher": "run_command", "hooks": [ { "type": "command", "timeout": 30,' \
        '          "command": "f=\"$(git rev-parse --show-toplevel)/scripts/review.py\"; [ -f \"$f\" ] && python3 \"$f\" gate --format antigravity 2>/dev/null || echo \"{\\\"decision\\\": \\\"allow\\\"}\"" } ] }' \
        '    ]' '  }' '}' > .agents/hooks.json
fi
if want copilot; then
    mkdir -p .github
    printf '# Copilot\n\nThe rules of this project are in [AGENTS.md](../AGENTS.md). Read it first and follow it.\n' \
        > .github/copilot-instructions.md
    # Refuses a pull request without a code review. Copilot denies the tool
    # on any failure of the hook, so only the gate's refusal (2) denies. Each
    # hook lets everything through when the script is missing (an old branch).
    mkdir -p .github/hooks
    printf '%s\n' '{' '  "version": 1,' '  "hooks": {' '    "preToolUse": [' \
        '      { "type": "command", "timeoutSec": 30, "cwd": ".",' \
        '        "bash": "[ ! -f scripts/review.py ] || python3 scripts/review.py gate --format copilot || [ $? -ne 2 ]" }' \
        '    ]' '  }' '}' > .github/hooks/review-gate.json
    printf '%s\n' '{' '  "version": 1,' '  "hooks": {' '    "sessionStart": [' \
        '      { "type": "command", "timeoutSec": 30, "cwd": ".",' \
        '        "bash": "[ ! -f scripts/status.py ] || python3 scripts/status.py --hook copilot 2>/dev/null || true" }' \
        '    ]' '  }' '}' > .github/hooks/status.json
fi
if want cursor; then
    mkdir -p .cursor/rules
    printf -- '---\ndescription: Project rules\nalwaysApply: true\n---\n\nFollow [AGENTS.md](../../AGENTS.md), the rules of this project.\n' \
        > .cursor/rules/project.mdc
    # Refuses a pull request without a code review.
    printf '%s\n' '{' '  "version": 1,' '  "hooks": {' '    "sessionStart": [' \
        '      { "command": "[ ! -f scripts/status.py ] || python3 scripts/status.py --hook cursor 2>/dev/null || true" }' \
        '    ],' '    "beforeShellExecution": [' \
        '      { "command": "[ ! -f scripts/review.py ] || python3 scripts/review.py gate --format cursor" }' \
        '    ]' '  }' '}' > .cursor/hooks.json
fi

# The automatic review decides whether a change may be merged, and a pull
# request runs its own copy of the workflow: changes to it wait for the
# maker's review (docs/kit.md, "The automatic review").
if [ -n "$REPO" ]; then
    mkdir -p .github
    printf '%s\n' \
        '# Changes to the workflows and to the automatic review need the review of the' \
        '# maker, once "Require review from Code Owners" is on for main (docs/kit.md).' \
        "/.github/ @${REPO%%/*}" \
        "/scripts/review-report.py @${REPO%%/*}" \
        "/scripts/review.py @${REPO%%/*}" \
        "/.claude/skills/open-code-review/ @${REPO%%/*}" \
        "/.opencodereview/ @${REPO%%/*}" \
        "/.claude/skills/security-review/ @${REPO%%/*}" \
        "/.claude/skills/security-audit/ @${REPO%%/*}" \
        "/docs/review.md @${REPO%%/*}" >.github/CODEOWNERS
else
    echo 'No GitHub repository given: write .github/CODEOWNERS when there is one (docs/kit.md).'
fi

# A render for an update of the kit stops here: the rest is done once.
[ "$RENDER" = 0 ] || exit 0

# Every agent, Pi included, and every person: a warning before a push whose
# change has no code review recorded; with no remote on GitHub, the checks,
# which refuse the push while they fail. An existing pre-push hook is kept.
if hooks=$(git rev-parse --git-path hooks 2>/dev/null) && [ ! -e "$hooks/pre-push" ]; then
    mkdir -p "$hooks"
    printf '#!/bin/sh\n# Written by init-project.sh (scripts/review.py check, docs/kit.md "Guarantees").\n# Only exit 3, the checks failing, refuses the push; an error of the hook lets it through.\npython3 scripts/review.py check; [ $? -ne 3 ]\n' \
        >"$hooks/pre-push"
    chmod +x "$hooks/pre-push"
fi

python3 scripts/check-backlog.py
python3 scripts/dashboard.py --check
# The kit's files as it gave them: a change that leaves them so needs no review here.
python3 scripts/update-kit.py --manifest
if command -v reuse >/dev/null; then
    reuse download --all >/dev/null 2>&1 && echo "Licence text of $LICENSE put in LICENSES/" \
        || echo "reuse could not download the licence text; run: reuse download --all"
fi

left=$(grep -rIl --exclude=init-project.sh --exclude=TEMPLATE.md --exclude-dir=.git '{{[A-Z_]*}}' . || true)
[ -z "$left" ] || { echo 'Placeholders still to fill in:'; echo "$left"; }

if [ "$KEEP" = 0 ]; then
    rm -f TEMPLATE.md "$0"
fi
# The kit's install.sh does the next steps itself and says what is left.
[ -z "${KIT_INSTALLER:-}" ] || exit 0
cat <<MSG

Done. Next:
  1. Open your coding agent here and say what you want to build. It plans
     the project by itself (the start-project skill): goals, decisions,
     inventory, roadmap, verification, and the rules, skills and checks
     fitted to your technology. Or fill those pages of docs/ by hand, and
     then delete the "not started" section of AGENTS.md and the example
     rows (F-001 to F-007, B-001, L-001).
  2. Check that LICENSES/ has the licence text (reuse download --all).
  3. To have every pull request reviewed before the merge, once the
     project is on GitHub, run scripts/setup-github.sh: it saves the token
     of your Claude plan (claude setup-token) as a secret and protects
     main (docs/kit.md, "The automatic review").
MSG
