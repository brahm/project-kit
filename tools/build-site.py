#!/usr/bin/env python3
"""Builds the kit's landing page (site/) into a folder for GitHub Pages.

The page's text lives in site/index.html (Brazilian Portuguese, at the
site's root) and site/en/index.html (English, under en/). What changes with
the kit is read from the repository at build time, so the page follows
every change to main:

- the version, from HISTORY.md;
- the skills, from project-template/.claude/skills/, grouped by the table
  of README.md ("The N skills, and when they run");
- the credits, from the Credits section of README.md;
- the hero illustration, from assets/project-kit-logo.svg.

The manual (site/manual/index.html and site/en/manual/index.html) is built
the same way, with the version. Its old addresses, guias/ and en/guides/,
get a page that sends the visitor on to it.

Usage: tools/build-site.py [--out _site]

It stops with a message, and builds nothing, when the repository and the
page disagree: a skill missing from the README table, a placeholder left
in the page, a credit it cannot read.
"""
import argparse
import html
import os
import pathlib
import re
import shutil
import subprocess
import sys

KIT = pathlib.Path(__file__).resolve().parent.parent
SITE = KIT / 'site'
REPO_URL = 'https://github.com/brahm/project-kit'
SITE_URL = 'https://brahm.github.io/project-kit/'

# The README's skill groups, in Portuguese for the page. A group the README
# adds later keeps its English name until it gets a line here.
GROUPS_PT = {
    'Plan': 'Planejar',
    'Build': 'Construir',
    'Review and audit': 'Revisar e auditar',
    'Record': 'Registrar',
    'Close and evolve': 'Fechar e evoluir',
}

# What each source gave the kit, in Portuguese, by its address. A source the
# README adds later shows the README's English text until it gets a line here.
CREDITS_PT = {
    'https://github.com/DietrichGebert/ponytail':
        'O jeito de escrever código, <code>ponytail-audit</code>, <code>ponytail-debt</code>, o checklist da revisão e as métricas de sessão do painel.',
    'https://github.com/alibaba/open-code-review':
        'A skill <code>open-code-review</code>: regras por arquivo, métricas e a CLI <code>ocr</code>, quando ela está instalada.',
    'https://github.com/cloudflare/security-audit-skill':
        '<code>security-audit</code> e <code>security-review</code>: o método de toda revisão e auditoria de segurança.',
    'https://github.com/mattpocock/skills':
        'As skills que viraram <code>interview-maker</code>, <code>build-prototype</code>, <code>diagnose-bug</code> e <code>write-setup-wizard</code>.',
    'https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing':
        'Os sinais de texto de IA que o <code>check-prose.py</code> reprova, com <em>The Elements of Style</em>, de William Strunk (1918, domínio público), e os princípios do ASD-STE100 para a linguagem simples. Da 1.13.0 à 2.0.0-alpha.1.9, o kit usou para isso o <a href="https://github.com/blader/humanizer">humanizer</a>, de Siqi Chen (MIT).',
    'https://developers.googleblog.com/agent-distraction/':
        'A regra contra TODOs esquecidos, e o trabalho enxuto na tarefa do perfil guided.',
    'https://github.com/anthropics/claude-code-action':
        'A revisão automática de cada pull request no CI.',
    'https://github.com/Graphify-Labs/graphify':
        'O grafo do código, opcional: o <code>scripts/code-graph.sh</code> roda uma versão fixa dele pelo <code>uvx</code>, só a partir do código, sem modelo. Nada dele é copiado para o kit.',
}
LICENCE_PT = {'Article': 'artigo'}
BRICKS = ['brick-blue', 'brick-green', 'brick-cream']

