#!/usr/bin/env python3
"""Scoped check for sql/enchants files: safe to run twice, and 000-reset takes back everything they add.

Why: a final check that replayed all 129 enchant files cost one agent about 170k tokens; this does the same proof for
the files a pull request changes, in a throwaway MariaDB, and prints a few lines.

    python3 -I tools/agents/sqlcheck.py --core <CoA core checkout> sql/enchants/234-x.sql [sql/enchants/235-y.sql ...]
      --all   replay every file in sql/enchants in order (as patch night does) instead of only 000-reset + the given ones

What it does, in strict SQL mode:
  1. Loads the core's own rows for the spell tables the files use (data/sql/base/db_world/<table>.sql), and only the
     CREATE TABLE for big non-spell tables (item_template, gameobject, conditions) and the CoA tables (from updates).
  2. Runs 000-reset, then the files, snapshots every table (checksum A); runs 000-reset + the files again (B).
  3. Runs 000-reset alone and compares with the state before the files ever ran (C).
Prints: any SQL error with file and line; "twice: same" or the tables that differ between A and B; "reset: clean" or the
tables 000-reset does not bring back. Exit 1 on any problem. MariaDB, not the live MySQL 8.4: syntax MySQL lacks is
not caught here (and the reverse).
"""
import argparse, os, re, shutil, subprocess, sys, tempfile, time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
SCHEMA_ONLY = {'item_template', 'gameobject', 'conditions', 'creature_template', 'creature', 'item_dbc'}
# Files that change or replace core rows on purpose (ascension-restoration/references/reset-limits.md): the reset
# cannot take those back, so a difference after the reset is KNOWN for them, not a failure.
# 090 and 095 set MySQL server variables (SET PERSIST) that MariaDB does not accept: skipped with --all.
SKIP = {'090', '095'}
ONE_WAY = {'005', '018', '020', '026', '027', '100', '110', '120', '130', '140', '154', '160', '161', '218', '221'}
TABLE_RE = re.compile(r'(?:FROM|INTO|UPDATE|JOIN|TABLE(?: IF NOT EXISTS)?)\s+`(\w+)`', re.I)


def tables_in(paths):
    t = set()
    for p in paths:
        t |= set(TABLE_RE.findall(Path(p).read_text(encoding='utf-8', errors='replace')))
    return {x for x in t if not x.startswith('wcme_')}


def statements(text):
    """Split SQL on semicolons outside quotes and comments."""
    out, cur, q, i = [], [], None, 0
    while i < len(text):
        c = text[i]
        if q:
            cur.append(c)
            if c == '\\':
                cur.append(text[i + 1:i + 2]); i += 1
            elif c == q:
                q = None
        elif c in "'\"`":
            q = c; cur.append(c)
        elif text.startswith('--', i):
            j = text.find('\n', i); i = len(text) if j < 0 else j; continue
        elif text.startswith('/*', i):
            j = text.find('*/', i); i = len(text) if j < 0 else j + 2; continue
        elif c == ';':
            out.append(''.join(cur).strip()); cur = []
        else:
            cur.append(c)
        i += 1
    if ''.join(cur).strip():
        out.append(''.join(cur).strip())
    return out


def create_stmt(core, table):
    """The table's CREATE TABLE (base file first, then the updates) plus every later ALTER TABLE, in file order."""
    name = re.compile(r'^(CREATE TABLE(?: IF NOT EXISTS)?|ALTER TABLE)\s+`?' + re.escape(table) + r'`?\s', re.I)
    base = core / 'data' / 'sql' / 'base' / 'db_world' / f'{table}.sql'
    files = ([base] if base.exists() else []) + sorted((core / 'data' / 'sql' / 'updates').rglob('*.sql'))
    found = []
    for f in files:
        text = f.read_text(encoding='utf-8', errors='replace')
        if table not in text:
            continue
        for st in statements(text):
            m = name.match(st)
            if m and (found or m.group(1).upper().startswith('CREATE')):
                if m.group(1).upper().startswith('CREATE') and found:
                    continue
                found.append(st + ';')
    return '\n'.join(found) or None


