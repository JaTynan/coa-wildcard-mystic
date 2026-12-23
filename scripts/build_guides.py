"""Writes launcher/site/build-guides.json, the short guides shown under the example builds on the website's Build Planner
page (planner.html), from the guide files in docs/build-guides/ (one Markdown file per build, written by name).

Website guides are guidelines, not full builds (James, 10 Dec 2026): a playstyle line, stat priority, suggested
starting abilities, key talents, a few picks worth exploring, one open question and known problems. Players fill in
the rest. The bots' builds (scripts/bot_builds.py) stay separate and prescriptive.

Run by hand from the repository root after changing a guide, the ability ledger or enchant statuses:

  python3 -I scripts/build_guides.py --tooltips <site>/wildcard-tooltips.json
  python3 -I scripts/build_guides.py --check          (checks the guides and that the JSON is up to date; no writing)

--tooltips is the live site's wildcard-tooltips.json (F:\\wildcard-site on the VM). It decides which abilities can be
starting abilities; without it the ledger's level 1 abilities stand in (a few of those can't start), and the script says so.

Names are looked up in docs/audits/ability-ledger.csv (abilities and talents) and launcher/site/enchant-status.json
(enchants). A name shared by several entries takes its class in brackets, for example
"Two-Handed Weapon Specialization (Warrior)"; an enchant name shared by several qualities takes the quality.

"Heads up" lines are written in the guide file, and the script adds one for every pick in the guide or the build's core
that the ledger lists as broken, partly working or doubled (a fixed one, triage IN-PR, says it is untested; ALREADY-OK
says nothing), and every enchant the status file lists as broken. A written line that names the pick replaces the
automatic one. Every example build needs a guide: --check fails if one has none.

Guide file layout (the order of the lines does not matter; "Start with" holds at most 4, "How it plays" at most 3):

  # <build name exactly as on the website>
  Plays: <one sentence>
  Stats: <stat> > <stat> > <stat>
  Start with: <ability>, <ability>, ...
  Key talents: <talent>, <talent>, ...
  Worth exploring: <ability or talent>, ...
  Enchants: <enchant>, ...
  Try: <one open question>
  Sources: <where the guide comes from; not shown on the site>

  ## How it plays
  - <tip>

  ## Heads up
  - <known problem, in players' words>
"""
import argparse
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GUIDES = ROOT / 'docs' / 'build-guides'
LEDGER = ROOT / 'docs' / 'audits' / 'ability-ledger.csv'
ENCHANTS = ROOT / 'launcher' / 'site' / 'enchant-status.json'
BUILDS = ROOT / 'launcher' / 'site' / 'builds.json'
OUT = ROOT / 'launcher' / 'site' / 'build-guides.json'
FIELDS = {'plays': 'Plays', 'stats': 'Stats', 'start': 'Start with', 'talents': 'Key talents',
          'explore': 'Worth exploring', 'enchants': 'Enchants', 'try': 'Try', 'sources': 'Sources'}
SECTIONS = {'how it plays': 'tips', 'heads up': 'watch'}
CLASS_NAMES = {'DeathKnight': 'Death Knight'}
QUALITIES = ['Legendary', 'Epic', 'Rare', 'Uncommon']
LIMITS = {'start': 4, 'tips': 3, 'plays': 1}


def key(name):
    return re.sub(r'\s+', '', name).lower()


def load_entries():
    entries = {}
    for row in csv.DictReader(LEDGER.open(encoding='utf-8')):
        row['id'] = int(row['entry'])
        entries.setdefault(key(row['name']), []).append(row)
    return entries


def load_enchants():
    enchants = {}
    for e in json.loads(ENCHANTS.read_text(encoding='utf-8'))['enchants']:
        enchants.setdefault(key(e['name']), []).append(e)
    for found in enchants.values():
        found.sort(key=lambda e: QUALITIES.index(e['quality']) if e['quality'] in QUALITIES else 9)
    return enchants


def load_starters(path):
    if not path:
        return None
    pool = json.loads(Path(path).read_text(encoding='utf-8'))
    return {e['id'] for e in pool['entries'] if e.get('starter') and not e['talent']}