# The pages: which page, its language, template, where it is written, the
# path back to the site's root, and the other language's page as seen from
# this one. The two languages of each page must have the same shape.
PAGES = [
    ('home', 'pt', 'index.html', 'index.html', '', 'en/'),
    ('home', 'en', 'en/index.html', 'en/index.html', '../', '../'),
    ('manual', 'pt', 'manual/index.html', 'manual/index.html', '../', '../en/manual/'),
    ('manual', 'en', 'en/manual/index.html', 'en/manual/index.html', '../../', '../../manual/'),
]
# Addresses a page had before, and the page that took its place, both from
# the site's root. Old links in READMEs, presentations and searches still work.
MOVED = {
    'guias/index.html': 'manual/',
    'en/guides/index.html': 'en/manual/',
}
TEXT = {
    'pt': {
        'creator': ('criador do kit',
                    'Idealizou o kit e escreveu o conjunto de regras em que ele se apoia, '
                    'vindo das boas práticas de uma carreira em desenvolvimento de software.'),
        'other_name': 'English version', 'other_code': 'en', 'other_hreflang': 'en',
        'to_dark': 'Usar o tema escuro', 'to_light': 'Usar o tema claro',
    },
    'en': {
        'creator': ('creator of the kit',
                    'Conceived the kit and wrote its core set of rules, drawn from the '
                    'practices of a career in software development.'),
        'other_name': 'Versão em português', 'other_code': 'pt', 'other_hreflang': 'pt-BR',
        'to_dark': 'Use the dark theme', 'to_light': 'Use the light theme',
    },
}


class SiteError(Exception):
    pass


def esc(text):
    return html.escape(text, quote=True)


def inline_md(text):
    """The little Markdown a README cell holds: code, links, the rest escaped."""
    out, pos = [], 0
    for m in re.finditer(r'`([^`]+)`|\[([^\]]+)\]\(([^)\s]+)\)', text):
        out.append(esc(text[pos:m.start()]))
        if m.group(1) is not None:
            out.append(f'<code>{esc(m.group(1))}</code>')
        else:
            url = m.group(3)
            if re.match(r'(https?://|#|[\w./-]+$)', url):
                out.append(f'<a href="{esc(url)}">{esc(m.group(2))}</a>')
            else:
                out.append(esc(m.group(2)))
        pos = m.end()
    out.append(esc(text[pos:]))
    return ''.join(out)


def read_history():
    text = (KIT / 'HISTORY.md').read_text(encoding='utf-8')
    heads = re.findall(r'^## Changes in (\S+) \((\d{4}-\d{2}-\d{2})\)$', text, re.M)
    if not heads:
        raise SiteError('HISTORY.md has no "## Changes in X.Y.Z (YYYY-MM-DD)" heading')
    return {'version': heads[0][0]}


def table_rows(lines):
    rows = []
    for line in lines:
        if not line.startswith('|'):
            break
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if all(re.fullmatch(r':?-+:?', c) for c in cells):
            continue
        rows.append(cells)
    return rows


def section(readme, heading_re):
    m = re.search(heading_re, readme, re.M)
    if not m:
        raise SiteError(f'README.md has no heading matching {heading_re!r}')
    rest = readme[m.end():]
    end = re.search(r'^## ', rest, re.M)
    return rest[:end.start()] if end else rest


def read_skills(readme):
    folder = KIT / 'project-template/.claude/skills'
    present = sorted(p.name for p in folder.iterdir() if (p / 'SKILL.md').is_file())
    body = section(readme, r'^## The \S+ skills, and when they run$')
    lines = body.splitlines()
    start = next((i for i, l in enumerate(lines) if l.startswith('|')), None)
    if start is None:
        raise SiteError('README.md: the section of the skills has no table')
    rows = table_rows(lines[start:])
    header, groups, seen = rows[0], {}, []
    for h in header:
        groups[h] = []
    for row in rows[1:]:
        for h, cell in zip(header, row):
            m = re.match(r'`([a-z0-9-]+)`(.*)', cell)
            if m:
                groups[h].append((m.group(1), 'asks' in m.group(2)))
                seen.append(m.group(1))
    missing = [s for s in present if s not in seen]
    extra = [s for s in seen if s not in present]
    if missing or extra:
        raise SiteError('the skills table of README.md and project-template/.claude/skills/ differ: '
                        f'missing from the table {missing}, not a skill folder {extra}')
    return present, groups


