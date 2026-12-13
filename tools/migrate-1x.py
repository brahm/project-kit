#!/usr/bin/env python3
"""Takes a project of the kit 1.x to the kit of this copy (2.0).

Usage: tools/migrate-1x.py PROJECT [--check] [--force] [--NAME VALUE...]

A project of 1.x has no docs/kit.toml, and its own rules sit anywhere in
its AGENTS.md. This script:

1. fetches the template of the project's kit version (the commit of
   tools/kit-versions.tsv, from the kit's git) and fills it with the
   project's values, read back from the lines the template filled;
2. writes docs/kit.toml with those values (an option such as --maker Ana
   gives one the files do not hold);
3. puts the lines of AGENTS.md that the old template did not have in the
   `project` block, then copies the kit in (scripts/update-kit.py);
4. deletes the files of the old kit that the new one no longer has and
   the project never changed, with the dashboard's old records
   (history.tsv, changes.tsv, snapshot.tsv);
5. brings the new text of the template into the project's pages where
   the project kept the old (a three-way merge, page by page), and adds
   the `records` markers to HISTORY.md and the project log, after the last
   commit, so that the history written by hand stays;
6. writes the list of legacy items (scripts/check-evidence.py, first run);
7. runs the check below.

--check changes nothing: it says whether the project is a project of this
kit, and runs scripts/check-all.sh. The script refuses a working tree with
uncommitted changes (--force takes it as it is). It never commits: review
the change with `git diff`, then open a pull request.
"""
import collections
import importlib.util
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib

KIT = pathlib.Path(__file__).resolve().parent.parent
TEMPLATE = KIT / 'project-template'
VERSIONS = KIT / 'tools' / 'kit-versions.tsv'
# The placeholders of the template 1.x, and the keys of docs/kit.toml they fill.
KEYS = {'PROJECT_NAME': 'name', 'PROJECT_SUMMARY': 'summary', 'OWNER': 'maker', 'REPO': 'repo',
        'REPO_LANGUAGE': 'repo_language', 'OWNER_LANGUAGE': 'maker_language',
        'DASHBOARD_LANG': 'dashboard_language', 'TIMEZONE': 'timezone', 'LICENSE': 'license',
        'DASHBOARD_URL': 'dashboard_url', 'YEAR': 'year'}
# The options that give a value the files do not hold, as init-project.sh names them.
OPTIONS = {'--name': 'name', '--summary': 'summary', '--maker': 'maker', '--repo': 'repo',
           '--repo-lang': 'repo_language', '--maker-lang': 'maker_language',
           '--dashboard-lang': 'dashboard_language', '--timezone': 'timezone', '--license': 'license',
           '--dashboard-url': 'dashboard_url', '--year': 'year'}
# The agents, and the file that shows the project gave them their files.
AGENTS = [('claude', 'CLAUDE.md'), ('codex', '.codex'), ('pi', '.pi'), ('opencode', '.opencode'),
          ('antigravity', '.gemini'), ('copilot', '.github/copilot-instructions.md'), ('cursor', '.cursor')]
# Records of the dashboard that 2.0 reads from git instead.
OLD_RECORDS = ['docs/dashboard/history.tsv', 'docs/dashboard/changes.tsv', 'docs/dashboard/snapshot.tsv']
PROJECT_BLOCK = '<!-- project begin: the rules of this project only, kept by kit updates -->'
NOT_STARTED = re.compile(r'<!-- kit:not-started begin -->.*?<!-- kit:not-started end -->\n*', re.S)


def say(text):
    print(text, flush=True)


def kit_version(folder):
    m = re.search(r'^\| Kit version \| (\S+) \|$', (folder / 'docs' / 'kit.md').read_text(encoding='utf-8'), re.M) \
        if (folder / 'docs' / 'kit.md').is_file() else None
    return m.group(1) if m else None


def git(*args, cwd=KIT):
    return subprocess.run(['git', *args], cwd=cwd, capture_output=True, text=True)