def split_qualifier(name):
    match = re.fullmatch(r'(.+?)\s*\(([^)]+)\)', name.strip())
    return (match.group(1), match.group(2)) if match else (name.strip(), '')


def resolve_entry(name, entries, where, problems, kinds):
    base, qualifier = split_qualifier(name)
    if [row for row in entries.get(key(name), []) if row['kind'] in kinds]:
        base, qualifier = name, ''
    found = [row for row in entries.get(key(base), []) if row['kind'] in kinds]
    if qualifier:
        found = [row for row in found if key(CLASS_NAMES.get(row['class'], row['class'])) == key(qualifier)
                 or key(row['tab']) == key(qualifier)]
    if not found:
        problems.append(f'{where}: no {" or ".join(sorted(kinds)).lower()} named "{name}"')
        return None
    if len(found) > 1:
        options = ', '.join(f'{base} ({CLASS_NAMES.get(r["class"], r["class"])})' for r in found)
        problems.append(f'{where}: "{name}" is ambiguous, write one of: {options}')
        return None
    return found[0]


def resolve_enchant(name, enchants, where, problems):
    base, quality = split_qualifier(name)
    found = enchants.get(key(base), [])
    if quality:
        found = [e for e in found if key(e['quality']) == key(quality)]
    if not found:
        problems.append(f'{where}: no enchant named "{name}"')
        return None
    return found[0]


def parse(path):
    guide = {'tips': [], 'watch': []}
    section = None
    for number, line in enumerate(path.read_text(encoding='utf-8').splitlines(), 1):
        text = line.strip()
        if not text:
            continue
        if text.startswith('# '):
            guide['name'] = text[2:].strip()
        elif text.startswith('## '):
            section = SECTIONS.get(text[3:].strip().lower())
            if section is None:
                raise ValueError(f'{path.name}:{number}: unknown section "{text[3:].strip()}"')
        elif text.startswith('- ') and section:
            guide[section].append(text[2:].strip())
        elif ':' in text and not section:
            label, value = (part.strip() for part in text.split(':', 1))
            field = next((f for f, l in FIELDS.items() if l.lower() == label.lower()), None)
            if field is None:
                raise ValueError(f'{path.name}:{number}: unknown line "{label}"')
            guide[field] = value
        else:
            raise ValueError(f'{path.name}:{number}: cannot read "{text}"')
    return guide


def names(value, separator=','):
    return [part.strip() for part in (value or '').split(separator) if part.strip()]


def problem_kind(row):
    audit = row['audit'].split(' (')[0]
    if audit == 'doubled':
        return 'doubled'
    if audit not in ('broken', 'partial') or row['triage'] == 'ALREADY-OK':
        return ''
    return 'fixed' if row['triage'] == 'IN-PR' else audit


PROBLEM_LINES = {
    'broken': ("{} doesn't work yet.", "These don't work yet: {}."),
    'partial': ('{} only partly works.', 'These only partly work: {}.'),
    'fixed': ("{} was just fixed and hasn't been tested in game yet.", "Just fixed, not tested in game yet: {}."),
    'doubled': ('{} applies part of its effect twice for now, so expect it to get weaker.',
                'These apply part of their effect twice for now, so expect them to get weaker: {}.'),
}


def join_names(names):
    return names[0] if len(names) == 1 else ', '.join(names[:-1]) + ' and ' + names[-1]


