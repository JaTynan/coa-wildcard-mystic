#!/usr/bin/env python3
"""Every repository path named in what agents load must exist: CLAUDE.md, skills, agent files, docs/agents.

Why (James, 6 Dec 2026): an agent that follows a pointer to a file that is not there spends a search finding out, and
two sessions that guess differently stop agreeing. A pointer is a backticked path or a markdown link.

    python3 -I tools/agents/path_check.py          # report; exit 1 if a pointer does not resolve
    python3 -I tools/agents/path_check.py --all    # also count what was checked per file

A path is looked up from the repository root, then from the file's own folder, then from its skill's folder. Paths with
a placeholder (<name>, {x}, NNN, *, ...), VM paths, web links and paths into the core or other repositories are not
checked. `sql/enchants/009` means the file numbered 009; `references/x.md` may be another skill's. History, lint
output and the proposal files (NOT_CHECKED) are skipped. A file that is planned, removed or in
another repository goes in ABSENT_ON_PURPOSE below with the reason; a wrong pointer gets fixed.
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
SOURCES = ['CLAUDE.md', '.claude/skills/**/*.md', '.claude/agents/*.md', 'docs/agents/**/*.md']
TOP = {p.name for p in REPO.iterdir() if p.name != '.git'}
LOCAL = ('references/', 'scripts/', 'sections/', 'context/', './', '../')

# path -> why it is named although it is not in this repository
ABSENT_ON_PURPOSE = {
    'sql/enchants/091-slow-query-log.sql': 'history: temporary file, removed in ea01588',
    'patches/squid-coa-validation.patch': 'history: a patch sent to SQUID, never kept here',
    'patches/mystic-enchants-skip-missing.patch': 'history: folded into mystic-enchants-wildcard.patch in f83171d',
    'docs/patch-night-build51': 'a branch name, not a path',
    '.github/pull_request_template.md': 'proposed practice P2, not adopted',
    'docs/lag-campaign-log.md': 'proposed, not built',
    'scripts/smoke-test-linux.sh': "the official build repository's file",
    'docs/server-release.md': "the official build repository's file",
    'patch-night/Check-AfterRestart.ps1': 'smoke test design, NOT BUILT YET',
}
# not checked: history and lint output quote old trees; proposals name files that would be built
NOT_CHECKED = (
    '.claude/skills/wildcard-failure-archaeology/',
    '.claude/skills/wildcard-validation-and-qa/references/lint-baseline-2026-11-22.md',
    '.claude/skills/wildcard-frontier/',
    '.claude/skills/wildcard-change-control/references/proposed-practices.md',
)

TICK = re.compile(r'`([^`\s]+)`')
LINK = re.compile(r'\[[^\]]*\]\(([^)\s]+)\)')
PLACEHOLDER = re.compile(r'[<>{}*$|]|\.\.\.|NNN|NN-|YYYY|__pycache__')
PLACEHOLDER_SEGMENT = re.compile(r'(NAME|SKILL|SCRIPT|PATH-TO-SCRIPT|X)(\.[a-z0-9]+)?')


def has_placeholder(token):
    if PLACEHOLDER.search(token):
        return True
    return any(PLACEHOLDER_SEGMENT.fullmatch(part) and part != 'SKILL.md' for part in token.split('/'))


def candidates(text):
    fenced = False
    for number, line in enumerate(text.splitlines(), 1):
        if line.lstrip().startswith('```'):
            fenced = not fenced
            continue
        if fenced:
            continue
        for m in TICK.finditer(line):
            yield number, m.group(1), False
        for m in LINK.finditer(line):
            yield number, m.group(1), True


def clean(token):
    token = token.split('#')[0].rstrip('.,;:)')
    token = re.sub(r':\d+(-\d+)?$', '', token)
    return token


def looks_like_repo_path(token, is_link):
    if not token or has_placeholder(token) or '://' in token or '\\' in token or token.startswith(('/', '~', '-')):
        return False
    if is_link:
        return not token.startswith('mailto:')
    if '/' not in token:
        return False
    first = token.split('/')[0]
    return first in TOP or token.startswith(LOCAL)


def resolves(token, source):
    bases = [REPO, source.parent]
    parts = source.relative_to(REPO).parts
    if parts[:2] == ('.claude', 'skills') and len(parts) > 3:
        bases.append(REPO / '.claude' / 'skills' / parts[2])
    if any((base / token).exists() for base in bases):
        return True
    if token.startswith(('references/', 'scripts/')) and any(REPO.glob('.claude/skills/*/' + token)):
        return True
    numbered = re.fullmatch(r'(sql/enchants|patches|patch-night)/(\d+)', token)
    return bool(numbered and any((REPO / numbered.group(1)).glob(numbered.group(2) + '-*')))


def main():
    show_all = '--all' in sys.argv
    missing, checked = [], 0
    for pattern in SOURCES:
        for source in sorted(REPO.glob(pattern)):
            rel = source.relative_to(REPO).as_posix()
            if rel.startswith(NOT_CHECKED):
                continue
            count = 0
            for number, raw, is_link in candidates(source.read_text(encoding='utf-8', errors='replace')):
                token = clean(raw)
                if not looks_like_repo_path(token, is_link):
                    continue
                count += 1
                if token in ABSENT_ON_PURPOSE or resolves(token, source):
                    continue
                missing.append((rel, number, token))
            checked += count
            if show_all:
                print(f'ok    {count:4} pointers  {rel}')
    for rel, number, token in missing:
        print(f'MISSING  {rel}:{number}  {token}')
    print(f'{checked} pointers checked. ' + (f'{len(missing)} do not resolve.' if missing else 'All resolve.'))
    return 1 if missing else 0


if __name__ == '__main__':
    sys.exit(main())
