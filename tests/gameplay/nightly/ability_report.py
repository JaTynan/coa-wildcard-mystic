"""Compares tonight's ability readings with earlier nights and writes the morning report.

  python ability_report.py judge  --plan <folder> --results <folder> --state <folder>
  python ability_report.py finish --plan <folder> --results <folder> --state <folder> [--again <results folder>]
                                  --night 2026-12-28 [--build <tag>] [--tests batch-output.txt]
                                  [--fights fight-tests.txt]
  python ability_report.py post   --state <folder> --settings signup-settings.json [--skipped "why"]

"judge" lists the pieces whose readings moved (doubts.json); they are tested three more times the same night. "finish"
keeps only what those three agree on, updates the history and writes report.md. "post" puts the report on one standing
GitHub issue and adds a comment when there is something to look at. See tests/gameplay/README.md.
"""
import argparse
import gzip
import json
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ability_scope  # noqa: E402

NEW, FORGIVEN = 3, 14  # tests seen before a reading that varies by itself is judged; nights a break stays on the report
SHOWN = 25
ISSUE_TITLE, ISSUE_LABEL = "Nightly ability checks", "nightly checks"
VARIES = re.compile(r"\(rolled\)|^fight (damage|healing|cooldown started)$")
COUNTS = re.compile(r"set off|^piece gave|^fight (casts|summoned|aura on \w+)$|^piece on hero$")


def load(path, default):
    return json.loads(path.read_text("utf-8")) if path.is_file() else default


def save(path, value):
    """Written next to the old file and then swapped, so a stopped run can't leave half a file."""
    new = path.with_suffix(path.suffix + ".new")
    new.write_text(json.dumps(value, separators=(",", ":")), "utf-8")
    new.replace(path)


def load_history(state):
    path = state / "history.json.gz"
    return json.loads(gzip.decompress(path.read_bytes())) if path.is_file() else {}


def save_history(state, history):
    new = state / "history.json.gz.new"
    new.write_bytes(gzip.compress(json.dumps(history, separators=(",", ":")).encode("utf-8"), 5))
    new.replace(state / "history.json.gz")


# ---- readings ---------------------------------------------------------------------------------------------------

def readings(steps):
    raw = {step["label"]: float(step["actual"]) for step in steps if step.get("action") == "snapshot" and "actual" in step}
    found = {}
    for label, value in raw.items():
        if label.startswith("without "):
            other = raw.get("with " + label[8:])
            if other is not None:
                found["adds " + label[8:]] = round(other - value, 4)
                if value:
                    found["times " + label[8:]] = round(other / value, 5)
        elif not label.startswith("with ") and " health " not in label:
            found[label] = value
    if "fight foe health after" in raw:
        found["fight damage"] = raw["fight foe health before"] - raw["fight foe health after"]
        found["fight healing"] = raw.get("fight hero health after", 1000) - 1000
    return found


def results(folder, plan):
    """{key: [readings, ...]} for the tests that ran to the end, and {key: why} for those that stopped."""
    done, stopped = {}, {}
    for path in sorted(Path(folder).rglob("result.json")):
        try:
            result = json.loads(path.read_text("utf-8"))
        except ValueError:
            continue
        key = result.get("scenario", "").split(" ", 1)[0]
        if key not in plan["pieces"]:
            continue
        if result.get("status") == "passed":
            done.setdefault(key, []).append(readings(result["steps"]))
        else:
            stopped[key] = {"why": result.get("message", ""), "at": int(result.get("completed_steps", 0))}
    return done, {key: value for key, value in stopped.items() if key not in done}


def failing_label(folder, key, stop):
    """The reading that a test stopped at, or "" when it stopped at something else."""
    steps = json.loads((Path(folder) / "cases" / f"{key}.json").read_text("utf-8"))["steps"]
    step = steps[stop["at"]] if stop["at"] < len(steps) else {}
    return re.sub(r"^(without|with) ", "", step.get("label", ""))


# ---- judging ----------------------------------------------------------------------------------------------------

def moved(label, value, past):
    """Whether a reading is outside what earlier nights showed. past = [nights, last, lowest, highest]."""
    nights, _, low, high = past
    if COUNTS.search(label):
        return value == 0 and low > 0 and nights >= (1 if label == "piece on hero" else NEW)
    if label == "fight refused":
        return value != 0 and high == 0 and nights >= NEW
    if VARIES.search(label):
        margin = 0.35 * max(abs(low), abs(high)) + 100 * (label == "fight healing")
        return nights >= NEW and not low - margin <= value <= high + margin
    margin = max(0.01 * abs(value), 0.011) + (high - low) / 2
    return not low - margin <= value <= high + margin


