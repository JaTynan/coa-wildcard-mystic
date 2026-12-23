"""Writes wiki-history.json, the dated change history behind the wiki's ability, talent, Mystic Enchant, race and
guide pages (wiki.html): every player-visible change, matched by name to the pages it belongs on.

Two sources: change-archive.jsonl next to this script (settled changes, committed; launcher/Update-ChangeArchive.ps1
adds to it) and the recent changes Publish-WildcardSite.ps1 just read from GitHub (--recent). Both hold the flat rows
of New-WildcardHistory in Changelog.ps1. A pull request in the recent rows replaces its archived rows, so a corrected
line in changelog-notes.txt wins.

  python3 -I launcher/tooltips/wiki_history.py --site F:\\wildcard-site --recent rows.json
  python3 -I launcher/tooltips/wiki_history.py --site <folder> --unmatched     lists ability and enchant changes whose
                                                                              name matched no page (a typo in a line)
  python3 -I launcher/tooltips/wiki_history.py --lines pr-body.md           says where each Changelog line of a pull
                                                                              request description will land; exits 1
                                                                              when an ability or enchant line names no page
"""
import argparse
import csv
import json
import os
import re
import sys
from collections import defaultdict
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
ARCHIVE = Path(__file__).resolve().parent / "change-archive.jsonl"
RACIALS = Path(__file__).resolve().parent / "racials.json"
KEEP = ("date", "type", "subject", "detail", "note", "stat", "before", "after")
QUALITY = r"(?:legendary|epic|rare|uncommon)"
ENCHANT_SUFFIX = re.compile(rf"[ ]*\((?:the )?(?:{QUALITY} ?)?(?:mystic )?enchants?\)$|[ ]*\({QUALITY}\)$"
                            rf"|[ ]+(?:{QUALITY} )?(?:mystic )enchants?$", re.I)
ENCHANT_PREFIX = re.compile(rf"^(?:{QUALITY} )?(?:mystic enchants?|enchants?) ", re.I)
OTHER_SUFFIX = re.compile(r"[ ]*\((?:[^()]*)\)$|[ ]+(?:ranks? \d+.*|copies|talent|ability|racial)$", re.I)
# Named parts of an ability or enchant that have no page of their own -> the page they belong on.
PART_OF = {"overcharged ward": "phaseblade vanguard", "phase lunge": "phaseblade vanguard", "phase swap": "phaseblade vanguard",
           "phase mark": "phaseblade vanguard"}
QUALITIES = re.compile(rf"\b{QUALITY}\b", re.I)
DETAIL_QUALITY = re.compile(rf"^(?:the |its )?({QUALITY}) (?:mystic )?(?:enchant|version|card)", re.I)
RACIAL = re.compile(r"\brac(?:e kits?|ials?)\b", re.I)
CHANGELOG_LINE = re.compile(r"^Changelog:[ ]*(?P<type>[a-z]+):[ ]*(?P<tags>(?:\[[^\]]*\][ ]*)*)(?P<subject>[^|]+)(?:\|(?P<detail>.*))?$", re.I | re.M)
MENTIONS_ENCHANT = re.compile(r"\bmystic enchant|\benchant(?:s|ment)?\b", re.I)


def read_rows(path):
    text = Path(path).read_text("utf-8-sig").strip()
    if not text:
        return []
    if text.startswith("["):
        return json.loads(text)
    return [json.loads(line) for line in text.splitlines() if line.strip()]


def merge(archive, recent):
    """Archive and recent rows without doubles: a pull request in the recent rows replaces its archived rows."""
    fresh = {row["number"] for row in recent}
    rows = [row for row in archive if row["number"] not in fresh] + list(recent)
    return sorted(rows, key=lambda row: (row["date"], row["number"]))


def key(name):
    return " ".join(name.replace("\u2019", "'").lower().split())


