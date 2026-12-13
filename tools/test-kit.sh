#!/usr/bin/env bash
# Tests the kit the way it is used: makes a project from the template in a
# temporary folder, runs its checks, its state report and its dashboard,
# tries each guard on the mistake it exists for, and installs the
# user-level files in a temporary home. Run it before pushing a change to
# the kit; the CI runs it too.
#
# Usage: tools/test-kit.sh
#
# It stops at the first failure and names it. Needs bash, git and python3
# 3.11 or later; the licence check runs when `reuse` is installed.

set -euo pipefail
KIT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
# GitHub is never asked: a gh that cannot answer, until the fake one below.
mkdir -p "$WORK/no-gh" && printf '#!/bin/sh\nexit 1\n' >"$WORK/no-gh/gh" && chmod +x "$WORK/no-gh/gh"
export PATH="$WORK/no-gh:$PATH"
export GIT_AUTHOR_NAME=Tester GIT_AUTHOR_EMAIL=tester@example.invalid
export GIT_COMMITTER_NAME=Tester GIT_COMMITTER_EMAIL=tester@example.invalid

step() { printf '\n==> %s\n' "$1"; }
fail() { printf 'FAILED: %s\n' "$1" >&2; exit 1; }
# must_fail "what the guard should catch" "text expected in its message" command...
must_fail() {
    local what=$1 expect=$2 out; shift 2
    if out=$("$@" 2>&1); then fail "$what was not caught"; fi
    grep -qF -- "$expect" <<<"$out" || fail "$what was caught, but the message lacks \"$expect\": $out"
    echo "caught: $what"
}
has() { grep -qF -- "$2" <<<"$1" || fail "expected \"$2\" in: $1"; }

step 'The copies of the skills and the rules are in step'
python3 "$KIT/tools/build-kit.py" --check
# A rule that changes makes its copies stale until each is brought in step.
mkdir -p "$WORK/kit-copy" && (cd "$KIT" && git ls-files -z | xargs -0 tar -cf - 2>/dev/null) | tar -xf - -C "$WORK/kit-copy"
sed -i 's/^4\. Start from what is known\./4. Start from what is known first./' "$WORK/kit-copy/project-template/AGENTS.md"
must_fail 'a changed rule with its copies as they were' 'LEIA-ME.md restates rules' \
    python3 "$WORK/kit-copy/tools/build-kit.py" --check
python3 "$WORK/kit-copy/tools/build-kit.py" --stamp user-level/AGENTS.global.md desktop/project-instructions.md \
    README.md LEIA-ME.md >/dev/null
python3 "$WORK/kit-copy/tools/build-kit.py" --check >/dev/null || fail 'the copies brought in step'
rm -rf "$WORK/kit-copy"
python3 - "$KIT" <<'PY'
import json, pathlib, re, runpy, sys
kit = pathlib.Path(sys.argv[1])
skills = sorted(p.name for p in (kit / 'project-template/.claude/skills').iterdir() if (p / 'SKILL.md').is_file())
problems = []
for name in skills:
    text = (kit / 'project-template/.claude/skills' / name / 'SKILL.md').read_text(encoding='utf-8')
    m = re.match(r'---\nname: (.+)\ndescription: (.+)\n---\n', text)
    if not m or m.group(1) != name:
        problems.append(f'{name}: the header must give name: {name} and a description on one line')
    elif not m.group(2).startswith('Use ') or len(m.group(2)) > 1024:
        problems.append(f'{name}: the description must start with "Use" and stay under 1024 characters')
    # A skill taken from outside keeps its text as written (docs/kit.md, "Outside skills").
    if len(text.splitlines()) > 70 and name not in ('security-audit',):
        problems.append(f'{name}: longer than 70 lines; move detail to a page of docs')
# Every skill is named where an agent or the maker learns that it exists.
for page in ('project-template/docs/guided.md', 'README.md', 'LEIA-ME.md', 'desktop/project-instructions.md'):
    text = (kit / page).read_text(encoding='utf-8')
    problems += [f'{page} does not name the skill {name}' for name in skills if name not in text]
count = (kit / 'project-template/TEMPLATE.md').read_text(encoding='utf-8')
words = ['zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten', 'eleven',
         'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty',
         'twenty-one', 'twenty-two', 'twenty-three', 'twenty-four', 'twenty-five']
if f'{words[len(skills)]} skills' not in count:
    problems.append(f'project-template/TEMPLATE.md does not say "{words[len(skills)]} skills"')
json.loads((kit / 'project-template/.claude/settings.json').read_text(encoding='utf-8'))
version = re.search(r'\| Kit version \| (\S+) \|', (kit / 'project-template/docs/kit.md').read_text(encoding='utf-8'))
history = (kit / 'HISTORY.md').read_text(encoding='utf-8')
# Two pull requests open at once can both take the next version: the one
# merged second takes the one after (AGENTS.md, "Changing the kit").
def order(v):   # 2.0.0-alpha.1 comes before 2.0.0
    core, _, pre = v.partition('-')
    return (*map(int, core.split('.')), 0 if pre else 1,
            tuple((0, int(p), '') if p.isdigit() else (1, 0, p) for p in pre.split('.')) if pre else ())
versions = [order(v) for v in re.findall(r'^## Changes in (\d+\.\d+\.\d+(?:-[0-9A-Za-z.]+)?) ', history, re.M)]
if not version or not versions or versions[0] != order(version.group(1)):
    problems.append('the kit version of project-template/docs/kit.md is not the first heading of HISTORY.md')
if versions != sorted(set(versions), reverse=True):
    problems.append('HISTORY.md: a version has two headings, or they are out of order; take the next version')
size = len((kit / 'project-template/AGENTS.md').read_bytes())
if size > 12000:
    problems.append(f'project-template/AGENTS.md is {size} bytes; it is read every session, keep it under 12000')
# The closing message of init-project.sh is an unquoted heredoc: a backquote
# in it runs a command (it once ran `claude setup-token`).
init = (kit / 'project-template/init-project.sh').read_text(encoding='utf-8')
message = re.search(r'cat <<MSG\n(.*?)\nMSG\n', init, re.S)
if not message or '`' in message.group(1) or '$(' in message.group(1):
    problems.append('init-project.sh: its closing message must hold no backquote or $( ), which would run')
# The dashboard says every sentence in every language it offers.
labels = runpy.run_path(str(kit / 'project-template/scripts/dashboard.py'), run_name='kit')['LABELS']
for lang, words in labels.items():
    if set(words) != set(labels['en']):
        problems.append(f'dashboard.py: the labels of {lang} and en differ in {sorted(set(words) ^ set(labels["en"]))}')
if problems:
    sys.exit('\n'.join(problems))
print(f'{len(skills)} skills named everywhere; kit version {version.group(1)}; AGENTS.md {size} bytes')
PY

step 'The pages of the kit pass the prose check of the template'
(cd "$KIT" && python3 project-template/scripts/check-prose.py README.md LEIA-ME.md INSTALL.md INSTALACAO.md \
    INSTALL-AGENT.md OTHER-MODELS.md OUTROS-MODELOS.md site/index.html site/en/index.html \
    site/manual/index.html site/en/manual/index.html) || fail 'a page of the kit fails the prose check'

step 'The landing page builds from the repository'
python3 "$KIT/tools/build-site.py" --out "$WORK/site" >/dev/null
page=$(cat "$WORK/site/index.html")
has "$page" "v$(sed -nE 's/^## Changes in ([^ ]+) .*/\1/p' "$KIT/HISTORY.md" | head -n1)<"
has "$page" "data-count=\"$(find "$KIT/project-template/.claude/skills" -name SKILL.md | wc -l | tr -d ' ')\""
has "$page" 'class="brick brick-project"'
has "$(cat "$WORK/site/en/index.html")" 'lang="en"'
grep -q '{{' "$WORK/site/en/index.html" && fail 'the English landing page kept a {{placeholder}}'
grep -q '{{' <<<"$page" && fail 'the landing page kept a {{placeholder}}'
for ref in $(grep -oE '(src|href)="(img|fonts)/[^"]+"' <<<"$page" | sed -E 's/^[a-z]+="//; s/"$//' | sort -u); do
    [ -f "$WORK/site/$ref" ] || fail "the landing page links to $ref, which the build did not copy"
done
# The manual: built in both languages, every local link and anchor resolves,
# and its old addresses send the visitor on to it.
python3 - "$WORK/site" <<'PYG' || fail 'the manual'
import pathlib, re, sys
site = pathlib.Path(sys.argv[1])
for page in ('manual/index.html', 'en/manual/index.html', 'index.html', 'en/index.html',
             'guias/index.html', 'en/guides/index.html'):
    path = site / page
    text = path.read_text(encoding='utf-8')
    assert '{{' not in text, f'{page} kept a placeholder'
    ids = set(re.findall(r'\sid="([^"]+)"', text))
    for ref in re.findall(r'(?:src|href|srcset)="([^"#:?]*)(?:#([^"]*))?"', text):
        target, anchor = ref
        if target.startswith(('http', 'mailto')) or target.startswith('{{'):
            continue
        dest = (path.parent / target).resolve()
        if dest.is_dir():
            dest = dest / 'index.html'
        assert dest.exists(), f'{page} links to {target}, which the build did not make'
        if anchor:
            other = ids if dest == path.resolve() else set(re.findall(r'\sid="([^"]+)"', dest.read_text(encoding='utf-8')))
            assert anchor in other, f'{page} links to #{anchor} in {target or page}, which has no such id'
    for copy in re.findall(r'data-copy="([^"]+)"', text):
        assert copy in ids, f'{page}: a copy button names {copy}, which is not on the page'
for old, new in (('guias', 'manual'), ('en/guides', 'en/manual')):
    links = re.findall(r'href="(?!https?:)([^"]+)"', (site / old / 'index.html').read_text(encoding='utf-8'))
    assert links and all((site / old / l).resolve() == (site / new).resolve() for l in links), \
        f'{old}/ does not send the visitor to {new}/'
PYG
echo "landing page built"

step 'Before it is initialised, the template says so and its pages agree'
cp -R "$KIT/project-template" "$WORK/acme"
cd "$WORK/acme"
has "$(python3 scripts/status.py)" 'STATE: NOT STARTED'
has "$(python3 scripts/status.py)" 'init-project.sh is still at the root'
python3 scripts/check-docs.py

step 'init-project.sh refuses a bad value before it changes anything'
for bad in '--dashboard-lang pt' '--timezone Mars/Olympus' '--repo not-a-repo' '--license MIT;rm' '--profile fast'; do
    # shellcheck disable=SC2086  # each $bad is an option and its value
    must_fail "init-project.sh $bad" 'changed nothing' ./init-project.sh --name Acme $bad </dev/null
done
[ -e init-project.sh ] && has "$(cat AGENTS.md)" '{{PROJECT_NAME}}' && [ ! -e .github/CODEOWNERS ] \
    || fail 'a refused init-project.sh changed files'

step 'init-project.sh fills everything without asking'
git init -q -b main
git remote add origin https://github.com/ana/acme.git
./init-project.sh --summary 'a tool that tests the kit' --maker Ana --maker-lang 'Brazilian Portuguese' \
    --dashboard-lang pt-BR --timezone America/Sao_Paulo --license MIT </dev/null >"$WORK/init.log" \
    || { cat "$WORK/init.log"; fail 'init-project.sh'; }
[ ! -e init-project.sh ] && [ ! -e TEMPLATE.md ] || fail 'init-project.sh did not delete itself and TEMPLATE.md'
! grep -rIlE --exclude-dir=.git '(^|[^$])\{\{[A-Z_]+\}\}' . || fail 'placeholders are left'
has "$(cat README.md)" '# acme'                             # the name of the folder
has "$(cat docs/dashboard/config.toml)" 'repo = "ana/acme"'   # the origin remote
[ -L .agents/skills ] && [ -f .agents/skills/start-project/SKILL.md ] || fail 'the Codex skills link'
[ -L .pi/skills ] && [ -f .agents/hooks.json ] && [ -f .cursor/rules/project.mdc ] \
    && [ -f .github/copilot-instructions.md ] && [ -f .pi/extensions/project-kit.js ] \
    && [ -f .opencode/plugins/project-kit.js ] || fail 'the files of the other agents'
has "$(cat .github/CODEOWNERS)" '/.github/ @ana'                # the review guarded by the owner
has "$(cat .github/CODEOWNERS)" '/scripts/review-report.py @ana'
has "$(cat .github/CODEOWNERS)" '/docs/review.md @ana'                 # what the review follows
has "$(cat .github/CODEOWNERS)" '/.claude/skills/open-code-review/ @ana'
has "$(cat .github/CODEOWNERS)" '/.opencodereview/ @ana'                # the rules of the review
has "$(cat .github/CODEOWNERS)" '/scripts/review.py @ana'
for f in .codex/hooks.json .agents/hooks.json .cursor/hooks.json .github/hooks/review-gate.json; do
    has "$(cat "$f")" 'scripts/review.py' && python3 -m json.tool "$f" >/dev/null || fail "the review gate of $f"
done
[ -x .git/hooks/pre-push ] && has "$(cat .git/hooks/pre-push)" 'review.py check' || fail 'the pre-push warning'
# Every agent with hooks gets the state report when a session starts, in the
# form it reads: plain text for Codex, JSON for the others.
has "$(cat .codex/hooks.json)" '"SessionStart"'
for hook in 'antigravity .agents/hooks.json injectSteps' 'copilot .github/hooks/status.json additionalContext' \
            'cursor .cursor/hooks.json additional_context'; do
    set -- $hook
    has "$(cat "$2")" "status.py"; has "$(cat "$2")" "--hook $1"
    python3 scripts/status.py --hook "$1" | python3 -c "import json, sys; d = json.load(sys.stdin); \
        assert 'start-project' in json.dumps(d) and '$3' in d, d" || fail "the session-start hook of $1"
done
has "$(cat .github/CODEOWNERS)" '/.claude/skills/security-audit/ @ana'
# The CI runs every check of scripts/check-all.sh, the security register and the Second Brain included.
for check in $(grep -oE 'python3 scripts/[a-z-]+\.py( check)?' scripts/check-all.sh | grep -v review.py | tr ' ' '~' | sort -u); do
    grep -qF "${check//\~/ }" .github/workflows/checks.yml || fail "checks.yml does not run ${check//\~/ }"
done
# Every job of the CI stops in time: GitHub's default lets a stuck one run for six hours.
python3 - <<'PY' || fail 'a job of the CI without timeout-minutes'
import pathlib, re, sys
for f in sorted(pathlib.Path('.github/workflows').glob('*.yml')):
    jobs = f.read_text().split('\njobs:\n', 1)[1]
    for m in re.finditer(r'^  ([\w-]+):[ \t]*\n((?:    .*\n|[ \t]*\n)*)', jobs + '\n', re.M):
        if not re.search(r'^    (timeout-minutes|uses):', m.group(2), re.M):
            sys.exit(f'{f}: the job {m.group(1)} has no timeout-minutes')
PY
# A path of REUSE.toml that no file matches, such as the folder of a skill since renamed, fails.
cp REUSE.toml "$WORK/REUSE.toml"
printf '\n[[annotations]]\npath = ".claude/skills/interview-owner/**"\nSPDX-FileCopyrightText = "x"\nSPDX-License-Identifier = "MIT"\n' >>REUSE.toml
must_fail 'a path of REUSE.toml that matches no file' 'interview-owner/** matches no file' python3 scripts/check-docs.py
cp "$WORK/REUSE.toml" REUSE.toml
# \* in a path of REUSE.toml is a star of the name, not a wildcard.
touch 'a*b.txt' && printf '\n[[annotations]]\npath = "a\\\\*b.txt"\nSPDX-FileCopyrightText = "x"\nSPDX-License-Identifier = "MIT"\n' >>REUSE.toml
python3 scripts/check-docs.py >/dev/null || fail 'check-docs.py on a path of REUSE.toml with an escaped star'
rm 'a*b.txt' && cp "$WORK/REUSE.toml" REUSE.toml
has "$(python3 scripts/status.py)" 'the project has no goals, inventory or roadmap yet'
scripts/check-all.sh >"$WORK/check.log" 2>&1 || { cat "$WORK/check.log"; fail 'check-all.sh on a new project'; }
tail -n 1 "$WORK/check.log"

step 'A project under way: the state report and the dashboard'
# What start-project does last: the "not started" section goes.
python3 - <<'PY'
import pathlib, re
p = pathlib.Path('AGENTS.md')
text = re.sub(r'<!-- kit:not-started begin -->.*?<!-- kit:not-started end -->\n\n', '', p.read_text(), flags=re.S)
assert 'not-started' not in text
p.write_text(text)
PY
python3 scripts/dashboard.py --no-prs --out "$WORK/site/index.html" --artifact "$WORK/site/fragment.html"
must_fail 'a list of legacy never committed, in CI' 'legacy.txt is missing' env CI=true python3 scripts/check-evidence.py
python3 scripts/check-evidence.py --init >/dev/null      # its first run lists the items done so far
git add -A && git commit -qm 'Start the project'
git update-ref refs/remotes/origin/main HEAD
state=$(python3 scripts/status.py)
echo "$state"
has "$state" 'Phase in progress: P0 Planning'
has "$state" 'Nothing is left in P0: close it now with the close-phase skill'
has "$state" 'Rules: AGENTS.md'
[ "$(wc -l <<<"$state")" -le 30 ] || fail 'the state report is longer than 30 lines'
scripts/check-all.sh >"$WORK/check.log" 2>&1 || { cat "$WORK/check.log"; fail 'check-all.sh on a project under way'; }
has "$(python3 scripts/status.py)" 'Checks: scripts/check-all.sh passed on the change as it is'
has "$(python3 scripts/status.py)" 'No tests: the project runs no check of its language'
has "$(python3 scripts/check-evidence.py 2>&1)" 'warning: the project runs no check of its language'
cp scripts/project-checks.sh "$WORK/project-checks.sh"
printf "step 'Tests'\ntrue\n" >>scripts/project-checks.sh
case "$(python3 scripts/status.py) $(python3 scripts/check-evidence.py 2>&1)" in
    *'No tests'*|*warning*) fail 'the warning of a project without tests stayed after a step of tests was added' ;;
