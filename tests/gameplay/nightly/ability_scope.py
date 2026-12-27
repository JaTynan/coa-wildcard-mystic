"""Decides which abilities, talents and Mystic Enchants need a test tonight.

Most nights that is a small part: what our patches changed since the piece's own last test, what an open pull request is
about to change (so that a fresh reading from before it exists), and what is new or still broken. Once a week every
piece is due, because a patch can break something that looks unrelated. See tests/gameplay/README.md.
"""
import gzip
import json
import re
import urllib.request
import zlib
from datetime import date, timedelta
from pathlib import Path

SOURCES = ("sql", "patches", "client-patch")
SUFFIXES = (".sql", ".ps1", ".py", ".patch", ".csv", ".json")
EVERYTHING = 7  # days between two rounds over every piece
LATE = 14  # days a merged change may take to reach the server: C++ waits for a build, spell data for a client patch
REPO = "JaTynan/coa-wildcard-mystic"


def load(path, default):
    return json.loads(path.read_text("utf-8")) if path.is_file() else default


def spell_ids(lines):
    return {int(n) for line in lines for n in re.findall(r"(?<![\d.])\d{3,8}(?![\d.])", line)}


def source_lines(repo):
    """{folder: every line with a number in it}"""
    found = {}
    for folder in SOURCES:
        lines = found[folder] = set()
        for path in sorted((Path(repo) / folder).rglob("*")):
            if path.suffix in SUFFIXES:
                lines.update(line.strip() for line in path.read_text("utf-8", "replace").splitlines()
                             if re.search(r"\d{3}", line))
    return found


def days(night, count):
    """The date so many days later. A night is "2026-12-28 03:31", which sorts after its own date."""
    return (date.fromisoformat(night[:10]) + timedelta(count)).isoformat()


def ask(path):
    """Reads our public repository without a login."""
    request = urllib.request.Request(f"https://api.github.com/repos/{REPO}/{path}", headers={
        "User-Agent": "Wildcard-NightlyChecks", "Accept": "application/vnd.github+json"})
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.loads(response.read())


def planned(call=ask):
    """Spell ids in the changed lines of our own open pull requests. Only numbers are taken from them, and requests from
    other people's copies of the repository are left out."""
    lines, cut = [], []
    for request in call("pulls?state=open&per_page=100"):
        if ((request["head"].get("repo") or {}).get("full_name") or "").lower() != REPO.lower():
            continue
        files = call(f"pulls/{request['number']}/files?per_page=100")
        whole = len(files) < 100
        for file in files:
            if file["filename"].startswith(tuple(folder + "/" for folder in SOURCES)) and file["filename"].endswith(SUFFIXES):
                whole = whole and "patch" in file  # GitHub leaves the lines of very large changes out
                lines += [line[1:] for line in (file.get("patch") or "").split("\n") if line[:1] in "+-"]
        if not whole:
            cut.append(f"#{request['number']}")
    if cut:
        print(f"open pull requests too large to read in full: {', '.join(cut)}")
    return spell_ids(lines)


def update(state, repo, night, build, rows, plans):
    """Notes tonight what changed, and returns the notes. night is the time the run began, to the minute, so that a second
    run on the same day still sees what changed in between:
      now      this run
      ours     {spell id: the night its change was last seen}: named in our changed lines
      data     the same for spells whose data on the server changed, whoever changed it
      planned  the same for our open pull requests
      code     when our C++ patches last named a spell: tested again when a new server build is installed
      round    the night the current weekly round over everything began"""
    scope = load(state / "scope.json", {"ours": {}, "data": {}, "planned": {}, "code": {}, "build": build})
    path, crcs = state / "source.txt.gz", state / "rows.json.gz"
    now = source_lines(repo)
    if path.is_file():
        before = set(gzip.decompress(path.read_bytes()).decode("utf-8").split("\n"))
        gone = before.difference(*now.values())
        for folder, lines in now.items():
            for spell in spell_ids(lines - before):
                scope["ours"][str(spell)] = night
                if folder == "patches":
                    scope["code"][str(spell)] = night
        for spell in spell_ids(gone):  # nobody knows any more which folder a deleted line was in
            scope["ours"][str(spell)] = scope["code"][str(spell)] = night
    known = json.loads(gzip.decompress(crcs.read_bytes())) if crcs.is_file() else None
    if known is not None:
        for spell in known.keys() | rows.keys():
            if known.get(spell) != rows.get(spell):
                scope["data"][spell] = night
                if scope["ours"].get(spell, "") >= days(night, -LATE):
                    scope["ours"][spell] = night
    if build != scope["build"]:
        for spell in scope["code"]:
            scope["ours"][spell] = night
    if plans is not None:
        scope["planned"] = {str(spell): scope["planned"].get(str(spell), night) for spell in plans}
    release = re.compile(r"build-?\d+$")
    nights = load(state / "nights.json", [])
    if "round" not in scope:
        scope["round"] = nights[0] if nights else night
    if night >= days(scope["round"], EVERYTHING) or release.sub("", build) != release.sub("", scope["build"]):
        scope["round"] = night
    scope["build"], scope["now"] = build, night
    for name, keep in (("ours", 60), ("data", 60), ("code", LATE)):
        scope[name] = {spell: seen for spell, seen in scope[name].items() if seen >= days(night, -keep)}
    # The notes first: if this stops half way, the same changes are only noted once more next night.
    for target, content in ((state / "scope.json", json.dumps(scope).encode("utf-8")),
                            (crcs, gzip.compress(json.dumps(rows).encode("utf-8"), 5)),
                            (path, gzip.compress("\n".join(sorted(set().union(*now.values()))).encode("utf-8"), 5))):
        new = target.with_suffix(target.suffix + ".new")
        new.write_bytes(content)
        new.replace(target)
    return scope


def crc(row):
    return zlib.crc32(repr(row).encode("utf-8"))


def changed(ids, since, *notes):
    """Whether one of the spell ids changed after that night."""
    return any(note.get(str(spell), "") > since for note in notes for spell in ids)


def due(pieces, ids, scope, seen, ongoing):
    """(the pieces that a change calls for, the ones that are only due in the weekly round), longest untested first."""
    called, weekly = [], []
    for piece in sorted(pieces, key=lambda piece: seen.get(piece["key"], "")):
        last = seen.get(piece["key"], "")
        if not last or piece["key"] in ongoing or \
                changed(ids(piece), last, scope["ours"], scope["data"], scope["planned"]):
            called.append(piece)
        elif last < scope["round"]:
            weekly.append(piece)
    return called, weekly