def changes(tonight, past):
    found = {label for label, value in tonight.items() if label in past and moved(label, value, past[label])}
    # A talent's share moves when the ability under it moves. Only a change in both the amount and the share is its own.
    for label in list(found):
        word, _, rest = label.partition(" ")
        twin = {"adds": "times", "times": "adds"}.get(word)
        if twin and f"{twin} {rest}" in tonight and f"{twin} {rest}" in past and f"{twin} {rest}" not in found:
            found.discard(label)
    return found


def broken(label, old, new):
    if label == "fight refused":
        return new != 0
    if COUNTS.search(label) or label == "fight damage":
        return old > 0 and new <= 0
    if label.startswith("adds "):
        return old != 0 and new == 0
    return False


def remember(past, label, value):
    old = past.get(label)
    past[label] = [old[0] + 1, value, min(old[2], value), max(old[3], value)] if old else [1, value, value, value]


# ---- words ------------------------------------------------------------------------------------------------------

def number(value):
    return f"{value:,.0f}" if abs(value) >= 100 or value == int(value) else f"{value:,.2f}".rstrip("0").rstrip(".")


def words(label, old, new, about):
    word, _, rest = label.partition(" ")
    if label == "fight refused":
        return f"it can't be cast any more in its test (the server's reason number is {new:.0f})"
    if label == "piece on hero":
        return "it no longer takes hold on the hero"
    match = re.match(r"(?:as is |adds |times )?(\d+) (.*)", label)
    names = {str(k): v for k, v in about["linked"].items()}
    owner = names[match.group(1)] + "'s " if match and match.group(1) in names else ""
    metric = (match.group(2) if match else rest).replace(" (rolled)", "")
    metric = re.sub(r"^effect (\d)$", lambda m: f"the size of effect {int(m.group(1)) + 1}", metric)
    metric = metric.replace("hero ", "the hero's ").replace("_", " ")
    metric = {"crit": "critical strike chance", "crit damage": "critical damage"}.get(metric, metric)
    if label.startswith(("adds ", "times ")):
        what = f"what it adds to {owner}{metric}"
    elif "set off" in label or label.startswith("piece gave"):
        what = f"how often spell {label.rsplit(' ', 1)[1]} follows"
    elif "aura on" in label:
        what = f"its aura on {'its target' if label.endswith('foe') else 'the hero'}"
    else:
        what = {"fight damage": "damage in its test fight", "fight healing": "healing in its test fight",
                "fight casts": "casts in its test fight"}.get(label, metric)
    if label.startswith("times ") and "crit" not in metric:
        return f"{what} went from {100 * (old - 1):+.1f}% to {100 * (new - 1):+.1f}%"
    if re.search(r"time$|duration|started", metric):
        return f"{what} went from {number(old / 1000)} to {number(new / 1000)} sec"
    share = f" ({100 * (new / old - 1):+.0f}%)" if old > 0 and new >= 0 else ""
    return f"{what} went from {number(old)} to {number(new)}{share}"


def line(about, found):
    """One line for a piece: its name, and the two readings that say most."""
    order = sorted(found, key=lambda label: (not broken(label, *found[label]), label.startswith("adds "), label))
    told = [label for label in order if not (label.startswith("adds ") and "times " + label[5:] in found
                                             and found["times " + label[5:]][1] != 1
                                             and "crit" not in label)]
    told = [label for label in told if not (label.startswith("times ") and
                                            (found[label][1] == 1 or "crit" in label))] or told
    more = f"; {len(told) - 2} more in all" if len(told) > 2 else ""
    return (f"**{about['name']}** ({about['kind']}, {about['spell']}): "
            + "; ".join(words(label, *found[label], about) for label in told[:2]) + more)


def section(title, lines):
    if not lines:
        return ""
    rest = f"\n- and {len(lines) - SHOWN} more, in the full report on the server" if len(lines) > SHOWN else ""
    return f"\n### {title} ({len(lines)})\n" + "\n".join("- " + text for text in lines[:SHOWN]) + rest + "\n"


# ---- the three commands -----------------------------------------------------------------------------------------