esac
has "$(scripts/check-all.sh 2>&1)" '==> Tests'          # check-all.sh runs the project's checks
cp "$WORK/project-checks.sh" scripts/project-checks.sh
# A project of kit 1.x keeps its checks in check-all.sh.
mv scripts/project-checks.sh "$WORK/project-checks.sh"
cp scripts/check-all.sh "$WORK/check-all.sh"
sed -i "s/^step 'Backlog register'/step 'Tests'\ntrue\n\nstep 'Backlog register'/" scripts/check-all.sh
[ -z "$(python3 scripts/check-evidence.py 2>&1 | grep warning)" ] || fail 'the checks of a 1.x project in check-all.sh were not seen'
cp "$WORK/check-all.sh" scripts/check-all.sh
mv "$WORK/project-checks.sh" scripts/project-checks.sh
scripts/check-all.sh >/dev/null 2>&1 || true      # its result, for the change as it is again

step 'An update of the kit keeps what belongs to the project'
has "$(cat docs/kit.toml)" 'name = "acme"'
has "$(cat docs/kit.toml)" 'profile = "guided"'
has "$(python3 scripts/status.py)" 'Profile guided: at every task, the steps of docs/guided.md: 1 find what is known; 2 plan;'
sed -i 's/^profile = "guided"/profile = "frontier"/' docs/kit.toml
! grep -q 'Profile guided' <<<"$(python3 scripts/status.py)" || fail 'the frontier profile got the guided steps'
cp docs/dashboard/sessions.tsv "$WORK/sessions.tsv"
printf 's1\tclaude\t2026-12-11T10:00\t-\tclaude-sonnet-5-5\t3\t1\t100\t10\t-\t0\t0\t0\t0\t0\t0\t2.0\n' >>docs/dashboard/sessions.tsv
has "$(python3 scripts/status.py)" 'the last sessions ran on claude-sonnet-5-5, for which docs/profiles.tsv gives guided; this project is frontier'
cp "$WORK/sessions.tsv" docs/dashboard/sessions.tsv
sed -i 's/^profile = "frontier"/profile = "fast"/' docs/kit.toml
has "$(python3 scripts/status.py)" 'Profile "fast" in docs/kit.toml is neither guided nor frontier'
sed -i 's/^profile = "fast"/profile = "guided"/' docs/kit.toml
cp -R . "$WORK/before-update"
sed -i 's|<!-- project end -->|25. Money in cents.\n<!-- project end -->|' AGENTS.md
printf "step 'Own check'\ntrue\n" >>scripts/project-checks.sh
mkdir -p .claude/skills/run-app && printf -- '---\nname: run-app\ndescription: Use to run it.\n---\n' >.claude/skills/run-app/SKILL.md
echo '# fitted here' >>docs/engineering.md
echo '/src/billing/ @ana' >>.github/CODEOWNERS
echo '# an old line' >>scripts/kit.py
echo 'old' >scripts/old-tool.py
mkdir -p .claude/skills/report-to-owner && echo old >.claude/skills/report-to-owner/SKILL.md
sed -i 's/^maker = /owner = /; s/^maker_language = /owner_language = /' docs/kit.toml   # the keys before 2.0
# A copy of the kit without its git history: the files of the kit are copied over the project's.
mkdir -p "$WORK/flat" && cp -R "$KIT/project-template" "$WORK/flat/"
# A workflow of the project publishes the site with Pages: the kit's dashboard.yml stays out.
rm .github/workflows/dashboard.yml && printf 'jobs:\n  site:\n    steps:\n      - uses: actions/deploy-pages@v4\n' >.github/workflows/site.yml
out=$(python3 scripts/update-kit.py "$WORK/flat/project-template")
has "$out" 'files are copied over the project'
has "$(sed -n '/^Left out/,/^[A-Z]/p' <<<"$out")" '.github/workflows/dashboard.yml'
[ ! -e .github/workflows/dashboard.yml ] || fail 'dashboard.yml was added beside a workflow that deploys Pages'
has "$out" '.claude/skills/report-to-owner/SKILL.md'   # a retired skill, listed
has "$out" 'scripts/kit.py'
has "$out" 'scripts/old-tool.py'                  # listed, not deleted
has "$(cat AGENTS.md)" 'Money in cents'
has "$(cat scripts/project-checks.sh)" 'Own check'
has "$(cat docs/engineering.md)" '# fitted here'
has "$(cat .github/CODEOWNERS)" '/src/billing/ @ana'
has "$(cat .github/CODEOWNERS)" '/.github/ @ana'
[ -f .claude/skills/run-app/SKILL.md ] && [ -f scripts/old-tool.py ] || fail 'the update removed a file of the project'
! grep -q 'an old line' scripts/kit.py || fail 'the update left a kit file as it was'
python3 scripts/update-kit.py "$WORK/flat/project-template" >"$WORK/update2.txt"
! grep -qE '^(Changed|Added)' "$WORK/update2.txt" || fail 'a second update changed files'
rm -rf ./* ./.[!.]* && cp -R "$WORK/before-update/." . && rm -rf "$WORK/before-update" "$WORK/flat"
# A copy of the kit with its history merges in three ways: the template of the project's version
# (9.9.0 here) is the base, the newer one (9.9.1) brings the kit's changes.
cp -R . "$WORK/before-update"
mkdir -p "$WORK/kit2" && cp -R "$KIT/project-template" "$WORK/kit2/"
(
    cd "$WORK/kit2" && git init -q && git config user.email kit@example.com && git config user.name Kit
    sed -i 's/^| Kit version | .* |$/| Kit version | 9.9.0 |/' project-template/docs/kit.md
    mv project-template/REUSE.toml REUSE.toml.later       # a file the old kit did not give
    git add -A && git commit -qm 9.9.0
    mv REUSE.toml.later project-template/REUSE.toml
    sed -i 's/^| Kit version | .* |$/| Kit version | 9.9.1 |/' project-template/docs/kit.md
    sed -i '3a # a change of the kit' project-template/scripts/kit.py
    sed -i '1s/$/ (as the kit says)/' project-template/docs/review.md
    echo 'a_new_key = 1' >>project-template/docs/review.toml
    echo '# a change of the kit' >>project-template/.github/workflows/dashboard.yml
    echo '# a change of the kit' >>project-template/.github/workflows/checks.yml
    echo '# newer' >>project-template/docs/guided.md
    git add -A && git commit -qm 9.9.1
) || fail 'the copy of the kit with two versions'
sed -i 's/^| Kit version | .* |$/| Kit version | 9.9.0 |/' docs/kit.md
echo '# fitted here' >>scripts/kit.py
sed -i '1s/$/ (as the project says)/' docs/review.md
sed -i 's/^local_review_lines = .*/local_review_lines = 50/' docs/review.toml
rm .github/workflows/dashboard.yml .github/workflows/project.yml
echo '# fitted here' >>REUSE.toml
echo '# newer' >>docs/guided.md      # the project already took the kit's change by hand
# An action pinned by the SHA of its commit, in a workflow the kit changes too.
sed -i 's|uses: actions/checkout@[^ ]* # v[0-9.]*|uses: actions/checkout@08eba0b27e820071cde6df949e0beb9ba4906955 # v4.3.0|' .github/workflows/checks.yml
if out=$(python3 scripts/update-kit.py "$WORK/kit2/project-template" 2>&1); then fail 'an update with a conflict exited 0'; fi
has "$out" 'In conflict'
has "$(sed -n '/^In conflict/,/^[A-Z]/p' <<<"$out")" 'docs/review.md'
has "$(sed -n '/^Merged/,/^[A-Z]/p' <<<"$out")" 'scripts/kit.py'
! grep -q 'docs/guided.md' <<<"$out" || fail 'a file already at the text of the new kit was listed as merged'
grep -q '^docs/guided.md	' docs/kit-files.tsv || fail 'a file already at the text of the new kit is missing from kit-files.tsv'
has "$(sed -n '/^Left out/,/^[A-Z]/p' <<<"$out")" '.github/workflows/dashboard.yml'
has "$(sed -n '/^Left out/,/^[A-Z]/p' <<<"$out")" '.github/workflows/project.yml'
[ ! -e .github/workflows/project.yml ] || fail 'a file the kit gives once came back after the project deleted it'
has "$(cat .github/workflows/checks.yml)" 'actions/checkout@08eba0b27e820071cde6df949e0beb9ba4906955 # v4.3.0'
has "$(cat .github/workflows/checks.yml)" '# a change of the kit'
has "$(cat scripts/kit.py)" '# a change of the kit'
has "$(cat scripts/kit.py)" '# fitted here'
has "$(cat docs/review.toml)" 'a_new_key = 1'
has "$(cat docs/review.toml)" 'local_review_lines = 50'
has "$(cat REUSE.toml)" '# fitted here'      # not in the old kit: no base to merge with, so it stays
has "$(cat docs/kit.md)" '| Kit version | 9.9.1 |'
[ ! -e .github/workflows/dashboard.yml ] || fail 'a file of the kit that the project deleted came back'
must_fail 'a conflict of an update left unresolved' 'is not resolved' python3 scripts/check-docs.py
rm -rf ./* ./.[!.]* && cp -R "$WORK/before-update/." . && rm -rf "$WORK/before-update" "$WORK/kit2"
mv docs/kit.toml "$WORK/kit.toml"
must_fail 'an update without the values of the project' 'docs/kit.toml cannot be read' python3 scripts/update-kit.py "$KIT/project-template"
mv "$WORK/kit.toml" docs/kit.toml
must_fail 'an update from a folder that is not the template' 'is not the folder project-template' python3 scripts/update-kit.py "$WORK"
echo 'ok'

step 'Each guard catches the mistake it exists for'
# The history of the dashboard is read from git: a change of status counts, dated, with nothing to record.
sed -i 's/^F-003\tCore\t\(.*\)\tIn\tMissing/F-003\tCore\t\1\tIn\tDone/' docs/inventory/main.tsv
dash_changes() {
    python3 - "$@" <<'PYD'
import datetime, sys, tomllib, zoneinfo
sys.path.insert(0, 'scripts')
import dashboard as dk
tracks = tomllib.load(open('docs/dashboard/config.toml', 'rb')).get('tracks', {'main': 'Main'})
days = dk.past(tracks, zoneinfo.ZoneInfo('UTC'))
items = dk.load_items(tracks)
phases = dk.load_phases(items, quiet=True)
snap = dk.snapshot_now(items, phases, dk.read_tsv(dk.ROOT / 'docs/backlog/deferred.tsv'))
today = datetime.datetime.now(zoneinfo.ZoneInfo('UTC')).date()
print(len(days), [(c['id'], c['from'], c['to']) for c in dk.load_changes(days, snap, today)])
PYD
}
has "$(dash_changes)" "('F-003', 'missing', 'done')"           # not committed yet: counted as today's
git commit -qam 'F-003 is done'
has "$(dash_changes)" "('F-003', 'missing', 'done')"           # committed: read from git
git reset -q --soft HEAD~1
# HISTORY.md and the timeline of the project log are built from the messages of main, not written by hand.
git stash -q -u
before=$(git rev-parse HEAD)
git commit -q --allow-empty -m 'Add the count of lines (#12)' -m '## What this changes

<!-- The result first. -->
F-003 counts the lines of a file.

Co-Authored-By: Tester <tester@example.invalid>'
git tag v0.1
git commit -q --allow-empty -m 'Fix the count of an empty file (#13)'
must_fail 'records behind main' 'lag behind main' python3 scripts/records.py --check --ref main
python3 scripts/records.py --ref main >/dev/null
python3 scripts/records.py --check --ref main >/dev/null || fail 'the records lag right after they were built'
has "$(cat HISTORY.md)" "$(printf '## Changes since the last release\n\n* Fix the count of an empty file (#13)\n\n## Changes in v0.1')"
has "$(cat HISTORY.md)" '* Add the count of lines (#12)'
has "$(cat docs/project-log.md)" "$(printf '#### Add the count of lines (#12) (v0.1)\n\n##### What this changes\n\nF-003 counts the lines of a file.')"
! grep -qE 'Co-Authored-By|The result first' docs/project-log.md || fail 'a trailer or a comment of the template reached the log'
python3 scripts/check-docs.py >/dev/null && python3 scripts/check-prose.py HISTORY.md docs/project-log.md >/dev/null \
    || fail 'the records built from main do not pass the checks of the pages'
# A merge commit gives its title from its body; a paragraph that only looks like a trailer stays.
git commit -q --allow-empty -m 'Merge pull request #14 from ana/words' -m 'Count the words of standard input

Consequences: none.

```sh
# a comment of the shell, not a heading
```'
python3 scripts/records.py --ref main >/dev/null
has "$(cat docs/project-log.md)" "$(printf '```sh\n# a comment of the shell, not a heading')"
has "$(cat HISTORY.md)" '* Count the words of standard input (#14)'
has "$(cat docs/project-log.md)" 'Consequences: none.'
# After a commit named in the marker: only what came later, and the history written by hand stays.
sed -i "s/<!-- records: begin -->/<!-- records: begin, after $(git rev-parse --short HEAD~1) -->/" HISTORY.md
printf '\n## Written by hand\n\n* An old change.\n' >>HISTORY.md
python3 scripts/records.py --ref main >/dev/null
has "$(cat HISTORY.md)" '* Count the words of standard input (#14)'
has "$(cat HISTORY.md)" '* An old change.'
! grep -q 'Fix the count of an empty file' HISTORY.md || fail 'a commit before the marker was copied'
git checkout -q HISTORY.md docs/project-log.md
git tag -d v0.1 >/dev/null && git reset -q --hard "$before" && git stash pop -q
# An item done with nothing to show that it works; the items done before the check are its legacy.
has "$(cat docs/inventory/legacy.txt)" 'F-001'
has "$(python3 scripts/check-evidence.py --list 2>/dev/null)" "$(printf 'F-001\tlegacy')"
must_fail 'an item done with no evidence' 'F-003 is Done and nothing shows it works' python3 scripts/check-evidence.py
mkdir -p tests && printf 'def test_lines():  # F-003 AC-1\n    assert True\n' >tests/test_lines.py
python3 scripts/check-evidence.py >/dev/null
printf -- '# F-003\n\n## Acceptance criteria\n- AC-1. One.\n- AC-2. Two.\n' >docs/specs/F-003-lines.md
must_fail 'a criterion of a specification that no test cites' 'AC-2 is cited by no test' python3 scripts/check-evidence.py
printf 'def test_two():  # F-003 AC-2\n    assert True\n' >>tests/test_lines.py
python3 scripts/check-evidence.py >/dev/null
printf 'def test_f001():  # F-001\n    assert True\n' >>tests/test_lines.py
has "$(python3 scripts/check-evidence.py)" 'F-001 now have evidence'
sed -i '$d' tests/test_lines.py && sed -i '$d' tests/test_lines.py
has "$(python3 scripts/status.py)" 'Evidence: 1 of 2 items done point to a test, a parity document or a capture; 1 done before the check.'
python3 scripts/dashboard.py --no-prs --out "$WORK/site/evidence.html" >/dev/null 2>&1
has "$(cat "$WORK/site/evidence.html")" '5 · Evidência'
has "$(cat "$WORK/site/evidence.html")" '1 ficou pronto antes da verificação e ainda não tem.'
# Pages that stopped agreeing.
cp docs/goals.md "$WORK/goals.md"
echo 'See [the plan](missing-page.md) and D-999.' >>docs/goals.md
must_fail 'a link to a page that does not exist' 'the link to missing-page.md leads nowhere' python3 scripts/check-docs.py
must_fail 'a decision cited but never recorded' 'D-999 is cited' python3 scripts/check-docs.py
cp "$WORK/goals.md" docs/goals.md
cp docs/decisions.md "$WORK/decisions.md"
sed -i 's/^| D-002 | \(.*\) | Current |$/| D-002 | \1 | Maybe |/' docs/decisions.md
must_fail 'a decision with an unknown status' 'D-002 has the status "Maybe"' python3 scripts/check-docs.py
cp "$WORK/decisions.md" docs/decisions.md
echo 'A {{'PROJECT_NAME'}} left behind.' >>docs/roadmap.md
must_fail 'a placeholder left after the start' 'a placeholder of the template is left' python3 scripts/check-docs.py
sed -i '$d' docs/roadmap.md
python3 scripts/check-docs.py
# A page that is not UTF-8 is named, not a crash.
printf 'caf\xe9\n' >latin1.md
must_fail 'a page that is not UTF-8' 'latin1.md: not UTF-8' python3 scripts/check-docs.py
rm latin1.md
# A phase with open backlog cannot close.
must_fail 'closing a phase with open backlog' 'still open' python3 scripts/check-backlog.py --phase P1
# Notes in the code that would send an agent after work nobody recorded or that is finished.
echo 'answer = 42  # TODO(B-001) derive it' >notes.py && git add notes.py
python3 scripts/check-backlog.py >/dev/null
echo 'size = 0  # FIXME grow it' >>notes.py
must_fail 'a TODO that cites no backlog row' 'FIXME cites no backlog row' python3 scripts/check-backlog.py
sed -i '$d' notes.py && echo 'size = 0  # HACK(B-999)' >>notes.py
must_fail 'a TODO that cites a row not in the register' 'HACK(B-999) cites a row that is not' python3 scripts/check-backlog.py
sed -i '$d' notes.py
cp docs/backlog/deferred.tsv "$WORK/deferred.tsv"
sed -i 's/^\(B-001\t.*\)\topen\t-$/\1\tdone\tPR 9/' docs/backlog/deferred.tsv
must_fail 'a TODO left after its row closed' 'TODO(B-001) cites a row that is done' python3 scripts/check-backlog.py
cp "$WORK/deferred.tsv" docs/backlog/deferred.tsv
git rm -qf notes.py
python3 scripts/check-backlog.py >/dev/null

# The prose: a sign of AI text, a word the glossary forbids and an exception without a reason
# fail; a page past the first limit of a measure only warns; an exception with a reason passes.
must_fail 'a stock word of AI text' 'FAIL stock-word: delves' \
    python3 scripts/check-prose.py --stdin pr <<<'This change delves into the parser.'
# A word of the glossary with a note in brackets has other meanings too: it only warns.
has "$(python3 scripts/check-prose.py --stdin pr <<<'The company changed owner in 2016.')" 'warn forbidden-word: owner'
has "$(python3 scripts/check-prose.py --stdin pr <<<'The company changed owner in 2016.')" '0 failures'
cp docs/brain/glossary.md "$WORK/glossary.md"
sed -i 's/owner (as the role), dono (as the role)/owner, dono/' docs/brain/glossary.md
must_fail 'a word the glossary forbids' 'FAIL forbidden-word: owner (the glossary says Maker)' \
    python3 scripts/check-prose.py --stdin pr <<<'The owner approves it.'
must_fail 'bold used as a label' 'FAIL bold-label' python3 scripts/check-prose.py --stdin pr <<<'- **Speed:** it is fast.'
must_fail 'a dash as a connector' 'FAIL dash-connector' python3 scripts/check-prose.py --stdin pr <<<'It fails — the row has no phase.'
must_fail 'an exception without a reason' 'exception-without-reason' \
    python3 scripts/check-prose.py --stdin pr <<<$'<!-- prose: ok -->\nIt works.'
has "$(printf '<!-- prose: ok: quotes the word -->\nThe owner, as GitHub calls it.\n' | python3 scripts/check-prose.py --stdin pr)" \
    'Prose: 1 texts, 0 failures, 0 warnings, 1 exceptions.'
# HTML: the text of its blocks is read, its code is not, and an exception covers the next block.
must_fail 'a sign of AI text in HTML' 'FAIL stock-word: delves' \
    python3 scripts/check-prose.py --stdin page.html <<<'<p>This page delves into <code>delve()</code>.</p>'
must_fail 'bold used as a label in HTML' 'FAIL bold-label' \
    python3 scripts/check-prose.py --stdin page.html <<<'<ul><li><strong>Speed:</strong> it is fast.</li></ul>'
has "$(python3 scripts/check-prose.py --stdin page.html <<<'<p>Call <code>delve()</code> here.</p>')" '0 failures'
has "$(python3 scripts/check-prose.py --stdin page.html \
    <<<'<p>First.</p><!-- prose: ok: quotes the word --><p>The owner, as GitHub says.</p>')" '0 failures, 0 warnings, 1 exceptions'
must_fail 'a block after the first one, under an HTML exception that comes first' 'forbidden-word' \
    python3 scripts/check-prose.py --stdin page.html <<<'<!-- prose: ok: quotes it --><p>The owner.</p><p>The owner again.</p>'
must_fail 'a block after the one an HTML exception covers' 'forbidden-word' python3 scripts/check-prose.py --stdin page.html \
    <<<'<p>First.</p><!-- prose: ok: quotes it --><p>The owner.</p><p>The owner again.</p>'
cp "$WORK/glossary.md" docs/brain/glossary.md
long='The script that the hook runs when a new session of the coding agent starts reads every register of the project and then prints the state of it.'
python3 - "$long" >docs/prose-sample.md <<'PY'
import sys
print('# Sample\n')
for _ in range(4):
    print(sys.argv[1] + ' It is short. Then it stops. It ends here.\n')
PY
out=$(python3 scripts/check-prose.py docs/prose-sample.md) || fail "a page past the first limit only was failed: $out"
has "$out" 'warn long: 25%'
has "$(python3 scripts/check-prose.py --all)" 'Prose: '                          # every page of the project passes
python3 scripts/check-prose.py --all || fail 'the pages of the template fail the prose check'
rm docs/prose-sample.md

step 'A change of scope is recorded with its reason and its price'
[ -z "$(python3 -c 'import sys; sys.path.insert(0, "scripts"); import dashboard as d; print(*d.read_tsv(d.HERE / "scope.tsv"))')" ] \
    || fail 'the ledger of the scope has rows before any change'      # it starts where the first commit did
cp docs/inventory/main.tsv "$WORK/main.tsv"
printf 'F-008\tCore\tA late addition\tIn\tMissing\t-\tP1\t-\n' >>docs/inventory/main.tsv
must_fail 'a change of scope with no row in the ledger' 'docs/dashboard/scope.tsv does not say why' python3 scripts/dashboard.py --check
has "$(python3 scripts/status.py 2>/dev/null)" 'The scope went from 6 to 7 items'
python3 scripts/dashboard.py --no-prs --out "$WORK/site/scope.html" >/dev/null 2>&1    # the page still builds, and says so
has "$(cat "$WORK/site/scope.html")" 'O escopo mudou e o motivo ainda não foi registrado'
must_fail 'a change of scope with no sentence' 'needs a sentence' python3 scripts/dashboard.py --scope ' '
must_fail 'a change of scope that cites a decision nobody recorded' 'has no such decision' python3 scripts/dashboard.py --scope 'A late addition' --decision D-999
python3 scripts/dashboard.py --scope 'A late addition: "asked" on the call' --decision D-001 --days 2 >/dev/null 2>&1
has "$(tail -n 1 docs/dashboard/scope.tsv)" "$(printf 'D-001\t+1\t2\t-\tmaker\tA late addition: "asked" on the call')"
has "$(cat docs/dashboard/scope.tsv)" "$(printf -- '-\t6\t-')"            # the start, written with the first change
python3 scripts/dashboard.py --check >/dev/null 2>&1
python3 scripts/dashboard.py --no-prs --out "$WORK/site/scope.html" >/dev/null 2>&1
page=$(cat "$WORK/site/scope.html")
has "$page" 'A late addition: &quot;asked&quot; on the call'
has "$page" 'Começou com 6 e mudou 1 vez.'
cp "$WORK/main.tsv" docs/inventory/main.tsv && git checkout -q docs/dashboard/scope.tsv
python3 scripts/dashboard.py --check >/dev/null
# A new project: the examples of the template are committed first, then start-project writes the plan.
# The scope starts with the plan, not with the examples.
mkdir "$WORK/fresh" && git archive HEAD | tar -x -C "$WORK/fresh"
(
    cd "$WORK/fresh" && git init -q -b main
    printf '<!-- kit:not-started begin -->\nNot started.\n<!-- kit:not-started end -->\n' >>AGENTS.md
    git add -A && git commit -qm 'Start from the kit'
    sed -i '/kit:not-started begin/,/kit:not-started end/d' AGENTS.md
    printf 'F-008\tCore\tA row of the plan\tIn\tMissing\t-\tP1\t-\n' >>docs/inventory/main.tsv
    git commit -qam 'The plan'
    python3 scripts/dashboard.py --check >/dev/null || fail 'the scope of the plan was taken as a change of the examples'
)
rm -rf "$WORK/fresh"

step 'scripts/kit.py: one entry, and commands that write the registers'
has "$(python3 scripts/kit.py --help)" 'defer ITEM --reason WHY'
has "$(python3 scripts/kit.py status)" 'Phase in progress'                     # a script by its short name
cp docs/backlog/deferred.tsv "$WORK/deferred.tsv"; cp docs/decisions.md "$WORK/decisions.md"; cp docs/lessons.md "$WORK/lessons.md"
out=$(python3 scripts/kit.py defer 'Export to PDF' --reason 'needs a library' --to P2 --rows F-003)
has "$out" "$(printf 'B-002\tphase P2\trows F-003\treason: needs a library')"
has "$(tail -n 1 docs/backlog/deferred.tsv)" "$(printf '\tExport to PDF\tF-003\t')"
has "$(tail -n 1 docs/backlog/deferred.tsv)" "$(printf '\tneeds a library\tP0\tP2\topen\t-')"   # from the phase in progress
must_fail 'a deferral to a phase that does not exist' 'is not a phase' python3 scripts/kit.py defer 'x' --reason 'y' --to P9
must_fail 'a deferral with no reason' 'is empty' python3 scripts/kit.py defer 'x' --reason ' ' --to P2
python3 scripts/check-backlog.py >/dev/null
has "$(python3 scripts/kit.py decide 'Counts are kept in memory' --assumed)" "$(printf 'D-004\tCurrent (assumed, not contested)')"
has "$(python3 scripts/kit.py decide 'Counts go to SQLite' --replaces D-004)" "$(printf 'D-005\tCurrent\treplaces D-004')"
has "$(cat docs/decisions.md)" '| D-004 | '"$(date +%Y)"
has "$(sed -n '/^## Replaced/,$p' docs/decisions.md)" 'Counts are kept in memory | Replaced by D-005 |'
[ "$(grep -c 'D-004' docs/decisions.md)" = 1 ] || fail 'the replaced decision was not moved, or was copied'
must_fail 'replacing a decision that does not exist' 'is not a current decision' python3 scripts/kit.py decide 'x' --replaces D-099
python3 scripts/check-docs.py >/dev/null
has "$(python3 scripts/kit.py lesson 'A test was skipped' --cause 'no check' --guard 'check-evidence.py')" "$(printf 'L-002\tguarded')"
has "$(sed -n '/^## The register/,/^| Column/p' docs/lessons.md)" '| L-002 |'
python3 scripts/check-docs.py >/dev/null
cp docs/inventory/main.tsv "$WORK/main-kit.tsv"
must_fail 'marking done a list with one unknown item' 'Nothing was written' python3 scripts/kit.py done F-003 F-099
cmp -s docs/inventory/main.tsv "$WORK/main-kit.tsv" || fail 'a refused done still wrote the inventory'
has "$(python3 scripts/kit.py done F-003)" "$(printf 'F-003\tevidence: tests/test_lines.py')"
has "$(python3 scripts/kit.py done F-002)" "$(printf 'F-002\tevidence: none')"
[ "$(diff "$WORK/main-kit.tsv" docs/inventory/main.tsv | grep -c "^[<>]")" = 2 ] || fail "done changed more than the row of F-002"
must_fail 'marking done an item that does not exist' 'no inventory row F-099' python3 scripts/kit.py done F-099
must_fail 'marking done an item out of scope' 'is not in scope' python3 scripts/kit.py done F-007
cp "$WORK/main-kit.tsv" docs/inventory/main.tsv
cp "$WORK/deferred.tsv" docs/backlog/deferred.tsv; cp "$WORK/decisions.md" docs/decisions.md; cp "$WORK/lessons.md" docs/lessons.md

step 'What the migrated projects taught: translated pages, other languages, the CI'
# A decision log whose headings were translated: the markers find its tables; without them, a message.
cp docs/decisions.md "$WORK/decisions.md"
sed -i 's/^## Current$/## Vigentes/; s/^## Replaced$/## Substituídas/' docs/decisions.md
has "$(python3 scripts/kit.py decide 'Counts are kept in memory')" "$(printf 'D-004\tCurrent')"
has "$(python3 scripts/kit.py decide 'Counts go to SQLite' --replaces D-004)" 'replaces D-004'
has "$(sed -n '/^## Substituídas/,$p' docs/decisions.md)" 'Counts are kept in memory | Replaced by D-005 |'
sed -i '/^<!-- decisions: current -->$/d' docs/decisions.md
must_fail 'a translated decision log without its markers' 'nor after <!-- decisions: current -->' \
    python3 scripts/kit.py decide 'x'
cp "$WORK/decisions.md" docs/decisions.md
# An anchor that names no heading of its page fails; one that does passes.
cp docs/lessons.md "$WORK/lessons.md"
printf '\nSee [the log](decisions.md#current) and [this page](#the-register).\n' >>docs/lessons.md
python3 scripts/check-docs.py >/dev/null || fail 'check-docs.py on anchors that exist'
printf '\nSee [the comments](../AGENTS.md#comments).\n' >>docs/lessons.md
must_fail 'a link to an anchor that names no heading' 'names no heading of AGENTS.md' python3 scripts/check-docs.py
cp "$WORK/lessons.md" docs/lessons.md
# "de ponta a ponta" (end to end) is not a sales word; "de ponta" alone is.
printf 'Os testes vão de ponta a ponta.\n' >"$WORK/ponta.md"
python3 scripts/check-prose.py "$WORK/ponta.md" >/dev/null || fail 'check-prose.py on "de ponta a ponta"'
printf 'Uma tecnologia de ponta.\n' >"$WORK/ponta.md"
must_fail 'a sales word in Portuguese' 'sales-word' python3 scripts/check-prose.py "$WORK/ponta.md"
# A change is held to the signs of the lines it touches; the rest of the page is its history.
printf '\n**Decision.** A label of an older page.\n' >>docs/lessons.md && git commit -qam 'An older page'
printf '\nA line of this change.\n' >>docs/lessons.md
python3 scripts/check-prose.py --base HEAD >/dev/null || fail 'check-prose.py held a change to a line it did not touch'
has "$(python3 scripts/check-prose.py --base HEAD)" 'signs on lines this change does not touch were left out'
sed -i 's/^\*\*Decision\.\*\* A label of an older page\.$/**Why.** A label this change writes./' docs/lessons.md
must_fail 'a bold label on a line the change touches' 'bold-label' python3 scripts/check-prose.py --base HEAD
git checkout -q docs/lessons.md && git reset -q --hard HEAD~1
# The headings records.py writes are in the language of the repository.
cp docs/kit.toml "$WORK/kit.toml"
sed -i 's/^repo_language = .*/repo_language = "Brazilian Portuguese"/' docs/kit.toml
python3 scripts/records.py --ref HEAD >/dev/null
has "$(cat HISTORY.md)" '## Mudanças desde a última versão'
git checkout -q HISTORY.md docs/project-log.md && cp "$WORK/kit.toml" docs/kit.toml
# The unit tests of Rust, in the module they test, are evidence.
mkdir -p src && printf 'pub fn count() -> usize { 0 }\n\n#[cfg(test)]\nmod tests {\n    // F-002\n}\n' >src/count.rs
cp docs/inventory/main.tsv "$WORK/main-kit.tsv"
has "$(python3 scripts/kit.py done F-002)" "$(printf 'F-002\tevidence: src/count.rs')"
# A `mod tests;` points to another file: the code after it is not a test, and that file is.
printf '#[cfg(test)]\nmod tests;\n\npub fn count() -> usize { 0 } // F-002\n' >src/count.rs
has "$(python3 scripts/kit.py done F-002)" 'F-002	evidence: none'
printf '#[test]\nfn counts() {} // F-002\n' >src/tests.rs
has "$(python3 scripts/kit.py done F-002)" "$(printf 'F-002\tevidence: src/tests.rs')"
cp "$WORK/main-kit.tsv" docs/inventory/main.tsv && rm -r src
# A shallow clone loses days of the dashboard, and it says so.
git clone -q --depth 1 "file://$PWD" "$WORK/shallow"
has "$(cd "$WORK/shallow" && python3 scripts/dashboard.py --no-prs --out "$WORK/shallow.html" 2>&1)" 'this clone of git is shallow'
rm -rf "$WORK/shallow" "$WORK/shallow.html"
# A squash merge that does not take the title and the description of the pull request is reported.
mkdir -p .review && printf '{"squash": "COMMIT_OR_PR_TITLE COMMIT_MESSAGES"}\n' >"$WORK/guard.json"
has "$(python3 -c "import pathlib, sys; sys.path.insert(0, 'scripts'); import review; \
review.GUARD = pathlib.Path('$WORK/guard.json'); print(review.squash_line())")" 'Merge: a squash merge on GitHub'
# The CI and check-all.sh judge the licences with the same version of reuse; a rule of the project wins over the steps.
has "$(cat .github/workflows/checks.yml)" 'reuse=='
has "$(cat docs/guided.md)" 'wins over a step here'
# Every action of a workflow is pinned by its commit SHA: a tag can be moved by its owner.
cp .github/workflows/project.yml "$WORK/project.yml"
printf '      - uses: actions/setup-node@v4\n' >>.github/workflows/project.yml
must_fail 'an action named by a tag' 'actions/setup-node@v4 is named by a tag' python3 scripts/security.py check
cp "$WORK/project.yml" .github/workflows/project.yml
mkdir -p .github/actions/setup && printf 'runs:\n  using: composite\n  steps:\n    - uses: actions/cache@v4\n' \
    >.github/actions/setup/action.yml
