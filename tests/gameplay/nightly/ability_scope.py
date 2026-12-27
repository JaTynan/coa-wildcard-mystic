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
from collections import Counter
from datetime import date, timedelta
from pathlib import Path

SOURCES = ("sql", "patches", "client-patch")
SUFFIXES = (".sql", ".ps1", ".py", ".patch", ".csv", ".json")
EVERYTHING = 7  # days between two rounds over every piece
LATE = 14  # days a merged change may take to reach the server: C++ waits for a build, spell data for a client patch
NEAR = 5  # lines around a changed line that names no spell itself, such as "SET direct = 0.8" above its WHERE
SETTINGS = "server-settings/server-settings.txt"
# A changed Wildcard setting starts a round over everything, except these, which have nothing to do with fighting.
OTHER_SETTINGS = re.compile(r"Wildcard\.(ShadowLayer|Synergy|Gathering|MountedGathering|Login|GMs|Card|Free|Quest|Scrolls|"
                            r"AllDuplicates|Duplicate|Mystic|Worldforged|Reroll|TalentRe|RemoveOutgrown|LearnOwned)")
REPO = "JaTynan/coa-wildcard-mystic"


def load(path, default):
    return json.loads(path.read_text("utf-8")) if path.is_file() else default


def spell_ids(lines):
    found = set()
    for line in lines:
        found.update(int(n) for n in re.findall(r"(?<![\d.])\d{3,8}(?![\d.])", line))
        for low, high in re.findall(r"BETWEEN (\d{3,8}) AND (\d{3,8})", line, re.I):
            found.update(range(int(low), min(int(high), int(low) + 1000)))
    return found


def source_files(repo):
    """{path: text} of every file in which our own changes to abilities are made."""
    root = Path(repo)
    paths = [path for folder in SOURCES for path in sorted((root / folder).rglob("*")) if path.suffix in SUFFIXES]
    if (root / SETTINGS).is_file():
        paths.append(root / SETTINGS)
    return {path.relative_to(root).as_posix(): path.read_text("utf-8", "replace") for path in paths}


def near(lines, at):
    """The spell ids in the lines at these places, or right around a line that has none itself."""
    found = set()
    for i in at:
        own = spell_ids(lines[i:i + 1])
        found |= own or (spell_ids(lines[max(0, i - NEAR):i + NEAR + 1]) if re.search(r"\d", lines[i]) else set())
    return found


def fresh(lines, other):
    """The places of the lines that the other version of a file lacks, or has fewer copies of."""
    left, found = Counter(other), []
    for i, line in enumerate(lines):
        if left[line]:
            left[line] -= 1
        else:
            found.append(i)
    return found


def edited(old, new):
    """Spell ids that the changes between two versions of a file are about."""
    old, new = [[line.strip() for line in text.splitlines()] for text in (old, new)]
    return near(new, fresh(new, old)) | near(old, fresh(old, new))


def fight_settings(files):
    return {line.strip() for line in files.get(SETTINGS, "").splitlines()
            if re.search(r"^[^#]*\| *Wildcard\.", line) and not OTHER_SETTINGS.search(line)}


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
    found, cut = set(), []
    for request in call("pulls?state=open&per_page=100"):
        if ((request["head"].get("repo") or {}).get("full_name") or "").lower() != REPO.lower():
            continue
        files = call(f"pulls/{request['number']}/files?per_page=100")
        whole = len(files) < 100
        for file in files:
            if file["filename"].startswith(tuple(folder + "/" for folder in SOURCES)) and file["filename"].endswith(SUFFIXES):
                whole = whole and "patch" in file  # GitHub leaves the lines of very large changes out
                for hunk in re.split(r"^@@.*$", file.get("patch") or "", flags=re.M):
                    lines = hunk.strip("\n").split("\n")
                    found |= near([line[1:] for line in lines], [i for i, line in enumerate(lines) if line[:1] in ("+", "-")])
        if not whole:
            cut.append(f"#{request['number']}")
    if cut:
        print(f"open pull requests too large to read in full: {', '.join(cut)}")
    return found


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
    path, crcs, first = state / "files.json.gz", state / "rows.json.gz", state / "source.txt.gz"
    now, settings = source_files(repo), False
    if path.is_file():
        before = json.loads(gzip.decompress(path.read_bytes()))
        settings = fight_settings(before) != fight_settings(now)
        for name in before.keys() | now.keys():
            if name != SETTINGS and before.get(name) != now.get(name):
                for spell in edited(before.get(name, ""), now.get(name, "")):
                    scope["ours"][str(spell)] = night
                    if name.startswith("patches/"):
                        scope["code"][str(spell)] = night
    elif first.is_file():  # the first night (28 Dec 2026) kept only the lines
        before = set(gzip.decompress(first.read_bytes()).decode("utf-8").split("\n"))
        lines = {line.strip() for name, text in now.items() if name != SETTINGS
                 for line in text.splitlines() if re.search(r"\d{3}", line)}
        for spell in spell_ids(before ^ lines):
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
    if settings or night >= days(scope["round"], EVERYTHING) or release.sub("", build) != release.sub("", scope["build"]):
        scope["round"] = night
    scope["build"], scope["now"] = build, night
    for name, keep in (("ours", 60), ("data", 60), ("code", LATE)):
        scope[name] = {spell: seen for spell, seen in scope[name].items() if seen >= days(night, -keep)}
    # The notes first: if this stops half way, the same changes are only noted once more next night.
    for target, content in ((state / "scope.json", json.dumps(scope).encode("utf-8")),
                            (crcs, gzip.compress(json.dumps(rows).encode("utf-8"), 5)),
                            (path, gzip.compress(json.dumps(now).encode("utf-8"), 5))):
        new = target.with_suffix(target.suffix + ".new")
        new.write_bytes(content)
        new.replace(target)
    first.unlink(missing_ok=True)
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
