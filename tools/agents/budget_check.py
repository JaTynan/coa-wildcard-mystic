#!/usr/bin/env python3
"""Size budget for everything agents load: CLAUDE.md, skill front pages and sections, agent files, context packs,
and the one-line descriptions of skills and agents.

Why (James, 4 Dec 2026): skills had grown to 25-44 KB each and loaded whole, so every session paid for text it did not
need. Front pages now hold routing and an index; detail lives in one file per section. This check keeps it that way.

    python3 -I tools/agents/budget_check.py          # report; exit 1 if anything is over budget
    python3 -I tools/agents/budget_check.py --all    # also list files within budget

When a file is over: move detail into a section or reference file and leave a one-line pointer. Raise a budget only
with a reason in EXCEPTIONS below and James's OK in the pull request.
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]

# (glob, budget in words, what it is)
BUDGETS = [
    ('CLAUDE.md', 400, 'standing instructions, loaded by every session'),
    ('.claude/skills/*/SKILL.md', 1300, 'skill front page: routing, start here, section index'),
    ('.claude/skills/*/references/sections/*.md', 2500, 'one skill section, read on demand'),
    ('.claude/skills/*/references/*.md', 6000, 'skill reference file, read on demand or searched'),
    ('.claude/agents/*.md', 1500, 'agent instructions, loaded by every run of that agent'),
    ('docs/agents/context/*.md', 1200, 'context pack, read by agents for one job'),
    ('docs/agents/*.md', 1000, 'agent operating docs'),
]

# path -> (budget, reason). Keep this list short.
EXCEPTIONS = {
    '.claude/skills/wildcard-debugging-playbook/SKILL.md':
        (2000, 'the first-five-minutes triage is the point of the skill and stays on the front page'),
    '.claude/skills/wildcard-settings-and-flags/references/settings-catalogue.md':
        (16000, 'generated catalogue of every setting: searched with grep, never read whole'),
    '.claude/skills/wildcard-debugging-playbook/references/symptom-table.md':
        (7500, 'symptom lookup table: searched with grep, never read whole'),
}


# (glob, budget in characters): a description is loaded by every session, whether or not the skill or agent is used
DESCRIPTIONS = [
    ('.claude/skills/*/SKILL.md', 250),
    ('.claude/agents/*.md', 250),
]
DESCRIPTION = re.compile(r'^description:\s*(.*)$', re.M)


def words(p):
    return len(p.read_text(encoding='utf-8', errors='replace').split())


def main():
    show_all = '--all' in sys.argv
    over, total = [], {}
    for pattern, budget, what in BUDGETS:
        for p in sorted(REPO.glob(pattern)):
            rel = str(p.relative_to(REPO))
            limit, why = EXCEPTIONS.get(rel, (budget, ''))
            n = words(p)
            total[what] = total.get(what, 0) + n
            if n > limit:
                over.append((rel, n, limit))
            elif show_all:
                print(f'ok    {n:6} / {limit:5}  {rel}' + (f'  ({why})' if why else ''))
    described = 0
    for pattern, budget in DESCRIPTIONS:
        for p in sorted(REPO.glob(pattern)):
            rel = str(p.relative_to(REPO))
            found = DESCRIPTION.search(p.read_text(encoding='utf-8', errors='replace'))
            n = len(found.group(1)) if found else 0
            described += n
            if n > budget or not found:
                over.append((rel + ' (description, characters)', n, budget))
            elif show_all:
                print(f'ok    {n:6} / {budget:5}  {rel} (description, characters)')
    for rel, n, limit in over:
        print(f'OVER  {n:6} / {limit:5}  {rel}')
    print('Totals (words): ' + '; '.join(f'{k}: {v}' for k, v in total.items()))
    print(f'Descriptions, loaded by every session (characters): {described}')
    print(f'{len(over)} file(s) over budget.' if over else 'All within budget.')
    return 1 if over else 0


if __name__ == '__main__':
    sys.exit(main())