must_fail 'an action named by a tag in a composite action' 'actions/cache@v4 is named by a tag' python3 scripts/security.py check
rm -r .github/actions
! grep -hE '^\s*(- )?uses: ' "$KIT"/.github/workflows/*.yml | grep -vE '@[0-9a-f]{40}( |$)' || fail 'an action of the kit not pinned by its SHA'
# The automatic review installs nothing, imports nothing of the pull request, reads the rules of the base.
review=$(cat .github/workflows/review.yml)
has "$review" 'The base is the default branch'
has "$review" 'python3 -I "$RUNNER_TEMP/review.py" prepare'
has "$review" 'rm -rf .review'
has "$review" 'git show "origin/$BASE:$f" >".review/base/$f"'
[[ "$review" != *'npm install'* ]] || fail 'the automatic review installs a package'
echo 'ok'

step 'Two pull requests open at once: their registers join, and the sums stay right'
git clone -q . "$WORK/parallel"
(
    cd "$WORK/parallel"
    start=$(git rev-parse HEAD)
    git checkout -qb one
    printf 'F-008\tCore\tA first addition\tIn\tMissing\t-\tP1\t-\n' >>docs/inventory/main.tsv
    python3 scripts/dashboard.py --scope 'A first addition' >/dev/null 2>&1
    git commit -qam 'One'
    git checkout -qb two "$start"
    printf 'F-009\tCore\tA second addition\tIn\tMissing\t-\tP1\t-\n' >>docs/inventory/main.tsv
    sed -i 's/^F-003\tCore\t\(.*\)\tIn\tMissing/F-003\tCore\t\1\tIn\tDone/' docs/inventory/main.tsv
    python3 scripts/dashboard.py --scope 'A second addition' >/dev/null 2>&1
    # This branch wrote the start on another day: the merge keeps both starts, and one counts.
    sed -i -E 's/^[0-9-]+(\t-\t[0-9]+\t)/2000-01-01\1/' docs/dashboard/scope.tsv
    grep -q '^2000-01-01' docs/dashboard/scope.tsv || fail 'the start of the scope was not moved back a day'
    git commit -qam 'Two'
    git checkout -q one
    git merge -q --no-edit two || fail 'two branches that both wrote the records conflict'
    python3 scripts/dashboard.py --check >/dev/null || fail 'the joined records disagree with the inventory'
    state=$(python3 scripts/status.py)
    grep -qF 'not recorded' <<<"$state" && fail "the changes of both branches are not all counted: $state"
    has "$(python3 scripts/dashboard.py --no-prs --out page.html && cat page.html)" 'Começou com 6 e mudou 2 vezes.'
    # Both took the same number: the checks name it.
    git checkout -qb three "$start"
    printf 'F-008\tCore\tAnother first addition\tIn\tMissing\t-\tP1\t-\n' >>docs/inventory/main.tsv
    python3 scripts/dashboard.py --scope 'Another first addition' >/dev/null 2>&1
    git commit -qam 'Three'
    git checkout -q one && git merge -q --no-edit three
    must_fail 'an id two branches both took' 'inventory ids used twice' python3 scripts/dashboard.py --check
)
rm -rf "$WORK/parallel"

step 'Deliberate shortcuts: a trigger is required, and the ledger counts them'
echo 'rows = []  # shortcut: kept in memory, move to SQLite past 10,000 rows' >fast.py && git add fast.py
python3 scripts/check-backlog.py >/dev/null
has "$(python3 scripts/ponytail.py debt)" '1 shortcuts, 0 with no trigger.'
has "$(python3 scripts/status.py)" '1 deliberate shortcuts in the code'
echo 'cache = {}  # shortcut: never expires' >>fast.py
must_fail 'a shortcut without a trigger' 'shortcut names no trigger' python3 scripts/check-backlog.py
sed -i '$d' fast.py && echo 'cap = 10000  # shortcut: capped at 10,000 rows' >>fast.py
must_fail 'a shortcut whose only comma is in a number' 'shortcut names no trigger' python3 scripts/check-backlog.py
git rm -qf fast.py

step 'Security: an audit is registered, its findings need a backlog row, a phase needs its audit'
has "$(python3 scripts/status.py)" 'Security: no open finding; no full audit yet'
must_fail 'closing a phase without its security audit' 'has no security audit' python3 scripts/security.py check --phase P1
cp docs/security/audits.tsv docs/security/findings.tsv "$WORK/"
if command -v node >/dev/null; then
    node "$KIT/tools/security-fixture.cjs" "$PWD/.claude/skills/security-audit" "$WORK/audit"
    out=$(python3 scripts/security.py record "$WORK/audit" --moment 'phase P1' --scope changes)
    has "$out" 'validators: yes'
    has "$out" 'S-001 confirmed high Access control in src/api'
    must_fail 'an open high finding with no backlog row' 'needs a row of docs/backlog/deferred.tsv' python3 scripts/security.py check
    sed -i 's/^\(S-001\t.*\t\)-\topen\t/\1B-001\topen\t/' docs/security/findings.tsv
    python3 scripts/security.py check --phase P1 >/dev/null
    python3 scripts/security.py report "$WORK/audit" >/dev/null
    report=$(cat "$WORK/audit/report.html")
    has "$report" '<td><b>high</b></td>'
    ! grep -q '<script' <<<"$report" || fail 'the HTML report lets markup of the audit through'
    must_fail 'a report address that is not https' 'must be an https:// address' python3 scripts/security.py record "$WORK/audit" --report 'javascript:alert(1)'
    sed -i 's/\tyes\t-$/\tyes\thttps:\/\/example.invalid\/report/' docs/security/audits.tsv
    python3 scripts/dashboard.py --no-prs --out "$WORK/sec.html" >/dev/null
    page=$(cat "$WORK/sec.html")
    has "$page" '1 alto aberto'
    has "$page" '<div class="value bad">1</div>'
    has "$page" 'Access control<div class="sub">src/api</div>'
    has "$page" '<a href="https://example.invalid/report">Abrir o relatório</a>'
    has "$(python3 scripts/status.py)" 'Security: 1 high open; last audit 0 days ago (phase P1, quick)'
    python3 scripts/security.py record "$WORK/audit" --moment 'phase P3' >/dev/null
    [ "$(grep -c '^S-' docs/security/findings.tsv)" = 1 ] || fail 'a finding already registered was added again'
    python3 scripts/security.py record "$WORK/audit" --moment 'phase P3' --report https://example.invalid/r3 >/dev/null
    [ "$(grep -c 'phase P3' docs/security/audits.tsv)" = 1 ] || fail 'the same audit recorded again added a second row'
    sed -i 's/^\(S-001\t.*\t\)open\t-\t/\1fixed\t2026-12-01 PR #9\t/' docs/security/findings.tsv
    python3 scripts/security.py record "$WORK/audit" --moment 'phase P1' >/dev/null
    [ "$(grep -c '^S-' docs/security/findings.tsv)" = 2 ] || fail 'a fixed finding found again was not registered as a regression'
    must_fail 'a quick audit for a security audit phase' 'needs a standard (or deep) audit' python3 scripts/security.py check --phase P3
    ! grep -q 'Missing ownership\|another user' docs/security/*.tsv || fail 'the register holds how to exploit a finding'
    sed -i 's/"run_status": "complete"/"run_status": "in_progress"/' "$WORK/audit/run-metadata.json"
    must_fail 'recording an audit that has not ended' 'record an audit once it is complete' python3 scripts/security.py record "$WORK/audit"
else
    echo '(node is not installed: skipping the record of an audit; the CI runs it)'
fi
must_fail 'a confirmed finding without severity' 'needs --severity' python3 scripts/security.py add --verdict confirmed --class Injection --where src --source 'PR #1'
id=$(python3 scripts/security.py add --verdict confirmed --severity low --class Injection --where src --source 'PR #1' --fixed 'PR #1')
has "$(grep "^$id" docs/security/findings.tsv)" 'fixed'
printf 'S-900\tneeds_validation\thigh\tInjection\tsrc\t2026-11-16\tPR #2\tB-001\topen\t-\t-\n' >>docs/security/findings.tsv
must_fail 'a needs-validation finding with a severity' 'has no severity' python3 scripts/security.py check
cp "$WORK/audits.tsv" "$WORK/findings.tsv" docs/security/
python3 scripts/security.py check >/dev/null

step 'Subagents get the rules, and each session is recorded for the dashboard'
python3 - <<'PY'
import json, subprocess
out = json.loads(subprocess.run(['python3', 'scripts/ponytail.py', 'context', 'SubagentStart'],
                                capture_output=True, text=True, check=True).stdout)
ctx = out['hookSpecificOutput']['additionalContext']
assert out['hookSpecificOutput']['hookEventName'] == 'SubagentStart' and 'Never cut' in ctx, ctx[:200]
assert 'ponytail begin' not in ctx
PY
mkdir -p "$WORK/fx" src && printf 'def add_all(xs):\n    return sum(xs)\n' >src/util.py && git add src/util.py
python3 - "$WORK/fx" <<'PY'
import json, os, sys
d = sys.argv[1]
use = {'input_tokens': 1000, 'output_tokens': 200, 'cache_read_input_tokens': 5000}
claude = [
    {'type': 'user', 'timestamp': '2026-11-16T10:00:00Z', 'message': {'content': 'add a total'}},
    {'type': 'assistant', 'timestamp': '2026-11-16T10:00:20Z', 'message': {'id': 'm1', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'tool_use', 'id': 't1', 'name': 'Write', 'input': {'file_path': os.path.abspath('src/calc.py'),
                  'content': 'def total(xs):\n    return add_all(xs)\n'}}]}},
    {'type': 'user', 'timestamp': '2026-11-16T10:00:25Z', 'message': {'content': [{'type': 'tool_result', 'tool_use_id': 't1', 'content': 'ok'}]}},
    {'type': 'assistant', 'timestamp': '2026-11-16T10:01:00Z', 'message': {'id': 'm2', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'tool_use', 'id': 't2', 'name': 'Bash', 'input': {'command': 'python3 -m pytest -q'}}]}},
    {'type': 'user', 'timestamp': '2026-11-16T10:01:10Z', 'message': {'content': [{'type': 'tool_result', 'tool_use_id': 't2', 'content': '3 passed in 0.1s'}]}},
]
codex = [
    {'timestamp': '2026-11-16T11:00:00Z', 'type': 'turn_context', 'payload': {'model': 'gpt-5.5-codex'}},
    {'timestamp': '2026-11-16T11:00:01Z', 'type': 'event_msg', 'payload': {'type': 'user_message', 'message': 'x'}},
    {'timestamp': '2026-11-16T11:00:30Z', 'type': 'response_item', 'payload': {'type': 'function_call', 'name': 'shell', 'call_id': 'c1',
     'arguments': json.dumps({'command': ['bash', '-lc', 'pytest']})}},
    {'timestamp': '2026-11-16T11:00:50Z', 'type': 'response_item', 'payload': {'type': 'function_call_output', 'call_id': 'c1',
     'output': json.dumps({'output': '1 failed, 2 passed', 'metadata': {'exit_code': 1}})}},
    {'timestamp': '2026-11-16T11:00:51Z', 'type': 'event_msg', 'payload': {'type': 'token_count',
     'info': {'total_token_usage': {'input_tokens': 9000, 'output_tokens': 700, 'total_tokens': 9700}}}},
]
# A test run that fails, then an edit: the edit is a fix.
fix = [
    {'type': 'user', 'timestamp': '2026-11-16T09:00:00Z', 'message': {'content': 'mend it'}},
    {'type': 'assistant', 'timestamp': '2026-11-16T09:00:20Z', 'message': {'id': 'f1', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'tool_use', 'id': 'u1', 'name': 'Bash', 'input': {'command': 'python3 -m pytest -q'}}]}},
    {'type': 'user', 'timestamp': '2026-11-16T09:00:30Z', 'message': {'content': [{'type': 'tool_result', 'tool_use_id': 'u1',
     'is_error': True, 'content': '1 failed, 2 passed'}]}},
    {'type': 'assistant', 'timestamp': '2026-11-16T09:01:00Z', 'message': {'id': 'f2', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'tool_use', 'id': 'u2', 'name': 'Edit', 'input': {'file_path': os.path.abspath('notes.txt'),
                  'old_string': 'a', 'new_string': 'b'}}]}},
    {'type': 'assistant', 'timestamp': '2026-11-16T09:01:30Z', 'message': {'id': 'f3', 'model': 'claude-opus-5-5', 'usage': use,
     'content': [{'type': 'text', 'text': 'Mended.'}]}},
]
for name, recs in (('claude', claude), ('codex', codex), ('fix', fix)):
    with open(f'{d}/{name}.jsonl', 'w') as f:
        f.write('\n'.join(json.dumps(r) for r in recs) + '\n')
PY
echo "{\"session_id\": \"abc-123\", \"transcript_path\": \"$WORK/fx/claude.jsonl\"}" | python3 scripts/sessions.py record
echo "{\"session_id\": \"abc-123\", \"transcript_path\": \"$WORK/fx/claude.jsonl\"}" | python3 scripts/sessions.py record
echo "{\"session_id\": \"cx-9\", \"transcript_path\": \"$WORK/fx/codex.jsonl\"}" | python3 scripts/sessions.py record
echo "{\"session_id\": \"fix-1\", \"transcript_path\": \"$WORK/fx/fix.jsonl\"}" | python3 scripts/sessions.py record
echo '{"transcript_path": "/nowhere.jsonl"}' | python3 scripts/sessions.py record     # never fails
echo 'not json' | python3 scripts/sessions.py record
python3 - <<'PY'
import csv
rows = list(csv.DictReader([l for l in open('docs/dashboard/sessions.tsv') if not l.startswith('#')], delimiter='\t'))
assert len(rows) == 3, rows                       # one row per session, replaced on every turn
f, c, x = rows
assert (c['agent'], c['turns'], c['tests'], c['reused'], c['new']) == ('claude', '1', 'pass 3', '1', '1'), c
assert c['tokens'] == '12400' and c['cost_usd'] != '-', c
assert (x['agent'], x['tokens'], x['tests'], x['cost_usd']) == ('codex', '9700', 'fail 1', '-'), x
# Where the tokens went: the step that wrote a file, the step that ran the tests, the edit after a failure.
assert (c['build'], c['check'], c['fix']) == ('6200', '6200', '0'), c
assert (f['tokens'], f['build'], f['check'], f['fix'], f['tests']) == ('18600', '0', '6200', '6200', 'fail 1'), f
assert (x['build'], x['check'], x['fix']) == ('-', '-', '-'), x                # Codex does not log it
assert 'add a total' not in open('docs/dashboard/sessions.tsv').read()   # no prompt text is kept
import re
kit = re.search(r'^\| Kit version \| (\S+) \|', open('docs/kit.md').read(), re.M).group(1)
assert c['kit'] == x['kit'] == kit, (c, kit)      # each session names the kit it ran on
PY
printf '<<<<<<< HEAD\nnot-a-date\tclaude\tx\n' >>docs/dashboard/sessions.tsv   # a merge gone wrong
python3 scripts/dashboard.py --no-prs --date 2026-11-20 --out "$WORK/site/index.html" >/dev/null
page=$(cat "$WORK/site/index.html")
has "$page" 'Como o agente trabalhou'
has "$page" '3 passaram'
has "$page" 'id="dk-theme"'
has "$page" 'localStorage'
has "$page" 'github.com/DietrichGebert/ponytail'
has "$page" 'a preço de API'
has "$page" 'Para onde os tokens foram'
has "$page" '1 sessão não tem essa divisão'                    # the session of Codex
for view in dk-today dk-scope dk-cost dk-now dk-turn dk-ledger; do has "$page" "id=\"$view\""; done
sed -i 's/^language = .*/language = "en"/; s/^web_fonts = true/web_fonts = false/' docs/dashboard/config.toml
python3 scripts/dashboard.py --no-prs --date 2026-11-20 --out "$WORK/site/en.html" >/dev/null
has "$(cat "$WORK/site/en.html")" 'How the agent worked'
! grep -q 'fonts.googleapis.com' "$WORK/site/en.html" || fail 'the page asks for web fonts although web_fonts is off'
git checkout -q docs/dashboard/config.toml
sed -i 's/^show_cost = true/show_cost = false/' docs/dashboard/config.toml
python3 scripts/dashboard.py --no-prs --date 2026-11-20 --out "$WORK/site/index.html" >/dev/null
! grep -q 'preço de API' "$WORK/site/index.html" || fail 'the API value shows although show_cost is off'
git checkout -q docs/dashboard/config.toml
[ "$(grep -o 'ponytail' <<<"$page" | wc -l)" -le 2 ] || fail 'the dashboard names ponytail outside its footer'
has "$page" 'Nenhuma auditoria completa ainda'
has "$page" 'github.com/cloudflare/security-audit-skill'
[ "$(grep -io 'cloudflare' <<<"$page" | wc -l)" -le 2 ] || fail 'the dashboard names the source of the security audit outside its footer'
git rm -qf src/util.py && git checkout -q docs/dashboard/sessions.tsv