def judge(options):
    plan, history = load(options.plan / "index.json", {}), load_history(options.state)
    done, stopped = results(options.results, plan)
    skip, doubts = load(options.state / "skip.json", {}), {}
    ongoing = load(options.state / "broken.json", {})
    for key, runs in done.items():
        found = changes(runs[0], history.get(key, {}))
        if found - set(ongoing.get(key, {}).get("labels", {})):
            doubts[key] = sorted(found)
    for key, stop in stopped.items():
        label = failing_label(options.plan, key, stop)
        if key not in history:
            if not label or label in skip.get(key, []):
                continue  # it can't be tested, and a second look won't change that
            skip.setdefault(key, []).append(label)  # it never could: test the piece without this reading
        if key not in ongoing:
            doubts[key] = [f"stopped: {stop['why']}"]
    times = sorted(path.stat().st_mtime for path in options.results.rglob("result.json"))
    if len(times) > 500:
        # Nine tenths of tonight's pace, measured without the runner's start: how many tests the next plan holds.
        save(options.state / "rate.json", round(0.9 * len(times) / max(times[-1] - times[0], 1), 2))
    save(options.state / "skip.json", skip)
    save(options.state / "doubts.json", doubts)
    print(f"{len(done)} pieces read, {len(stopped)} stopped early, {len(doubts)} to test again")


