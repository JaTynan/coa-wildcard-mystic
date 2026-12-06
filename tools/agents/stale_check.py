#!/usr/bin/env python3
"""Which skill pages were last checked before the files they describe changed.

Why (James, 6 Dec 2026): skill pages said "as of 22 Nov, checkout fcfee51" in prose, so nobody could list which ones
had fallen behind. Each page now carries one line under its first heading:

    <!-- checked: 2026-11-24 3ea4d6a -->

the date and commit at which its content was last read against the repository. This script compares that date with
the last commit to every repository path the page names.

    python3 -I tools/agents/stale_check.py                 # pages with changed files, most changed first
    python3 -I tools/agents/stale_check.py --skill NAME    # one skill, with the changed files listed
    python3 -I tools/agents/stale_check.py --unstamped     # exit 1 if a page has no stamp (for a pull request)

Rules: re-read a page against the files listed before trusting a claim on it; when you have, correct it and set its
stamp to today's date and the commit you read. Never move a stamp without the re-read. Generated pages and history
pages (GENERATED, HISTORY) carry no stamp. The first stamps (6 Dec 2026) are each page's last content change, not
a re-read, so treat any page listed here as unread since then. It needs git history back to the oldest stamp; a shallow clone says so.
"""
import re
import subprocess
import sys
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import path_check  # noqa: E402

REPO = path_check.REPO
STAMP = re.compile(r'^<!-- checked: (\d{4}-\d{2}-\d{2}) ([0-9a-f]{7,40}) -->\s*$', re.M)
GENERATED = (
    '.claude/skills/wildcard-settings-and-flags/references/settings-catalogue.md',
)
HISTORY = (
    '.claude/skills/wildcard-failure-archaeology/',
    '.claude/skills/wildcard-validation-and-qa/references/lint-baseline-2026-11-22.md',
)
OWN_TREES = ('.claude/', 'docs/agents/')


def pages():
    for page in sorted(REPO.glob('.claude/skills/*/**/*.md')):
        rel = page.relative_to(REPO).as_posix()
        if rel not in GENERATED and not rel.startswith(HISTORY):
            yield page, rel


def last_changes(since):
    out = subprocess.run(['git', '-C', str(REPO), 'log', '--since', since, '--name-only', '--format=@%cs'],
                         capture_output=True, text=True, check=True).stdout
    changed, day = {}, ''
    for line in out.splitlines():
        if line.startswith('@'):
            day = line[1:]
        elif line and line not in changed:
            changed[line] = day
    return changed


def named_paths(page, rel):
    found = set()
    for _, raw, is_link in path_check.candidates(page.read_text(encoding='utf-8', errors='replace')):
        token = path_check.clean(raw)
        if path_check.looks_like_repo_path(token, is_link) and (REPO / token).exists():
            if not token.startswith(OWN_TREES):
                found.add(token.rstrip('/'))
    return found


def main():
    args = sys.argv[1:]
    only = args[args.index('--skill') + 1] if '--skill' in args else None
    stamped, unstamped = [], []
    for page, rel in pages():
        if only and rel.split('/')[2] != only:
            continue
        m = STAMP.search(page.read_text(encoding='utf-8', errors='replace'))
        (stamped.append((page, rel, m.group(1))) if m else unstamped.append(rel))
    if '--unstamped' in args:
        for rel in unstamped:
            print(f'NO STAMP  {rel}')
        print(f'{len(unstamped)} page(s) without a stamp.' if unstamped else 'Every page has a stamp.')
        return 1 if unstamped else 0
    if not stamped:
        print('No stamped pages found.')
        return 0
    oldest = min(day for _, _, day in stamped)
    shallow = subprocess.run(['git', '-C', str(REPO), 'rev-parse', '--is-shallow-repository'],
                             capture_output=True, text=True).stdout.strip() == 'true'
    changed = last_changes(oldest)
    rows = []
    for page, rel, day in stamped:
        hits = []
        for token in named_paths(page, rel):
            newest = max((d for f, d in changed.items() if f == token or f.startswith(token + '/')), default='')
            if newest > day:
                hits.append((newest, token))
        if hits:
            rows.append((len(hits), rel, day, sorted(hits, reverse=True)))
    rows.sort(key=lambda r: (-r[0], r[1]))
    for count, rel, day, hits in rows:
        print(f'STALE  {count:3} changed since {day}  {rel}')
        if only:
            for newest, token in hits:
                print(f'         {newest}  {token}')
    print(f'{len(stamped)} pages checked, {len(rows)} name a file that changed after their stamp, '
          f'{len(unstamped)} have no stamp.')
    if shallow:
        print(f'Note: shallow clone. Changes older than its first commit are not seen (oldest stamp {oldest}).')
    return 0


if __name__ == '__main__':
    sys.exit(main())