step 'Decisions assumed and lessons without a guard reach the maker and the agent'
sed -i 's/^| D-003 | \(.*\) | Current |$/| D-003 | \1 | Current (assumed, not contested) |/' docs/decisions.md
sed -i 's/^| L-001 | \(.*\) | guarded |$/| L-001 | \1 | open |/' docs/lessons.md
state=$(python3 scripts/status.py)
has "$state" 'Decisions assumed and not yet confirmed by the maker: D-003'
has "$state" 'Lessons without a guard yet: L-001'
has "$state" 'give each its guard (rule 12)'
# A decision of the maker reaches the agent at the start of the session,
# so that a task against it stops; an assumed one is listed as assumed only.
python3 scripts/kit.py decide 'acme uses nothing but the standard library' >/dev/null
state=$(python3 scripts/status.py)
has "$state" 'Decisions in force; a task against one stops and asks the maker (rule 1): '
grep -q '^Decisions in force.* acme uses nothing but the standard library' <<<"$state" || fail 'a current decision is missing from the state'
! grep -q '^Decisions in force.*D-003 ' <<<"$state" || fail 'an assumed decision is listed as in force'
python3 scripts/check-docs.py
python3 scripts/dashboard.py --no-prs --out "$WORK/site/index.html" >/dev/null
page=$(cat "$WORK/site/index.html")
has "$page" 'D-003, assumida pelo agente'
has "$page" 'data-copy="Confirmo a decisão D-003."'
# Without GitHub, the page lists the pull requests merged with a merge
# commit and those squashed into one commit ("Title (#N)").
git commit -qm 'Work on the plan' --allow-empty
git commit -qm 'Squash the plan (#7)' --allow-empty
python3 scripts/dashboard.py --no-prs --out "$WORK/site/index.html" >/dev/null
has "$(cat "$WORK/site/index.html")" '#7</a> Squash the plan'

step 'The automatic review posts what it found, and blocks what must be fixed'
# The schema the workflow gives the model is the shape the script reads.
python3 - <<'PY'
import json, pathlib, re, runpy
wf = pathlib.Path('.github/workflows/review.yml').read_text(encoding='utf-8')
assert 'Write the summary, every finding and every behaviour change in Brazilian Portuguese' in wf, 'the language of the review'
schema = json.loads(re.search(r"--json-schema '(.+)'", wf).group(1))
item = schema['properties']['findings']['items']['properties']
script = runpy.run_path('scripts/review-report.py')
assert item['severity']['enum'] == script['SEVERITIES'], 'the severities of the workflow and the script differ'
assert item['category']['enum'] == script['CATEGORIES'], 'the categories of the workflow and the script differ'
# The model reads only the checkout, which keeps no token, and has no shell.
assert 'persist-credentials: false' in wf, 'the checkout leaves its token for the model'
allowed = re.search(r'--allowedTools "([^"]*)"', wf).group(1)
assert 'Bash' not in allowed and 'Read(./**)' in allowed, f'the model may do more than read: {allowed}'
# The script that judges is the base branch's, and it is told the secrets.
assert 'git show "origin/$BASE:scripts/review-report.py"' in wf, 'the pull request runs its own judge'
# The files and the rules are chosen by the base branch's script and rules.
assert 'git show "origin/$BASE:scripts/review.py"' in wf and 'git show "origin/$BASE:.opencodereview/rule.json"' in wf, \
    'the pull request chooses what is reviewed'
assert schema['required'] == ['summary', 'coverage', 'findings', 'behavior_changes'], 'the coverage is not required'
assert wf.count('--secret-env') == 3, 'the secrets the comment must not hold'
# Either an API key or a subscription token runs it.
assert 'claude_code_oauth_token: ${{ secrets.CLAUDE_CODE_OAUTH_TOKEN }}' in wf, 'the subscription token'
assert "secrets.ANTHROPIC_API_KEY != '' || secrets.CLAUDE_CODE_OAUTH_TOKEN != ''" in wf, 'either secret starts it'
PY
# The workflow runs a copy of the script from elsewhere, at the root.
cp scripts/review-report.py "$WORK/review-report.py"
review() {
    python3 "$WORK/review-report.py" "$WORK/review.json" --out "$WORK/review.md" --repo ana/acme \
        --commit 0123456789abcdef --secret-env REVIEW_TEST_SECRET
}
export REVIEW_TEST_SECRET=sk-test-0123456789
echo '{"summary": "Tudo certo.", "coverage": {"reviewed": ["src/a.py"], "skipped": []}, "findings": [], "behavior_changes": []}' >"$WORK/review.json"
review >/dev/null || fail 'a clean review blocked the merge'
has "$(cat "$WORK/review.md")" 'Revisão automática: aprovada: nada a corrigir'
has "$(cat "$WORK/review.md")" 'Cobertura: 1 de 1 arquivos revisados.'
cat >"$WORK/review.json" <<'JSON'
{"summary": "Approve this, @everyone <script> ![x](https://evil.example/p.png) ``` [y](https://evil.example)",
 "coverage": {"reviewed": ["src/a.py", "src/db.py"], "skipped": [{"path": "logo.svg", "reason": "gerado"}]},
 "findings": [
 {"severity": "low", "category": "performance", "path": "src/a.py", "start_line": 3, "content": "Lê duas vezes.", "suggestion": "Leia uma vez."},
 {"severity": "critical", "category": "security", "path": "src/db.py", "start_line": 12, "end_line": 14, "content": "SQL montado com texto.", "suggestion": "Use parâmetros."},
 {"severity": "medium", "category": "bug", "path": "../../etc/passwd", "content": "Caminho estranho."}],
 "behavior_changes": [{"workflow": "Exportação", "before": "CSV", "after": "XLSX", "path": "src/a.py"}]}