def finish(options):
    state = options.state
    plan, history, seen = load(options.plan / "index.json", {}), load_history(state), load(state / "seen.json", {})
    skip, ongoing = load(state / "skip.json", {}), load(state / "broken.json", {})
    first = not history
    done, stopped = results(options.results, plan)
    again, again_stopped = results(options.again, plan) if options.again else ({}, {})
    scope, before = load(state / "scope.json", {"ours": {}, "now": options.night}), dict(seen)
    now = scope["now"]
    breaks, drifts, explained, mended, followed, unsure = [], [], [], [], [], 0
    moved_abilities, waiting, told = set(), set(), set()
    usual = set(ongoing) | {key for key in stopped if key not in history}

    def tell(key, found, is_break):
        about = plan["pieces"][key]
        under = {label.split(" ")[1] for label in found}
        if key.startswith("A"):
            moved_abilities.add(str(about["spell"]))
        elif not is_break and under <= moved_abilities:
            followed.append(line(about, found))
            return
        touched = ability_scope.changed(about["ids"], before.get(key, ""), scope["ours"])
        text = line(about, found) if found else ""
        (breaks if is_break else explained if touched else drifts).append(text + (" (we changed this)" if touched and is_break else ""))

    for key, about in sorted(plan["pieces"].items()):  # abilities (A...) first
        past = history.get(key)
        if key not in done:
            if key in again and past is None:
                history[key] = {}
                for label, value in again[key][0].items():
                    remember(history[key], label, value)
                seen[key] = now
            elif key in stopped and past and key not in again:
                if key not in ongoing and key in again_stopped:
                    breaks.append(f"**{about['name']}** ({about['kind']}, {about['spell']}): its test can't finish any "
                                  f"more ({stopped[key]['why']})")
                    ongoing[key] = {"since": options.night, "labels": {}, "text": breaks[-1]}
                    told.add(key)
                elif key not in ongoing:
                    waiting.add(key)
            elif key in stopped and past is None:
                seen.pop(key, None)
            continue
        tonight = done[key][0]
        seen[key] = now
        past = history.setdefault(key, {})
        known = ongoing.get(key, {})
        found = changes(tonight, past)
        repeats = again.get(key, [])
        sure, fluke = {}, set()
        for label in found - set(known.get("labels", {})):
            values = [run[label] for run in repeats if label in run]
            if len(values) < 2:
                fluke.add(label)  # not tested again: keep the old range, so that it is noticed again next night
                waiting.add(key)
            elif all(moved(label, value, past[label]) for value in values):
                sure[label] = [past[label][1], tonight[label]]
            elif VARIES.search(label) or COUNTS.search(label):
                unsure += 1
            elif not any(moved(label, value, past[label]) for value in values):
                fluke.add(label)  # one odd reading: forget it. When the repeats differ too, the range is widened below.
        bad = {label: pair for label, pair in sure.items() if broken(label, *pair)}
        if sure:
            tell(key, sure, bool(bad))
        if bad:
            told.add(key)
            ongoing[key] = {"since": options.night, "labels": {**known.get("labels", {}), **sure}, "text": breaks[-1]}
        elif known:
            left = {label: pair for label, pair in known["labels"].items() if label in found}
            if not left:
                mended.append(f"**{about['name']}** ({about['kind']}, {about['spell']})")
                ongoing.pop(key)
            else:
                known["labels"] = left
        held = ongoing.get(key, {}).get("labels", {})
        for label, value in tonight.items():
            if label in held or label in fluke:
                continue
            if label in sure:
                past.pop(label)
            remember(past, label, value)

    for key in waiting:  # not judged yet, so not tested yet: it stays due, and what we changed stays remembered
        if key in before:
            seen[key] = before[key]
        else:
            seen.pop(key, None)
    planned, why = len(plan["pieces"]), plan["why"]
    # Known broken pieces and ones that never could be tested stop every night. When most of the others give no result,
    # the run itself failed; only on a small night may that be a handful of new breaks.
    expected = set(plan["pieces"]) - usual
    answered = expected & (set(done) if len(expected) >= 50 else set(done) | set(stopped))
    short = len(answered) < len(expected) / 2 or (planned >= 50 and not done)
    names = {**load(state / "names.json", {}),
             **{key: f"**{about['name']}** ({about['kind']}, {about['spell']})" for key, about in plan["pieces"].items()}}
    for key in set(history) - set(plan["all"]):
        breaks.append(f"{names.get(key, key)}: it is gone from the server's data")
        history.pop(key), seen.pop(key, None), skip.pop(key, None), ongoing.pop(key, None), names.pop(key, None)
    nights = load(state / "nights.json", [])
    if options.night not in nights and not short:
        nights.append(options.night)
    for key in [k for k, entry in ongoing.items() if entry["since"] in nights and
                len(nights) - 1 - nights.index(entry["since"]) >= FORGIVEN]:
        labels = ongoing.pop(key)["labels"]  # after this many nights the new state is taken as meant
        for label in labels:
            history[key].pop(label, None)
        if not labels:
            history.pop(key)
    still = [f"{entry['text']}, since {entry['since']}" for key, entry in ongoing.items() if key not in told]
    tests, missing = [], set()
    if options.tests and options.tests.is_file():
        text = options.tests.read_text("utf-8", "replace")
        tests = sorted(set(re.findall(r"^FAIL\s+\S*?:?(wcme-[\w-]+)", text, re.M)))
        if options.fights:  # the runner starts with the longest tests, so a run that is cut off misses the short ones
            wanted = re.findall(r"(wcme-[\w-]+)\.json", options.fights.read_text("utf-8-sig"))
            missing = set(wanted) - set(re.findall(r"^(?:PASS|FAIL)\s+\S*?:?(wcme-[\w-]+)", text, re.M))
    ran = len(done)
    on = f" on server build {options.build}" if options.build else ""
    if why["weekly"]:
        head = [f"Night of {options.night}, weekly round over everything: {ran:,} of {len(plan['all']):,} abilities, "
                f"talents and enchants tested{on}."]
    elif planned:
        head = [f"Night of {options.night}: {ran:,} abilities, talents and enchants tested{on}, the ones that a patch "
                f"touches or that need another look."]
    else:
        head = [f"Night of {options.night}: no patch touched an ability, talent or enchant, so only the fight tests ran{on}."]
    if short:
        head.append("Most of the checks gave no result, so this report says little. The run itself needs a look: "
                    "patch-night.log on the server.")
    elif first:
        head.append("This was the first night, so there was nothing to compare with yet.")
    elif planned and not breaks and not drifts and not tests and not waiting and not missing:
        head.append(f"Nothing {'new ' if still else ''}broke, and nothing changed that we did not change ourselves.")
    if waiting:
        head.append(f"{len(waiting):,} pieces moved, but there was no time to test them again. They come back next night.")
    if ran < planned:
        head.append(f"{planned - ran:,} planned tests did not finish.")
    if missing:
        head.append(f"{len(missing)} fight tests did not finish: {', '.join(sorted(missing))}.")
    if why.get("left"):
        head.append(f"{why['left']:,} did not fit in tonight's window; they come next night.")
    report = "\n".join(head) + "\n"
    report += section("Stopped working", breaks) + section("Changed, and we did not change it", drifts)
    report += section("Fight tests that failed", tests) + section("Still broken", still)
    report += section("Working again", mended)
    if followed:
        report += f"\n{len(followed)} talents and enchants moved along with an ability that changed.\n"
    if explained:
        report += f"\n{len(explained)} more changed because of our own updates.\n"
    full = report + "".join(f"\n### {title}\n" + "\n".join("- " + text for text in lines) + "\n" for title, lines in
                            (("All that stopped working", breaks), ("All unexplained changes", drifts),
                             ("Moved along with an ability", followed),
                             ("All changes from our own updates", explained)) if lines)
    old = load(state / "report.json", {})
    save_history(state, history)
    save(state / "names.json", names)
    save(state / "seen.json", seen)
    save(state / "skip.json", skip)
    save(state / "broken.json", ongoing)
    save(state / "nights.json", nights[-60:])
    news = bool(short or waiting or missing or breaks or drifts or set(tests) - set(old.get("tests", [])))
    save(state / "report.json", {"night": options.night, "news": news, "tests": tests, "text": report})
    (state / "report.md").write_text(full, "utf-8")
    print(f"{ran} tested, {len(breaks)} stopped working, {len(drifts)} changed without our doing, "
          f"{len(explained)} changed by our updates, {len(mended)} working again, {len(still)} still broken, "
          f"{len(tests)} fight tests failed, {unsure} readings only wavered")


