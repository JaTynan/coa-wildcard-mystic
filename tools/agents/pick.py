#!/usr/bin/env python3
"""Pick the next fix batch from the ledger by triage call.

    python3 -I tools/agents/pick.py --call DATA-PROC,DATA-ACTION --count 25 --out /tmp/batch.csv [--priority 1,2]
      [--class Warrior] [--exclude 36504,36515]

Writes the chosen ledger rows (only entries still broken, partial, doubled or cannot tell) in priority then entry
order, and prints their entries and names. Give the agent that file, not the ledger.
"""
import argparse, csv
from pathlib import Path

LEDGER = Path(__file__).resolve().parents[2] / 'docs' / 'audits' / 'ability-ledger.csv'
OPEN = ('broken', 'partial', 'doubled', 'cannot tell')

ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
ap.add_argument('--call', required=True, help='comma-separated triage calls')
ap.add_argument('--count', type=int, default=25)
ap.add_argument('--out', required=True)
ap.add_argument('--priority', default='')
ap.add_argument('--class', dest='cls', default='')
ap.add_argument('--exclude', default='')
a = ap.parse_args()
calls = {c.strip() for c in a.call.split(',')}
pri = {p for p in a.priority.split(',') if p}
excl = {e for e in a.exclude.split(',') if e}
rows = list(csv.DictReader(open(LEDGER, encoding='utf-8')))
pick = [r for r in rows if r['audit'] in OPEN and r.get('triage') in calls and r['entry'] not in excl
        and (not pri or r['priority'] in pri) and (not a.cls or r['class'] == a.cls)]
pick.sort(key=lambda r: (int(r['priority'] or 9), int(r['entry'])))
pick = pick[:a.count]
with open(a.out, 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(pick)
for r in pick:
    print(r['entry'], r['name'], r['triage'])
print(f'{len(pick)} rows -> {a.out}')