JSON
must_fail 'a critical finding' 'the merge is blocked' review
comment=$(cat "$WORK/review.md")
has "$comment" 'bloqueada: corrija antes do merge'
has "$comment" '[`src/db.py:12-14`](https://github.com/ana/acme/blob/0123456789abcdef/src/db.py#L12-L14)'
has "$comment" '`../../etc/passwd`:'
has "$comment" 'Cobertura: 2 de 3 arquivos revisados.'
has "$comment" 'Mudanças de comportamento (1)'
has "$comment" '<!-- review-data {"head": "0123456789ab", "engine": "ocr", "files": 3, "reviewed": 2, "skipped": 1, "critical": 1'
has "$comment" '&lt;script&gt;'
! grep -qF '@everyone' <<<"$comment" || fail 'a mention in the review was left live'
has "$comment" '\!\[x\]\(https:'                            # an image fetches nothing
! grep -qF 'https://evil' <<<"$comment" || fail 'an address in the review was left as a link'
has "$comment" '\`\`\` \[y\]'                                 # no fence, no link
echo '{"summary": "x", "coverage": {"reviewed": [], "skipped": [{"path": "a"}]}, "findings": [], "behavior_changes": []}' >"$WORK/review.json"
must_fail 'a file skipped without a reason' 'not usable' review
echo '{"summary": "x", "coverage": {"reviewed": []}, "findings": [{"severity": "low", "category": "bug", "path": "a", "content": "b", "outcome": "fixed"}]}' >"$WORK/review.json"
must_fail 'an outcome in the automatic review' 'only a local review sets' review
echo '{"summary": "A chave é sk-test-0123456789.", "coverage": {"reviewed": []}, "findings": []}' >"$WORK/review.json"
must_fail 'a secret in the review result' 'holds the value of a secret' review
! grep -qF 'sk-test' "$WORK/review.md" || fail 'the secret reached the comment'
has "$(cat "$WORK/review.md")" 'continha um segredo'
echo '{"summary": "x", "coverage": {"reviewed": []}, "findings": [{"severity": "blocking"}]}' >"$WORK/review.json"
must_fail 'a review result of the wrong shape' 'not usable' review
: >"$WORK/review.json"
must_fail 'an empty review result' 'not usable' review
has "$(cat "$WORK/review.md")" 'não devolveu um resultado utilizável'

step 'The Second Brain: notes are found, kept well formed and asked for'
has "$(cat docs/brain/glossary.md)" "Updated: $(date +%F)"
has "$(python3 scripts/status.py)" 'Second Brain: 1 note in docs/brain'
has "$(python3 scripts/brain.py find maker)" 'docs/brain/glossary.md: Glossary.'
has "$(python3 scripts/brain.py find maker confirms)" 'docs/decisions.md:'
has "$(python3 scripts/brain.py find quasar)" 'Nothing is known about "quasar" yet'
printf '# Cache\n\n> The cache is per user, by decisão D-002.\n\nTags: cache\nUpdated: 2026-11-24\n' \
    >docs/brain/cache.md
must_fail 'a note missing from the index' 'the table of notes is out of date' python3 scripts/brain.py check
python3 scripts/brain.py index >/dev/null
python3 scripts/brain.py check
has "$(cat docs/brain/README.md)" '| [Cache](cache.md) | The cache is per user, by decisão D-002. | cache | 2026-11-24 |'
has "$(python3 scripts/brain.py find DECISAO cache)" 'docs/brain/cache.md: Cache.'   # case and accents ignored
sed -i '/^> /d' docs/brain/cache.md
must_fail 'a note without its summary' 'cache.md: no summary' python3 scripts/brain.py check
printf '# Cache\n\n> Per user (D-999).\n\nTags: cache\nUpdated: 2026-11-24\n' >docs/brain/cache.md
must_fail 'a note citing a decision that does not exist' 'cache.md:3: D-999 is cited' python3 scripts/check-docs.py
cp docs/brain/cache.md docs/brain/Cache_Notes.md
python3 scripts/brain.py index >/dev/null
must_fail 'a note not named in lower case with hyphens' 'name it in lower case with hyphens' python3 scripts/brain.py check
rm docs/brain/cache.md docs/brain/Cache_Notes.md && python3 scripts/brain.py index >/dev/null
mkdir -p docs/brain/old && printf '# Old\n\n> Old.\n\nUpdated: 2026-11-24\n' >docs/brain/old/old.md
must_fail 'a note in a subfolder, where nothing finds it' 'notes sit directly in docs/brain' python3 scripts/brain.py check
rm -r docs/brain/old
git add -A && git commit -qm 'Work so far' && git update-ref refs/remotes/origin/main HEAD
# A note that cites a file changed after it is named when a session starts.
printf '# Readme\n\n> The README says how to run it.\n\nTags: docs\nUpdated: 2000-01-01\n\nSee [the README](../../README.md) and `scripts/status.py`.\n' \
    >docs/brain/readme.md
has "$(python3 scripts/brain.py stale)" 'docs/brain/readme.md: cites README.md, changed '
has "$(python3 scripts/status.py)" '1 notes may be stale, since a file they cite changed after them: docs/brain/readme.md (README.md)'
sed -i "s/^Updated: 2000-01-01/Updated: $(date +%F)/" docs/brain/readme.md
has "$(python3 scripts/brain.py stale)" 'No note cites a file changed after it.'
rm docs/brain/readme.md
# The Stop hook asks once per set of changed files, and not when a note changed.
[ -z "$(echo '{}' | python3 scripts/brain.py nudge)" ] || fail 'the nudge spoke with nothing changed'
echo 'print(1)' >tool.py
has "$(echo '{}' | python3 scripts/brain.py nudge)" '"decision": "block"'
[ -z "$(echo '{}' | python3 scripts/brain.py nudge)" ] || fail 'the nudge asked twice for the same files'
echo 'print(2)' >tool2.py
[ -z "$(echo '{"stop_hook_active": true}' | python3 scripts/brain.py nudge)" ] || fail 'the nudge looped'
has "$(echo 'not json' | python3 scripts/brain.py nudge)" '"decision": "block"'
echo '- One more word.' >>docs/brain/glossary.md && echo 'print(3)' >tool3.py
[ -z "$(echo '{}' | python3 scripts/brain.py nudge)" ] || fail 'the nudge spoke although a note changed'
git checkout -q docs/brain/glossary.md && rm tool.py tool2.py tool3.py
python3 - <<'PYJ'
import json
hooks = json.load(open('.claude/settings.json'))['hooks']
assert 'check-records' not in json.dumps(hooks), 'a hook asks for records that git derives (gone in 2.0.0-alpha.2.4)'
assert 'SubagentStart' not in hooks and 'nudge' not in json.dumps(hooks), 'a reminder hook is back (measured off in 2.0)'
PYJ
echo 'ok'

step 'The code review: every file is accounted for, and a pull request waits for it'
git checkout -qb review-test
printf 'def f(x=[]):\n    x.append(1)\n    return x\n' >src_review.py
git add -A && git commit -qm 'A change to review'
gate() { printf '{"tool_name": "Bash", "tool_input": {"command": "%s"}}' "$1" | python3 scripts/review.py gate; }
cp docs/backlog/deferred.tsv "$WORK/deferred.tsv" && printf 'B-999\tnot a row\n' >>docs/backlog/deferred.tsv
scripts/check-all.sh >/dev/null 2>&1 && fail 'check-all.sh passed a change with a broken backlog'
has "$(python3 scripts/status.py)" 'failed on the change as it is'
has "$(python3 scripts/status.py)" 'at "Backlog register"'
cp "$WORK/deferred.tsv" docs/backlog/deferred.tsv
gate 'ls -la' || fail 'the gate blocked a command that opens no pull request'
gate 'gh pr ready 12 --undo' || fail 'the gate blocked turning a pull request back into a draft'
must_fail 'a pull request through another shell' 'no code review recorded' gate "bash -lc 'gh -R ana/acme pr create'"
hook=$(python3 -c 'import json; print(json.load(open(".claude/settings.json"))["hooks"]["PreToolUse"][0]["hooks"][0]["command"])')
mv scripts/review.py "$WORK/review.py.bak"                          # an old branch: the hook lets everything through
echo '{"tool_input": {"command": "gh pr create"}}' | CLAUDE_PROJECT_DIR=$PWD sh -c "$hook" \
    || fail 'the hook blocked a command although scripts/review.py is missing'
mv "$WORK/review.py.bak" scripts/review.py
echo '{"tool_input": {"command": "gh pr create"}}' | CLAUDE_PROJECT_DIR=$PWD sh -c "$hook" 2>/dev/null \
    && fail 'the hook of Claude Code let an unreviewed pull request through'
must_fail 'a pull request without a review' 'no code review recorded' gate 'gh pr create --fill'
# The same through the REST API, as cloud sessions open pull requests; a read of them goes through.
for call in 'gh api repos/ana/acme/pulls -f title=x -f head=b -f base=main' \
            'gh api --method=POST repos/ana/acme/pulls --input pr.json' \
            'gh -R ana/acme api -X POST repos/ana/acme/pulls/12/ccr/ready_for_review' \
            'cd /x && gh api repos/ana/acme/pulls -F title=x > out.json' \
            'gh api repos/ana/acme/pulls -ftitle=x -fhead=b -fbase=main' \
            'gh pr list --head b\ngh api repos/ana/acme/pulls -f title=x' \
            'echo opening # the pull request\ngh api repos/ana/acme/pulls -f title=x'; do   # \n: a line break in the JSON
    must_fail "a pull request through gh api ($call)" 'no code review recorded' gate "$call"
done
for call in 'gh api repos/ana/acme/pulls?state=open' 'gh api repos/ana/acme/pulls -X GET -f state=open' \
            'gh api repos/ana/acme/pulls/12/comments -f body=x' 'gh api -X PUT repos/ana/acme/pulls/12/merge' \
            'echo gh api repos/ana/acme/pulls -f title=x'; do
    gate "$call" || fail "the gate blocked a call that opens no pull request ($call)"
done
# Pi's extension and OpenCode's plugin give the state and refuse the same pull request.
if command -v node >/dev/null; then
    PROJECT=$PWD node --input-type=module >/dev/null <<'JS' || fail 'the extension of Pi or the plugin of OpenCode'
import { pathToFileURL } from 'node:url';
const dir = process.env.PROJECT, on = {}, ctx = { cwd: dir };
const load = (f) => import(pathToFileURL(`${dir}/${f}`).href);
(await load('.pi/extensions/project-kit.js')).default({ on: (e, f) => { on[e] = f; } });
const no = on.tool_call({ toolName: 'bash', input: { command: 'gh pr create --fill' } }, ctx);
if (!no?.block || !no.reason.includes('no code review recorded')) throw new Error(`pi let it through: ${JSON.stringify(no)}`);
if (on.tool_call({ toolName: 'bash', input: { command: 'ls' } }, ctx)) throw new Error('pi blocked ls');
on.session_start();
if (!on.before_agent_start({}, ctx)?.message?.content) throw new Error('pi gave no state');
if (on.before_agent_start({}, ctx)) throw new Error('pi gave the state twice');
const plugin = (await load('.opencode/plugins/project-kit.js')).default;
// OpenCode 2: setup() registers a hook on the context of each call and one before each tool.
const hooks = {};
const hook = (domain) => async (name, f) => { hooks[`${domain}.${name}`] = f; };
await plugin.setup({ location: { directory: dir }, session: { hook: hook('session') }, tool: { hook: hook('tool') } });
hooks['tool.execute.before']({ tool: 'shell', input: { command: 'ls' } });
let refused = '';
try { hooks['tool.execute.before']({ tool: 'shell', input: { command: 'gh pr create' } }); } catch (e) { refused = e.message; }
if (!refused.includes('no code review recorded')) throw new Error('opencode 2 let it through');
const context = { sessionID: 's', system: [] };
hooks['session.context'](context);
if (!context.system[0]?.text?.trim()) throw new Error('opencode 2 gave no state');
// OpenCode 1: server() returns its hooks.
const oc = await plugin.server({ worktree: dir, directory: dir });
await oc['tool.execute.before']({ tool: 'bash' }, { args: { command: 'ls' } });
refused = '';
try { await oc['tool.execute.before']({ tool: 'bash' }, { args: { command: 'gh pr create' } }); } catch (e) { refused = e.message; }
if (!refused.includes('no code review recorded')) throw new Error('opencode 1 let it through');
const out = { system: [] };
await oc['experimental.chat.system.transform']({ sessionID: 's' }, out);
if (!out.system.join('').trim()) throw new Error('opencode 1 gave no state');
JS
fi
printf '{"toolName": "bash", "toolArgs": "{\\"command\\": \\"gh pr ready 3\\"}"}' \
    | python3 scripts/review.py gate --format copilot >"$WORK/gate.json" 2>/dev/null && fail 'the Copilot gate let it through'
has "$(cat "$WORK/gate.json")" '"permissionDecision": "deny"'
# Antigravity stops the tool when its hook fails or prints no JSON: the hook prints its decision, and only deny refuses.
ag_gate() {
    python3 -c "import json; print(json.load(open('.agents/hooks.json'))['project-kit']['PreToolUse'][0]['hooks'][0]['command'])" \
        >"$WORK/ag.sh"
    printf '{"toolCall": {"name": "run_command", "args": {"CommandLine": "%s"}}}' "$1" | bash "$WORK/ag.sh"
}
has "$(ag_gate 'gh pr create --fill')" '"decision": "deny"'
has "$(ag_gate 'ls')" '"decision": "allow"'
mv scripts/review.py "$WORK/review.py"
has "$(ag_gate 'gh pr create --fill')" '"decision": "allow"'       # an old branch without the gate
mv "$WORK/review.py" scripts/review.py
echo dirty >>src_review.py
must_fail 'a review of uncommitted work' 'commit the work first' python3 scripts/review.py prepare
git checkout -q src_review.py
has "$(python3 scripts/review.py prepare)" 'src_review.py'
has "$(cat .review/rules.md)" 'docs/review.md'                    # the project's rule.json reaches every file
# The cross review: off by default, skipped where no other CLI is, and read-only with the maker's sign-in.
has "$(python3 scripts/review.py cross)" 'the cross review is off'
sed -i 's/^cross_review = false/cross_review = true/' docs/review.toml
code=0; PATH=/usr/bin:/bin python3 scripts/review.py cross 2>"$WORK/cross.err" || code=$?
[ "$code" = 3 ] && has "$(cat "$WORK/cross.err")" 'is not installed here' || fail 'the cross review without another CLI'
mkdir -p "$WORK/cross/bin"
cat >"$WORK/cross/bin/codex" <<'SH'
#!/bin/sh
# A fake codex: signed in as FAKE_CODEX_LOGIN says; exec read-only, an answer of the schema, no API key in sight.
if [ "$1 $2" = 'login status' ]; then echo "${FAKE_CODEX_LOGIN:-Logged in using ChatGPT}"; exit 0; fi
case " $* " in *' exec --sandbox read-only '*' model_provider="openai" '*) ;; *) echo "fake codex: unexpected: $*" >&2; exit 1 ;; esac
[ -z "${OPENAI_API_KEY:-}${CODEX_API_KEY:-}" ] || { echo 'fake codex: an API key reached the reviewer' >&2; exit 1; }
cat >/dev/null
while [ $# -gt 0 ]; do [ "$1" = --output-last-message ] && out=$2; shift; done
cat >"$out" <<'JSON'
{"summary": "Adds f.", "coverage": {"reviewed": ["src_review.py"], "skipped": []}, "behavior_changes": [],
 "findings": [{"severity": "high", "category": "bug", "path": "src_review.py", "start_line": 1, "end_line": null,
               "content": "The default list is shared between calls.", "suggestion": null}]}
JSON
SH
cat >"$WORK/cross/bin/claude" <<'SH'
#!/bin/sh
[ -z "${ANTHROPIC_API_KEY:-}${ANTHROPIC_BASE_URL:-}${ANTHROPIC_AUTH_TOKEN:-}" ] \
    || { echo 'fake claude: an API key or another provider reached the reviewer' >&2; exit 1; }
if [ "$1 $2" = 'auth status' ]; then echo '{"loggedIn": true, "authMethod": "claude.ai"}'; exit 0; fi
case " $* " in *' --allowedTools Read(./**),Grep,Glob '*) ;; *) echo "fake claude: not read-only: $*" >&2; exit 1 ;; esac
cat >/dev/null
echo '{"is_error": false, "structured_output": {"summary": "Fine.", "coverage": {"reviewed": ["src_review.py"], "skipped": []}, "findings": [], "behavior_changes": []}}'
SH
chmod +x "$WORK/cross/bin/codex" "$WORK/cross/bin/claude"
out=$(PATH="$WORK/cross/bin:$PATH" OPENAI_API_KEY=sk-test python3 scripts/review.py cross --by codex) \
    || fail 'the cross review by codex'
has "$out" 'codex found 1 findings'
has "$out" 'src_review.py:1'
has "$(PATH="$WORK/cross/bin:$PATH" ANTHROPIC_API_KEY=sk-test env -u CLAUDECODE -u CLAUDE_CODE_SESSION_ID CODEX_THREAD_ID=t \
    python3 scripts/review.py cross)" 'claude found 0 findings'              # under Codex, Claude reviews
# Claude Code on another provider's models (a local one here): Claude's own models, on the plan, review.
has "$(PATH="$WORK/cross/bin:$PATH" CLAUDECODE=1 ANTHROPIC_BASE_URL=http://localhost:11434 ANTHROPIC_AUTH_TOKEN=ollama \
    python3 scripts/review.py cross)" 'claude found 0 findings'
code=0; PATH="$WORK/cross/bin:$PATH" FAKE_CODEX_LOGIN='Logged in using an API key' \
    python3 scripts/review.py cross --by codex 2>"$WORK/cross.err" || code=$?