def github(settings, method, path, body=None):
    """One call to our repository's issues. The token is the one the in-game bug reports use; it is never printed."""
    repo = str(settings.get("githubRepo", "")).strip() or "JaTynan/coa-wildcard-mystic"
    request = urllib.request.Request(
        f"https://api.github.com/repos/{repo}/{path}", method=method,
        data=None if body is None else json.dumps(body).encode("utf-8"),
        headers={"Authorization": "Bearer " + str(settings["githubToken"]).strip(), "User-Agent": "Wildcard-NightlyChecks",
                 "Accept": "application/vnd.github+json", "X-GitHub-Api-Version": "2022-11-28"})
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.loads(response.read())


def post(options, call=github):
    try:
        settings = json.loads(options.settings.read_text("utf-8-sig"))
    except (OSError, ValueError):
        settings = {}
    if not isinstance(settings, dict) or not str(settings.get("githubToken", "")).strip():
        print("not posted: no githubToken in the settings file")
        return
    report = load(options.state / "report.json", {})
    if options.skipped:
        text, news = f"Night of {options.night}: the ability checks did not run. {options.skipped}\n", True
        earlier = f"\nLast report before that:\n\n{report['text']}" if report else ""
    elif report:
        text, news, earlier = report["text"], report["news"], ""
    else:
        return
    body = text + earlier + "\n_Written by the server after patch night (tests/gameplay/README.md)._\n"
    known = load(options.state / "issue.json", 0)  # GitHub may drop the label, so the number is what counts
    found = [call(settings, "GET", f"issues/{known}")] if known else []
    if not found or found[0].get("state") != "open":
        found = [issue for issue in call(settings, "GET", "issues?state=open&per_page=100&labels=" +
                                         ISSUE_LABEL.replace(" ", "%20")) if issue["title"] == ISSUE_TITLE]
    if found:
        call(settings, "PATCH", f"issues/{found[0]['number']}", {"body": body})
        if options.skipped and "the ability checks did not run" in (found[0].get("body") or ""):
            news = False  # one comment for a row of skipped nights
        if news:
            call(settings, "POST", f"issues/{found[0]['number']}/comments", {"body": text})
        save(options.state / "issue.json", found[0]["number"])
        print(f"posted to issue #{found[0]['number']}" + (" with a comment" if news else ""))
    else:
        issue = call(settings, "POST", "issues", {"title": ISSUE_TITLE, "body": body, "labels": [ISSUE_LABEL]})
        save(options.state / "issue.json", issue["number"])
        print(f"posted as new issue #{issue['number']}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=("judge", "finish", "post"))
    for name in ("plan", "results", "again", "state", "tests", "fights", "settings"):
        parser.add_argument(f"--{name}", type=Path)
    for name in ("night", "build", "skipped"):
        parser.add_argument(f"--{name}", default="")
    options = parser.parse_args()
    options.state.mkdir(parents=True, exist_ok=True)
    try:
        {"judge": judge, "finish": finish, "post": post}[options.command](options)
    except Exception as error:
        if options.command == "post":
            sys.exit(f"post failed: {type(error).__name__} {getattr(error, 'code', '')}")  # its text could hold the token
        raise


if __name__ == "__main__":
    main()