class Names:
    """Which wiki pages a change's name belongs to."""

    def __init__(self, entries, enchants, races):
        self.entries, self.enchants, self.races = defaultdict(list), defaultdict(list), {}
        for entry in entries:
            self.entries[key(entry["name"])].append((entry["id"], key(entry["class"]).replace(" ", "")))
        for enchant in enchants:
            self.enchants[key(enchant["name"])].append((enchant["spell"], enchant.get("quality", "").lower()))
        for race in races:
            for name in race["words"]:
                self.races[key(name)] = race["race"]
        self.race_names = {key(race["race"]): race["race"] for race in races}
        # Names of two or more words can be told apart inside a sentence; single words ("Charge") cannot.
        long_names = sorted({n for n in (*self.entries, *self.enchants) if " " in n}, key=len, reverse=True)
        self.inside = self.finder(long_names)
        self.races_inside = self.finder(sorted(self.races, key=len, reverse=True))

    @staticmethod
    def finder(names):
        return re.compile(r"(?<![\w'])(?:" + "|".join(map(re.escape, names)) + r")(?![\w'])") if names else re.compile(r"(?!)")

    def known(self, name):
        return key(name) in self.entries or key(name) in self.enchants or key(name) in self.races

    def parts(self, subject, detail=""):
        """The names a change is about: its subject, the names the subject lists, or, for an early summary line
        ("Talents: Impact, Missile Barrage and four more now ..."), the names inside its text."""
        subject = PART_OF.get(key(subject), subject)
        for clean in (subject, ENCHANT_SUFFIX.sub("", subject), ENCHANT_PREFIX.sub("", subject), OTHER_SUFFIX.sub("", subject)):
            if self.known(clean):
                return [clean]
        parts = [p for p in re.split(r",[ ]*(?:and )?|[ ]+and[ ]+|[ ]*/[ ]*", subject) if p]
        parts = [OTHER_SUFFIX.sub("", ENCHANT_SUFFIX.sub("", p)) if not self.known(p) else p for p in parts]
        found = [p for p in parts if self.known(p)]
        if found:
            return found
        inside = self.inside.findall(key(subject))
        if not inside and key(subject) in ("talents", "showcase talents fixed", "eight general talents now work"):
            inside = self.inside.findall(key(detail)) + [p for p in re.split(r"[ ]*,[ ]*|[ ]+and[ ]+", detail) if key(p) in self.entries]
        return list(dict.fromkeys(key(name) for name in inside))

    def pages(self, row):
        """{"entries": ids, "enchants": spells, "races": names} for one change."""
        out = {"entries": [], "enchants": [], "races": []}
        if "entry" in row or "enchant" in row:  # the backfill of 23 Dec names its page by id
            out["entries"], out["enchants"] = [row[k] for k in ("entry",) if k in row], [row[k] for k in ("enchant",) if k in row]
            return out
        text = f"{row['subject']} {row.get('detail', '')}"
        of_enchants = row["area"] == "enchants" or bool(ENCHANT_SUFFIX.search(row["subject"]) or ENCHANT_PREFIX.match(row["subject"]))
        qualities = {q.lower() for q in QUALITIES.findall(row["subject"]) + DETAIL_QUALITY.findall(row.get("detail", ""))}
        wanted = key(row.get("group", "")).replace(" ", "")
        for name in self.parts(row["subject"], row.get("detail", "")):
            k = key(name)
            if wanted == "racials" and k in self.races:
                out["races"].append(self.races[k])
                continue
            entries, enchants = self.entries.get(k, []), self.enchants.get(k, [])
            # "Pure Shadow (Epic)" is about that enchant only, not the Legendary of the same name.
            enchants = [spell for spell, q in enchants if q in qualities] or [spell for spell, _ in enchants]
            of_class = [e for e in entries if e[1] == wanted] or entries
            if enchants and (of_enchants or not entries):
                out["enchants"] += enchants
            else:
                out["entries"] += [e[0] for e in of_class]
                if enchants and MENTIONS_ENCHANT.search(text):
                    out["enchants"] += enchants
            if not entries and not enchants and k in self.races:
                out["races"].append(self.races[k])
        if not any(out.values()) and (row["area"] == "abilities" or RACIAL.search(text)):
            out["races"] = [self.races[name] for name in self.races_inside.findall(key(text))]
            if RACIAL.search(text):
                out["races"] += [race for name, race in self.race_names.items() if re.search(rf"\b{name}\b", key(text))]
        return {kind: list(dict.fromkeys(pages)) for kind, pages in out.items()}


def topic_finders(articles):
    """Guide page -> what puts a change on it: its topics as whole words at the start of the change's subject."""
    return {a["slug"]: re.compile(r"^(?:" + "|".join(re.escape(key(t)) for t in a["topics"]) + r")(?![\w'])") for a in articles}


def build(rows, names, topics=None):
    """(the wiki-history.json object, the ability and enchant changes that matched no page)."""
    changes, index, unmatched, shared = [], {"entries": {}, "enchants": {}, "races": {}, "guides": {}}, [], {}
    for row in rows:
        pages = names.pages(row)
        if not any(pages.values()):
            pages["guides"] = [slug for slug, finder in (topics or {}).items() if finder.search(key(row["subject"]))]
        if not any(pages.values()):
            if row["area"] in ("abilities", "enchants"):
                unmatched.append(row)
            continue
        change = {k: row[k] for k in KEEP if row.get(k)}
        if "entry" in row or "enchant" in row:  # a batch repair reads the same on every page: keep it once
            change.pop("subject")
        at = shared.setdefault(json.dumps(change), len(changes))
        if at == len(changes):
            changes.append(change)
        for kind, ids in pages.items():
            for page in ids:
                on_page = index[kind].setdefault(str(page), [])
                if at not in on_page:
                    on_page.append(at)
    return dict(changes=changes, **index), unmatched