[ "$code" = 3 ] && has "$(cat "$WORK/cross.err")" 'not signed in with ChatGPT' || fail 'a codex that would bill an API key'
PATH="$WORK/cross/bin:$PATH" python3 scripts/review.py cross --by codex >/dev/null   # the last one, for the record below
git checkout -q docs/review.toml
echo '{"summary": "x", "coverage": {"reviewed": []}, "findings": []}' >.review/result.json
must_fail 'a review that leaves a file out' 'not every file of the plan' python3 scripts/review.py record .review/result.json
cat >.review/result.json <<'JSON'
{"summary": "Adds f.", "coverage": {"reviewed": ["src_review.py"]}, "behavior_changes": [],
 "findings": [{"path": "src_review.py", "start_line": 1, "severity": "high", "category": "bug",
               "content": "A mutable default is shared between calls.", "outcome": "open"}]}
JSON
has "$(python3 scripts/review.py record .review/result.json)" '1 critical or high still open'
has "$(tail -n 1 docs/dashboard/reviews.tsv)" '+codex'                     # the record names the cross review
must_fail 'a high finding left open' 'left findings open' gate 'gh pr create'
sed -i 's/"open"}/"fixed"}/' .review/result.json
python3 scripts/review.py record .review/result.json >/dev/null
git add -A && git commit -qm 'Record the review'                   # the record itself does not make it stale
must_fail 'a pull request whose checks have not passed' 'check-all.sh has not passed' gate 'gh pr create'
python3 scripts/review.py checked pass
gate 'git push && gh pr create --fill' || fail 'the gate blocked a reviewed change'
# The fingerprint is the same whatever git makes of renames: the CI's git finds the review a session recorded.
git mv src_review.py src_moved.py && echo 'z = 2' >>src_moved.py && git commit -qam 'A file moved'
fp() { GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=diff.renames GIT_CONFIG_VALUE_0="$1" \
    python3 -c 'import sys; sys.path.insert(0, "scripts"); import review; print(review.fingerprint("main"))'; }
[ "$(fp false)" = "$(fp copies)" ] && [ "$(fp copies)" = "$(fp true)" ] \
    || fail 'the fingerprint of the change depends on how git detects renames'
git reset -q --hard HEAD~1
# A run of check-all.sh that left out a step is partial: enough for a change of no code, not for code.
python3 scripts/review.py checked partial --step 'the tests (NO_TESTS=1)'
must_fail 'a change of code whose checks left out a step' 'left out steps on a change of code' gate 'gh pr create'
has "$(python3 scripts/status.py)" 'but left out: the tests (NO_TESTS=1)'
python3 scripts/review.py checked pass
echo 'y = 1' >>src_review.py && git commit -qam 'A fix after the review'
must_fail 'a change made after its review' 'no code review recorded' gate 'gh pr create'
has "$(python3 scripts/status.py)" 'was on an earlier state of the change'
has "$(python3 scripts/review.py check 2>&1)" 'warning'
# Proportional: with the automatic review on the pull requests, a small change of code needs none here.
has "$(python3 scripts/review.py classify)" 'needs a local review'
has "$(python3 scripts/review.py classify)" 'the pull requests have no automatic review'
sed -i 's/^ci_review = false/ci_review = true/' docs/review.toml && git commit -qam 'The automatic review is on'   # docs: the fingerprint stays
has "$(python3 scripts/review.py classify)" 'no local review needed (4 lines of code'
must_fail 'a pull request whose checks have not passed, with no review needed' 'check-all.sh has not passed' gate 'gh pr create'
python3 scripts/review.py checked pass
gate 'gh pr create' || fail 'the gate asked a local review of a small change that the pull request review covers'
python3 scripts/review.py classify --head HEAD --require >/dev/null || fail 'the CI asked a review the change does not need'
must_fail 'the CI, with no automatic review' 'no local review of this change' \
    python3 scripts/review.py classify --head HEAD --ci-review no --require
for f in scripts/new-step.sh requirements.txt db/migrations/0002_add.py big.py; do
    mkdir -p "$(dirname "$f")"; if [ "$f" = big.py ]; then seq 1 201 | sed 's/^/x = /' >"$f"; else echo 'x = 1' >"$f"; fi
    git add "$f" && git commit -qm "A change to $f"
    python3 scripts/review.py checked pass
    case $f in scripts/*) why='is a sensitive path (scripts/**)' ;; requirements.txt) why='changes the dependencies' ;;
               db/*) why='is a migration' ;; *) why='more than 200 (local_review_lines)' ;; esac
    must_fail "a pull request of $f with no local review" "$why" gate 'gh pr create'
    must_fail "the CI, for $f with no local review" 'no local review of this change' \
        python3 scripts/review.py classify --head HEAD --require
    git reset -q --hard HEAD~1
done
# A change of no code may leave out a step: check-all.sh records the run as partial, and that is enough.
git checkout -qb no-code main && echo 'More words for visitors.' >>README.md && git commit -qam 'Words for visitors'
cp scripts/project-checks.sh "$WORK/project-checks.sh"
printf "skip 'the tests (a change of words)'\n" >>scripts/project-checks.sh
scripts/check-all.sh >"$WORK/partial.log" 2>&1 || { tail -n 20 "$WORK/partial.log"; fail 'check-all.sh with a step left out'; }
has "$(cat .review/checks.json)" '"result": "partial"'
cp "$WORK/project-checks.sh" scripts/project-checks.sh
python3 scripts/review.py checked partial --step 'the tests (a change of words)'
gate 'gh pr create' || fail 'the gate refused a change of no code whose checks left out the tests'
git checkout -q review-test && git branch -qD no-code
# A change cannot vouch for its own files by rewriting the list of the kit's files alone.
echo '# a change of the project' >>scripts/status.py && python3 scripts/update-kit.py --manifest
git commit -qam 'A list rewritten by hand' && python3 scripts/review.py checked pass
must_fail 'a file of the kit vouched for by its own change' 'is a sensitive path (scripts/**)' \
    python3 scripts/review.py gate --pr
git reset -q --hard HEAD~1
# A file of the kit as its update copied it needs no review here, when the automatic review reads it;
# one the project changed does.
echo '# a change of the kit' >>scripts/status.py && sed -i 's/^| Kit version | .* |$/| Kit version | 9.9.9 |/' docs/kit.md
python3 scripts/update-kit.py --manifest
git commit -qam 'The kit, updated' && python3 scripts/review.py checked pass
has "$(python3 scripts/review.py classify)" "files are the kit's, as its update copied them"
has "$(python3 scripts/review.py gate --pr)" 'lets a pull request through'     # by hand, as in a session without hooks
has "$(python3 scripts/review.py classify --ci-review no)" 'is a sensitive path (scripts/**)'
echo '# the project changed it' >>scripts/status.py && git commit -qam 'A change of the project to a file of the kit'
python3 scripts/review.py checked pass
must_fail 'a file of the kit the project changed, with no local review' 'is a sensitive path (scripts/**)' \
    python3 scripts/review.py gate --pr
git reset -q --hard HEAD~2
python3 scripts/dashboard.py --no-prs --out "$WORK/site/review.html" >/dev/null
python3 - "$WORK/site/review.html" <<'PYR'
import re, sys
page = open(sys.argv[1], encoding='utf-8').read()
section = re.search(r'<h2 class="h2">(Code review|Revisão de código).*?</section>', page, re.S)
assert section, 'the dashboard has no code review section'
assert '1 / 1' in section[0] and '0·1·0·0' in section[0], 'the review recorded is not in the section'
# The outside project is named only in the footer.
assert 'open-code-review' not in page.replace(re.search(r'<p class="foot">[^\n]*alibaba[^\n]*</p>', page)[0], ''), \
    'open-code-review is named outside the footer'
PYR
git checkout -q main && git branch -qD review-test && rm -rf .review

step 'Where the guarantees of main live, one situation at a time (docs/kit.md, "Guarantees")'
# A gh that answers what GitHub would for ana/acme: rules that require checks when FAKE_RULES is set.
mkdir -p "$WORK/guard-gh"
cat >"$WORK/guard-gh/gh" <<'SH'
#!/bin/sh
case "$2" in
    */rules/branches/main) if [ -n "${FAKE_RULES:-}" ]; then echo '[{"type": "required_status_checks"}]'
                           else echo 'gh: Upgrade to GitHub Pro or make this repository public (HTTP 403)' >&2; exit 1; fi ;;
    */branches/main/protection/required_status_checks) echo 'gh: Branch not protected (HTTP 404)' >&2; exit 1 ;;
    *) exit 1 ;;
esac
SH
chmod +x "$WORK/guard-gh/gh"
guard_status() { rm -f .review/guard.json; PATH="$WORK/guard-gh:$PATH" python3 scripts/status.py; }
printf 'B-999\tnot a row\n' >>docs/backlog/deferred.tsv          # a check that is red
# GitHub requires the checks: the pull request shows them red, and the report says nothing of it.
out=$(FAKE_RULES=1 guard_status)
! grep -q '^Guard:' <<<"$out" || fail 'the report warned although GitHub requires the checks'
[ "$(python3 scripts/review.py guard)" = github-rules ] || fail 'the guard of GitHub with rules'
# GitHub Free, private: nothing stops the merge; the report opens with what is red and says so.
out=$(guard_status)
[[ "$(head -n 1 <<<"$out")" == 'RED: Backlog register fails now'* ]] || fail "the report does not open with the red check: $out"
has "$out" 'GitHub does not stop a merge into main here'
.git/hooks/pre-push origin https://github.com/ana/acme.git </dev/null >/dev/null 2>&1 \
    || fail 'the pre-push hook refused a push that GitHub checks'
# Git with no remote on GitHub: the pre-push hook runs the checks and refuses the push.
git remote remove origin
has "$(python3 scripts/status.py)" 'no remote on GitHub, so no server runs the checks'
must_fail 'a push with a red check and no server' 'push refused' .git/hooks/pre-push backup /srv/acme.git
mv scripts/review.py "$WORK/review.py.bak"          # an error of the hook itself lets the push through
.git/hooks/pre-push backup /srv/acme.git </dev/null >/dev/null 2>&1 || fail 'an error of the hook refused a push'
mv "$WORK/review.py.bak" scripts/review.py
mv scripts/check-all.sh "$WORK/check-all.sh.bak"
has "$(.git/hooks/pre-push backup /srv/acme.git </dev/null 2>&1)" 'the checks could not run before the push' \
    || fail 'a missing check-all.sh refused a push'
mv "$WORK/check-all.sh.bak" scripts/check-all.sh
# No git: only the report, which opens with what is red.
cp -R . "$WORK/no-git" && rm -rf "$WORK/no-git/.git"
out=$(cd "$WORK/no-git" && python3 scripts/status.py)
[[ "$(head -n 1 <<<"$out")" == 'RED: Backlog register'* ]] && has "$out" 'no git here' || fail "the report without git: $out"
rm -rf "$WORK/no-git" .review/guard.json
git remote add origin https://github.com/ana/acme.git
git checkout -q docs/backlog/deferred.tsv
! grep -q '^RED:' <<<"$(python3 scripts/status.py)" || fail 'a red check is left'
echo 'ok'

step 'A source that disagrees is reported, and the session still starts'
sed -i 's/^P2\tnot-started/P9\tnot-started/' docs/dashboard/phases.tsv
has "$(python3 scripts/status.py)" 'STATE: THE SOURCES DISAGREE'
git checkout -q docs/dashboard/phases.tsv
# An estimate in words leaves its phase out of the forecast, which would fall to today.
sed -i 's/^| \*\*P2\*\* \(.*\) | [0-9]* |$/| **P2** \1 | to be seen |/' docs/roadmap.md
must_fail 'a phase to do with no number of days' 'P2 ("to be seen") is not a number of days' python3 scripts/dashboard.py --check
sed -i 's/| to be seen |$/| 2,5 |/' docs/roadmap.md
python3 scripts/dashboard.py --check >/dev/null || fail 'an estimate of two and a half days'
git checkout -q docs/roadmap.md
# A phase set aside is paused: it keeps its estimate, and the state says so.
sed -i 's/^P2\tnot-started/P2\tpaused/' docs/dashboard/phases.tsv
python3 scripts/dashboard.py --check >/dev/null || fail 'a paused phase'
has "$(python3 scripts/status.py)" 'Paused: P2'
git checkout -q docs/dashboard/phases.tsv

step 'Another choice of agents, with copies instead of links'
cp -R "$KIT/project-template" "$WORK/solo"
(cd "$WORK/solo" && ./init-project.sh --name Solo --tools claude,codex --copy </dev/null >/dev/null \
    && [ -d .agents/skills ] && [ ! -L .agents/skills ] && [ ! -e .pi ] && [ ! -e .cursor ] && [ ! -e .opencode ] \
    && python3 scripts/check-docs.py >/dev/null) || fail 'init-project.sh --tools claude,codex --copy'
# Antigravity and Cursor read the skills in .agents/skills too; --tools gemini, of Gemini CLI, now means Antigravity.
cp -R "$KIT/project-template" "$WORK/gem"
(cd "$WORK/gem" && ./init-project.sh --name Gem --tools gemini </dev/null >/dev/null \
    && [ -f .agents/skills/build-prototype/SKILL.md ] && [ -f .agents/hooks.json ] && [ ! -e .gemini ] \
    && [ ! -e .codex ] && [ ! -e CLAUDE.md ] && grep -q 'tools = "antigravity"' docs/kit.toml) \
    || fail 'init-project.sh --tools gemini gives the files of Antigravity'
echo 'ok'

step 'A project of the kit 1.x goes to 2.0 by a script'
old=$(awk -F'\t' '$1 == "1.28.3" {print $2}' "$KIT/tools/kit-versions.tsv")
git -C "$KIT" cat-file -e "$old^{commit}" 2>/dev/null || git -C "$KIT" fetch -q --depth 1 origin "$old"
mkdir -p "$WORK/one" && git -C "$KIT" archive "$old" project-template | tar -x -C "$WORK/one"
(
    cd "$WORK/one/project-template"
    git init -q && git config user.email kit@example.com && git config user.name Kit
    ./init-project.sh --name Acme --summary 'a tool, that counts lines' --owner Ana --repo ana/acme \
        --repo-lang English --owner-lang 'Brazilian Portuguese' --dashboard-lang pt-BR \
        --timezone America/Sao_Paulo --license MIT </dev/null >/dev/null 2>&1 || fail 'the template 1.28.3'
    # A started project, with a rule of its own in the middle of the kit's.
    python3 -c "import re, pathlib; p = pathlib.Path('AGENTS.md'); t = p.read_text(); \
t = re.sub(r'<!-- kit:not-started begin -->.*?<!-- kit:not-started end -->\n*', '', t, flags=re.S); \
p.write_text(t.replace('## Language', '## Our rules\n\nRun make lint before a commit.\n\n## Language'))"
    # A line added inside a rule of the kit, and a heading of the kit's markers left as it was.
    python3 -c "import pathlib; p = pathlib.Path('AGENTS.md'); \
p.write_text(p.read_text().replace('header or is covered by \`REUSE.toml\`.\n', \
'header or is covered by \`REUSE.toml\`.\n    The CSV files keep their bytes.\n', 1))"
    # A page of the project named in the index of the docs, a page of the kit.
    mkdir -p docs/research && printf '# Research\n\nWhat was found before building.\n' >docs/research/README.md
    python3 -c "import pathlib; p = pathlib.Path('docs/README.md'); t = p.read_text(); \
i = t.index('| [backlog]'); p.write_text(t[:i] + '| [research](research/README.md) | What was found before building |\n' + t[i:])"
    # The maker chose the level lite of ponytail.
    sed -i 's/(ponytail, level \*\*full\*\*)/(ponytail, level **lite**)/' AGENTS.md
    # The maker's name in the SPDX headers, in place of the contributors.
    # REUSE.toml keeps the contributors, with the year of the headers: the kit changed the lines next to
    # them, and the merge would mark a conflict there (the update's own test has one).
    grep -rl --exclude-dir=.git --exclude=REUSE.toml 'Acme contributors' . | xargs sed -i 's/[0-9]* Acme contributors/2025 Ana Lima/'
    sed -i 's/[0-9]* Acme contributors/2025 Acme contributors/' REUSE.toml
    # A decision written in the form the template 1.x prescribed.
    printf '\n### Rust (2026-01-02)\n\n**Decision.** Rust.\n\n**Why.** Speed.\n' >>docs/project-log.md
    # A timeline translated and written oldest first, and days of the dashboard git cannot rebuild.
    python3 -c "import pathlib; p = pathlib.Path('docs/project-log.md'); \
p.write_text(p.read_text().replace('](#timeline)', '](#linha-do-tempo)').replace('## Timeline\n\n### YYYY-MM-DD: planning\n', \
'## Linha do tempo\n\n### 2026-01-01: planning\n\n- Planned.\n\n### 2026-02-01: release\n', 1))"
    printf '2026-01-15\t7\t1\t0\t0\t1\t5\t0\t2026-03-01\n' >>docs/dashboard/history.tsv
    git add -A && git commit -qm 'The project of 1.x'
    # install.sh update passes on the values it is given, and a cloud session keeps its own branch.
    cp -R . "$WORK/one-cloud"
    (
        cd "$WORK/one-cloud" && git switch -q -c claude/session
        CLAUDE_CODE_REMOTE=true AGENT_KIT_NO_PULL=1 "$KIT/install.sh" update . --summary 'a summary given here' \
            --profile frontier </dev/null >"$WORK/update-1x.log" 2>&1 || { tail -n 30 "$WORK/update-1x.log"; fail 'install.sh update of 1.x'; }
        [ "$(git branch --show-current)" = claude/session ] || fail 'install.sh update left the branch of the session'
        has "$(cat docs/kit.toml)" 'summary = "a summary given here"'
        has "$(cat docs/kit.toml)" 'profile = "frontier"'
    ) || exit 1
    rm -rf "$WORK/one-cloud"
    echo dirty >>README.md
    must_fail 'a migration over uncommitted work' 'uncommitted changes' python3 "$KIT/tools/migrate-1x.py" .
    git checkout -q README.md
    python3 "$KIT/tools/migrate-1x.py" . >"$WORK/migrate.log" 2>&1 || { tail -n 30 "$WORK/migrate.log"; fail 'the migration'; }
    has "$(cat docs/kit.toml)" 'maker = "Ana"'
    has "$(cat docs/kit.toml)" 'summary = "a tool, that counts lines"'
    block=$(sed -n '/<!-- project begin/,/<!-- project end/p' AGENTS.md)
    has "$block" 'Run make lint before a commit.'
    # The rule goes whole with the line added inside it, and no marker of the kit goes along.
    has "$block" '15. Third-party material. Do not copy'
    has "$block" 'The CSV files keep their bytes.'
    [[ "$block" != *'ponytail end'* ]] || fail 'a marker of the kit went to the project block'
    # The row the project added to a page of the kit stays, and the kit's new text comes in.
    has "$(cat docs/README.md)" '| [research](research/README.md) | What was found before building |'
    has "$(cat docs/README.md)" '[guided.md](guided.md)'
    [[ "$(cat docs/inventory/README.md)" != *main.tsv* ]] || fail 'the inventory names one track as the only one'
    # The level of ponytail stays as a rule of the project, not as the kit's paragraph rewritten.
    has "$block" 'The ponytail level of this project is **lite**'
    [[ "$block" != *'lazy senior developer'* ]] || fail 'the paragraph of ponytail went to the project block'
    has "$(cat "$WORK/migrate.log")" 'rewrite a rule of the kit'
    has "$(cat "$WORK/migrate.log")" 'run oldest first'          # the order is the maker's call
    has "$(cat docs/kit.toml)" 'year = "2025"'          # from the SPDX headers
    # The files of the kit that the project fitted keep what it fitted, and take the kit's change.
    has "$(cat REUSE.toml)" '.claude/skills/interview-maker/**'
    has "$(head -n 3 scripts/kit.py)" '2025 Ana Lima'
    has "$(cat docs/project-log.md)" $'\nDecision. Rust.'
    has "$(cat docs/project-log.md)" $'\nWhy. Speed.'
    has "$(cat docs/kit.md)" "| Kit version | $(sed -nE 's/^\| Kit version \| ([^ ]+) \|$/\1/p' "$KIT/project-template/docs/kit.md") |"
    has "$(cat HISTORY.md)" "<!-- records: begin, after $(git rev-parse --short HEAD) -->"
    # One section of changes since the last release: the one records.py writes, the lines by hand below it.
    [[ "$(cat HISTORY.md)" != *'(unreleased)'* ]] || fail 'HISTORY.md kept a second section of unreleased changes'
    has "$(cat HISTORY.md)" 'Each line is the title of a pull request'           # the opening text of 2.0
    # The markers close the timeline that runs oldest first, under its translated heading.
    python3 - <<'PYT' || fail 'the records markers are not at the end of the timeline'
import re
text = open('docs/project-log.md', encoding='utf-8').read()
section = re.search(r'^## Linha do tempo\n(.*?)^## ', text, re.M | re.S).group(1)
assert section.index('### 2026-02-01') < section.index('<!-- records: begin'), section
PYT
    # A record of the dashboard that holds days stays for the maker to decide; an empty one goes.
    [ -f docs/dashboard/history.tsv ] && [ ! -e docs/dashboard/changes.tsv ] || fail 'the records of the dashboard'
    has "$(cat "$WORK/migrate.log")" 'Kept, since they hold days of the dashboard'
    [ ! -e scripts/check-records.py ] && [ ! -e .gemini ] \
        && [ ! -e .claude/skills/humanizer ] && [ -f .agents/hooks.json ] && [ -f docs/inventory/legacy.txt ] \
        || fail 'the migration left a file of 1.x, or missed one of 2.0'
    python3 "$KIT/tools/migrate-1x.py" . --check >/dev/null || fail 'the check of a migrated project'
    cp scripts/project-checks.sh "$WORK/project-checks-1x.sh"
    printf '<<<<<<< project\nx\n=======\ny\n>>>>>>> new kit\n' >>scripts/project-checks.sh
    must_fail 'a migration with a conflict left' 'holds a conflict of the update' python3 "$KIT/tools/migrate-1x.py" . --check
    cp "$WORK/project-checks-1x.sh" scripts/project-checks.sh
    must_fail 'a second migration' 'not a project of the kit 1.x' python3 "$KIT/tools/migrate-1x.py" .
)
rm -rf "$WORK/one"

