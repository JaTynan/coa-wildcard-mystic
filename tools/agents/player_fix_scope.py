#!/usr/bin/env python3
"""Mechanical gate for an automatic player-report fix: is the diff gameplay only, and did no player text leak in?

    python3 -I tools/agents/player_fix_scope.py --base origin/main --head HEAD [--issue 123]

Checks, from git alone (and the issue body with --issue, read through `gh api`):
  1. every changed file is in a gameplay path (patches/, sql/enchants/, the trackers, notes and ledger, CHANGES.md);
  2. no patch touches the bot modules, the world update loop, the database layer, accounts or networking;
  3. no SQL names another database or does account, permission, server-variable or schema work;
  4. no added line repeats a line of the player's text (30 characters or more), which would mean player input
     went into code, SQL or a commit unfiltered.
Prints one line per finding and exits 1 on any. A pass is necessary, not sufficient: the security reviewer still
reads the diff. Standard library only.
"""
import argparse
import json
import re
import subprocess
import sys

ALLOWED = (
    re.compile(r'^patches/[^/]+$'),
    re.compile(r'^sql/enchants/[^/]+\.sql$'),
    re.compile(r'^enchants/[^/]+\.(csv|md)$'),
    re.compile(r'^docs/audits/ability-ledger\.csv$'),
    re.compile(r'^CHANGES\.md$'),
)
PATCH_FORBIDDEN = re.compile(
    r'playerbot|squid|modules/mod-|src/server/database|src/server/shared|src/common|World::Update|MapManager|'
    r'WorldSocket|AccountMgr|RBAC|rbac|Battlenet|authserver|realmlist|ChatCommand|CommandTable',
    re.IGNORECASE)
SQL_FORBIDDEN = re.compile(
    r'acore_(auth|characters)|`?(auth|characters)`?\.|^\s*USE\s|\bSET\s+(PERSIST|GLOBAL)|\bGRANT\b|\bREVOKE\b|'
    r'\bCREATE\s+USER|\bDROP\s+(TABLE|DATABASE|SCHEMA)|\bTRUNCATE\b|\bALTER\s+TABLE|\baccount\w*\b|'
    r'\brbac_|\bcommand\b|\bplayerbots?_|\bLOAD\s+DATA|\bINTO\s+OUTFILE',
    re.IGNORECASE)
MIN_ECHO = 30


def git(*args):
    return subprocess.run(['git', *args], check=True, capture_output=True, text=True).stdout


def player_lines(issue):
    out = subprocess.run(['gh', 'api', f'repos/JaTynan/coa-wildcard-mystic/issues/{issue}'],
                         check=True, capture_output=True, text=True).stdout
    data = json.loads(out)
    lines = [line[2:].strip() for line in (data.get('body') or '').splitlines() if line.startswith('> ')]
    title = (data.get('title') or '').replace('[Player report]', '').strip()
    return [t.replace('​', '') for t in lines + [title] if len(t.replace('​', '')) >= MIN_ECHO]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--base', required=True)
    ap.add_argument('--head', default='HEAD')
    ap.add_argument('--issue', type=int)
    a = ap.parse_args()

    findings = []
    files = [f for f in git('diff', '--name-only', f'{a.base}...{a.head}').splitlines() if f]
    if not files:
        findings.append('no changed files')
    for name in files:
        if not any(p.match(name) for p in ALLOWED):
            findings.append(f'{name}: outside the gameplay paths, so not automatic')

    added = {}
    for name in files:
        diff = git('diff', '-U0', f'{a.base}...{a.head}', '--', name)
        added[name] = [l[1:] for l in diff.splitlines() if l.startswith('+') and not l.startswith('+++')]
    for name, lines in added.items():
        rule = PATCH_FORBIDDEN if name.startswith('patches/') else SQL_FORBIDDEN if name.endswith('.sql') else None
        for line in lines if rule else []:
            if name.endswith('.sql') and line.lstrip().startswith('--'):
                continue
            hit = rule.search(line)
            if hit:
                findings.append(f'{name}: "{hit.group(0)}" in an added line: {line.strip()[:100]}')

    if a.issue:
        echoes = player_lines(a.issue)
        message = git('log', '--format=%B', f'{a.base}..{a.head}')
        targets = [(n, l) for n, ls in added.items() for l in ls] + [('commit message', l) for l in message.splitlines()]
        for text in echoes:
            for where, line in targets:
                if text in line:
                    findings.append(f'{where}: repeats the player\'s text "{text[:60]}"')

    for f in findings:
        print('FAIL ', f)
    print(f'{len(files)} file(s) checked, {len(findings)} finding(s).')
    return 1 if findings else 0


if __name__ == '__main__':
    sys.exit(main())
