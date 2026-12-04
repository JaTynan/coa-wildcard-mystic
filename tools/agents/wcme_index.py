#!/usr/bin/env python3
"""Fact index for agents fixing abilities, talents and enchants: one build, then short answers instead of grepping.

Why: most of a fix batch's cost was each agent rediscovering the same facts (spell effects, every copy of an ability,
which copies a player can get, where an id is used in the core and in our files). This builds those once into a local
SQLite file and prints them as a short "card".

Build (once per session, about a minute):
    python3 -I tools/agents/wcme_index.py build --dbc "<client>/Data/dbc" --core <CoA core checkout at the pinned commit>
      --dbc   the client's DBC folder (stage it from the VM: C:\\Games\\CoA Server\\Data\\dbc, or F:\\CoAClient)
      --core  the core at the release the server runs; preflight.py running --keep leaves one in its workspace (core/)
Query:
    python3 -I tools/agents/wcme_index.py card <ledger entry | spell id>   everything an agent needs about one entry
    python3 -I tools/agents/wcme_index.py where <spell id>                 every line in core and repo that names it
    python3 -I tools/agents/wcme_index.py name "<spell name>"              ids with that exact name, with rank text

The index lives outside the repository (~/.cache/wcme-index.sqlite by default; --db to change). Cards print client
tooltip text for the agent to read: never paste it into the repository.
"""
import argparse, csv, json, os, re, sqlite3, struct, sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
DB = Path(os.environ.get('WCME_INDEX', Path.home() / '.cache' / 'wcme-index.sqlite'))
ID_RE = re.compile(r'(?<![\w.])-?(\d{4,8})(?![\w.])')
TABLE_RE = re.compile(r'(?:INSERT\s+(?:IGNORE\s+)?INTO|REPLACE\s+INTO|DELETE\s+(?:\w+\s+)?FROM|UPDATE)\s+`?(\w+)`?', re.I)
# SQL tables worth indexing: spell data and the CoA/our spell tables, not creatures, loot or spawns (most of the noise).
SPELL_TABLE = re.compile(r'spell|coa_|mystic|enchant|wcme|trainer|playercreateinfo', re.I)


class Dbc:
    def __init__(self, path):
        self.data = Path(path).read_bytes()
        if self.data[:4] != b'WDBC':
            raise SystemExit(f'{path} is not a DBC file')
        self.count, self.fields, self.size, self.slen = struct.unpack_from('<4I', self.data, 4)
        self.strings = 20 + self.count * self.size

    def rows(self):
        for i in range(self.count):
            yield struct.unpack_from(f'<{self.size // 4}I', self.data, 20 + i * self.size)

    def floats(self, i):
        return struct.unpack_from(f'<{self.size // 4}f', self.data, 20 + i * self.size)

    def text(self, off):
        if not 0 < off < self.slen:
            return ''
        s = self.strings + off
        return self.data[s:self.data.index(b'\0', s)].decode('utf-8', 'replace')


def sig(x):
    return x - (1 << 32) if x >= 1 << 31 else x