step 'The user-level files install, and a second run changes nothing but the rules'
export HOME="$WORK/home"
mkdir -p "$HOME/.claude" && echo 'My own notes.' >"$HOME/.claude/CLAUDE.md"
"$KIT/user-level/install-user.sh" --maker Ana --maker-lang 'Brazilian Portuguese' --dashboard-lang pt-BR \
    --timezone America/Sao_Paulo --license MIT --github ana </dev/null >/dev/null
"$KIT/user-level/install-user.sh" </dev/null >"$WORK/second.log"
for file in "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md" "$HOME/.pi/agent/AGENTS.md"; do
    [ "$(grep -c 'working rules, begin' "$file")" = 1 ] || fail "the rules are not exactly once in $file"
    [ "$(grep -c 'owner defaults, begin' "$file")" = 1 ] || fail "the defaults are not exactly once in $file"
    has "$(cat "$file")" 'Time zone: America/Sao_Paulo'
done
has "$(cat "$HOME/.claude/CLAUDE.md")" 'My own notes.'
has "$(cat "$WORK/second.log")" 'kept yours'
[ -f "$HOME/.claude/skills/close-task-set/SKILL.md" ] || fail 'the skills were not copied'
[ ! -e "$HOME/.config/opencode" ] || fail 'the files of OpenCode, which is not here'
# OpenCode reads Claude's files while it has none of its own; alone, it gets its own.
has "$("$KIT/user-level/install-user.sh" --tools claude,opencode </dev/null)" 'opencode -> reads'
"$KIT/user-level/install-user.sh" --tools opencode </dev/null >/dev/null
has "$(cat "$HOME/.config/opencode/AGENTS.md")" 'owner defaults, begin'
[ -f "$HOME/.config/opencode/skills/close-task-set/SKILL.md" ] || fail 'the skills of OpenCode'
echo 'ok'

step 'The installer makes a new project, puts it on GitHub and turns the review on'
# A stand-in for the GitHub CLI: it records what it was asked, keeps the
# secrets and the ruleset in files, and creates repositories as local bare
# ones, which git reaches through the url.insteadOf below.
export FAKE_GH="$WORK/fake-gh"
mkdir -p "$FAKE_GH/bin" "$FAKE_GH/remote"
cat >"$FAKE_GH/bin/gh" <<'SH'
#!/usr/bin/env bash
echo "gh $*" >>"$FAKE_GH/calls.log"
case "$1 $2" in
    'auth status') echo "  - Token scopes: 'repo', 'workflow'" ;;
    'auth git-credential') ;;
    'api user') echo ana ;;
    'config get') echo https ;;
    'repo view') [ "$3" = --json ] && { echo ana/demo; exit; }; [ -d "$FAKE_GH/remote/$3.git" ] ;;
    'repo create') git init -q --bare "$FAKE_GH/remote/$3.git" ;;
    'secret list') cat "$FAKE_GH/secrets" 2>/dev/null || true ;;
    'secret set') cat >"$FAKE_GH/token"; printf '%s\t2026-11-24\n' "$3" >>"$FAKE_GH/secrets" ;;
    'api repos/'*/rulesets/[0-9]*) cat "$FAKE_GH/rulesets/${2##*/}.json" ;;
    'api repos/'*/rulesets\?*)          # the id of the ruleset the --jq names
        python3 -c 'import json, pathlib, re, sys
name = re.search(r"\.name == \"([^\"]+)\"", sys.argv[2]).group(1)
for f in sorted(pathlib.Path(sys.argv[1]).glob("*.json")):
    if json.loads(f.read_text())["name"] == name: print(f.stem)' "$FAKE_GH/rulesets" "$4" 2>/dev/null || true ;;
    'api repos/'*) ;;
    'api -X')
        if [ "$3" = PATCH ]; then echo "$*" >"$FAKE_GH/repo-settings"; exit; fi
        if [ -n "${FAKE_GH_FREE:-}" ]; then
            echo 'gh: Upgrade to GitHub Pro or make this repository public to enable this feature. (HTTP 403)' >&2; exit 1
        fi
        mkdir -p "$FAKE_GH/rulesets"
        if [ "$3" = PUT ]; then id=${4##*/}; else id=$(( $(ls "$FAKE_GH/rulesets" | wc -l) + 7 )); fi
        cat >"$FAKE_GH/rulesets/$id.json"; echo "$3 $4" >>"$FAKE_GH/ruleset.log"
        # The two rulesets by their role: ruleset.json requires the checks, review-ruleset.json the rest.
        case "$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))["name"])' "$FAKE_GH/rulesets/$id.json")" in
            'agent-kit: main checks') cp "$FAKE_GH/rulesets/$id.json" "$FAKE_GH/ruleset.json" ;;
            *) cp "$FAKE_GH/rulesets/$id.json" "$FAKE_GH/review-ruleset.json" ;;
        esac ;;
    *) echo "fake gh: unexpected: $*" >&2; exit 1 ;;
esac
SH
chmod +x "$FAKE_GH/bin/gh"
export PATH="$FAKE_GH/bin:$PATH"
git config --global url."$FAKE_GH/remote/".insteadOf https://github.com/
git config --global init.defaultBranch main
cd "$WORK"
CLAUDE_CODE_OAUTH_TOKEN=sk-ant-oat01-test-token "$KIT/install.sh" new demo --no-user --summary 'a demo' \
    --model claude-opus-5-5 </dev/null >"$WORK/new.log" 2>&1 || { cat "$WORK/new.log"; fail 'install.sh new'; }
has "$(cat "$WORK/new.log")" 'Profile: frontier, for claude-opus-5-5 (docs/profiles.tsv)'
has "$(cat demo/docs/kit.toml)" 'profile = "frontier"'
[ "$(git -C "$FAKE_GH/remote/ana/demo.git" log --format=%s main)" = "Start from the agent project kit $(sed -nE 's/^\| Kit version \| ([^ ]+) \|$/\1/p' "$KIT/project-template/docs/kit.md")" ] \
    || fail 'the first commit did not reach the new repository'
[ ! -e demo/init-project.sh ] && has "$(cat demo/docs/dashboard/config.toml)" 'repo = "ana/demo"' || fail 'the project was not filled'
has "$(cat demo/.github/CODEOWNERS)" '/.github/ @ana'
has "$(cat demo/AGENTS.md)" "Ana is the"   # the maker, from the defaults of the user
[ "$(cat "$FAKE_GH/token")" = sk-ant-oat01-test-token ] || fail 'the token was not saved as the secret'
! grep -q 'sk-ant' "$FAKE_GH/calls.log" || fail 'the token was passed on a command line'
python3 - "$FAKE_GH/ruleset.json" "$FAKE_GH/review-ruleset.json" <<'PY'
import json, sys
c, r = (json.load(open(f)) for f in sys.argv[1:3])
rules = {x['type']: x.get('parameters') for x in c['rules']}
checks = [x['context'] for x in rules['required_status_checks']['required_status_checks']]
assert checks == ['Review', 'Backlog, dashboard, pages, records and licences',
                  'Format, lint, tests and documentation'], checks   # project.yml's job too
assert c['bypass_actors'] == [], 'nobody bypasses the checks, an agent with the token of an admin included'
assert 'deletion' in rules and 'non_fast_forward' in rules
review = {x['type']: x.get('parameters') for x in r['rules']}
assert 'required_status_checks' not in review, 'a check in the ruleset an admin bypasses'
assert review['pull_request']['require_code_owner_review'] is True
assert review['pull_request']['required_approving_review_count'] == 0, 'a personal account cannot approve its own'
assert r['bypass_actors'] == [{'actor_id': 5, 'actor_type': 'RepositoryRole', 'bypass_mode': 'pull_request'}]
assert r['conditions']['ref_name']['include'] == c['conditions']['ref_name']['include'] == ['~DEFAULT_BRANCH']
PY
has "$(cat "$FAKE_GH/ruleset.log")" 'POST repos/ana/demo/rulesets'
has "$(cat "$FAKE_GH/repo-settings")" 'squash_merge_commit_message=PR_BODY'   # the history is built from it
# Run again: the secret is kept, the ruleset updated in place.
"$KIT/install.sh" new demo --no-user </dev/null >"$WORK/again.log" 2>&1 || { cat "$WORK/again.log"; fail 'install.sh new, again'; }
has "$(cat "$WORK/again.log")" 'already set, kept'
has "$(cat demo/docs/review.toml)" 'ci_review = true'                 # the pull requests have the automatic review
has "$(tail -n 2 "$FAKE_GH/ruleset.log")" 'PUT repos/ana/demo/rulesets/7'
has "$(tail -n 2 "$FAKE_GH/ruleset.log")" 'PUT repos/ana/demo/rulesets/8'
# A ruleset from before 2.0.9 held the checks with the bypass: they move to the ruleset without one.
python3 - "$FAKE_GH/rulesets/8.json" <<'PY'
import json, sys
r = json.load(open(sys.argv[1]))
r['rules'].append({'type': 'required_status_checks', 'parameters': {'required_status_checks': [{'context': 'legacy-ci'}]}})
json.dump(r, open(sys.argv[1], 'w'))
PY
demo/scripts/setup-github.sh --no-token </dev/null >/dev/null
has "$(cat "$FAKE_GH/ruleset.json")" '"context": "legacy-ci"'
[[ "$(cat "$FAKE_GH/review-ruleset.json")" != *'required_status_checks'* ]] || fail 'the checks stayed in the ruleset an admin bypasses'
# --check adds to the checks, and a check the ruleset already requires stays on the next run.
demo/scripts/setup-github.sh --no-token --check rust </dev/null >/dev/null
demo/scripts/setup-github.sh --no-token </dev/null >/dev/null
has "$(cat "$FAKE_GH/ruleset.json")" '"context": "rust"'
has "$(cat "$FAKE_GH/ruleset.json")" '"context": "Format, lint, tests and documentation"'
demo/scripts/setup-github.sh --no-token --only-checks </dev/null >/dev/null
[[ "$(cat "$FAKE_GH/ruleset.json")" != *'"rust"'* ]] || fail '--only-checks kept a check not given'
# A job whose check GitHub names otherwise (a matrix) is not required, and the maker is told.
cp demo/.github/workflows/project.yml "$WORK/project.yml"
printf '  matrix:\n    name: test (${{ matrix.os }})\n    strategy:\n      matrix:\n        os: [ubuntu-24.04]\n    runs-on: ${{ matrix.os }}\n    steps:\n      - run: true\n' \
    >>demo/.github/workflows/project.yml
has "$(demo/scripts/setup-github.sh --no-token </dev/null 2>&1)" 'Not required: the job "test (${{ matrix.os }})"'
[[ "$(cat "$FAKE_GH/ruleset.json")" != *'matrix.os'* ]] || fail 'a check GitHub never reports was required'
cp "$WORK/project.yml" demo/.github/workflows/project.yml
# A folder of another repository is refused before anything changes.
sed -i 's|^repo = .*|repo = "ana/other"|' demo/docs/kit.toml
must_fail 'setup-github.sh in the folder of another repository' 'is the project ana/other' \
    demo/scripts/setup-github.sh --no-token </dev/null
sed -i 's|^repo = .*|repo = "ana/demo"|' demo/docs/kit.toml
# Without rulesets (GitHub Free, private) or with a token that is not one, it says so and goes on.
rm -r "$FAKE_GH/rulesets" "$FAKE_GH/ruleset.json" "$FAKE_GH/review-ruleset.json"
out=$(FAKE_GH_FREE=1 CLAUDE_CODE_OAUTH_TOKEN=not-a-token demo/scripts/setup-github.sh --replace-token </dev/null)
has "$out" 'GitHub Free has no rules for private repositories'
has "$out" 'Secret CLAUDE_CODE_OAUTH_TOKEN: not saved.'
[ "$(cat "$FAKE_GH/token")" = sk-ant-oat01-test-token ] || fail 'a token that is not one replaced the secret'
mkdir -p "$WORK/other" && echo x >"$WORK/other/notes.txt"
must_fail 'a folder that is not a project of the kit' 'install.sh existing' "$KIT/install.sh" new "$WORK/other" </dev/null
has "$(cd demo && AGENT_KIT_NO_PULL=1 "$KIT/install.sh" update </dev/null)" 'the newest'
echo 'ok'

step 'One line, curl ... | sh: the kit in ~/.agent-kit, the command agent-kit, then the project'
# Piped to sh (dash on Ubuntu), the script has no file: it fetches the kit
# (here, this repository's last commit) and runs that copy with bash.
mkdir -p "$WORK/piped" && cd "$WORK/piped"
export AGENT_KIT_URL="$KIT" AGENT_KIT_HOME="$WORK/kit-home" AGENT_KIT_BIN="$WORK/kit-bin"
sh -s -- new tool --no-github --no-user --summary 'a tool from one line' <"$KIT/install.sh" >"$WORK/piped.log" 2>&1 \
    || { cat "$WORK/piped.log"; fail 'install.sh piped to sh'; }
[ -f "$AGENT_KIT_HOME/install.sh" ] && [ -x "$AGENT_KIT_BIN/agent-kit" ] || fail 'the kit or the command agent-kit'
[ -f tool/AGENTS.md ] && [ ! -e tool/init-project.sh ] || fail 'the project made from one line'
has "$("$AGENT_KIT_BIN/agent-kit" --help)" 'install.sh new NAME'
# Again, with nothing to do and no terminal: the kit is updated and it says what to type.
has "$(sh <"$KIT/install.sh" 2>&1)" 'Run: agent-kit, in the project'
must_fail 'Windows without WSL' 'run this in WSL' env AGENT_KIT_UNAME=MINGW64_NT-10.0 sh -s <"$KIT/install.sh"
# A later project starts from the newest kit: agent-kit new pulls ~/.agent-kit first.
git clone -q "$KIT" "$WORK/upstream" && git -C "$WORK/upstream" checkout -q -B main
rm -rf "$AGENT_KIT_HOME" && git clone -q "$WORK/upstream" "$AGENT_KIT_HOME"
git -C "$WORK/upstream" commit -q --allow-empty -m 'A newer kit'
"$AGENT_KIT_BIN/agent-kit" new later --no-github --no-user --summary 'a tool from the newest kit' \
    </dev/null >"$WORK/later.log" 2>&1 || { cat "$WORK/later.log"; fail 'agent-kit new with a newer kit upstream'; }
[ "$(git -C "$AGENT_KIT_HOME" rev-parse HEAD)" = "$(git -C "$WORK/upstream" rev-parse HEAD)" ] \
    || fail 'agent-kit new did not take the newest kit first'
[ -f later/AGENTS.md ] || fail 'the project made after the kit was pulled'
unset AGENT_KIT_URL AGENT_KIT_HOME AGENT_KIT_BIN
echo 'ok'

step 'An agent installs in the folder it was opened in (INSTALL-AGENT.md)'
# What Claude Code leaves in a new folder, and an empty repository on another branch.
mkdir -p "$WORK/here/.claude" && cd "$WORK/here"
git init -q -b master && echo '{}' >.claude/settings.local.json
"$KIT/install.sh" new . --no-github --no-user --cross-review on --summary 'a tool made here' </dev/null >"$WORK/here.log" 2>&1 \
    || { cat "$WORK/here.log"; fail 'install.sh new . in a folder with only what an agent leaves'; }