def check_lines(body, names, topics, classes):
    """[(line, where it lands, whether it should have named a page)] for a pull request description."""
    results = []
    for line in CHANGELOG_LINE.finditer(body):
        if line["type"].lower() in ("skip", "internal"):
            continue
        group = next(iter(re.findall(r"\[([^\]]*)\]", line["tags"])), "")
        tag = key(group).replace(" ", "")
        area = "enchants" if "enchant" in tag else "abilities" if tag in classes | {"racials"} else "other"
        row = {"area": area, "group": group, "subject": line["subject"].strip(), "detail": (line["detail"] or "").strip()}
        pages = names.pages(row)
        guides = [] if any(pages.values()) else [slug for slug, finder in topics.items() if finder.search(key(row["subject"]))]
        lands = [f"{kind} {', '.join(map(str, ids))}" for kind, ids in (*pages.items(), ("guides", guides)) if ids]
        results.append((line[0].strip(), "; ".join(lands), area != "other" and not lands))
    return results


def report_lines(path):
    """Prints where each line lands, from the repository's own files. Returns how many name no page."""
    with open(ROOT / "docs" / "audits" / "ability-ledger.csv", encoding="utf-8-sig", newline="") as ledger:
        entries = [{"id": int(row["entry"]), "name": row["name"], "class": row["class"]} for row in csv.DictReader(ledger)]
    site = ROOT / "launcher" / "site"
    names = Names(entries, json.loads((site / "enchant-status.json").read_text("utf-8"))["enchants"],
                  json.loads(RACIALS.read_text("utf-8"))["races"])
    topics = topic_finders(json.loads((site / "wiki-articles.json").read_text("utf-8"))["articles"])
    results = check_lines(path.read_text("utf-8-sig").replace("\r\n", "\n"), names, topics,
                          {key(e["class"]).replace(" ", "") for e in entries})
    for line, lands, lost in results:
        print(f"{'NO PAGE' if lost else 'ok     '}  {line[:110]}\n         -> {lands or 'the Changes page only'}")
    lost = sum(1 for result in results if result[2])
    print(f"{len(results)} line(s), {lost} naming no page." if results else "No Changelog lines found.")
    return lost


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--lines", help="check the Changelog lines of a pull request description (a text file); needs no --site")
    parser.add_argument("--site", help="folder with wildcard-tooltips.json and enchant-status.json")
    parser.add_argument("--recent", help="rows Publish just read from GitHub (JSON)")
    parser.add_argument("--unmatched", action="store_true", help="only list changes whose name matched no page")
    args = parser.parse_args()
    if args.lines:
        sys.exit(1 if report_lines(Path(args.lines)) else 0)
    if not args.site:
        parser.error("--site or --lines is needed")
    site = Path(args.site)
    names = Names(json.loads((site / "wildcard-tooltips.json").read_text("utf-8-sig"))["entries"],
                  json.loads((site / "enchant-status.json").read_text("utf-8-sig"))["enchants"],
                  json.loads(RACIALS.read_text("utf-8"))["races"])
    rows = merge(read_rows(ARCHIVE), read_rows(args.recent) if args.recent else [])
    guides = site / "wiki-articles.json"
    topics = topic_finders(json.loads(guides.read_text("utf-8-sig"))["articles"]) if guides.is_file() else {}
    data, unmatched = build(rows, names, topics)
    if args.unmatched:
        for row in unmatched:
            print(f"#{row['number']} {row['date']} [{row['group']}] {row['subject']} | {row['detail'][:80]}")
    else:
        data = {"updated": datetime.now().astimezone().isoformat(timespec="seconds"), **data}
        target = site / "wiki-history.json"
        temporary = target.with_suffix(".tmp")
        temporary.write_text(json.dumps(data, separators=(",", ":"), ensure_ascii=False), "utf-8")
        os.replace(temporary, target)
    print(f"Wiki history: {len(data['changes'])} changes from {rows[0]['date'] if rows else 'nowhere'} on, on "
          f"{len(data['entries'])} abilities and talents, {len(data['enchants'])} enchants and {len(data['races'])} races; "
          f"{len(unmatched)} ability or enchant change(s) name no page.")


if __name__ == "__main__":
    main()
