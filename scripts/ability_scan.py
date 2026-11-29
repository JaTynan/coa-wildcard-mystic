"""Scan every Wildcard ability and talent and sort them by how likely they are to be broken (the ability ledger).

Usage: python3 scripts/ability_scan.py <server Data/dbc folder> <work folder>

The work folder must hold four lists made from a clone of the core at the commit the server runs and this repository:
  ssn.txt           every spell_script_names binding as "id,ScriptName" (from the core's and its modules' SQL and ours)
  code-ints.txt     every 4 to 7 digit number in the core's and modules' .cpp and .h files
  patch-ints.txt    the same for patches/
  oursql-ints.txt   the same for sql/enchants/
It writes ability-ledger.csv there. The spell data is client data: it is read, never copied; the ledger holds only
ids, names and the scan's own words. docs/audits/README.md explains the columns and what the scan cannot see.
"""
import struct,sys,csv,re,collections,os
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'launcher'/'tooltips'))
import wildcard_planner as wp
DBC=Path(sys.argv[1]); os.chdir(sys.argv[2])
def load(name):
    d=open(DBC/name,'rb').read(); magic,count,fields,size,strs=struct.unpack_from("<4s4I",d,0); base=20; sb=base+count*size
    def s(off):
        e=d.index(b'\0',sb+off); return d[sb+off:e].decode('utf8','replace')
    return {struct.unpack_from("<I",d,base+i*size)[0]:struct.unpack_from("<%dI"%fields,d,base+i*size) for i in range(count)},s
spell,ss=load('Spell.dbc')
rank_rows,_=load('SpellRank.dbc') if (DBC/'SpellRank.dbc').exists() else ({},None)
# SpellRank.dbc: find chains: rows hold (id, first, ...ranks?) -- layout unknown, so build chains by trying: each row lists spell ids
# SpellRank.dbc rows are (id, first spell of the chain, spell, rank number)
by_first=collections.defaultdict(set)
for r in rank_rows.values():
    if r[1] in spell and r[2] in spell: by_first[r[1]].update((r[1],r[2]))
chain_of={x:ids for ids in by_first.values() for x in ids}
bind=collections.defaultdict(set)
for l in open('ssn.txt'):
    a,b=l.strip().split(',',1); bind[int(a)].add(b)
ints=lambda f:{int(x) for x in open(f).read().split()}
code=ints('code-ints.txt'); patch=ints('patch-ints.txt'); oursql=ints('oursql-ints.txt')
NEED_EFF={3:'dummy effect',77:'script effect'}; NEED_AURA={4:'dummy aura',226:'periodic dummy aura',112:'class-script aura'}
STOCK_MAX=80864
def analyse(sid,depth=0,seen=None):
    seen=seen or set()
    if sid in seen: return [],[]
    seen.add(sid)
    r=spell.get(sid)
    if not r: return [('MISSING',f'spell {sid} is not in the server data')],[]
    notes=[];trig=[]
    effs=[(r[71+k],r[95+k],r[116+k]) for k in range(3)]
    if not any(e for e,_,_ in effs): notes.append(('EMPTY',f'{sid} has no effects'))
    for k,(e,a,t) in enumerate(effs):
        if e in NEED_EFF: notes.append(('NEEDS',f'{sid} effect {k}: {NEED_EFF[e]}'))
        if e in (6,27,35,65,128,129,143) and a in NEED_AURA: notes.append(('NEEDS',f'{sid} effect {k}: {NEED_AURA[a]}'))
        if t:
            if t not in spell: notes.append(('MISSING',f'{sid} effect {k} casts {t}, which is not in the server data'))
            else: trig.append(t)
    return notes,trig
def has_code(ids):
    for i in ids:
        if i in bind or -i in bind: return 'script bound'
    for i in ids:
        if i in code: return 'named in core code'
        if i in patch: return 'named in our patches'
    for i in ids:
        if i in oursql: return 'named in our SQL'
    return None
entries=[e for e in wp.pool(DBC) if not e['name'].startswith('Glyph of ') and (e['talent'] or e['cost'])]
rows=[];tally=collections.Counter()
for e in entries:
    ids=set(e['spells'])
    for s0 in list(ids): ids|=chain_of.get(s0,set())
    notes=[];trigs=set()
    for sid in sorted(ids):
        n,t=analyse(sid); notes+=n; trigs|=set(t)
    hook=[]
    for t in sorted(trigs):
        n,t2=analyse(t)
        nm=ss(spell[t][136])
        if re.search(r'proxy|dummy|hook',nm,re.I) and len(t2)>=2: hook.append(f'casts hook spell {t} ({nm}) which casts {len(t2)} more with no condition in the data')
        notes+=[(k,'via '+m) for k,m in n if k=='MISSING']
    kinds={k for k,_ in notes}
    codeby=has_code(ids|trigs)
    stock=max(ids)<=STOCK_MAX
    if 'MISSING' in kinds: cls='missing'
    elif hook: cls='hook'
    elif 'NEEDS' in kinds and not codeby: cls='needs code, none found'
    elif 'EMPTY' in kinds and not codeby: cls='empty'
    elif 'NEEDS' in kinds: cls='needs code, found'
    else: cls='data only'
    risk={'missing':1,'hook':1,'needs code, none found':1,'empty':1,'needs code, found':2,'data only':3}[cls]
    if cls=='data only' and stock: risk=4
    tally[(cls,'stock' if stock else 'custom')]+=1
    why='; '.join(dict.fromkeys([m for k,m in notes if k in('MISSING','EMPTY')]+hook+[m for k,m in notes if k=='NEEDS']))[:300]
    rows.append({'entry':e['id'],'name':e['name'],'kind':e['kind'],'class':e['class'],'tab':e['tab'],'level':e['level'],'first_spell':e['spells'][0],'ranks':len(ids),'stock':'yes' if stock else 'no','scan':cls,'priority':risk,'code':codeby or '','why':why,'audit':'','audit_date':'','audit_note':'','fix':'','test':'','for_james':''})
rows.sort(key=lambda r:(r['priority'],r['class'],r['tab'],r['name']))
w=csv.DictWriter(open('ability-ledger.csv','w',newline=''),fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
print(len(rows),'entries'); 
for k,v in sorted(tally.items()): print(f'  {k[0]:26s} {k[1]:7s} {v}')
print('by priority',sorted(collections.Counter(r['priority'] for r in rows).items()))
print('kinds',collections.Counter(r['kind'] for r in rows))