def build(starters):
    entries, enchants = load_entries(), load_enchants()
    builds = {b['name']: b for b in json.loads(BUILDS.read_text(encoding='utf-8'))['builds']}
    by_id = {row['id']: row for rows in entries.values() for row in rows}
    problems, guides = [], {}
    for path in sorted(GUIDES.glob('*.md')):
        if path.name.lower() == 'readme.md':
            continue
        try:
            g = parse(path)
        except ValueError as error:
            problems.append(str(error))
            continue
        where = path.name
        name = g.get('name', '')
        if name not in builds:
            problems.append(f'{where}: "{name}" is not an example build in builds.json')
            continue
        if name in guides:
            problems.append(f'{where}: a second guide for "{name}"')
            continue
        for field in ('plays', 'stats', 'start', 'talents'):
            if not g.get(field):
                problems.append(f'{where}: missing "{FIELDS[field]}"')
        if len(g['tips']) > LIMITS['tips']:
            problems.append(f'{where}: How it plays has {len(g["tips"])} tips, at most {LIMITS["tips"]}')
        start = [resolve_entry(n, entries, where, problems, {'Ability', 'TalentAbility'}) for n in names(g.get('start'))]
        talents = [resolve_entry(n, entries, where, problems, {'Talent'}) for n in names(g.get('talents'))]
        explore = [resolve_entry(n, entries, where, problems, {'Ability', 'Talent', 'TalentAbility'})
                   for n in names(g.get('explore'))]
        chosen = [resolve_enchant(n, enchants, where, problems) for n in names(g.get('enchants'))]
        start, talents, explore, chosen = ([x for x in xs if x] for xs in (start, talents, explore, chosen))
        if len(start) > LIMITS['start']:
            problems.append(f'{where}: {len(start)} starting abilities, at most {LIMITS["start"]}')
        for row in start:
            eligible = row['id'] in starters if starters is not None else (
                row['level'] == '1' and row['kind'] == 'Ability')
            if not eligible:
                problems.append(f'{where}: {row["name"]} cannot be a starting ability')
        watch = list(g['watch'])
        core = [by_id[i] for i in builds[name]['core'] + builds[name]['support'] if i in by_id]
        grouped = {kind: [] for kind in PROBLEM_LINES}
        for row in [*start, *talents, *explore, *core]:
            kind = problem_kind(row)
            if kind and row['name'] not in grouped[kind] and not any(key(row['name']) in key(line) for line in watch):
                grouped[kind].append(row['name'])
        for kind, found in grouped.items():
            if found:
                one, many = PROBLEM_LINES[kind]
                watch.append(one.format(found[0]) if len(found) == 1 else many.format(join_names(found)))
        for e in chosen:
            if e['status'] == 'broken' and not any(key(e['name']) in key(line) for line in watch):
                watch.append(f"{e['name']} ({e['quality']} enchant) doesn't work yet.")
        guides[name] = {'plays': g['plays'], 'stats': names(g['stats'], '>'),
                        'start': [r['id'] for r in start], 'talents': [r['id'] for r in talents],
                        'tips': g['tips'], 'explore': [r['id'] for r in explore],
                        'enchants': [e['spell'] for e in chosen], 'try': g.get('try', ''), 'watch': watch}
    return {'guides': {n: guides[n] for n in builds if n in guides}}, problems, sorted(set(builds) - set(guides))


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n\n')[0])
    parser.add_argument('--tooltips', help="the live site's wildcard-tooltips.json")
    parser.add_argument('--check', action='store_true', help='check only; fail if the JSON is out of date')
    args = parser.parse_args()
    starters = load_starters(args.tooltips)
    if starters is None:
        print('No --tooltips: level 1 abilities stand in for starting abilities.', file=sys.stderr)
    data, problems, missing = build(starters)
    for problem in problems:
        print('problem:', problem, file=sys.stderr)
    if missing:
        problems.append(f'{len(missing)} example builds have no guide: {", ".join(missing)}')
        print('problem:', problems[-1], file=sys.stderr)
    text = json.dumps(data, indent=1, ensure_ascii=False) + '\n'
    if args.check:
        current = OUT.read_text(encoding='utf-8') if OUT.exists() else ''
        if current != text:
            problems.append(f'{OUT.relative_to(ROOT)} is out of date: run scripts/build_guides.py')
            print('problem:', problems[-1], file=sys.stderr)
        sys.exit(1 if problems else 0)
    if problems:
        sys.exit(f'{len(problems)} problems; nothing written')
    OUT.write_text(text, encoding='utf-8')
    print(f'{len(data["guides"])} guides written to {OUT.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