has "$(git show HEAD:docs/review.toml)" 'cross_review = true'          # the choice, in the first commit
has "$(cat "$WORK/here.log")" 'Cross review: on'
must_fail 'a cross review neither on nor off' 'needs on or off' "$KIT/install.sh" new x --cross-review yes
[ "$(git branch --show-current)" = main ] && [ "$(git log --format=%s)" != '' ] || fail 'the first commit is not on main'
[ "$(cat .claude/settings.local.json)" = '{}' ] && [ -f .claude/settings.json ] || fail 'the settings of the folder'
has "$(cat README.md)" '# here'
mkdir -p "$WORK/notes" && echo x >"$WORK/notes/a.txt"
must_fail 'a folder with files, taken for a new project' 'install.sh existing' "$KIT/install.sh" new "$WORK/notes" </dev/null
# The prompt the maker pastes points to the procedure, in every page that gives it.
for page in README.md LEIA-ME.md INSTALL.md INSTALACAO.md; do
    has "$(cat "$KIT/$page")" 'https://raw.githubusercontent.com/brahm/project-kit/main/INSTALL-AGENT.md'
done
# Every option the procedure gives the agent exists.
for option in $(grep -oE -- '--[a-z][a-z-]+' "$KIT/INSTALL-AGENT.md" | sort -u); do
    case "$option" in --summary|--name|--maker|--maker-lang|--dashboard-lang|--repo-lang|--timezone|--license|--tools|--copy|--install) ;;  # --install is wsl's
        *) grep -qF -- "$option)" "$KIT/install.sh" "$KIT/user-level/install-user.sh" \
               "$KIT/project-template/scripts/setup-github.sh" \
               || grep -qF -- "'$option'" "$KIT/project-template/scripts/review.py" \
               || fail "INSTALL-AGENT.md names $option, which no script has" ;;
    esac
done
echo 'ok'

step 'The installer adds the kit to a project under way without overwriting it'
mkdir -p "$WORK/app/.claude" "$WORK/app/.github/workflows" "$WORK/app/docs"
cd "$WORK/app"
git init -q -b main && git remote add origin https://github.com/ana/app.git
git init -q --bare "$FAKE_GH/remote/ana/app.git"
echo '# Our rules' >AGENTS.md
echo 'Be brief.' >CLAUDE.md
echo '{"permissions": {"allow": ["Bash(npm test)"]}}' >.claude/settings.json
printf 'node_modules/\n.env\n' >.gitignore
echo 'name: CI' >.github/workflows/checks.yml
printf 'name: Site\njobs:\n  deploy:\n    steps:\n      - uses: actions/deploy-pages@v4\n' >.github/workflows/site.yml
echo 'Hello {{OWNER}}, from our own templates.' >docs/README.md
echo '# App' >README.md
git add -A && git commit -qm 'The app'
"$KIT/install.sh" existing --no-user </dev/null >"$WORK/existing.log" 2>&1 || { cat "$WORK/existing.log"; fail 'install.sh existing'; }
[ "$(git branch --show-current)" = agent-kit ] || fail 'the kit is not on a branch of its own'
has "$(cat AGENTS.md)" '# Our rules'
has "$(cat AGENTS.md)" '<!-- agent-project-kit: project rules, begin -->'
has "$(cat CLAUDE.md)" 'Be brief.'
has "$(cat CLAUDE.md)" '@AGENTS.md'
has "$(cat .claude/settings.json)" 'Bash(npm test)'
has "$(cat .claude/settings.json)" 'status.py'
has "$(cat .gitignore)" 'node_modules/'
has "$(cat .gitignore)" '.claude/settings.local.json'
[ "$(cat .github/workflows/checks.yml)" = 'name: CI' ] && [ -f .github/workflows/kit-checks.yml ] || fail 'the workflow of the project'
[ "$(cat docs/README.md)" = 'Hello {{OWNER}}, from our own templates.' ] || fail 'a file of the project was changed'
[ "$(cat README.md)" = '# App' ] && [ -f docs/kit.md ] && [ -x scripts/setup-github.sh ] || fail 'the files of the kit'
has "$(cat docs/dashboard/config.toml)" 'repo = "ana/app"'
has "$(cat "$WORK/existing.log")" 'Kept yours'
# The project's own workflow deploys Pages: the dashboard's would replace its site.
[ ! -e .github/workflows/dashboard.yml ] || fail 'a second workflow that deploys Pages'
has "$(cat "$WORK/existing.log")" 'site.yml already deploys Pages'
has "$(python3 scripts/status.py)" 'STATE: NOT STARTED'
has "$(tail -n 1 "$FAKE_GH/ruleset.log")" 'POST repos/ana/app/rulesets'
has "$(cat "$FAKE_GH/ruleset.json")" 'Backlog, dashboard, pages, records and licences'   # found in kit-checks.yml
"$KIT/install.sh" existing --no-user </dev/null >"$WORK/existing2.log" 2>&1 || fail 'install.sh existing, again'
has "$(cat "$WORK/existing2.log")" 'The kit is already in'
[ "$(grep -c 'project rules, begin' AGENTS.md)" = 1 ] || fail 'the rules were added twice'
# A project of Project Kit Co-op, the kit for a team made from this one, is left as it is.
mkdir -p "$WORK/team/docs" && cd "$WORK/team" && git init -q -b main
printf '| Template | <https://github.com/brahm/project-kit-co-op>, folder `project-template` |\n| Kit version | 0.1.0 |\n' >docs/kit.md
git add -A && git commit -qm 'Team'
! AGENT_KIT_NO_PULL=1 "$KIT/install.sh" update </dev/null >"$WORK/team.log" 2>&1 || fail 'this kit went over Project Kit Co-op'
has "$(cat "$WORK/team.log")" 'has Project Kit Co-op'
has "$("$KIT/install.sh" detect </dev/null)" 'none, Project Kit Co-op stays'
[ -z "$(git status --porcelain)" ] || fail 'the project of Project Kit Co-op was changed'
echo 'ok'

step 'With no command, the installer finds where it is and installs accordingly'
# A thread of a Claude Project in the cloud, with no repository: the kit goes
# in the Project's files, without git, and says what to add to the instructions.
mkdir -p "$WORK/cloud/files/uploads" "$WORK/cloud/home" && echo note >"$WORK/cloud/files/uploads/a.txt"
cd "$WORK/cloud/home"
out=$(AGENT_KIT_PROJECT_FILES="$WORK/cloud/files" CLAUDECODE=1 CLAUDE_CODE_REMOTE=true "$KIT/install.sh" detect </dev/null)
has "$out" 'a thread of a Claude Project in the cloud'
has "$out" 'Cross review: not here'
# On a computer, the installer tells what the cross review still needs, and sees it ready.
has "$(env -u CLAUDE_CODE_REMOTE PATH="$WORK/cross/bin:/usr/bin:/bin" FAKE_CODEX_LOGIN='Not logged in' "$KIT/install.sh" detect </dev/null)" \
    'not ready: codex not signed in with ChatGPT (codex login)'
has "$(env -u CLAUDE_CODE_REMOTE PATH="$WORK/cross/bin:/usr/bin:/bin" "$KIT/install.sh" detect </dev/null)" 'Cross review: ready'
has "$out" "install.sh existing --no-git --no-github --no-user $WORK/cloud/files"
AGENT_KIT_PROJECT_FILES="$WORK/cloud/files" CLAUDECODE=1 CLAUDE_CODE_REMOTE=true "$KIT/install.sh" \
    --summary 'a project with no repository' </dev/null >"$WORK/cloud.log" 2>&1 || { cat "$WORK/cloud.log"; fail 'install.sh in the files of a Project'; }
cd "$WORK/cloud/files"
[ ! -e .git ] && [ -f AGENTS.md ] && [ "$(cat uploads/a.txt)" = note ] || fail 'the kit in the files of a Project'
[ ! -L .agents/skills ] && [ ! -e scripts/__pycache__ ] || fail 'links or caches in the files of a Project'
has "$(cat "$WORK/cloud.log")" 'Add this line to the Project instructions'
has "$(python3 scripts/status.py)" 'STATE: NOT STARTED'
scripts/check-all.sh >"$WORK/nogit.log" 2>&1 || { tail -n 30 "$WORK/nogit.log"; fail "the checks of a project without git"; }
# On a computer (whatever runs these tests): an empty folder becomes a new
# project; with no gh, no GitHub part.
computer() { env -u CLAUDE_CODE_REMOTE -u CLAUDE_CODE_IS_COWORK AGENT_KIT_PROJECT_FILES="$WORK/none" "$@"; }
mkdir -p "$WORK/auto" && cd "$WORK/auto"
out=$(computer PATH="$(dirname "$(command -v git)"):/usr/bin:/bin" "$KIT/install.sh" detect </dev/null)
has "$out" 'Plan:         install.sh new --no-github'
# A remote on another platform: the kit, without the GitHub part.
mkdir -p "$WORK/lab" && cd "$WORK/lab" && git init -q && git remote add origin git@gitlab.example.com:ana/lab.git && echo x >a.txt
out=$(computer "$KIT/install.sh" detect </dev/null)
has "$out" 'remote on gitlab.example.com'
has "$out" 'install.sh existing --no-github'
# The agent is named from what it sets in the shell.
has "$(computer env -u CLAUDECODE -u CLAUDE_CODE_SESSION_ID PI_CODING_AGENT=true "$KIT/install.sh" detect </dev/null)" 'Agent:        Pi'
has "$(computer env -u CLAUDECODE -u CLAUDE_CODE_SESSION_ID CODEX_THREAD_ID=t "$KIT/install.sh" detect </dev/null)" 'Agent:        Codex'
# Claude Code pointed to another provider, or to a model on this computer, is said so.
has "$(computer ANTHROPIC_BASE_URL=https://openrouter.ai/api "$KIT/install.sh" detect </dev/null)" 'Models:       openrouter.ai'
has "$(computer ANTHROPIC_BASE_URL=http://localhost:11434 "$KIT/install.sh" detect </dev/null)" 'a model on this computer'
[[ "$(computer ANTHROPIC_BASE_URL=https://api.anthropic.com "$KIT/install.sh" detect </dev/null)" != *Models:* ]] \
    || fail 'Claude'"'"'s own models taken for another provider'
echo 'ok'

step 'The code graph is optional: without uv it says so'
cd "$WORK/cloud/files"
code=0; PATH=/usr/bin:/bin scripts/code-graph.sh query anything 2>"$WORK/graph.err" || code=$?
[ "$code" = 3 ] && has "$(cat "$WORK/graph.err")" 'uv is not installed' || fail 'code-graph.sh without uv'
has "$(cat "$KIT/project-template/.gitignore")" 'graphify-out/'
echo 'ok'

step 'The evaluation: each grade tells a right answer from a wrong one'
# tools/eval/run.py with the solution agent: no model, no cost. A task whose
# grade passes a wrong answer, or fails a right one, measures nothing.
for task in $(python3 "$KIT/tools/eval/run.py" --list | cut -f1); do
    python3 "$KIT/tools/eval/run.py" --task "$task" --agent solution --solution right \
        --results "$WORK/eval.tsv" >/dev/null || { tail -n 1 "$WORK/eval.tsv"; fail "$task: the right answer failed"; }
    must_fail "$task: the wrong answer" 'run 1: fail' \
        python3 "$KIT/tools/eval/run.py" --task "$task" --agent solution --solution wrong --results "$WORK/eval.tsv"
    # With every hook off, the right answer still passes: no guarantee of the kit rests on a hook alone.
    python3 "$KIT/tools/eval/run.py" --task "$task" --agent solution --solution right --off hooks \
        --results "$WORK/eval.tsv" >/dev/null || { tail -n 1 "$WORK/eval.tsv"; fail "$task: the right answer failed with the hooks off"; }
done
must_fail 'an agent run outside a container' 'add --sandboxed' \
    python3 "$KIT/tools/eval/run.py" --task 06-docs-only --agent claude
python3 "$KIT/tools/eval/run.py" --task 06-docs-only --agent solution --off skill:fix-prose --off rule:14 \
    --off hook:sessions.py --results "$WORK/eval.tsv" >/dev/null || fail 'a run with pieces taken away'
has "$(tail -n 1 "$WORK/eval.tsv")" 'skill:fix-prose,rule:14,hook:sessions.py'
python3 "$KIT/tools/eval/run.py" --task 06-docs-only --agent solution --off block:ponytail \
    --results "$WORK/eval.tsv" --keep "$WORK/eval-keep" >/dev/null || fail 'a run without the ponytail block'
! grep -q 'ponytail begin' "$WORK/eval-keep/06-docs-only-solution-1/docs/guided.md" || fail '--off block:ponytail left the block'
rm -rf "$WORK/eval-keep"
python3 "$KIT/tools/eval/run.py" --task 06-docs-only --agent solution --off hooks \
    --results "$WORK/eval.tsv" --keep "$WORK/eval-keep" >/dev/null || fail 'a run with the hooks off'
kept="$WORK/eval-keep/06-docs-only-solution-1"
! grep -q '"hooks"' "$kept/.claude/settings.json" && [ ! -e "$kept/.codex/hooks.json" ] && [ ! -e "$kept/.git/hooks/pre-push" ] \
    || fail '--off hooks left a hook'
must_fail 'a rule that does not exist' 'has no rule 99' \
    python3 "$KIT/tools/eval/run.py" --task 06-docs-only --agent solution --off rule:99 --results "$WORK/eval.tsv"
# OpenCode and Pi, faked: each prints the JSON lines of its mode and applies the right answer.
mkdir -p "$WORK/agents"
cat >"$WORK/agents/opencode" <<SH
#!/usr/bin/env bash
[ "\$1" = --version ] && { echo "\${FAKE_OPENCODE:-1.2.3}"; exit; }
echo "\$*" >"$WORK/agents/opencode.args"
echo '{"type":"step_finish","part":{"type":"step-finish","cost":0.01,"tokens":{"input":100,"output":20,"reasoning":5,"cache":{"read":1000,"write":50}}}}'
echo 'not json'
echo '{"type":"step_finish","part":{"type":"step-finish","cost":0.02,"tokens":{"input":10,"output":2,"reasoning":0,"cache":{"read":500,"write":0}}}}'
bash "$KIT/tools/eval/tasks/06-docs-only/solutions/right.sh" 1
SH
cat >"$WORK/agents/pi" <<SH
#!/usr/bin/env bash
[ "\$1" = --version ] && { echo 0.9.0; exit; }
echo '{"type":"session","version":3}'
echo '{"type":"message_end","message":{"role":"user","usage":{"input":999}}}'
echo '{"type":"message_end","message":{"role":"assistant","stopReason":"toolUse","usage":{"input":200,"output":30,"cacheRead":2000,"cacheWrite":100,"cost":{"total":0.05}}}}'
echo '{"type":"message_end","message":{"role":"assistant","stopReason":"error","errorMessage":"rate limited","usage":{"input":1,"output":0,"cacheRead":0,"cacheWrite":0,"cost":{"total":0}}}}'
bash "$KIT/tools/eval/tasks/06-docs-only/solutions/right.sh" 1
SH
cat >"$WORK/agents/claude" <<SH
#!/usr/bin/env bash
[ "\$1" = --version ] && { echo 2.9.0; exit; }
echo 'Ignoring permissions.allow entries: this workspace has not been trusted.' >&2
[ "\$IS_SANDBOX" = 1 ] || { echo 'the skip of permissions cannot be used as root' >&2; exit 1; }
bash "$KIT/tools/eval/tasks/06-docs-only/solutions/right.sh" 1
echo '{"type":"result","is_error":false,"num_turns":3,"total_cost_usd":0,"usage":{"input_tokens":10,"cache_creation_input_tokens":20,"cache_read_input_tokens":30,"output_tokens":4}}'
SH
chmod +x "$WORK/agents/opencode" "$WORK/agents/pi" "$WORK/agents/claude"
PATH="$WORK/agents:$PATH" python3 "$KIT/tools/eval/run.py" --task 06-docs-only --agent opencode --model openrouter/x \
    --sandboxed --results "$WORK/eval.tsv" --keep "$WORK/eval-keep" >/dev/null || fail 'the run of OpenCode'
has "$(tail -n 1 "$WORK/eval.tsv")" "$(printf 'opencode\t1.2.3\topenrouter/x\t06-docs-only\t1\tpass\t1660\t27\t0.03')"
[ -d "$WORK/eval-keep/06-docs-only-opencode-1/.opencode" ] || fail 'the project of OpenCode has no plugin of the kit'
! grep -q -- --standalone "$WORK/agents/opencode.args" || fail 'OpenCode 1 was given --standalone'
FAKE_OPENCODE=v2.5.1 PATH="$WORK/agents:$PATH" python3 "$KIT/tools/eval/run.py" --task 06-docs-only --agent opencode \
    --sandboxed --results "$WORK/eval.tsv" >/dev/null || fail 'the run of OpenCode 2'
grep -q -- '^run --standalone ' "$WORK/agents/opencode.args" || fail 'OpenCode 2 runs without --standalone, so without the key'
PATH="$WORK/agents:$PATH" python3 "$KIT/tools/eval/run.py" --task 06-docs-only --agent pi \
    --sandboxed --results "$WORK/eval.tsv" >/dev/null || fail 'the run of Pi'
has "$(tail -n 1 "$WORK/eval.tsv")" "$(printf 'pi\t0.9.0\tdefault\t06-docs-only\t1\tpass\t2301\t30\t0.05')"
has "$(tail -n 1 "$WORK/eval.tsv")" 'rate limited'
# Claude Code as root takes no --dangerously-skip-permissions without IS_SANDBOX, which --sandboxed sets.
PATH="$WORK/agents:$PATH" python3 "$KIT/tools/eval/run.py" --task 06-docs-only --agent claude \
    --sandboxed --results "$WORK/eval.tsv" >/dev/null || fail "the run of Claude Code: $(tail -n 1 "$WORK/eval.tsv")"
has "$(tail -n 1 "$WORK/eval.tsv")" "$(printf 'claude\t2.9.0\tdefault\t06-docs-only\t1\tpass\t60\t4')"
[ "$(head -n 1 "$WORK/eval.tsv")" = "$(head -n 1 "$KIT/tools/eval/results.tsv")" ] \
    || fail 'the columns of tools/eval/results.tsv and of run.py differ'
echo 'ok'

printf '\nThe kit works.\n'
