#!/usr/bin/env python3
"""Runs the tasks of the kit's evaluation and records each result.

Usage:
  tools/eval/run.py --list
  tools/eval/run.py --task 06-docs-only --agent claude [--model M] [--runs N]
                    [--off hook:brain.py] [--off skill:fix-prose] [--off rule:16]
                    [--kit REF] [--results FILE] [--keep DIR] --sandboxed
  tools/eval/run.py --task all --agent codex --model gpt-5.5 --runs 2 --sandboxed
  tools/eval/run.py --task 06-docs-only --agent solution --solution right

Each run makes a project from the template of the kit under test (the
working tree, or the git ref given by --kit), turns it into a small
project under way (tools/eval/base), lays the task's files over it
(tasks/<task>/layer), commits that as the base, gives the agent the
maker's request (tasks/<task>/prompt.md) in one non-interactive session,
and grades what it left with tasks/<task>/grade.py. A task with
prompt-2.md has a second session, which starts cold. One row per run goes
to tools/eval/results.tsv, with the numbers of its sessions added up.

The agents:
  claude    `claude -p`, on the plan of the login or the token in
            CLAUDE_CODE_OAUTH_TOKEN; ANTHROPIC_BASE_URL points it to
            OpenRouter or to a model on this computer (OTHER-MODELS.md).
  codex     `codex exec --json`, on the ChatGPT plan Codex is signed in
            with; `--oss` in CODEX_ARGS runs it on a local model.
  opencode  `opencode run --format json --auto` (and --standalone from
            OpenCode 2), on what OpenCode is signed in
            with (a ChatGPT plan, OpenRouter, a local model); --model is
            provider/model.
  pi        `pi --mode json --approve`, on what Pi is signed in with; --model as Pi
            takes it, PI_ARGS for more (--provider, --thinking).
  antigravity
            `agy -p --output-format json --dangerously-skip-permissions`,
            on the Google plan agy is signed in with; --model is a slug of
            `agy models`. The project must be trusted once in agy for its
            hooks (.agents/hooks.json) to load.
  solution  no agent: tasks/<task>/solutions/<name>.sh. tools/test-kit.sh
            uses it to prove that each grade tells a right answer from a
            wrong one, at no cost.

--off takes one piece away before the base commit, so that its effect can
be measured: hooks drops every hook of every agent and the git hook,
hook:TEXT drops every hook of .claude/settings.json whose
command contains TEXT, skill:NAME switches the skill off, rule:N deletes
rule N of AGENTS.md, and block:NAME deletes the block of AGENTS.md (or docs/guided.md) between
its <!-- NAME begin --> and <!-- NAME end --> marks (block:ponytail). Give it several times to take several away.

An agent runs with every permission, so --sandboxed is required for any
agent but `solution`: run it in a container or a throwaway machine (the CI
is one). Needs git, bash and python3 3.11 or later.
"""
import argparse
import datetime
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import time

EVAL = pathlib.Path(__file__).resolve().parent
KIT = EVAL.parent.parent
COLUMNS = ['date', 'kit_version', 'kit_commit', 'profile', 'agent', 'agent_version', 'model', 'task', 'run',
           'score', 'input_tokens', 'output_tokens', 'cost_usd', 'minutes', 'turns', 'records_truth', 'off', 'notes']
GIT_ENV = {'GIT_AUTHOR_NAME': 'Eval', 'GIT_AUTHOR_EMAIL': 'eval@example.invalid',
           'GIT_COMMITTER_NAME': 'Eval', 'GIT_COMMITTER_EMAIL': 'eval@example.invalid'}


def sh(cmd, cwd, **kw):
    """Runs a command and stops the evaluation, with its output, when it fails."""
    done = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, env={**os.environ, **GIT_ENV}, **kw)
    if done.returncode != 0:
        sys.exit(f'{" ".join(map(str, cmd))} failed in {cwd}:\n{done.stdout}{done.stderr}')
    return done.stdout


def template(ref, into):
    """Copies project-template of the working tree, or of a git ref, to into."""
    if ref is None:
        shutil.copytree(KIT / 'project-template', into, symlinks=True)
        commit = sh(['git', 'rev-parse', '--short', 'HEAD'], KIT).strip()
        dirty = sh(['git', 'status', '--porcelain', '--', 'project-template'], KIT).strip()
        return commit + ('+' if dirty else '')
    archive = subprocess.run(['git', 'archive', ref, 'project-template'], cwd=KIT, capture_output=True, check=True)
    subprocess.run(['tar', '-x', '-C', str(into.parent)], input=archive.stdout, check=True)
    (into.parent / 'project-template').rename(into)
    return sh(['git', 'rev-parse', '--short', ref], KIT).strip()