def build(args):
    dbc = Path(args.dbc)
    core = Path(args.core) if args.core else None
    DB.parent.mkdir(parents=True, exist_ok=True)
    if DB.exists():
        DB.unlink()
    db = sqlite3.connect(DB)
    db.executescript('''
        CREATE TABLE spell (id INTEGER PRIMARY KEY, name TEXT, rank TEXT, family INT, flags TEXT, proc_flags INT,
            proc_chance INT, charges INT, attr TEXT, effects TEXT, tooltip TEXT);
        CREATE INDEX spell_name ON spell(name);
        CREATE TABLE rank (spell INTEGER PRIMARY KEY, first INT, rank INT);
        CREATE TABLE source (spell INT, how TEXT);
        CREATE INDEX source_spell ON source(spell);
        CREATE TABLE ref (id INT, file TEXT, line INT, text TEXT);
        CREATE INDEX ref_id ON ref(id);
        CREATE TABLE meta (k TEXT PRIMARY KEY, v TEXT);''')
    sp = Dbc(dbc / 'Spell.dbc')
    rows = []
    for i, u in enumerate(sp.rows()):
        f = sp.floats(i)
        effects = []
        for e in range(3):
            if not u[71 + e]:
                continue
            effects.append({'e': e, 'effect': u[71 + e], 'aura': u[95 + e], 'bp': sig(u[80 + e]) + 1, 'die': u[74 + e],
                            'per_level': round(f[77 + e], 3), 'misc': sig(u[110 + e]), 'miscB': sig(u[113 + e]),
                            'trigger': u[116 + e], 'amp': u[98 + e], 'targets': [u[86 + e], u[89 + e]],
                            'mask': f'{u[122 + 3 * e]:x},{u[123 + 3 * e]:x},{u[124 + 3 * e]:x}'})
        rows.append((u[0], sp.text(u[136]), sp.text(u[153]), u[208], f'{u[209]:x},{u[210]:x},{u[211]:x}', u[34], u[35],
                     u[36], ','.join(f'{x:x}' for x in u[4:12]), json.dumps(effects, separators=(',', ':')),
                     sp.text(u[170])))
    db.executemany('INSERT INTO spell VALUES (?,?,?,?,?,?,?,?,?,?,?)', rows)
    known = {r[0] for r in rows}
    db.executemany('INSERT OR IGNORE INTO rank VALUES (?,?,?)', ((r[2], r[1], r[3]) for r in Dbc(dbc / 'SpellRank.dbc').rows()))
    src = []
    adv = Dbc(dbc / 'CharacterAdvancement.dbc')
    for r in adv.rows():
        for s in r[2:7]:
            if s:
                src.append((s, f'CharacterAdvancement {r[0]}'))
    for r in Dbc(dbc / 'SkillLineAbility.dbc').rows():
        if r[2]:
            src.append((r[2], f'SkillLineAbility line {r[1]}'))
    for r in Dbc(dbc / 'MysticEnchant.dbc').rows():
        if r[1]:
            src.append((r[1], f'MysticEnchant {r[0]} classmask {r[13]}'))
    db.executemany('INSERT INTO source VALUES (?,?)', src)
    refs = []
    roots = [(REPO / 'sql', 'repo'), (REPO / 'patches', 'repo'), (REPO / 'enchants', 'repo')]
    if core:
        roots += [(core / 'data' / 'sql', 'core'), (core / 'src' / 'server', 'core'), (core / 'modules', 'core')]
    for root, tag in roots:
        if not root.exists():
            continue
        for p in root.rglob('*'):
            if not p.is_file() or p.suffix.lower() not in ('.sql', '.cpp', '.h', '.ps1', '.patch', '.csv', '.hpp'):
                continue
            try:
                lines = p.read_text(encoding='utf-8', errors='replace').splitlines()
            except OSError:
                continue
            rel = f'{tag}:{p.relative_to(root.parent if tag == "repo" else core)}'
            sql = p.suffix.lower() == '.sql'
            table = ''
            for n, line in enumerate(lines, 1):
                if sql:
                    m = TABLE_RE.search(line)
                    if m:
                        table = m.group(1)
                    if not SPELL_TABLE.search(table):
                        continue
                ids = {int(m) for m in ID_RE.findall(line)} & known
                if ids:
                    t = line.strip()[:160]
                    refs.extend((i, rel, n, t) for i in ids)
    db.executemany('INSERT INTO ref VALUES (?,?,?,?)', refs)
    db.executemany('INSERT INTO meta VALUES (?,?)', [('dbc', str(dbc)), ('core', str(core or ''))])
    db.commit()
    print(f'{len(rows)} spells, {len(src)} source rows, {len(refs)} references -> {DB}')


def connect():
    if not DB.exists():
        raise SystemExit(f'No index at {DB}: run "build" first (see --help).')
    return sqlite3.connect(DB)


def ledger_row(entry):
    for r in csv.DictReader(open(REPO / 'docs' / 'audits' / 'ability-ledger.csv', encoding='utf-8')):
        if r['entry'] == str(entry):
            return r
    return None


def spell_line(db, sid):
    r = db.execute('SELECT id,name,rank,family,flags,proc_flags,proc_chance,charges,effects FROM spell WHERE id=?',
                   (sid,)).fetchone()
    if not r:
        return f'  {sid}: NOT IN Spell.dbc'
    rk = db.execute('SELECT first,rank FROM rank WHERE spell=?', (sid,)).fetchone()
    srcs = [s for (s,) in db.execute('SELECT how FROM source WHERE spell=?', (sid,))]
    out = [f'  {r[0]} [{r[2]}] fam{r[3]} flags{r[4]} proc{r[5]:x}/{r[6]}%/ch{r[7]}'
           + (f' rank{rk[1]} of {rk[0]}' if rk else '') + (f' | from: {"; ".join(srcs[:3])}' if srcs else ' | from: none found')]
    for e in json.loads(r[8]):
        out.append(f'      e{e["e"]} eff{e["effect"]} aura{e["aura"]} bp{e["bp"]} misc{e["misc"]} trig{e["trigger"]}'
                   f' mask{e["mask"]} tgt{e["targets"]}' + (f' ppl{e["per_level"]}' if e['per_level'] else ''))
    return '\n'.join(out)