def render_skills(groups, lang):
    out = []
    for i, (name, skills) in enumerate(groups.items()):
        if not skills:
            continue
        items = ''.join(
            f'<li><a href="{REPO_URL}/blob/main/project-template/.claude/skills/{esc(s)}/SKILL.md">'
            f'{esc(s)}{" *" if asks else ""}</a></li>'
            for s, asks in skills)
        label = GROUPS_PT.get(name, name) if lang == 'pt' else name
        out.append(f'      <div class="skills__group reveal" style="--i:{i}"><h3>{esc(label)}</h3><ul>{items}</ul></div>')
    return '\n'.join(out)


def read_credits(readme):
    body = section(readme, r'^## Credits$')
    creator = re.search(r'conceived by \[([^\]]+)\]\(([^)]+)\)', body)
    if not creator:
        raise SiteError('README.md: the Credits section does not name who conceived the kit')
    lines = body.splitlines()
    start = next((i for i, l in enumerate(lines) if l.startswith('| Source')), None)
    if start is None:
        raise SiteError('README.md: the Credits section has no "| Source |" table')
    sources = []
    for cells in table_rows(lines[start:])[1:]:
        if len(cells) < 3:
            raise SiteError(f'README.md: a credits row has {len(cells)} cells: {cells}')
        m = re.match(r'\[([^\]]+)\]\(([^)]+)\)\s*(?:by\s+|,\s*)(.+)$', cells[0])
        if not m:
            raise SiteError(f'README.md: cannot read the credits source {cells[0]!r}')
        name, url, author = m.group(1).strip('"'), m.group(2), m.group(3).strip()
        if not url.startswith('https://'):
            raise SiteError(f'README.md: the credits source {name!r} has no https address')
        sources.append({'name': name, 'url': url, 'author': author,
                        'licence': cells[1], 'what': cells[2]})
    return {'name': creator.group(1), 'url': creator.group(2)}, sources


def render_creator(creator, lang, root):
    handle = creator['url'].rstrip('/').rsplit('/', 1)[-1]
    role, about = TEXT[lang]['creator']
    return (
        '    <div class="card card--dark creator reveal">\n'
        f'      <img src="{root}img/brick-blue.webp" alt="" width="92" height="60" loading="lazy">\n'
        f'      <div><h3><a href="{esc(creator["url"])}" style="color:inherit">{esc(creator["name"])}</a></h3>'
        f'<p class="who">@{esc(handle)} · {role}</p><p>{about}</p></div>\n'
        '    </div>')


def render_credits(sources, lang, root):
    out = []
    for i, s in enumerate(sources):
        what = CREDITS_PT.get(s['url']) if lang == 'pt' else None
        if what:
            what_html = what
        elif lang == 'pt':
            what_html = f'<span lang="en">{inline_md(s["what"])}</span>'
        else:
            what_html = inline_md(s['what'])
        licence = LICENCE_PT.get(s['licence'], s['licence']) if lang == 'pt' else s['licence'].lower()
        out.append(
            f'      <li class="card reveal" style="--i:{i % 2}">'
            f'<img src="{root}img/{BRICKS[i % len(BRICKS)]}.webp" alt="" width="52" height="34" loading="lazy">'
            f'<div><h3>{esc(s["author"])}</h3>'
            f'<span class="meta"><a href="{esc(s["url"])}">{esc(s["name"])}</a> · {esc(licence)}</span>'
            f'<p>{what_html}</p></div></li>')
    return '\n'.join(out)