def old_template(version, into):
    """The template of the kit `version`, from the commit tools/kit-versions.tsv names."""
    rows = [line.split('\t') for line in VERSIONS.read_text(encoding='utf-8').splitlines()
            if line and not line.startswith('#')]
    commit = dict(r[:2] for r in rows[1:]).get(version)
    if not commit:
        sys.exit(f'migrate-1x.py: the kit {version} is not in tools/kit-versions.tsv')
    if git('cat-file', '-e', f'{commit}^{{commit}}').returncode != 0:
        say(f'Fetching the template of the kit {version} ({commit[:7]})...')
        if git('fetch', '-q', '--depth', '1', 'origin', commit).returncode != 0:
            sys.exit(f'migrate-1x.py: the commit {commit[:7]} of the kit {version} could not be fetched; '
                     f'run git -C {KIT} fetch --unshallow and try again')
    tar = subprocess.run(['git', 'archive', commit, 'project-template'], cwd=KIT, capture_output=True)
    if tar.returncode != 0:
        sys.exit(f'migrate-1x.py: git archive {commit[:7]} failed: {tar.stderr.decode(errors="replace")}')
    subprocess.run(['tar', '-x', '-C', str(into)], input=tar.stdout, check=True)
    return into / 'project-template'


def text_files(folder):
    for path in sorted(folder.rglob('*')):
        if path.is_file() and not path.is_symlink() and '.git' not in path.relative_to(folder).parts:
            try:
                yield path.relative_to(folder).as_posix(), path.read_text(encoding='utf-8')
            except UnicodeDecodeError:
                continue


def infer(template, project):
    """The values the template was filled with, read back from the lines it filled in the project."""
    votes = collections.defaultdict(collections.Counter)
    for rel, text in text_files(template):
        if rel in ('init-project.sh', 'TEMPLATE.md') or '{{' not in text or not (project / rel).is_file():
            continue
        try:
            mine = (project / rel).read_text(encoding='utf-8').splitlines()
        except UnicodeDecodeError:
            continue
        for line in text.splitlines():
            parts = re.split(r'\{\{([A-Z_]+)\}\}', line)
            names, literal = parts[1::2], ''.join(parts[0::2])
            if not names or len(literal.strip()) < 8 or any(n not in KEYS for n in names):
                continue
            pattern = re.compile('^' + ''.join(re.escape(p) if i % 2 == 0 else f'(?P<g{i}>.+?)'
                                               for i, p in enumerate(parts)) + '$')
            for own in mine:
                m = pattern.match(own)
                if m:
                    for i, name in enumerate(names):
                        value = m.group(f'g{2 * i + 1}')
                        if '{{' not in value:
                            votes[KEYS[name]][value] += 1
    return {key: counter.most_common(1)[0][0] for key, counter in votes.items()}


def fill(template, values):
    """The template with the project's values in place of its placeholders, like init-project.sh 1.x."""
    for path in template.rglob('*'):
        if path.is_file() and not path.is_symlink():
            try:
                text = path.read_text(encoding='utf-8')
            except UnicodeDecodeError:
                continue
            new = re.sub(r'\{\{([A-Z_]+)\}\}', lambda m: values.get(KEYS.get(m.group(1), ''), m.group(0)), text)
            if new != text:
                path.write_text(new, encoding='utf-8')


def own_lines(old, mine):
    """The paragraphs of the project's AGENTS.md that the old template did not have."""
    import difflib
    a = NOT_STARTED.sub('', old).splitlines()
    b = NOT_STARTED.sub('', mine).splitlines()
    hunks = []
    for tag, _, _, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if tag in ('insert', 'replace') and any(line.strip() for line in b[j1:j2]):
            hunks.append('\n'.join(b[j1:j2]).strip('\n'))
    return hunks