def refs_of(db, sid, limit):
    rows = db.execute('SELECT file,line,text FROM ref WHERE id=? ORDER BY file,line', (sid,)).fetchall()
    out = [f'    {f}:{n}  {t}' for f, n, t in rows[:limit]]
    if len(rows) > limit:
        out.append(f'    ... {len(rows) - limit} more (where {sid})')
    return out


def card(args):
    db = connect()
    key = int(args.key)
    led = ledger_row(key)
    sid = int(led['first_spell']) if led and led['first_spell'] else key
    if led:
        print(f'ENTRY {led["entry"]} {led["name"]} ({led["kind"]}, {led["class"]}) audit: {led["audit"]}')
        for k in ('triage', 'triage_detail'):
            if led.get(k):
                print(f'  {k}: {led[k]}')
        print(f'  note: {led["audit_note"][:600]}')
        if led.get('fix'):
            print(f'  fix: {led["fix"][:300]}')
    name = db.execute('SELECT name, tooltip FROM spell WHERE id=?', (sid,)).fetchone()
    if not name:
        print(f'{sid} is not in Spell.dbc'); return
    print(f'TOOLTIP ({sid}, do not copy into the repo): {name[1][:500]}')
    ids = [i for (i,) in db.execute('SELECT id FROM spell WHERE name=? ORDER BY id', (name[0],))]
    first = db.execute('SELECT first FROM rank WHERE spell=?', (sid,)).fetchone()
    chain = [s for (s,) in db.execute('SELECT spell FROM rank WHERE first=? ORDER BY rank', (first[0],))] if first else [sid]
    print(f'RANK CHAIN of {sid}: {chain}')
    print(f'SAME-NAME SPELLS "{name[0]}" ({len(ids)}):')
    for i in ids[:args.max]:
        print(spell_line(db, i))
    if len(ids) > args.max:
        print(f'  ... {len(ids) - args.max} more (name "{name[0]}")')
    trig = set()
    for i in chain:
        for (eff,) in db.execute('SELECT effects FROM spell WHERE id=?', (i,)):
            trig |= {e['trigger'] for e in json.loads(eff) if e['trigger']}
    if trig:
        print('TRIGGERED SPELLS:')
        for t in sorted(trig)[:8]:
            print(spell_line(db, t))
    print(f'WHERE {sid} AND ITS RANKS ARE NAMED:')
    for i in chain[:4]:
        print(f'  {i}:'); print('\n'.join(refs_of(db, i, args.refs)) or '    (nowhere)')


def where(args):
    db = connect()
    print('\n'.join(refs_of(connect(), int(args.id), 10000)) or '(nowhere)')


def name(args):
    db = connect()
    for i, r, s in db.execute('SELECT s.id, s.rank, (SELECT group_concat(how, "; ") FROM source WHERE spell=s.id) '
                              'FROM spell s WHERE name=? ORDER BY id', (args.name,)):
        print(i, f'[{r}]', s or 'not obtainable (no advancement, skill line or enchant row)')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--db', help='index file (default ~/.cache/wcme-index.sqlite or $WCME_INDEX)')
    sub = ap.add_subparsers(dest='cmd', required=True)
    b = sub.add_parser('build'); b.add_argument('--dbc', required=True); b.add_argument('--core'); b.set_defaults(fn=build)
    c = sub.add_parser('card'); c.add_argument('key'); c.add_argument('--max', type=int, default=25)
    c.add_argument('--refs', type=int, default=12); c.set_defaults(fn=card)
    w = sub.add_parser('where'); w.add_argument('id'); w.set_defaults(fn=where)
    n = sub.add_parser('name'); n.add_argument('name'); n.set_defaults(fn=name)
    a = ap.parse_args()
    if a.db:
        global DB
        DB = Path(a.db)
    a.fn(a)


if __name__ == '__main__':
    main()
