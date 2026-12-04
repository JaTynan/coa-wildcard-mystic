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
    python3 -I tools/agents/wcme_index.py related <spell id>               what it triggers, what triggers it, rows that
                                                                          tie it to other spells, its scripts, and which
                                                                          spells change it (class masks) or it changes
    python3 -I tools/agents/wcme_index.py similar <spell id>               spells built the same way (same effects and
                                                                          proc flags), with their ledger triage: "broken
                                                                          the same way" candidates
    python3 -I tools/agents/wcme_index.py symbol <name>                    where a C++ function, class or spell script is
                                                                          defined, bound and called (core and patches)
    python3 -I tools/agents/wcme_index.py refresh                          re-read only our repo files (seconds) after a
                                                                          pull; the DBC and core part stays
    python3 -I tools/agents/wcme_index.py stats                            hit rate and output size of past lookups

Cost rules (docs/agents/context/ability-fix-playbook.md, "Lookups"): every command prints at most --limit lines (default
40) and says how many it left out; every lookup is logged to ~/.cache/wcme-index-log.tsv so "stats" can show whether
the index still pays for itself.

The index lives outside the repository (~/.cache/wcme-index.sqlite by default; --db to change). Cards print client
tooltip text for the agent to read: never paste it into the repository.
"""
import argparse, csv, json, os, re, sqlite3, struct, subprocess, sys, time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
DB = Path(os.environ.get('WCME_INDEX', Path.home() / '.cache' / 'wcme-index.sqlite'))
ID_RE = re.compile(r'(?<![\w.])-?(\d{4,8})(?![\w.])')
TABLE_RE = re.compile(r'(?:INSERT\s+(?:IGNORE\s+)?INTO|REPLACE\s+INTO|DELETE\s+(?:\w+\s+)?FROM|UPDATE)\s+`?(\w+)`?', re.I)
# SQL tables worth indexing: spell data and the CoA/our spell tables, not creatures, loot or spawns (most of the noise).
SPELL_TABLE = re.compile(r'spell|coa_|mystic|enchant|wcme|trainer|playercreateinfo', re.I)
# Tables whose rows tie one spell to another: two spell ids on one line of these become a "related" edge.
REL_TABLE = re.compile(r'^(spell_linked_spell|wcme_enchant_action|wcme_enchant_teach|coa_mystic_enchant_aura_link|'
                       r'coa_mystic_enchant_proc|wcme_enchant_override|spell_group|spell_ranks)$', re.I)
SCRIPT_ROW = re.compile(r"\(\s*'?(-?\d+)'?\s*,\s*'(\w+)'")
SCRIPT_DEF = re.compile(r'^\s*(?:class\s+(\w+)\s*(?:final\s*)?:\s*public\s+(?:\w+::)?(\w+)|Register\w*Script\w*\(\s*(\w+))')
FUNC_DEF = re.compile(r'^[\w:<>,\*&\s]*?\b(\w+)::(~?\w+)\s*\([^;]*$')
CHANGER_AURAS = {4, 42, 107, 108, 112, 231, 286}  # dummy, proc trigger, flat/pct modifier, class script, proc w/ value, periodic crit
LOG = Path.home() / '.cache' / 'wcme-index-log.tsv'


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
        CREATE TABLE meta (k TEXT PRIMARY KEY, v TEXT);
        CREATE TABLE sig (spell INTEGER PRIMARY KEY, sig TEXT, proc INT);
        CREATE INDEX sig_sig ON sig(sig, proc);
        CREATE TABLE fam (spell INTEGER PRIMARY KEY, fam INT, f0 INT, f1 INT, f2 INT);
        CREATE TABLE affect (spell INT, e INT, fam INT, m0 INT, m1 INT, m2 INT);
        CREATE INDEX affect_fam ON affect(fam);
        CREATE TABLE edge (src INT, dst INT, kind TEXT, file TEXT, line INT);
        CREATE INDEX edge_src ON edge(src); CREATE INDEX edge_dst ON edge(dst);
        CREATE TABLE script (spell INT, name TEXT, file TEXT, line INT);
        CREATE INDEX script_spell ON script(spell); CREATE INDEX script_name ON script(name);
        CREATE TABLE symbol (name TEXT, qual TEXT, kind TEXT, file TEXT, line INT);
        CREATE INDEX symbol_name ON symbol(name);''')
    sp = Dbc(dbc / 'Spell.dbc')
    rows, sigs, fams, affects, edges = [], [], [], [], []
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
            if u[116 + e]:
                edges.append((u[0], u[116 + e], f'triggers (effect {e})', 'dbc', 0))
            # Only auras that change, fire from, or script other spells by class mask; most effects carry a mask anyway.
            if u[95 + e] in CHANGER_AURAS and (u[122 + 3 * e] or u[123 + 3 * e] or u[124 + 3 * e]):
                affects.append((u[0], e, u[208], u[122 + 3 * e], u[123 + 3 * e], u[124 + 3 * e]))
        sigs.append((u[0], ';'.join(f'{x["effect"]}.{x["aura"]}' for x in effects), u[34]))
        if u[208]:
            fams.append((u[0], u[208], u[209], u[210], u[211]))
        rows.append((u[0], sp.text(u[136]), sp.text(u[153]), u[208], f'{u[209]:x},{u[210]:x},{u[211]:x}', u[34], u[35],
                     u[36], ','.join(f'{x:x}' for x in u[4:12]), json.dumps(effects, separators=(',', ':')),
                     sp.text(u[170])))
    db.executemany('INSERT INTO spell VALUES (?,?,?,?,?,?,?,?,?,?,?)', rows)
    db.executemany('INSERT INTO sig VALUES (?,?,?)', sigs)
    db.executemany('INSERT INTO fam VALUES (?,?,?,?,?)', fams)
    db.executemany('INSERT INTO affect VALUES (?,?,?,?,?,?)', affects)
    db.executemany('INSERT INTO edge VALUES (?,?,?,?,?)', edges)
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
    roots = repo_roots()
    if core:
        roots += [(core / 'data' / 'sql', 'core'), (core / 'src' / 'server', 'core'), (core / 'modules', 'core')]
    n = scan(db, roots, known, core)
    db.executemany('INSERT INTO meta VALUES (?,?)', [('dbc', str(dbc)), ('core', str(core or '')),
                                                     ('repo_head', repo_head())])
    db.commit()
    print(f'{len(rows)} spells, {len(src)} source rows, {n} references, {len(edges)} trigger links -> {DB}')


def repo_roots():
    return [(REPO / 'sql', 'repo'), (REPO / 'patches', 'repo'), (REPO / 'enchants', 'repo')]


def repo_head():
    try:
        return subprocess.run(['git', '-C', str(REPO), 'log', '-1', '--format=%H', '--', 'sql', 'patches', 'enchants'],
                              capture_output=True, text=True, timeout=20).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return ''


def scan(db, roots, known, core):
    """Read SQL, C++ and patch files once: id references, spell-to-spell rows, script bindings and C++ definitions."""
    refs, edges, scripts, symbols = [], [], [], []
    for root, tag in roots:
        if not root.exists():
            continue
        for p in root.rglob('*'):
            if not p.is_file() or p.suffix.lower() not in ('.sql', '.cpp', '.h', '.ps1', '.patch', '.csv', '.hpp'):
                continue
            if tag == 'core' and {'old', 'archive'} & set(p.relative_to(root).parts):
                continue  # core SQL history that is never applied: noise only
            try:
                lines = p.read_text(encoding='utf-8', errors='replace').splitlines()
            except OSError:
                continue
            rel = f'{tag}:{p.relative_to(root.parent if tag == "repo" else core)}'
            sql = p.suffix.lower() == '.sql'
            code = p.suffix.lower() in ('.cpp', '.h', '.hpp', '.patch', '.ps1')
            table = ''
            for n, line in enumerate(lines, 1):
                if code:
                    m = SCRIPT_DEF.match(line)
                    if m:
                        nm = m.group(1) or m.group(3)
                        symbols.append((nm, m.group(2) or 'registered', 'script' if m.group(3) else 'class', rel, n))
                    m = FUNC_DEF.match(line)
                    if m and not line.lstrip().startswith(('//', 'return', 'if', 'else', '*')):
                        symbols.append((m.group(2), f'{m.group(1)}::{m.group(2)}', 'function', rel, n))
                if sql:
                    m = TABLE_RE.search(line)
                    if m:
                        table = m.group(1)
                    if not SPELL_TABLE.search(table):
                        continue
                if sql and 'spell_script_names' in table.lower():
                    for sid, nm in SCRIPT_ROW.findall(line):
                        scripts.append((int(sid), nm, rel, n))  # negative = every rank of that spell
                found = [int(x) for x in ID_RE.findall(line)]
                ids = {i for i in found if i in known}
                if not ids:
                    continue
                t = line.strip()[:160]
                refs.extend((i, rel, n, t) for i in ids)
                if sql and REL_TABLE.match(table):
                    order = [i for i in dict.fromkeys(found) if i in known]
                    edges.extend((order[0], d, table, rel, n) for d in order[1:])
    db.executemany('INSERT INTO ref VALUES (?,?,?,?)', refs)
    db.executemany('INSERT INTO edge VALUES (?,?,?,?,?)', edges)
    db.executemany('INSERT INTO script VALUES (?,?,?,?)', scripts)
    db.executemany('INSERT INTO symbol VALUES (?,?,?,?,?)', symbols)
    return len(refs)


def refresh(args):
    """Re-read our own files only; the DBC and core parts are unchanged between pulls."""
    db = connect(check=False)
    for t in ('ref', 'edge', 'script', 'symbol'):
        db.execute(f"DELETE FROM {t} WHERE file LIKE 'repo:%'")
    known = {i for (i,) in db.execute('SELECT id FROM spell')}
    core = db.execute("SELECT v FROM meta WHERE k='core'").fetchone()[0]
    n = scan(db, repo_roots(), known, Path(core) if core else None)
    db.execute("INSERT OR REPLACE INTO meta VALUES ('repo_head', ?)", (repo_head(),))
    db.commit()
    print(f'Re-read our files: {n} references.')


def connect(check=True):
    if not DB.exists():
        raise SystemExit(f'No index at {DB}: run "build" first (see --help).')
    db = sqlite3.connect(DB)
    if check:
        built = (db.execute("SELECT v FROM meta WHERE k='repo_head'").fetchone() or [''])[0]
        now = repo_head()
        if built and now and built != now:
            print(f'NOTE: our sql/patches/enchants changed since the index was built: run "refresh" (seconds).')
    return db


class Out:
    """Caps output at --limit lines, says what it left out, and logs the lookup for "stats"."""
    def __init__(self, args):
        self.limit = args.limit or (120 if args.cmd == 'card' else 40)
        self.full, self.n, self.cut, self.args = args.full, 0, 0, args

    def __call__(self, *parts):
        for line in ' '.join(str(p) for p in parts).split('\n'):
            if self.full or self.n < self.limit:
                print(line); self.n += 1
            else:
                self.cut += 1

    def done(self, hit=True):
        if self.cut:
            print(f'... {self.cut} more lines left out (--full, or --limit N)')
        try:
            LOG.parent.mkdir(parents=True, exist_ok=True)
            with open(LOG, 'a', encoding='utf-8') as f:
                f.write(f'{int(time.time())}\t{self.args.cmd}\t{getattr(self.args, "key", "")}\t{self.n}\t{self.cut}\t'
                        f'{"hit" if hit else "miss"}\n')
        except OSError:
            pass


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
    out = Out(args)
    key = int(args.key)
    led = ledger_row(key)
    sid = int(led['first_spell']) if led and led['first_spell'] else key
    if led:
        out(f'ENTRY {led["entry"]} {led["name"]} ({led["kind"]}, {led["class"]}) audit: {led["audit"]}')
        for k in ('triage', 'triage_detail'):
            if led.get(k):
                out(f'  {k}: {led[k]}')
        out(f'  note: {led["audit_note"][:600]}')
        if led.get('fix'):
            out(f'  fix: {led["fix"][:300]}')
    name = db.execute('SELECT name, tooltip FROM spell WHERE id=?', (sid,)).fetchone()
    if not name:
        out(f'{sid} is not in Spell.dbc'); out.done(False); return
    out(f'TOOLTIP ({sid}, do not copy into the repo): {name[1][:500]}')
    ids = [i for (i,) in db.execute('SELECT id FROM spell WHERE name=? ORDER BY id', (name[0],))]
    first = db.execute('SELECT first FROM rank WHERE spell=?', (sid,)).fetchone()
    chain = [s for (s,) in db.execute('SELECT spell FROM rank WHERE first=? ORDER BY rank', (first[0],))] if first else [sid]
    out(f'RANK CHAIN of {sid}: {chain}')
    out(f'SAME-NAME SPELLS "{name[0]}" ({len(ids)}):')
    for i in ids[:args.max]:
        out(spell_line(db, i))
    if len(ids) > args.max:
        out(f'  ... {len(ids) - args.max} more (name "{name[0]}")')
    trig = set()
    for i in chain:
        for (eff,) in db.execute('SELECT effects FROM spell WHERE id=?', (i,)):
            trig |= {e['trigger'] for e in json.loads(eff) if e['trigger']}
    if trig:
        out('TRIGGERED SPELLS:')
        for t in sorted(trig)[:8]:
            out(spell_line(db, t))
    out(f'WHERE {sid} AND ITS RANKS ARE NAMED:')
    for i in chain[:4]:
        out(f'  {i}:'); out('\n'.join(refs_of(db, i, args.refs)) or '    (nowhere)')
    out.done()


def where(args):
    db, out = connect(), Out(args)
    rows = refs_of(db, int(args.key), 10000)
    out('\n'.join(rows) or '(nowhere)'); out.done(bool(rows))


def name(args):
    db, out = connect(), Out(args)
    hit = False
    for i, r, s in db.execute('SELECT s.id, s.rank, (SELECT group_concat(how, "; ") FROM source WHERE spell=s.id) '
                              'FROM spell s WHERE name=? ORDER BY id', (args.name,)):
        out(i, f'[{r}]', s or 'not obtainable (no advancement, skill line or enchant row)'); hit = True
    out.done(hit)


def nm(db, sid):
    r = db.execute('SELECT name, rank FROM spell WHERE id=?', (sid,)).fetchone()
    obt = db.execute('SELECT 1 FROM source WHERE spell=? LIMIT 1', (sid,)).fetchone()
    return (f'{sid} {r[0]}' + (f' [{r[1]}]' if r[1] else '') + ('' if obt else ' (not obtainable)')) if r else f'{sid} (not in Spell.dbc)'


def ledger_by_spell():
    out = {}
    for r in csv.DictReader(open(REPO / 'docs' / 'audits' / 'ability-ledger.csv', encoding='utf-8')):
        if r.get('first_spell'):
            out.setdefault(int(r['first_spell']), r)
    return out


def related(args):
    db, out = connect(), Out(args)
    sid = int(args.key)
    out(f'RELATED TO {nm(db, sid)}')
    for title, q in (('TRIGGERS / LINKS TO', 'SELECT dst, kind, file, line FROM edge WHERE src=? ORDER BY kind'),
                     ('TRIGGERED / LINKED BY', 'SELECT src, kind, file, line FROM edge WHERE dst=? ORDER BY kind')):
        rows = db.execute(q, (sid,)).fetchall()
        out(f'{title} ({len(rows)}):')
        for o, kind, f, n in rows[:args.each]:
            out(f'  {nm(db, o)}  via {kind}' + (f' ({f}:{n})' if f != 'dbc' else ''))
        if len(rows) > args.each:
            out(f'  ... {len(rows) - args.each} more')
    first = (db.execute('SELECT first FROM rank WHERE spell=?', (sid,)).fetchone() or [sid])[0]
    rows = db.execute('SELECT name, file, line FROM script WHERE spell IN (?, ?)', (sid, -first)).fetchall()
    out(f'SCRIPTS BOUND ({len(rows)}; a negative id in the row means every rank):')
    for name_, f, n in rows:
        d = db.execute("SELECT file, line FROM symbol WHERE name=? AND kind IN ('class','script') ORDER BY kind LIMIT 1",
                       (name_,)).fetchone()
        out(f'  {name_}  bound at {f}:{n}' + (f'; code at {d[0]}:{d[1]}' if d else '; code not found'))
    fam = db.execute('SELECT fam, f0, f1, f2 FROM fam WHERE spell=?', (sid,)).fetchone()
    if fam:
        rows = db.execute('SELECT DISTINCT a.spell FROM affect a WHERE a.fam=? AND ((a.m0 & ?)!=0 OR (a.m1 & ?)!=0 OR '
                          '(a.m2 & ?)!=0) AND a.spell IN (SELECT spell FROM source)', fam).fetchall()
        out(f'CHANGED BY (obtainable spells whose class mask covers it, family {fam[0]}) ({len(rows)}):')
        for (o,) in rows[:args.each]:
            out(f'  {nm(db, o)}')
        if len(rows) > args.each:
            out(f'  ... {len(rows) - args.each} more')
    mine = db.execute('SELECT fam, m0, m1, m2 FROM affect WHERE spell=?', (sid,)).fetchall()
    if mine:
        hits = set()
        for f, a, b, c in mine:
            hits |= {o for (o,) in db.execute('SELECT spell FROM fam WHERE fam=? AND ((f0 & ?)!=0 OR (f1 & ?)!=0 OR '
                                               '(f2 & ?)!=0) AND spell IN (SELECT spell FROM source)', (f, a, b, c))}
        out(f'CHANGES (obtainable spells its class mask covers) ({len(hits)}):')
        for o in sorted(hits)[:args.each]:
            out(f'  {nm(db, o)}')
        if len(hits) > args.each:
            out(f'  ... {len(hits) - args.each} more')
    out.done()


def similar(args):
    db, out = connect(), Out(args)
    sid = int(args.key)
    row = db.execute('SELECT sig, proc FROM sig WHERE spell=?', (sid,)).fetchone()
    if not row or not row[0]:
        out(f'{sid}: no effects to compare'); out.done(False); return
    led = ledger_by_spell()
    rows = [o for (o,) in db.execute('SELECT spell FROM sig WHERE sig=? AND proc=? AND spell<>? AND spell IN '
                                     '(SELECT spell FROM source) ORDER BY spell', (row[0], row[1], sid))]
    out(f'SAME BUILD AS {nm(db, sid)}: effects.auras {row[0]}, proc flags {row[1]:x}; {len(rows)} obtainable spells')
    rows.sort(key=lambda o: (o not in led, o))
    for o in rows[:args.each * 2]:
        r = led.get(o)
        out(f'  {nm(db, o)}' + (f'  ledger {r["entry"]}: {r["audit"]}' + (f', triage {r["triage"]}' if r.get('triage') else '')
                                if r else ''))
    out.done(bool(rows))


def symbol(args):
    db, out = connect(), Out(args)
    key = args.key
    rows = db.execute('SELECT qual, kind, file, line FROM symbol WHERE name=? ORDER BY kind, file', (key,)).fetchall()
    out(f'DEFINED ({len(rows)}):')
    for q, k, f, n in rows[:args.each]:
        out(f'  {k} {q}  {f}:{n}')
    binds = db.execute('SELECT spell, file, line FROM script WHERE name=?', (key,)).fetchall()
    if binds:
        out(f'BOUND TO SPELLS ({len(binds)}):')
        for s_, f, n in binds[:args.each]:
            out(f'  {nm(db, abs(s_))}' + (' (every rank)' if s_ < 0 else '') + f'  at {f}:{n}')
    core = (db.execute("SELECT v FROM meta WHERE k='core'").fetchone() or [''])[0]
    paths = [str(p) for p in ([Path(core) / 'src' / 'server', Path(core) / 'modules'] if core else []) + [REPO / 'patches']
             if p.exists()]
    used = []
    if paths:
        try:
            r = subprocess.run(['rg', '-n', '-w', '-F', '--no-heading', '-g', '!*.sql', key] + paths,
                               capture_output=True, text=True, timeout=60)
            defs = {(f, n) for _, _, f, n in rows}
            for line in r.stdout.splitlines():
                f, n, t = line.split(':', 2)
                tag = f'core:{os.path.relpath(f, core)}' if core and f.startswith(core) else f'repo:{os.path.relpath(f, REPO)}'
                if (tag, int(n)) not in defs:
                    used.append(f'  {tag}:{n}  {t.strip()[:120]}')
        except (OSError, subprocess.SubprocessError, ValueError):
            out('  (ripgrep not available: use the locator agent)')
    out(f'USED ({len(used)} lines):')
    for u in used[:args.each]:
        out(u)
    if len(used) > args.each:
        out(f'  ... {len(used) - args.each} more (raise --each)')
    out.done(bool(rows or binds or used))


def stats(args):
    if not LOG.exists():
        print('No lookups logged yet.'); return
    by = {}
    for line in open(LOG, encoding='utf-8'):
        p = line.rstrip('\n').split('\t')
        if len(p) < 6:
            continue
        b = by.setdefault(p[1], [0, 0, 0, 0])
        b[0] += 1; b[1] += p[5] == 'hit'; b[2] += int(p[3]); b[3] += int(p[4]) > 0
    print('command  lookups  hit%  avg lines  cut%')
    for k, (n, h, l, c) in sorted(by.items()):
        print(f'{k:8} {n:7} {100 * h // n:5} {l // n:10} {100 * c // n:5}')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--db', help='index file (default ~/.cache/wcme-index.sqlite or $WCME_INDEX)')
    sub = ap.add_subparsers(dest='cmd', required=True)
    b = sub.add_parser('build'); b.add_argument('--dbc', required=True); b.add_argument('--core'); b.set_defaults(fn=build)
    common = argparse.ArgumentParser(add_help=False)
    common.add_argument('--limit', type=int, help='most lines to print (default 40; card 120)')
    common.add_argument('--full', action='store_true', help='print everything')
    common.add_argument('--each', type=int, default=8, help='most items per section (default 8)')
    c = sub.add_parser('card', parents=[common]); c.add_argument('key'); c.add_argument('--max', type=int, default=25)
    c.add_argument('--refs', type=int, default=12); c.set_defaults(fn=card)
    for cmd, fn in (('where', where), ('related', related), ('similar', similar), ('symbol', symbol)):
        x = sub.add_parser(cmd, parents=[common]); x.add_argument('key'); x.set_defaults(fn=fn)
    n = sub.add_parser('name', parents=[common]); n.add_argument('name'); n.set_defaults(fn=name)
    sub.add_parser('refresh').set_defaults(fn=refresh)
    sub.add_parser('stats').set_defaults(fn=stats)
    a = ap.parse_args()
    if a.db:
        global DB
        DB = Path(a.db)
    a.fn(a)


if __name__ == '__main__':
    main()
