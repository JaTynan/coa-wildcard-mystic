"""Writes launcher/site/ability-status.json, how each ability and talent on the website's wiki is doing, from the
ability ledger (docs/audits/ability-ledger.csv). The statuses are the Mystic Enchants' own (enchant_status.py), plus unsure:

- confirmed: passed an in-game test (the ledger has no such record yet, so nothing is listed as confirmed).
- restored: we fixed or rebuilt it; not confirmed in game yet.
- feedback: should work by our check of the server code; nobody has confirmed it.
- unsure: our check of the server code could not tell; it needs an in-game test.
- broken: known not to work or only partly, and not fixed yet.

Run after changing the ledger, from the repository root: python3 -I scripts/ability_status.py
--check fails if the file is out of date.
"""
import argparse
import csv
import json
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEDGER = ROOT / 'docs' / 'audits' / 'ability-ledger.csv'
OUT = ROOT / 'launcher' / 'site' / 'ability-status.json'


def status_of(row):
    audit, triage = row['audit'].strip(), row['triage'].strip()
    if triage == 'IN-PR':
        return 'restored'
    if triage == 'ALREADY-OK' or audit.startswith('complete'):
        return 'feedback'
    if audit == 'cannot tell':
        return 'unsure'
    return 'broken'


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--check', action='store_true', help='check only; fail if the JSON is out of date')
    args = parser.parse_args()
    with open(LEDGER, encoding='utf-8-sig', newline='') as ledger:
        statuses = {row['entry']: status_of(row) for row in csv.DictReader(ledger)}
    text = json.dumps({'statuses': statuses}, separators=(',', ':')).replace(',"', ',\n"') + '\n'
    if args.check:
        if not OUT.is_file() or OUT.read_text(encoding='utf-8') != text:
            sys.exit(f'{OUT.relative_to(ROOT)} is out of date: run python3 -I scripts/ability_status.py')
    else:
        OUT.write_text(text, encoding='utf-8')
    print(f'{len(statuses)} abilities and talents:', ', '.join(f'{k} {n}' for k, n in sorted(Counter(statuses.values()).items())))


if __name__ == '__main__':
    main()