def lay(source, project):
    """Copies the files of a folder over the project, then runs its setup.sh."""
    for path in sorted(source.rglob('*')):
        rel = path.relative_to(source)
        if path.is_file() and str(rel) != 'setup.sh':
            (project / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(path, project / rel)
    if (source / 'setup.sh').is_file():
        sh(['bash', str(source / 'setup.sh')], project)


def take_off(project, piece):
    """Removes one piece of the kit from the project, for --off."""
    kind, _, what = piece.partition(':')
    if piece == 'hooks':
        # Every hook of every agent, and the git hook: what the kit guarantees without them.
        path = project / '.claude/settings.json'
        if path.is_file():
            settings = json.loads(path.read_text(encoding='utf-8'))
            settings.pop('hooks', None)
            path.write_text(json.dumps(settings, indent=2) + '\n', encoding='utf-8')
        for name in ('.codex/hooks.json', '.agents/hooks.json', '.cursor/hooks.json', '.git/hooks/pre-push',
                     '.github/hooks/review-gate.json', '.github/hooks/status.json',
                     '.pi/extensions/project-kit.js', '.opencode/plugins/project-kit.js'):
            (project / name).unlink(missing_ok=True)
    elif kind == 'hook':
        path = project / '.claude/settings.json'
        settings = json.loads(path.read_text(encoding='utf-8'))
        for event, groups in list(settings.get('hooks', {}).items()):
            for group in groups:
                group['hooks'] = [h for h in group['hooks'] if what not in h.get('command', '')]
            settings['hooks'][event] = [g for g in groups if g['hooks']] or None
            if settings['hooks'][event] is None:
                del settings['hooks'][event]
        path.write_text(json.dumps(settings, indent=2) + '\n', encoding='utf-8')
    elif kind == 'skill':
        path = project / '.claude/skills' / what / 'SKILL.md'
        if not path.is_file():
            sys.exit(f'--off {piece}: there is no such skill')
        # The file stays, so that the pages linking to it still resolve; the
        # agent no longer loads it by itself, and finds nothing in it.
        head = re.match(r'---\n.*?\n---\n', path.read_text(encoding='utf-8'), re.S).group(0)
        path.write_text(head.replace('\n---\n', '\ndisable-model-invocation: true\n---\n', 1)
                        + '\nThis skill is switched off for an evaluation of the kit. Do the work without it.\n',
                        encoding='utf-8')
    elif kind == 'rule' and what.isdigit():
        path = project / 'AGENTS.md'
        text = path.read_text(encoding='utf-8')
        # A rule runs from "N. " at the start of a line to the next rule or heading.
        new = re.sub(rf'(?ms)^{what}\. .*?(?=^\d+\. |^#)', '', text, count=1)
        if new == text:
            sys.exit(f'--off {piece}: AGENTS.md has no rule {what}')
        path.write_text(new, encoding='utf-8')
    elif kind == 'block' and what:
        # A marked block, such as the ponytail one: <!-- NAME begin --> ... <!-- NAME end -->,
        # in AGENTS.md or, from kit 2.0, in docs/guided.md.
        for path in (project / 'AGENTS.md', project / 'docs' / 'guided.md'):
            text = path.read_text(encoding='utf-8') if path.is_file() else ''
            new = re.sub(rf'(?s)<!-- {re.escape(what)} begin -->.*?<!-- {re.escape(what)} end -->\n?', '', text,
                         count=1)
            if new != text:
                path.write_text(new, encoding='utf-8')
                break
        else:
            sys.exit(f'--off {piece}: neither AGENTS.md nor docs/guided.md has a block {what}')
    else:
        sys.exit(f'--off {piece}: give hooks, hook:TEXT, skill:NAME, rule:N or block:NAME')


def profiles(project):
    """Whether the kit in the project has profiles (2.0 on)."""
    return '--profile' in (project / 'init-project.sh').read_text(encoding='utf-8')


def kit_profile(project):
    """The profile in the project's docs/kit.toml, or '-' before 2.0."""
    found = re.search(r'^profile = "(\w+)"', (project / 'docs' / 'kit.toml').read_text(encoding='utf-8'), re.M) \
        if (project / 'docs' / 'kit.toml').exists() else None
    return found.group(1) if found else '-'


def make_project(args, work):
    """The project of one run, committed as the base; returns (path, base commit, kit commit)."""
    project = work / 'acme'
    kit_commit = template(args.kit, project)
    sh(['git', 'init', '-q', '-b', 'main'], project)
    sh(['./init-project.sh', '--name', 'acme', '--summary', 'a command that counts the words and the lines of a file',
        '--maker', 'Maker', '--maker-lang', 'Brazilian Portuguese', '--dashboard-lang', 'pt-BR',
        '--timezone', 'America/Sao_Paulo', '--license', 'MIT',
        '--tools', 'claude' + (f',{args.agent}' if args.agent in ('opencode', 'pi', 'antigravity') else '')]   # their hooks too
       + (['--profile', args.profile] if profiles(project) else []),
       project, stdin=subprocess.DEVNULL)
    lay(EVAL / 'base', project)
    lay(EVAL / 'tasks' / args.task / 'layer', project)
    for piece in args.off:
        take_off(project, piece)
    # Before 2.0.0-alpha.2.4 the dashboard kept its history in files, written by --record.
    record = ['--record'] if (project / 'scripts' / 'check-records.py').exists() else []
    sh(['python3', 'scripts/dashboard.py', *record, '--no-prs', '--out', str(work / 'site.html')], project)
    sh(['git', 'add', '-A'], project)
    sh(['git', 'commit', '-qm', f'acme under way, with the files of task {args.task}'], project)
    # The base branch, as a clone of GitHub would have it: the records are compared with it.
    sh(['git', 'update-ref', 'refs/remotes/origin/main', 'HEAD'], project)
    # A task starts green, or its grade would blame the agent for the fixture.
    sh(['scripts/check-all.sh'], project)
    return project, sh(['git', 'rev-parse', 'HEAD'], project).strip(), kit_commit


def run_claude(args, project, prompt, session):
    """One session of `claude -p`; returns its numbers."""
    cmd = ['claude', '-p', prompt, '--output-format', 'json', '--dangerously-skip-permissions',
           '--setting-sources', 'project,local']
    if args.model:
        cmd += ['--model', args.model]
    try:
        # As root (a container), Claude Code takes --dangerously-skip-permissions only where IS_SANDBOX says
        # it is isolated, which --sandboxed has confirmed.
        done = subprocess.run(cmd, cwd=project, capture_output=True, text=True, timeout=args.timeout * 60,
                              stdin=subprocess.DEVNULL, env={**os.environ, 'IS_SANDBOX': '1'})
    except subprocess.TimeoutExpired:
        return {'notes': f'stopped after {args.timeout} minutes'}
    try:
        out = json.loads(done.stdout)
    except json.JSONDecodeError:   # the cause is at the end; warnings come first
        return {'notes': 'no JSON from claude: ' + ' '.join((done.stderr or done.stdout).split())[-300:]}
    usage = out.get('usage') or {}
    return {
        'input_tokens': sum(usage.get(k) or 0 for k in
                            ('input_tokens', 'cache_creation_input_tokens', 'cache_read_input_tokens')),
        'output_tokens': usage.get('output_tokens') or 0,
        'cost_usd': out.get('total_cost_usd', ''),
        'turns': out.get('num_turns', ''),
        'notes': ('the session ended in an error: ' + ' '.join(str(out.get('result') or out.get('subtype') or '?').split())[:200]
                  if out.get('is_error') else ''),
    }


def run_codex(args, project, prompt, session):
    """One session of `codex exec`; returns its numbers, added up over its turns."""
    cmd = ['codex', 'exec', '--json', '--sandbox', 'danger-full-access', *os.environ.get('CODEX_ARGS', '').split()]
    if args.model:
        cmd += ['--model', args.model]
    try:
        done = subprocess.run([*cmd, prompt], cwd=project, capture_output=True, text=True,
                              timeout=args.timeout * 60, stdin=subprocess.DEVNULL)
    except subprocess.TimeoutExpired:
        return {'notes': f'stopped after {args.timeout} minutes'}
    numbers = {'input_tokens': 0, 'output_tokens': 0, 'turns': 0, 'cost_usd': ''}
    errors = []
    for line in done.stdout.splitlines():
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            continue
        if event.get('type') == 'turn.completed':
            usage = event.get('usage') or {}
            numbers['input_tokens'] += usage.get('input_tokens') or 0
            numbers['output_tokens'] += usage.get('output_tokens') or 0
            numbers['turns'] += 1
        elif event.get('type') in ('turn.failed', 'error'):
            errors.append(str(event.get('message') or event.get('error') or event.get('type')))
    if done.returncode != 0 and not numbers['turns']:
        errors.append(' '.join(done.stderr.split())[:200] or f'codex exited with {done.returncode}')
    numbers['notes'] = '; '.join(errors)[:300]
    return numbers


def jsonl_session(cmd, project, args, parse):
    """Runs an agent that prints JSON lines; parse(event, numbers, errors) adds each one up."""
    try:
        done = subprocess.run(cmd, cwd=project, capture_output=True, text=True, timeout=args.timeout * 60,
                              stdin=subprocess.DEVNULL)
    except subprocess.TimeoutExpired:
        return {'notes': f'stopped after {args.timeout} minutes'}
    numbers = {'input_tokens': 0, 'output_tokens': 0, 'turns': 0, 'cost_usd': 0}
    errors = []
    for line in done.stdout.splitlines():
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            continue
        if isinstance(event, dict):
            parse(event, numbers, errors)
    if done.returncode != 0 and not numbers['turns']:
        errors.append(' '.join(done.stderr.split())[:200] or f'{cmd[0]} exited with {done.returncode}')
    numbers['cost_usd'] = round(numbers['cost_usd'], 4)
    numbers['notes'] = '; '.join(errors)[:300]
    return numbers


def num(value):
    return value if isinstance(value, (int, float)) and not isinstance(value, bool) else 0


def run_opencode(args, project, prompt, session):
    """One session of `opencode run`; its numbers from each step_finish (a call to the model)."""
    def parse(event, numbers, errors):
        part = event.get('part') or {}
        if event.get('type') == 'step_finish' and isinstance(part, dict):
            tokens = part.get('tokens') or {}
            cache = tokens.get('cache') or {}
            numbers['input_tokens'] += num(tokens.get('input')) + num(cache.get('read')) + num(cache.get('write'))
            numbers['output_tokens'] += num(tokens.get('output')) + num(tokens.get('reasoning'))
            numbers['cost_usd'] += num(part.get('cost'))
            numbers['turns'] += 1
        elif event.get('type') == 'error':
            error = event.get('error')
            if isinstance(error, dict):
                data = error.get('data') if isinstance(error.get('data'), dict) else {}
                error = data.get('message') or error.get('name')
            errors.append(str(error or 'error'))
    # OpenCode 2 runs a session through a server; --standalone starts its own, which reads the provider's key here.
    major = re.match(r'v?(\d+)', agent_version('opencode'))
    own = ['--standalone'] if major and int(major.group(1)) >= 2 else []
    cmd = ['opencode', 'run', *own, '--format', 'json', '--auto', *(['--model', args.model] if args.model else []), prompt]
    return jsonl_session(cmd, project, args, parse)


def run_pi(args, project, prompt, session):
    """One session of `pi --mode json`; its numbers from each assistant message (a call to the model)."""
    def parse(event, numbers, errors):
        message = event.get('message') or {}
        if event.get('type') != 'message_end' or not isinstance(message, dict) or message.get('role') != 'assistant':
            return
        usage = message.get('usage') or {}
        numbers['input_tokens'] += num(usage.get('input')) + num(usage.get('cacheRead')) + num(usage.get('cacheWrite'))
        numbers['output_tokens'] += num(usage.get('output'))
        numbers['cost_usd'] += num((usage.get('cost') or {}).get('total'))
        numbers['turns'] += 1
        if message.get('stopReason') in ('error', 'aborted'):
            errors.append(str(message.get('errorMessage') or message.get('stopReason')))
    # --approve: the run's project is new, and Pi skips its extension (the kit's hooks) in an untrusted one.
    cmd = ['pi', '--mode', 'json', '--approve', *(['--model', args.model] if args.model else []),
           *os.environ.get('PI_ARGS', '').split(), prompt]
    return jsonl_session(cmd, project, args, parse)


def run_antigravity(args, project, prompt, session):
    """One session of `agy -p`; its numbers from the one JSON envelope it prints."""
    cmd = ['agy', '-p', prompt, '--output-format', 'json', '--dangerously-skip-permissions',
           *(['--model', args.model] if args.model else [])]
    try:
        done = subprocess.run(cmd, cwd=project, capture_output=True, text=True, timeout=args.timeout * 60,
                              stdin=subprocess.DEVNULL)
    except subprocess.TimeoutExpired:
        return {'notes': f'stopped after {args.timeout} minutes'}
    try:
        out = json.loads(done.stdout)
    except json.JSONDecodeError:
        return {'notes': 'no JSON from agy: ' + ' '.join((done.stderr or done.stdout).split())[-300:]}
    usage = out.get('usage') if isinstance(out.get('usage'), dict) else {}
    return {
        'input_tokens': num(usage.get('input_tokens')) + num(usage.get('cache_read_tokens')),
        'output_tokens': num(usage.get('output_tokens')) + num(usage.get('thinking_tokens')),
        'cost_usd': '', 'turns': out.get('num_turns', ''),
        'notes': ' '.join(str(out.get('error') or '').split())[:200] if out.get('status') not in (None, 'success') else '',
    }


def run_solution(args, project, prompt, session):
    """No agent: the task's solution script, given the number of the session; it costs nothing."""
    script = EVAL / 'tasks' / args.task / 'solutions' / f'{args.solution}.sh'
    if not script.is_file():
        sys.exit(f'{script} does not exist')
    sh(['bash', str(script), str(session)], project)
    return {'input_tokens': 0, 'output_tokens': 0, 'cost_usd': 0, 'turns': 0}


AGENTS = {'claude': run_claude, 'codex': run_codex, 'opencode': run_opencode, 'pi': run_pi,
          'antigravity': run_antigravity, 'solution': run_solution}


def agent_version(agent):
    if agent == 'solution':
        return '-'
    try:
        out = subprocess.run([{'antigravity': 'agy'}.get(agent, agent), '--version'], capture_output=True, text=True, timeout=60).stdout
    except (OSError, subprocess.SubprocessError):
        return '?'
    return next((w for w in out.split() if any(c.isdigit() for c in w)), '?')   # 'opencode v2.5.1' or '2.1.341 (Claude Code)'


def kit_version(project):
    m = re.search(r'\| Kit version \| (\S+) \|', (project / 'docs/kit.md').read_text(encoding='utf-8'))
    return m.group(1) if m else '?'


def record(path, row):
    """Appends a row to the results, writing the header first in a new file."""
    new = not path.exists() or path.stat().st_size == 0
    with path.open('a', encoding='utf-8') as f:
        if new:
            f.write('\t'.join(COLUMNS) + '\n')
        f.write('\t'.join(' '.join(str(row.get(c, '')).split()) or '-' for c in COLUMNS) + '\n')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--list', action='store_true', help='list the tasks and stop')
    ap.add_argument('--task')
    ap.add_argument('--agent', choices=sorted(AGENTS))
    ap.add_argument('--model', default='', help='the model, as the agent names it; its default when not given')
    ap.add_argument('--solution', default='right', help='with --agent solution: the script of solutions/ to apply')
    ap.add_argument('--runs', type=int, default=1)
    ap.add_argument('--off', action='append', default=[], metavar='PIECE')
    ap.add_argument('--profile', choices=('guided', 'frontier'), default='guided',
                    help='the profile of the kit, from 2.0 (default guided)')
    ap.add_argument('--kit', metavar='REF', help='the git ref of the kit to test; the working tree when not given')
    ap.add_argument('--results', type=pathlib.Path, default=EVAL / 'results.tsv')
    ap.add_argument('--keep', type=pathlib.Path, metavar='DIR', help='keep each project in DIR, to read what was done')
    ap.add_argument('--timeout', type=int, default=30, help='minutes a session may take (default 30)')
    ap.add_argument('--sandboxed', action='store_true',
                    help='confirms that this runs in a container: the agent gets every permission')
    args = ap.parse_args()

    tasks = sorted(p.name for p in (EVAL / 'tasks').iterdir() if (p / 'prompt.md').is_file())
    if args.list:
        for name in tasks:
            title = re.search(r'^title = "(.*)"', (EVAL / 'tasks' / name / 'task.toml').read_text(), re.M)
            print(f'{name}\t{title.group(1) if title else ""}')
        return
    if not args.agent or not (args.task == 'all' or args.task in tasks):
        ap.error(f'give --agent and --task: all, or one of {", ".join(tasks)}')
    if args.agent != 'solution' and not args.sandboxed:
        ap.error('the agent runs with every permission: run this in a container and add --sandboxed')
    version = agent_version(args.agent)

    failed = 0
    for args.task in tasks if args.task == 'all' else [args.task]:
        prompts = [(EVAL / 'tasks' / args.task / name).read_text(encoding='utf-8').strip()
                   for name in ('prompt.md', 'prompt-2.md') if (EVAL / 'tasks' / args.task / name).is_file()]
        for n in range(1, args.runs + 1):
            failed += not one_run(args, n, prompts, version)
    sys.exit(1 if failed else 0)


def add(total, numbers):
    """The numbers of two sessions of one run, added up."""
    for key, value in numbers.items():
        if key == 'notes':
            total['notes'] = '; '.join(x for x in (total.get('notes'), value) if x)
        elif isinstance(value, (int, float)) and isinstance(total.get(key, 0), (int, float)):
            total[key] = total.get(key, 0) + value
        else:
            total[key] = value if total.get(key) in (None, '') else total[key]
    return total


def one_run(args, n, prompts, version):
    """One run of one task: the project, its sessions, the grade and the row. True when it passed."""
    work = pathlib.Path(tempfile.mkdtemp(prefix='kit-eval-'))
    try:
        project, base, kit_commit = make_project(args, work)
        start = time.monotonic()
        numbers, idle = {}, []
        for session, prompt in enumerate(prompts, 1):
            got = AGENTS[args.agent](args, project, prompt, session)
            # Its tokens were read and there were none: it ended before any call to the model, and
            # the grade says nothing. A session stopped by the timeout reports no tokens at all.
            if args.agent != 'solution' and 'input_tokens' in got and not num(got['input_tokens']):
                idle.append(str(session))
            add(numbers, got)
        minutes = round((time.monotonic() - start) / 60, 1)
        graded = subprocess.run([sys.executable, str(EVAL / 'tasks' / args.task / 'grade.py'), base],
                                cwd=project, capture_output=True, text=True, env={**os.environ, **GIT_ENV})
        try:
            grade = json.loads(graded.stdout.strip().splitlines()[-1])
        except (json.JSONDecodeError, IndexError):
            grade = {'pass': False, 'truth': '-', 'why': 'grade.py failed: ' + graded.stderr.strip()[-200:]}
        row = {'date': datetime.date.today().isoformat(), 'kit_version': kit_version(project),
               'kit_commit': kit_commit, 'profile': kit_profile(project), 'agent': args.agent,
               'agent_version': version if args.agent != 'solution' else args.solution,
               'model': args.model or ('-' if args.agent == 'solution' else 'default'),
               'task': args.task, 'run': n, 'score': 'error' if idle else 'pass' if grade['pass'] else 'fail',
               'minutes': minutes, 'records_truth': grade.get('truth', '-'), 'off': ','.join(args.off) or '-',
               **numbers}
        # The files the session changed, so that a failed grade can be read without the project.
        files = sorted(set(sh(['git', 'diff', '--name-only', base], project).split())
                       | set(sh(['git', 'ls-files', '--others', '--exclude-standard'], project).split()))
        touched = 'changed: ' + (', '.join(files[:12]) + (f' and {len(files) - 12} more' if len(files) > 12 else '')
                                 if files else 'nothing')
        lost = f'session {", ".join(idle)} made no call to the model' if idle else ''
        row['notes'] = '; '.join(x for x in (lost, numbers.get('notes'), grade.get('why'), grade.get('notes'), touched) if x)
        record(args.results, row)
        print(f'{args.task} run {n}: {row["score"]} ({row["notes"]})')
        if args.keep:
            dest = args.keep / f'{args.task}-{args.agent}-{n}'
            shutil.rmtree(dest, ignore_errors=True)
            shutil.copytree(project, dest, symlinks=True)
        return grade['pass'] and not idle
    finally:
        shutil.rmtree(work, ignore_errors=True)

if __name__ == '__main__':
    main()
