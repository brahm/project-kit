#!/usr/bin/env python3
"""Takes a project of the kit 1.x to the kit of this copy (2.0).

Usage: tools/migrate-1x.py PROJECT [--check] [--force] [--profile guided|frontier] [--NAME VALUE...]

A project of 1.x has no docs/kit.toml, and its own rules sit anywhere in
its AGENTS.md. This script:

1. fetches the template of the project's kit version (the commit of
   tools/kit-versions.tsv, from the kit's git) and fills it with the
   project's values, read back from the lines the template filled;
2. writes docs/kit.toml with those values (an option such as --maker Ana
   gives one the files do not hold; the year falls back on the SPDX
   headers and the first commit);
3. puts the paragraphs of AGENTS.md that the old template did not have in
   the `project` block, whole, then merges the kit in with the old
   template as the base (scripts/update-kit.py --base): what the project
   fitted in a file of the kit stays, and a conflict is marked and listed;
4. deletes the files of the old kit that the new one no longer has and
   the project never changed but in their SPDX header, and the dashboard's
   old records (history.tsv, changes.tsv, snapshot.tsv) that hold no day of
   the project; the others stay for the maker to decide;
5. brings the new text of the template into the project's pages where
   the project kept the old (a three-way merge, page by page), and adds
   the `records` markers to HISTORY.md and the project log, after the last
   commit, so that the history written by hand stays (in the log, in the
   section of its dated entries, at the end when they run oldest first),
   and writes plain the labels in bold that the old template prescribed
   (**Why.**), which the prose check of 2.0 fails;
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
MARKER = re.compile(r'<!--.*-->')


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


def paragraphs(text):
    """The paragraphs of a page: the blocks between blank lines, and each item of a list on its own."""
    found = []
    for block in re.split(r'\n[ \t]*\n', text):
        found += [b.strip('\n') for b in re.split(r'\n(?=[ \t]*(?:\d+\.|[-*+]) )', block) if b.strip()]
    return found


def flat(text):
    return ' '.join(text.split())


def own_lines(old, mine):
    """The paragraphs of the project's AGENTS.md that the old template did not have, whole, and the first
    line of each that rewrites a paragraph of the template instead of adding one.

    A paragraph is compared whole, its lines joined: a line that the project
    added inside a rule of the kit takes the rule with it, so that the
    project block never holds half a sentence. A marker line of the kit at
    either end of a paragraph (`<!-- ponytail end -->`) stays the kit's.
    """
    import difflib
    markers = {line.strip() for line in old.splitlines() if MARKER.fullmatch(line.strip())}

    def inner(paragraph):
        lines = paragraph.splitlines()
        while lines and lines[0].strip() in markers:
            lines.pop(0)
        while lines and lines[-1].strip() in markers:
            lines.pop()
        return '\n'.join(lines)
    kit = [inner(p) for p in paragraphs(NOT_STARTED.sub('', old))]
    known = {flat(p) for p in kit}
    hunks, rewritten = [], []
    # The level of ponytail the maker chose stays as a rule of its own: 2.0 writes full in docs/guided.md.
    level = PONYTAIL_LEVEL.search(mine)
    if level and level.group(2) != 'full' and PONYTAIL_LEVEL.search(old):
        mine = PONYTAIL_LEVEL.sub(r'\1full\3', mine)
        hunks.append(f'The ponytail level of this project is **{level.group(2)}**, not the full of '
                     '[docs/guided.md](docs/guided.md): a decision of the maker.')
    for p in paragraphs(NOT_STARTED.sub('', mine)):
        p = inner(p)
        lines = p.splitlines()
        if not p.strip() or flat(p) in known:
            continue
        # The labels in bold of the old rules are written plain, as the prose check of this kit asks.
        p = LABEL.sub(lambda m: m.group(1) + m.group(2) if f'**{m.group(2)}**' in old else m.group(0), p)
        hunks.append(p)
        if any(difflib.SequenceMatcher(None, flat(k), flat(p), autojunk=False).ratio() >= 0.6
               for k in kit if len(k) > 40):
            rewritten.append(lines[0].strip())
    return hunks, rewritten


PONYTAIL_LEVEL = re.compile(r'(\(ponytail, level \*\*)(\w+)(\*\*\))')
# A label in bold at the start of a paragraph or an item, as the template 1.x wrote them (**Decision.**).
LABEL = re.compile(r'^([ \t]*(?:[-*+] |\d+\. )?)\*\*([^*\n]{1,60}?[.:])\*\*', re.M)
SPDX_HOLDER = re.compile(r'^.*SPDX-FileCopyrightText:.*$', re.M)


def labels(template, is_kit):
    """The labels in bold that the pages of the template gave the project to fill; the prose check of 2.0
    fails them."""
    return {m.group(2) for rel, text in text_files(template) if rel.endswith('.md') and not is_kit(rel)
            for m in LABEL.finditer(text)}


def unbold(project, prescribed, is_kit):
    """The pages of the project with the labels of the template 1.x written plain: `**Why.** ...` becomes
    `Why. ...`. Bold the project chose for itself stays. Returns the pages changed and the labels in each."""
    changed = {}
    listed = git('ls-files', '-z', '--', '*.md', cwd=project)
    names = [n for n in listed.stdout.split('\0') if n] if listed.returncode == 0 else \
        [rel for rel, _ in text_files(project) if rel.endswith('.md')]
    for rel in names:
        if is_kit(rel) or not (project / rel).is_file():
            continue
        try:
            text = (project / rel).read_text(encoding='utf-8')
        except UnicodeDecodeError:
            continue
        count = [0]

        def plain(m):
            if m.group(2) not in prescribed:
                return m.group(0)
            count[0] += 1
            return m.group(1) + m.group(2)
        new = LABEL.sub(plain, text)
        if new != text:
            (project / rel).write_text(new, encoding='utf-8')
            changed[rel] = count[0]
    return changed


def same_but_holder(a, b):
    """Two texts that differ at most in their SPDX copyright lines: a header the project changed."""
    return SPDX_HOLDER.sub('', a) == SPDX_HOLDER.sub('', b)


def year_of(project):
    """The year a project began, when its files do not hold it: its SPDX headers, then its first commit."""
    years = collections.Counter(m.group(1) for _, text in text_files(project / 'scripts')
                                for m in re.finditer(r'SPDX-FileCopyrightText: (\d{4})\b', text))
    if years:
        return years.most_common(1)[0][0]
    first = git('log', '--reverse', '--format=%ad', '--date=format:%Y', cwd=project).stdout.split()
    return first[0] if first else ''


def dashboard_url_of(project):
    """The address of the hosted dashboard that the project wrote in its own words, when only one is there."""
    found = collections.Counter()
    for rel in ('docs/dashboard/README.md', 'README.md', 'docs/README.md'):
        path = project / rel
        if path.is_file():
            for line in path.read_text(encoding='utf-8', errors='replace').splitlines():
                if 'dashboard' in line.lower():
                    found.update(u.rstrip('.,;:)>]`*') for u in re.findall(r'https?://[^\s<>()`"\']+', line)
                                 if 'github.com/' not in u)
    return next(iter(found)) if len(found) == 1 else ''


def update_kit():
    spec = importlib.util.spec_from_file_location('update_kit', TEMPLATE / 'scripts' / 'update-kit.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def kit_toml(values, tools, copy, profile='guided'):
    lines = ['# The values init-project.sh filled in, read by scripts/update-kit.py to fill',
             '# a newer version of the kit the same way. Edit a value here, and the next',
             '# update of the kit takes it.', '', '[project]']
    lines += [f'{key} = {json.dumps(values[key], ensure_ascii=False)}' for key in KEYS.values()]
    lines += ['', '[kit]', '# guided: the steps of docs/guided.md at every task; frontier: the rules alone.',
              f'profile = {json.dumps(profile)}', '', '[agents]', f'tools = {json.dumps(tools)}',
              f'copy_skills = {"true" if copy else "false"}']
    return '\n'.join(lines) + '\n'


DATED = re.compile(r'^### (\d{4}-\d{2}-\d{2})\b', re.M)
UNRELEASED = re.compile(r'^## Changes since .*\(unreleased\)\n+', re.M)


def timeline_at(text):
    """Where the records markers go in a project log: in the section of its dated entries, whatever its
    heading says (a log may be translated), at the top when they run newest first and at the end when
    oldest first; after `## Timeline` when nothing is dated yet. None when there is no such place."""
    sections = list(re.finditer(r'^## .*\n+', text, re.M))
    best, dates = None, []
    for i, s in enumerate(sections):
        end = sections[i + 1].start() if i + 1 < len(sections) else len(text)
        found = DATED.findall(text, s.end(), end)
        if len(found) > len(dates):
            best, dates = (s.end(), end), found
    if best:
        return best[1] if dates[0] < dates[-1] else best[0]
    m = re.search(r'^## Timeline\n+', text, re.M)
    return m.end() if m else None


def markers(project, after):
    """The records markers of 2.0 in HISTORY.md and the project log, after the last commit. Returns the
    pages where no place for them was found, which then get them at their end, and those whose entries
    written by hand run oldest first."""
    begin = f'<!-- records: begin{", after " + after if after else ""} -->\n<!-- records: end -->\n\n'
    lost, oldest_first = [], []
    for rel in ('HISTORY.md', 'docs/project-log.md'):
        path = project / rel
        if not path.is_file():
            continue
        text = path.read_text(encoding='utf-8')
        if '<!-- records: begin' in text:      # from the template: start after the history written by hand
            if after:
                path.write_text(text.replace('<!-- records: begin -->', f'<!-- records: begin, after {after} -->'),
                                encoding='utf-8')
            continue
        if rel == 'HISTORY.md':
            # The lines written by hand since the last release join those the markers will hold under
            # the one heading records.py writes, instead of a second "unreleased" section.
            m = re.search(r'^## ', text, re.M)
            at = m.start() if m else None
            if m and UNRELEASED.match(text, m.start()):
                text = text[:m.start()] + text[UNRELEASED.match(text, m.start()).end():]
        else:
            at = timeline_at(text)
            dates = DATED.findall(text)
            if len(dates) > 1 and dates[0] < dates[-1]:
                oldest_first.append(rel)
        if at is None:
            lost.append(rel)
            at = len(text)
        head = text[:at]
        gap = '' if not head or head.endswith('\n\n') else '\n' if head.endswith('\n') else '\n\n'
        path.write_text(head + gap + begin + text[at:], encoding='utf-8')
    return lost, oldest_first


def history_intro(project, old, new):
    """The new opening text of HISTORY.md, when the project's is still the old template's."""
    path = project / 'HISTORY.md'
    if not (path.is_file() and (old / 'HISTORY.md').is_file() and (new / 'HISTORY.md').is_file()):
        return False
    cut = lambda text, rx: text[:m.start()] if (m := re.search(rx, text, re.M)) else None
    mine, was = path.read_text(encoding='utf-8'), (old / 'HISTORY.md').read_text(encoding='utf-8')
    intro, old_intro = cut(mine, r'^## |^<!-- records'), cut(was, r'^## |^<!-- records')
    new_intro = cut((new / 'HISTORY.md').read_text(encoding='utf-8'), r'^<!-- records|^## ')
    if intro is None or new_intro is None or intro != old_intro or intro == new_intro:
        return False
    path.write_text(new_intro + mine[len(intro):], encoding='utf-8')
    return True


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
    problems += ['scripts/check-records.py is a script of the kit 1.x'] if (project / 'scripts' / 'check-records.py').exists() else []
    problems += [f'{rel} has no records markers' for rel in ('HISTORY.md', 'docs/project-log.md')
                 if (project / rel).is_file() and '<!-- records: begin' not in (project / rel).read_text(encoding='utf-8')]
    if not (project / 'docs' / 'inventory' / 'legacy.txt').is_file():
        problems.append('docs/inventory/legacy.txt is missing (run python3 scripts/check-evidence.py once)')
    marked = subprocess.run(['git', 'grep', '--untracked', '-l', '-E', '^(<<<<<<< project|>>>>>>> new kit)$'],
                            cwd=project, capture_output=True, text=True).stdout.split()
    problems += [f'{rel} holds a conflict of the update: keep what is right of both sides and remove the markers'
                 for rel in marked]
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
    args, given, force, only_check, profile = [], {}, False, False, 'guided'
    i = 0
    while i < len(argv):
        a = argv[i]
        if a == '--check':
            only_check = True
        elif a == '--force':
            force = True
        elif a == '--profile' and i + 1 < len(argv) and argv[i + 1] in ('guided', 'frontier'):
            profile = argv[i + 1]
            i += 1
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
        held = infer(old, project)            # the values as the project's files hold them
        values = held | given
        if not values.get('year') and year_of(project):
            values['year'] = year_of(project)
            say(f'The year {values["year"]}: from the SPDX headers or the first commit.')
        if not values.get('dashboard_url') or values['dashboard_url'].startswith('none yet'):
            url = dashboard_url_of(project)
            if url:
                values['dashboard_url'] = url
                say(f'The address of the dashboard, from the pages of the project: {url} (--dashboard-url to change it).')
        # The words of the kit 1.x for "no hosted dashboard yet" become those of this kit.
        if values.get('dashboard_url', '').startswith('none yet') or not values.get('dashboard_url'):
            values['dashboard_url'] = 'none yet (set it here when the maker creates one)'
        missing = [k for k in KEYS.values() if not values.get(k)]
        if missing:
            give = ' '.join(next(o for o, k in OPTIONS.items() if k == key) + ' VALUE' for key in missing)
            sys.exit('migrate-1x.py: these values are not in the files of the project: ' + ', '.join(missing)
                     + f'. Give them: {give} (to install.sh update or to this script).')
        # The old template is filled as the project's files are, so that the merge sees only what the
        # project changed; the new one gets the values of this kit (an address of the dashboard, say).
        fill(old, values | held)
        tools = [name for name, marker in AGENTS if (project / marker).exists()]
        tools = 'all' if len(tools) == len(AGENTS) else ','.join(tools) or 'claude'
        copy = any((project / d).is_dir() and not (project / d).is_symlink() for d in ('.agents/skills', '.pi/skills'))
        (project / 'docs' / 'kit.toml').write_text(kit_toml(values, tools, copy, profile), encoding='utf-8')
        say('Wrote docs/kit.toml: ' + ', '.join(f'{k} = {values[k]!r}' for k in KEYS.values()))

        # The project's own lines of AGENTS.md go into the project block, which the update keeps.
        agents = project / 'AGENTS.md'
        mine = agents.read_text(encoding='utf-8')
        hunks, rewritten = own_lines((old / 'AGENTS.md').read_text(encoding='utf-8'), mine)
        agents.write_text(mine.rstrip('\n') + '\n\n## This project\n\n' + PROJECT_BLOCK + '\n'
                          + ''.join(h + '\n\n' for h in hunks) + '<!-- project end -->\n', encoding='utf-8')
        say(f'AGENTS.md: {len(hunks)} passages that the template {version} did not have go to the project block.')
        if rewritten:
            say('AGENTS.md: these passages of the project block rewrite a rule of the kit, which went whole with '
                'them; keep only what is the project\'s:\n  ' + '\n  '.join(rewritten))

        uk = update_kit()
        new = pathlib.Path(tmp) / 'new'
        uk.render(TEMPLATE, values, {'tools': tools, 'copy_skills': copy}, new)
        gone = [rel for rel, text in text_files(old) if uk.is_kit(rel) and not (new / rel).exists()
                and (project / rel).is_file()
                and same_but_holder((project / rel).read_text(encoding='utf-8', errors='replace'), text)]
        prescribed = labels(old, uk.is_kit)
        old_records = [r for r in OLD_RECORDS if (old / r).is_file() and (project / r).is_file()
                       and same_but_holder((project / r).read_text(encoding='utf-8', errors='replace'),
                                           (old / r).read_text(encoding='utf-8'))]
        # The pages that are the project's: the new template's text comes in where the project kept the old.
        merged, kept = (['HISTORY.md'] if history_intro(project, old, new) else []), []
        for rel, _ in text_files(old):
            if uk.is_kit(rel) or not rel.endswith('.md') or not (new / rel).is_file() or not (project / rel).is_file() \
                    or rel in merged:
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
    if done.returncode and not (done.returncode == 1 and 'In conflict:' in done.stdout):   # 1 with conflicts: marked
        sys.exit(f'migrate-1x.py: scripts/update-kit.py failed:\n{done.stdout}{done.stderr}')
    say(done.stdout.rstrip() if done.stdout else 'The kit was merged in.')
    # The dashboard's records of 1.x go only when they hold nothing but the template's lines: the days
    # they hold may be older than the history git can rebuild, and deleting them is the maker's call.
    records_kept = [r for r in OLD_RECORDS if (project / r).exists() and r not in old_records]
    removed = []
    for rel in sorted(set(gone + [r for r in OLD_RECORDS if r in old_records and (project / r).exists()])):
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
    if records_kept:
        say('Kept, since they hold days of the dashboard that git may not rebuild; the dashboard of this kit '
            'reads its history from git, so delete them (git rm) when the maker decides:\n  ' + '\n  '.join(records_kept))
    head = git('rev-parse', '--short', 'HEAD', cwd=project).stdout.strip() if in_git else ''
    lost, oldest_first = markers(project, head)
    if lost:
        say('No timeline with dated entries found, so the records markers went to the end of: '
            + ', '.join(lost) + '; move them where the records should be written.')
    if oldest_first:
        say('The entries written by hand in ' + ', '.join(oldest_first) + ' run oldest first, and '
            'scripts/records.py writes newest first after them; put the old ones newest first too if the page '
            'should read in one order (the maker decides).')
    plain = unbold(project, prescribed, uk.is_kit)
    if plain:
        say('Labels in bold that the template 1.x prescribed, now plain, as the prose check of this kit asks:\n  '
            + '\n  '.join(f'{rel}: {n}' for rel, n in sorted(plain.items())))
    subprocess.run([sys.executable, 'scripts/check-evidence.py'], cwd=project, capture_output=True,
                   env={k: v for k, v in os.environ.items() if k != 'CI'})
    if merged:
        say('Pages of the project that take the new text of the template where they kept the old:\n  '
            + '\n  '.join(merged))
    if kept:
        say('Pages of the project left as they were, since both the project and the template changed the '
            'same lines; compare them with the template by hand:\n  ' + '\n  '.join(kept))
    status = check(project)
    say('Next: review the change with `git diff`, then commit it on a branch and open a pull request.')
    return status


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
