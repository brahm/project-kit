#!/usr/bin/env python3
# SPDX-FileCopyrightText: {{YEAR}} {{PROJECT_NAME}} contributors
# SPDX-License-Identifier: {{LICENSE}}
"""The ponytail way of working, made automatic: its rules for subagents and
the ledger of deliberate shortcuts.

Usage:
  scripts/ponytail.py debt              the ledger of `shortcut:` comments
  scripts/ponytail.py context EVENT     the rules as hook output (Claude Code)

`debt` lists every `shortcut: <limit>, <when to upgrade>` comment kept in
git (the skill ponytail-debt). `context` prints the section of AGENTS.md
between the `ponytail` markers as the JSON a Claude Code hook returns, so
that a subagent, which reads no CLAUDE.md of its own, follows them too.
"""
import fnmatch
import json
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
# A marker is a comment, so prose that names the convention is not one.
SHORTCUT = re.compile(r'(?:#|//|/\*|--|;|<!--)\s?(?:shortcut|ponytail):\s*(.*?)\s*(?:\*/|-->)?\s*$')
# Prose, and the scripts that name the marker in their own source.
NOT_SCANNED = ['*.md', '*.mdc', 'scripts/ponytail.py', 'scripts/check-backlog.py']
BEGIN, END = '<!-- ponytail begin -->', '<!-- ponytail end -->'


def tracked_files(root=ROOT):
    """The paths, relative to root, of the files kept in git; every file
    under root when it is not a git repository."""
    try:
        out = subprocess.run(['git', 'ls-files', '-z'], cwd=root, capture_output=True, check=True)
        names = [n for n in out.stdout.decode('utf-8').split('\0') if n]
    except (OSError, subprocess.CalledProcessError):
        names = [str(p.relative_to(root)) for p in root.rglob('*')
                 if p.is_file() and '.git' not in p.parts]
    return [n for n in names
            if not any(fnmatch.fnmatch(n, pat) or fnmatch.fnmatch(pathlib.Path(n).name, pat)
                       for pat in NOT_SCANNED)]


def shortcuts(root=ROOT, files=None):
    """Every shortcut marker, as dicts with file, line, limit and trigger
    (empty when the comment names none)."""
    found = []
    for name in tracked_files(root) if files is None else files:
        try:
            text = (root / name).read_text(encoding='utf-8')
        except (OSError, UnicodeDecodeError):
            continue
        for n, line in enumerate(text.splitlines(), start=1):
            m = SHORTCUT.search(line)
            if m:
                limit, _, trigger = m.group(1).partition(',')
                found.append({'file': name, 'line': n, 'limit': limit.strip(),
                              'trigger': trigger.strip()})
    return found


def rules(root=ROOT):
    """The ponytail section of AGENTS.md, or '' when it has none."""
    try:
        text = (root / 'AGENTS.md').read_text(encoding='utf-8')
    except OSError:
        return ''
    start, end = text.find(BEGIN), text.find(END)
    return text[start + len(BEGIN):end].strip() if 0 <= start < end else ''


def main(argv):
    if argv == ['debt']:
        found = shortcuts()
        for s in found:
            trigger = s['trigger'] or 'NO TRIGGER'
            print(f"{s['file']}:{s['line']}, {s['limit']}. upgrade: {trigger}.")
        missing = sum(not s['trigger'] for s in found)
        print(f'{len(found)} shortcuts, {missing} with no trigger.' if found
              else 'No shortcut debt. Clean ledger.')
    elif len(argv) == 2 and argv[0] == 'context':
        text = rules()
        if text:
            print(json.dumps({'hookSpecificOutput': {'hookEventName': argv[1],
                                                     'additionalContext': text}}))
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    main(sys.argv[1:])