def head_script(lang, other):
    """Runs before the first paint: the theme the visitor chose, and the page
    in their language. A choice made on the page (?lang= or the stored one)
    wins over the browser's language; any Portuguese gets the Portuguese page."""
    return (
        '<script>(function () {\n'
        '  var d = document.documentElement, s = null, q;\n'
        '  d.classList.replace("no-js", "js");\n'
        '  try { s = localStorage; } catch (e) {}\n'
        '  var theme = s && s.getItem("pk-theme");\n'
        '  if (theme === "dark" || theme === "light") d.setAttribute("data-theme", theme);\n'
        '  q = /[?&]lang=(pt|en)\\b/.exec(location.search);\n'
        '  if (q) { try { s && s.setItem("pk-lang", q[1]); } catch (e) {} return; }\n'
        '  var lang = s && s.getItem("pk-lang");\n'
        '  if (lang !== "pt" && lang !== "en") {\n'
        '    var first = (navigator.languages && navigator.languages[0]) || navigator.language || "";\n'
        '    lang = /^pt(-|$)/i.test(first) ? "pt" : "en";\n'
        '  }\n'
        f'  if (lang !== "{lang}") location.replace("{other}" + location.hash);\n'
        '})();</script>')


def nav_tools(lang):
    x = TEXT[lang]
    return (
        '    <div class="nav__tools">\n'
        f'      <button class="theme-toggle" type="button" data-label-dark="{x["to_dark"]}" '
        f'data-label-light="{x["to_light"]}" aria-label="{x["to_dark"]}" title="{x["to_dark"]}">\n'
        '        <svg class="i-moon" viewBox="0 0 24 24" aria-hidden="true"><path d="M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5Z"/></svg>\n'
        '        <svg class="i-sun" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="4.2"/>'
        '<path d="M12 2v2.5M12 19.5V22M2 12h2.5M19.5 12H22M4.9 4.9l1.8 1.8M17.3 17.3l1.8 1.8M4.9 19.1l1.8-1.8M17.3 6.7l1.8-1.8"/></svg>\n'
        '      </button>\n'
        '    </div>')


def lang_link(lang, other):
    x = TEXT[lang]
    return (f'<a class="footer__lang" href="{other}?lang={x["other_code"]}" hreflang="{x["other_hreflang"]}" '
            f'lang="{x["other_hreflang"]}" data-lang="{x["other_code"]}">{x["other_name"]}</a>')


def hero_svg():
    """The logo, with each brick in its own group so that they can move."""
    svg = (KIT / 'assets/project-kit-logo.svg').read_text(encoding='utf-8')
    svg = re.sub(r'<\?xml[^>]*\?>\s*', '', svg)
    svg = re.sub(r'\s(width|height)="[^"]*"', '', svg, count=2)
    svg = svg.replace(' role="img" aria-labelledby="pk3-name pk3-desc"', ' focusable="false"', 1)
    tilt = '<g transform="matrix(1 .085 0 1 0 0)">'
    blue = '<path d="M10 24l24 -18h180v48'
    if svg.count(tilt) == 1 and svg.count(blue) == 1 and svg.rstrip().endswith('</g></svg>'):
        svg = svg.replace(tilt, tilt + '\n<g class="brick brick-kit">', 1)
        svg = svg.replace(blue, '</g>\n<g class="brick brick-project">\n' + blue, 1)
        svg = svg.rstrip()[:-len('</g></svg>')] + '</g>\n</g></svg>'
    else:
        print('build-site: the logo changed shape; the hero shows it without the bricks moving',
              file=sys.stderr)
    return svg


def moved_page(old, new):
    """A page left at an old address: it sends the visitor on, with the
    section they asked for (the #fragment), and links there without script."""
    target, rel = SITE_URL + new, '../' * old.count('/') + new
    return (
        '<!doctype html>\n<html><head><meta charset="utf-8">\n'
        f'<title>Project Kit</title>\n<link rel="canonical" href="{esc(target)}">\n'
        '<meta name="robots" content="noindex">\n'
        f'<meta http-equiv="refresh" content="0; url={esc(rel)}">\n'
        f'<script>location.replace("{rel}" + location.hash);</script>\n'
        f'</head><body><p><a href="{esc(rel)}">Project Kit: manual</a></p></body></html>\n')