class Server:
    def __init__(self):
        self.dir = Path(tempfile.mkdtemp(prefix='wcme-sqlcheck-'))
        self.sock = self.dir / 'sock'
        subprocess.run(['mariadb-install-db', f'--datadir={self.dir}/data', '--auth-root-authentication-method=normal',
                        '--skip-test-db'], check=True, capture_output=True)
        self.proc = subprocess.Popen(['mariadbd', f'--datadir={self.dir}/data', f'--socket={self.sock}',
                                      '--skip-networking', '--user=root', "--sql-mode=STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION",
                                      '--innodb-buffer-pool-size=256M', f'--log-error={self.dir}/err.log'],
                                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for _ in range(100):
            if self.sock.exists():
                break
            time.sleep(0.2)
        self.sql('CREATE DATABASE world;', db='')

    def sql(self, text, db='world', check=True, force=False):
        r = subprocess.run(['mariadb', f'--socket={self.sock}', '-uroot', '--batch', '--skip-column-names'] +
                           (['--force'] if force else []) +
                           ([db] if db else []), input=text, capture_output=True, text=True)
        if check and r.returncode:
            raise RuntimeError(r.stderr.strip())
        return r

    def run_file(self, path):
        r = subprocess.run(['mariadb', f'--socket={self.sock}', '-uroot', 'world'], stdin=open(path, 'rb'),
                           capture_output=True, text=True)
        return r.stderr.strip()

    def snapshot(self):
        names = self.sql('SHOW TABLES;').stdout.split()
        out = self.sql(''.join(f'CHECKSUM TABLE `{n}`;' for n in names)).stdout.split('\n')
        return dict(line.split('\t') for line in out if '\t' in line)

    def close(self):
        self.proc.terminate()
        try:
            self.proc.wait(20)
        except subprocess.TimeoutExpired:
            self.proc.kill()
        shutil.rmtree(self.dir, ignore_errors=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--core', required=True, help='CoA core checkout (data/sql) at the release the server runs')
    ap.add_argument('--all', action='store_true')
    ap.add_argument('files', nargs='*')
    a = ap.parse_args()
    core = Path(a.core)
    reset = REPO / 'sql' / 'enchants' / '000-reset.sql'
    every = sorted((REPO / 'sql' / 'enchants').glob('*.sql'))
    files = [Path(f).resolve() for f in a.files]
    run = [p for p in every if p != reset and p.name[:3] not in SKIP] if a.all else files
    if not run:
        raise SystemExit('name the files to check, or --all')
    srv = Server()
    problems = 0
    try:
        for t in sorted(tables_in([reset] + run)):
            base = core / 'data' / 'sql' / 'base' / 'db_world' / f'{t}.sql'
            if base.exists() and t not in SCHEMA_ONLY:
                err = srv.run_file(base)
            else:
                stmt = create_stmt(core, t)
                err = srv.sql(stmt, check=False, force=True).stderr.strip() if stmt else f'no CREATE TABLE found for {t}'
            if err:
                print(f'setup {t}: {err.splitlines()[-1][:200]}')
        def pass_(label):
            nonlocal problems
            for p in [reset] + run:
                err = srv.run_file(p)
                if err:
                    problems += 1
                    print(f'{label} {p.name}: {err.splitlines()[-1][:300]}')
        before_err = srv.run_file(reset)
        if before_err:
            print(f'000-reset (first): {before_err[:300]}')
        before = srv.snapshot()
        if not before:
            raise SystemExit('RESULT FAIL: no table was loaded, so nothing was checked (is `mariadb` really the client?)')
        pass_('run1'); a1 = srv.snapshot()
        pass_('run2'); a2 = srv.snapshot()
        diff = [t for t in a1 if a1[t] != a2.get(t)]
        print('twice: same' if not diff else f'twice: DIFFERENT in {", ".join(sorted(diff))}')
        problems += bool(diff)
        srv.run_file(reset); c = srv.snapshot()
        left = [t for t in before if before[t] != c.get(t) and not t.startswith('wcme_')]
        known = sorted(p.name[:3] for p in run if p.name[:3] in ONE_WAY)
        if not left:
            print('reset: clean')
        elif known:
            print(f'reset: KNOWN, {", ".join(sorted(left))} differ; files {", ".join(known)} change core rows on purpose')
        else:
            print(f'reset: NOT clean, {", ".join(sorted(left))} differ from before the files ran')
            problems += 1
    finally:
        srv.close()
    print('RESULT', 'FAIL' if problems else 'PASS', f'({len(run)} file(s), MariaDB strict mode)')
    sys.exit(1 if problems else 0)


if __name__ == '__main__':
    main()