def update_kit():
    spec = importlib.util.spec_from_file_location('update_kit', TEMPLATE / 'scripts' / 'update-kit.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def kit_toml(values, tools, copy):
    lines = ['# The values init-project.sh filled in, read by scripts/update-kit.py to fill',
             '# a newer version of the kit the same way. Edit a value here, and the next',
             '# update of the kit takes it.', '', '[project]']
    lines += [f'{key} = {json.dumps(values[key], ensure_ascii=False)}' for key in KEYS.values()]
    lines += ['', '[kit]', '# guided: the steps of docs/guided.md at every task; frontier: the rules alone.',
              'profile = "guided"', '', '[agents]', f'tools = {json.dumps(tools)}',
              f'copy_skills = {"true" if copy else "false"}']
    return '\n'.join(lines) + '\n'


def markers(project, after):
    """The records markers of 2.0 in HISTORY.md and the project log, after the last commit."""
    begin = f'<!-- records: begin{", after " + after if after else ""} -->\n<!-- records: end -->\n\n'
    for rel, where in (('HISTORY.md', re.compile(r'^## ', re.M)), ('docs/project-log.md', re.compile(r'^## Timeline\n+', re.M))):
        path = project / rel
        if not path.is_file():
            continue
        text = path.read_text(encoding='utf-8')
        if '<!-- records: begin' in text:      # from the template: start after the history written by hand
            if after:
                path.write_text(text.replace('<!-- records: begin -->', f'<!-- records: begin, after {after} -->'),
                                encoding='utf-8')
            continue
        m = where.search(text)
        at = (m.end() if rel != 'HISTORY.md' else m.start()) if m else len(text)
        path.write_text(text[:at] + begin + text[at:], encoding='utf-8')


def check(project):
    """What makes a project one of this kit; then its own checks."""
    problems = []
    try:
        data = tomllib.loads((project / 'docs' / 'kit.toml').read_text(encoding='utf-8'))
        missing = [k for k in KEYS.values() if k not in data.get('project', {})]
        problems += [f'docs/kit.toml has no {", ".join(missing)}'] if missing else []
    except (OSError, tomllib.TOMLDecodeError) as e:
        problems.append(f'docs/kit.toml cannot be read ({e})')
    agents = (project / 'AGENTS.md').read_text(encoding='utf-8') if (project / 'AGENTS.md').is_file() else ''
    if '<!-- project begin' not in agents or '<!-- project end -->' not in agents:
        problems.append('AGENTS.md has no project block')
    if kit_version(project) != kit_version(TEMPLATE):
        problems.append(f'docs/kit.md says the kit {kit_version(project)}, not {kit_version(TEMPLATE)}')
    problems += [f'{rel} is a record of the kit 1.x' for rel in OLD_RECORDS + ['scripts/check-records.py']
                 if (project / rel).exists()]
    problems += [f'{rel} has no records markers' for rel in ('HISTORY.md', 'docs/project-log.md')
                 if (project / rel).is_file() and '<!-- records: begin' not in (project / rel).read_text(encoding='utf-8')]
    if not (project / 'docs' / 'inventory' / 'legacy.txt').is_file():
        problems.append('docs/inventory/legacy.txt is missing (run python3 scripts/check-evidence.py once)')
    if problems:
        say('The project is not yet one of the kit ' + str(kit_version(TEMPLATE)) + ':\n  ' + '\n  '.join(problems))
        return 1
    done = subprocess.run(['bash', 'scripts/check-all.sh'], cwd=project)
    if done.returncode:
        say('scripts/check-all.sh fails: fix what it reports.')
        return 1
    say(f'The project is one of the kit {kit_version(TEMPLATE)}, and its checks pass.')
    return 0


def main(argv):
    args, given, force, only_check = [], {}, False, False
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == '--check':
            only_check = True
        elif a == '--force':
            force = True
        elif a in OPTIONS and i + 1 < len(argv):
            given[OPTIONS[a]] = argv[i + 1]
            i += 1
        elif a.startswith('-'):
            sys.exit(__doc__)
        else:
            args.append(a)
        i += 1
    if len(args) != 1:
        sys.exit(__doc__)
    project = pathlib.Path(args[0]).resolve()
    if only_check:
        return check(project)
    version = kit_version(project)
    if (project / 'docs' / 'kit.toml').is_file() or not version or not version.startswith('1.'):
        sys.exit(f'migrate-1x.py: {project} is not a project of the kit 1.x '
                 f'(kit {version or "unknown"}{", with docs/kit.toml" if (project / "docs" / "kit.toml").is_file() else ""}); '
                 'update it with scripts/update-kit.py')
    in_git = git('rev-parse', '--is-inside-work-tree', cwd=project).returncode == 0
    if in_git and not force and git('status', '--porcelain', cwd=project).stdout.strip():
        sys.exit('migrate-1x.py: the project has uncommitted changes; commit them first (or --force)')
    say(f'The project has the kit {version}; this kit is {kit_version(TEMPLATE)}.')
    with tempfile.TemporaryDirectory() as tmp:
        old = old_template(version, pathlib.Path(tmp))
        values = infer(old, project) | given
        # The words of the kit 1.x for "no hosted dashboard yet" become those of this kit.
        if values.get('dashboard_url', '').startswith('none yet') or not values.get('dashboard_url'):
            values['dashboard_url'] = 'none yet (set it here when the maker creates one)'
        missing = [k for k in KEYS.values() if not values.get(k)]
        if missing:
            sys.exit('migrate-1x.py: these values are not in the files of the project: '
                     + ', '.join(missing) + '. Give them: ' + ' '.join(
                         next(o for o, k in OPTIONS.items() if k == key) + ' VALUE' for key in missing))
        fill(old, values)
        tools = [name for name, marker in AGENTS if (project / marker).exists()]
        tools = 'all' if len(tools) == len(AGENTS) else ','.join(tools) or 'claude'
        copy = any((project / d).is_dir() and not (project / d).is_symlink() for d in ('.agents/skills', '.pi/skills'))
        (project / 'docs' / 'kit.toml').write_text(kit_toml(values, tools, copy), encoding='utf-8')
        say('Wrote docs/kit.toml: ' + ', '.join(f'{k} = {values[k]!r}' for k in KEYS.values()))

        # The project's own lines of AGENTS.md go into the project block, which the update keeps.
        agents = project / 'AGENTS.md'
        mine = agents.read_text(encoding='utf-8')
        hunks = own_lines((old / 'AGENTS.md').read_text(encoding='utf-8'), mine)
        agents.write_text(mine.rstrip('\n') + '\n\n## This project\n\n' + PROJECT_BLOCK + '\n'
                          + ''.join(h + '\n\n' for h in hunks) + '<!-- project end -->\n', encoding='utf-8')
        say(f'AGENTS.md: {len(hunks)} passages that the template {version} did not have go to the project block.')

        # What the project fitted in the kit's files, before the update copies the new ones over them.
        uk = update_kit()
        fitted = [rel for rel, text in text_files(old) if uk.is_kit(rel) and rel != 'AGENTS.md'
                  and (project / rel).is_file() and (project / rel).read_text(encoding='utf-8', errors='replace') != text]
        new = pathlib.Path(tmp) / 'new'
        uk.render(TEMPLATE, values, {'tools': tools, 'copy_skills': copy}, new)
        gone = [rel for rel, text in text_files(old) if uk.is_kit(rel) and not (new / rel).exists()
                and (project / rel).is_file() and (project / rel).read_text(encoding='utf-8', errors='replace') == text]
        # The pages that are the project's: the new template's text comes in where the project kept the old.
        merged, kept = [], []
        for rel, _ in text_files(old):
            if uk.is_kit(rel) or not rel.endswith('.md') or not (new / rel).is_file() or not (project / rel).is_file():
                continue
            out = subprocess.run(['git', 'merge-file', '-p', '-q', str(project / rel), str(old / rel), str(new / rel)],
                                 capture_output=True, text=True)
            if out.returncode == 0 and out.stdout != (project / rel).read_text(encoding='utf-8'):
                (project / rel).write_text(out.stdout, encoding='utf-8')
                merged.append(rel)
            elif out.returncode != 0:
                kept.append(rel)

        done = subprocess.run([sys.executable, str(TEMPLATE / 'scripts' / 'update-kit.py'), str(TEMPLATE),
                               '--project', str(project), '--base', str(old)], capture_output=True, text=True)
    if done.returncode > 1:
        sys.exit(f'migrate-1x.py: scripts/update-kit.py failed:\n{done.stdout}{done.stderr}')
    say(done.stdout if done.stdout else 'The kit was copied in.')
    removed = []
    for rel in sorted(set(gone + [r for r in OLD_RECORDS if (project / r).exists()])):
        (project / rel).unlink()
        removed.append(rel)
        parent = (project / rel).parent
        while parent != project and not any(parent.iterdir()):     # a folder left empty goes too
            parent.rmdir()
            parent = parent.parent
    # Gemini CLI gave way to Antigravity: its settings go when they are only the kit's.
    gemini = project / '.gemini' / 'settings.json'
    if gemini.is_file() and 'scripts/review.py' in gemini.read_text(encoding='utf-8', errors='replace'):
        gemini.unlink()
        removed.append('.gemini/settings.json')
        if not any(gemini.parent.iterdir()):
            gemini.parent.rmdir()
    if removed:
        say('Removed, as the kit no longer has them:\n  ' + '\n  '.join(removed))
    head = git('rev-parse', '--short', 'HEAD', cwd=project).stdout.strip() if in_git else ''
    markers(project, head)
    subprocess.run([sys.executable, 'scripts/check-evidence.py'], cwd=project, capture_output=True,
                   env={k: v for k, v in os.environ.items() if k != 'CI'})
    if merged:
        say('Pages of the project that take the new text of the template where they kept the old:\n  '
            + '\n  '.join(merged))
    if kept:
        say('Pages of the project left as they were, since both the project and the template changed the '
            'same lines; compare them with the template by hand:\n  ' + '\n  '.join(kept))
    if fitted:
        say('The project had changed these files of the kit, which now hold the new text; take back '
            'with `git diff` what is the project\'s (into its own files or the project block):\n  ' + '\n  '.join(fitted))
    status = check(project)
    say('Next: review the change with `git diff`, then commit it on a branch and open a pull request.')
    return status


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