def commit():
    sha = os.environ.get('GITHUB_SHA')
    if not sha:
        try:
            sha = subprocess.run(['git', '-C', str(KIT), 'rev-parse', 'HEAD'], capture_output=True,
                                 text=True, check=True).stdout.strip()
        except (OSError, subprocess.CalledProcessError):
            sha = 'main'
    return sha


def render_page(lang, template, root, other, common):
    values = dict(common)
    values.update({
        'skill_groups': render_skills(common['groups'], lang),
        'creator': render_creator(common['creator_data'], lang, root),
        'credits': render_credits(common['sources'], lang, root),
        'head_script': head_script(lang, other),
        'nav_tools': nav_tools(lang),
        'lang_link': lang_link(lang, other),
    })
    page = (SITE / template).read_text(encoding='utf-8')
    page = re.sub(r'\{\{(\w+)\}\}', lambda m: str(values.get(m.group(1), m.group(0))), page)
    left = sorted(set(re.findall(r'\{\{\w+\}\}', page)))
    if left:
        raise SiteError(f'site/{template} has placeholders the build does not know: {left}')
    return page


def build(out):
    readme = (KIT / 'README.md').read_text(encoding='utf-8')
    hist = read_history()
    skills, groups = read_skills(readme)
    creator, sources = read_credits(readme)
    sha = commit()
    common = {
        'version': esc(hist['version']),
        'skill_count': str(len(skills)),
        'groups': groups, 'creator_data': creator, 'sources': sources,
        'hero_svg': hero_svg(),
        'repo_url': REPO_URL,
        'site_url': SITE_URL,
        'commit': esc(sha),
        'commit_short': esc(sha[:7]),
    }
    pages = {target: render_page(lang, template, root, other, common)
             for _, lang, template, target, root, other in PAGES}
    groups = {}
    for page, _, _, target, _, _ in PAGES:
        groups.setdefault(page, []).append(target)
    for targets in groups.values():
        shape = {target: (pages[target].count('<section'), len(re.findall(r'\sid="', pages[target])),
                          len(re.findall(r'class="[^"]*\breveal\b', pages[target])),
                          pages[target].count('data-copy='), pages[target].count('class="shot"'),
                          pages[target].count('data-replay'))
                 for target in targets}
        if len(set(shape.values())) != 1:
            raise SiteError('the languages of a page differ in shape (sections, ids, revealed blocks, '
                            'copy buttons, illustrations, animations): '
                            + '; '.join(f'{k} {v}' for k, v in shape.items()))

    if out in (KIT, SITE) or out in KIT.parents or out.is_relative_to(SITE):
        raise SiteError(f'refusing to write the page into {out}')
    if out.exists():
        if any(out.iterdir()) and not (out / '.nojekyll').exists():
            raise SiteError(f'{out} is not empty and is not an earlier build; choose another --out')
        shutil.rmtree(out)
    shutil.copytree(SITE, out, ignore=shutil.ignore_patterns('README.md', 'index.html'))
    for target, page in pages.items():
        (out / target).parent.mkdir(parents=True, exist_ok=True)
        (out / target).write_text(page, encoding='utf-8')
    for old, new in MOVED.items():
        (out / old).parent.mkdir(parents=True, exist_ok=True)
        (out / old).write_text(moved_page(old, new), encoding='utf-8')
    (out / '.nojekyll').write_text('', encoding='utf-8')
    print(f'Built {out}: version {hist["version"]}, {len(skills)} skills, '
          f'{len(sources)} credits, {len(pages)} pages, commit {sha[:7]}')


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--out', default=str(KIT / '_site'), help='folder to write (default: _site)')
    args = parser.parse_args()
    try:
        build(pathlib.Path(args.out).resolve())
    except SiteError as err:
        sys.exit(f'build-site: {err}')


if __name__ == '__main__':
    main()
