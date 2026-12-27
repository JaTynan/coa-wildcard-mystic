"""python -B -m unittest discover -s tests/gameplay/nightly"""
import argparse
import gzip
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ability_report as report  # noqa: E402
import ability_scope as scope  # noqa: E402

FIREBALL = {"key": "A25306", "kind": "ability", "name": "Fireball", "spell": 25306, "linked": {}, "ids": [25306]}
TALENT = {"key": "T11083", "kind": "talent", "name": "Fire Power", "spell": 11083, "linked": {"25306": "Fireball"},
          "ids": [11083, 25306]}


class Case(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)
        self.state, self.repo = self.root / "state", self.root / "repo"
        self.state.mkdir()
        (self.repo / "sql").mkdir(parents=True)
        self.source("SELECT 1000;")
        self.day, self.build, self.rows, self.plans = 0, "wcme-server-0.1-build1", {"25306": 1}, set()
        self.tests = self.fights = None
        self.why = {"called": 0, "weekly": 2}

    def source(self, text):
        (self.repo / "sql" / "a.sql").write_text(text, "utf-8")

    def folder(self, name, pieces, planned, runs):
        plan, results = self.root / f"{name}-plan", self.root / f"{name}-results"
        (plan / "cases").mkdir(parents=True)
        (plan / "index.json").write_text(json.dumps({"all": list(pieces), "why": self.why, "pieces": {
            key: about for key, about in pieces.items() if planned is None or key in planned}}), "utf-8")
        for key, copies in runs.items():
            for i, values in enumerate(copies):
                steps = [{"action": "snapshot", "label": label, "actual": str(value)}
                         for label, value in (values or {}).items()]
                (plan / "cases" / f"{key}.json").write_text(json.dumps({"steps": [{"label": "learn piece"}]}), "utf-8")
                (results / f"{key}-{i}").mkdir(parents=True)
                (results / f"{key}-{i}" / "result.json").write_text(json.dumps(
                    {"scenario": f"{key} name", "steps": steps, "completed_steps": "0", "message": "Spell learning failed",
                     "status": "failed" if values is None else "passed"}), "utf-8")
        return plan, results

    def night(self, runs, again=None, pieces=None, planned=None):
        """One night; runs = {key: readings}, again = {key: readings of the second look}. Returns the report."""
        self.day += 1
        pieces = pieces or {"A25306": FIREBALL, "T11083": TALENT}
        pieces = {key: about for key, about in pieces.items()}
        plan, results = self.folder(f"n{self.day}", pieces, planned, {key: [values] for key, values in runs.items()})
        options = argparse.Namespace(plan=plan, results=results, state=self.state, tests=self.tests, fights=self.fights, build="",
                                     night=f"2026-12-{self.day:02}", again=None)
        scope.update(self.state, self.repo, f"{options.night} 03:31", self.build, self.rows, self.plans)
        report.judge(options)
        self.doubts = json.loads((self.state / "doubts.json").read_text("utf-8"))
        if again:
            options.again = self.folder(f"again{self.day}", pieces, planned, {key: [v] * 3 for key, v in again.items()})[1]
        report.finish(options)
        return json.loads((self.state / "report.json").read_text("utf-8"))


class Nights(Case):
    def test_quiet_night(self):
        self.assertIn("first night", self.night({"A25306": {"as is 25306 damage": 1500}})["text"])
        quiet = self.night({"A25306": {"as is 25306 damage": 1500}})
        self.assertFalse(quiet["news"])
        self.assertIn("Nothing broke", quiet["text"])

    def test_a_run_without_results_is_never_a_quiet_night(self):
        self.night({"A25306": {"as is 25306 damage": 1500}, "T11083": {"piece on hero": 1}})
        empty = self.night({})
        self.assertTrue(empty["news"])
        self.assertNotIn("Nothing broke", empty["text"])

    def test_a_fight_test_that_did_not_finish_is_named(self):
        fine = {"A25306": {"as is 25306 damage": 1500}, "T11083": {"piece on hero": 1}}
        self.night(fine)
        self.tests, self.fights = self.root / "output.txt", self.root / "fights.txt"
        self.tests.write_text("PASS exploratory:wcme-a 1.0\nPASS exploratory:a25306 1.0\n", "utf-8")
        self.fights.write_text("C:\\x\\wcme-a.json\r\nC:\\x\\wcme-b-c.json\r\n", "utf-8")
        cut = self.night(fine)
        self.assertTrue(cut["news"])
        self.assertIn("1 fight tests did not finish: wcme-b-c.", cut["text"])
        self.assertNotIn("Nothing broke", cut["text"])

    def test_change_needs_the_second_look(self):
        self.night({"A25306": {"as is 25306 damage": 1500}})
        waiting = self.night({"A25306": {"as is 25306 damage": 1200}})
        self.assertEqual(["A25306"], list(self.doubts))
        self.assertTrue(waiting["news"])
        self.assertIn("1 pieces moved, but there was no time to test them again", waiting["text"])
        odd = self.night({"A25306": {"as is 25306 damage": 1200}}, {"A25306": {"as is 25306 damage": 1500}})
        self.assertFalse(odd["news"])
        real = self.night({"A25306": {"as is 25306 damage": 1200}}, {"A25306": {"as is 25306 damage": 1200}})
        self.assertIn("damage went from 1,500 to 1,200 (-20%)", real["text"])
        self.assertFalse(self.night({"A25306": {"as is 25306 damage": 1200}})["news"])

    def test_our_own_change_is_not_news(self):
        self.night({"A25306": {"as is 25306 damage": 1500}})
        self.source("SELECT 1000;\nUPDATE spell_bonus_data SET direct_bonus = 0.8 WHERE entry = 25306;")
        ours = self.night({"A25306": {"as is 25306 damage": 1200}}, {"A25306": {"as is 25306 damage": 1200}})
        self.assertFalse(ours["news"])
        self.assertIn("1 more changed because of our own updates", ours["text"])

    def test_talent_is_not_blamed_for_its_ability(self):
        self.night({"T11083": {"without 25306 damage": 1500, "with 25306 damage": 1650}})
        self.night({"T11083": {"without 25306 damage": 1200, "with 25306 damage": 1320}})
        self.assertEqual({}, self.doubts)

    def test_talent_that_moves_with_its_ability_is_only_counted(self):
        before = {"A25306": {"as is 25306 damage": 1500}, "T11083": {"without 25306 damage": 1500, "with 25306 damage": 1650}}
        after = {"A25306": {"as is 25306 damage": 1200}, "T11083": {"without 25306 damage": 1200, "with 25306 damage": 1300}}
        self.night(before)
        text = self.night(after, after)["text"]
        self.assertIn("did not change it (1)", text)
        self.assertIn("1 talents and enchants moved along with an ability that changed", text)

    def test_break_stays_until_it_works_again(self):
        good = {"T11083": {"without 25306 damage": 1500, "with 25306 damage": 1650}}
        bad = {"T11083": {"without 25306 damage": 1500, "with 25306 damage": 1500}}
        only = {"T11083": TALENT}
        self.night(good, pieces=only)
        broke = self.night(bad, bad, only)
        self.assertTrue(broke["news"])
        self.assertIn("### Stopped working (1)", broke["text"])
        still = self.night(bad, pieces=only)
        self.assertEqual({}, self.doubts)
        self.assertFalse(still["news"])
        self.assertIn("### Still broken", still["text"])
        self.assertIn("### Working again (1)", self.night(good, pieces=only)["text"])
        self.assertNotIn("Fire Power", self.night(good, pieces=only)["text"])

    def test_a_second_run_on_the_same_day_still_names_the_break(self):
        good, bad = {"T11083": {"piece on hero": 1}}, {"T11083": {"piece on hero": 0}}
        only = {"T11083": TALENT}
        self.night(good, pieces=only)
        self.night(bad, bad, only)
        broken = json.loads((self.state / "broken.json").read_text("utf-8"))
        broken["T11083"]["since"] = "2026-12-03"
        (self.state / "broken.json").write_text(json.dumps(broken), "utf-8")
        again = self.night(bad, pieces=only)
        self.assertIn("Still broken", again["text"])

    def test_dice_need_three_nights(self):
        cast, silent = {"T11083": {"fight set off 64343": 2}}, {"T11083": {"fight set off 64343": 0}}
        self.night(cast), self.night(cast)
        self.assertFalse(self.night(silent, silent)["news"])
        self.setUp()
        self.night(cast), self.night(cast), self.night(cast)
        self.assertIn("Stopped working", self.night(silent, silent)["text"])

    def test_piece_that_can_not_be_learned_any_more(self):
        self.night({"T11083": {"piece on hero": 1}})
        lost = self.night({"T11083": None}, {"T11083": None})
        self.assertIn("its test can't finish any more (Spell learning failed)", lost["text"])
        self.assertIn("Still broken", self.night({"T11083": None}, {"T11083": None})["text"])
        self.assertIn("Working again", self.night({"T11083": {"piece on hero": 1}})["text"])

    def test_piece_that_stops_without_a_second_look(self):
        self.night({"T11083": {"piece on hero": 1}, "A25306": {"as is 25306 damage": 1500}})
        lost = self.night({"T11083": None, "A25306": {"as is 25306 damage": 1500}})
        self.assertTrue(lost["news"])
        self.assertNotIn("Nothing broke", lost["text"])

    def test_after_two_weeks_a_break_counts_as_meant(self):
        fine = {"as is 25306 damage": 1500}
        self.night({"T11083": {"piece on hero": 1}, "A25306": fine})
        for _ in range(report.FORGIVEN + 4):
            last = self.night({"T11083": None, "A25306": fine}, {"T11083": None})
        self.assertFalse(last["news"])
        self.assertEqual({}, self.doubts)

    def test_piece_that_never_could_be_learned(self):
        self.assertFalse(self.night({"T11083": None, "A25306": {"as is 25306 damage": 1500}})["news"])
        self.assertEqual({"T11083": ["learn piece"]}, json.loads((self.state / "skip.json").read_text("utf-8")))

    def test_piece_that_left_the_data(self):
        self.night({"A25306": {"as is 25306 damage": 1500}, "T11083": {"piece on hero": 1}})
        gone = self.night({"A25306": {"as is 25306 damage": 1500}}, pieces={"A25306": FIREBALL})
        self.assertIn("**Fire Power** (talent, 11083): it is gone from the server's data", gone["text"])

    def test_a_break_without_a_second_look_is_not_forgotten(self):
        good = {"T11083": {"fight casts": 2, "fight damage": 900, "fight refused": 0}}
        bad = {"T11083": {"fight casts": 0, "fight damage": 0, "fight refused": 12}}
        self.night(good), self.night(good), self.night(good)
        self.assertIn("no time to test", self.night(bad)["text"])
        self.assertIn("### Stopped working (1)", self.night(bad, bad)["text"])

    def test_same_night_twice(self):
        self.night({"A25306": {"as is 25306 damage": 1500}})
        self.day -= 1
        for path in self.root.glob("n1-*"):
            path.rename(path.with_name("old-" + path.name))
        self.night({"A25306": {"as is 25306 damage": 1500}})
        self.assertEqual(1, len(json.loads((self.state / "nights.json").read_text("utf-8"))))


class Scope(Case):
    """Which pieces are due after a change."""
    READ = {"A25306": {"as is 25306 damage": 1500}, "T11083": {"piece on hero": 1}}

    def due(self):
        notes = scope.update(self.state, self.repo, f"2026-12-{self.day + 1:02} 03:31", self.build, self.rows, self.plans)
        load = lambda name: report.load(self.state / name, {})  # noqa: E731
        return [[piece["key"] for piece in part] for part in
                scope.due([FIREBALL, TALENT], lambda piece: piece["ids"], notes, load("seen.json"), load("broken.json"))]

    def test_nothing_changed(self):
        self.night(self.READ)
        self.assertEqual([[], []], self.due())

    def test_our_change_calls_for_the_piece_and_what_works_on_it(self):
        self.night(self.READ)
        self.source("SELECT 1000;\nUPDATE x SET y = 1 WHERE id = 25306;")
        self.assertEqual([["A25306", "T11083"], []], self.due())
        self.night(self.READ)
        self.assertEqual([[], []], self.due())
        self.source("SELECT 1000;\nUPDATE x SET y = 1 WHERE id = 25306;\nSELECT 11083;")
        self.assertEqual([["T11083"], []], self.due())

    def test_a_line_that_another_file_has_too(self):
        (self.repo / "sql" / "b.sql").write_text("UPDATE x SET y = 0.8 WHERE id = 11083;", "utf-8")
        self.source("SELECT 1000;")
        self.night(self.READ)
        self.source("SELECT 1000;\nUPDATE x SET y = 0.8 WHERE id = 11083;")
        self.assertEqual([["T11083"], []], self.due())

    def test_a_changed_number_beside_its_spell(self):
        text = "UPDATE x\nSET y = 0.8\nWHERE id = 11083;" + "\n--" * 9 + "\nSELECT 25306;"
        self.source(text)
        self.night(self.READ)
        self.source(text.replace("0.8", "0.5"))
        self.assertEqual([["T11083"], []], self.due())

    def test_ranges(self):
        self.assertEqual({500, 501, 502}, scope.spell_ids(["id BETWEEN 500 AND 502"]) - {503})

    def test_only_a_fight_setting_starts_a_round(self):
        folder = self.repo / "server-settings"
        folder.mkdir()
        lines = "a.conf | Wildcard.Rate = 1\nb.conf | Wildcard.ShadowLayer.Maps = 0\nb.conf | AiPlayerbot.Bots = 600\n"
        (folder / "server-settings.txt").write_text(lines, "utf-8")
        self.night(self.READ)
        (folder / "server-settings.txt").write_text(lines.replace("600", "700").replace("Maps = 0", "Maps = 1"), "utf-8")
        self.assertEqual([[], []], self.due())
        (folder / "server-settings.txt").write_text(lines.replace("Rate = 1", "Rate = 2"), "utf-8")
        self.day += 1
        self.assertEqual([[], ["A25306", "T11083"]], self.due())

    def test_the_first_night_kept_only_lines(self):
        self.night(self.READ)
        (self.state / "files.json.gz").unlink()
        (self.state / "source.txt.gz").write_bytes(gzip.compress(b"SELECT 1000;"))
        self.source("SELECT 1000;\nSELECT 11083;")
        self.assertEqual([["T11083"], []], self.due())
        self.assertFalse((self.state / "source.txt.gz").exists())

    def test_a_change_waits_for_a_night_that_was_skipped(self):
        self.night(self.READ)
        self.source("SELECT 25306;")
        self.due()
        self.day += 3
        self.assertEqual([["A25306", "T11083"], []], self.due())

    def test_a_second_run_on_the_same_day_sees_what_changed_in_between(self):
        self.night(self.READ)
        self.source("SELECT 25306;")
        notes = scope.update(self.state, self.repo, "2026-12-01 14:00", self.build, self.rows, self.plans)
        self.assertTrue(scope.changed([25306], report.load(self.state / "seen.json", {})["A25306"], notes["ours"]))

    def test_the_notes_of_the_first_night_had_dates_only(self):
        self.night(self.READ)
        (self.state / "scope.json").unlink()
        (self.state / "seen.json").write_text(json.dumps({"A25306": "2026-12-01", "T11083": "2026-12-01"}), "utf-8")
        self.assertEqual([[], []], self.due())

    def test_many_known_breaks_do_not_look_like_a_failed_run(self):
        pieces = {f"E{n}": {**TALENT, "key": f"E{n}", "spell": n, "ids": [n]} for n in range(5000, 5080)}
        fine, stop = {key: {"piece on hero": 1} for key in pieces}, dict.fromkeys(list(pieces)[:60])
        self.night(fine, pieces=pieces)
        self.night({**fine, **stop}, stop, pieces=pieces)
        usual = self.night({**fine, **stop}, pieces=pieces)
        self.assertFalse(usual["news"])
        self.assertNotIn("gave no result", usual["text"])
        self.assertIn("gave no result", self.night(dict.fromkeys(pieces), pieces=pieces)["text"])

    def test_code_is_tested_again_with_the_next_build(self):
        self.night(self.READ)
        (self.repo / "patches").mkdir()
        (self.repo / "patches" / "K9.ps1").write_text("case 11083:", "utf-8")
        self.assertEqual([["T11083"], []], self.due())
        self.night(self.READ)
        self.assertEqual([[], []], self.due())
        self.build = "wcme-server-0.1-build2"
        self.assertEqual([["T11083"], []], self.due())
        half = {**self.READ, "T11083": {"piece on hero": 0}}
        self.assertIn("(we changed this)", self.night(half, {"T11083": half["T11083"]})["text"])

    def test_changed_data_that_we_did_not_name(self):
        self.night(self.READ)
        self.rows = {"25306": 2}
        self.assertEqual([["A25306", "T11083"], []], self.due())
        weaker = {"A25306": {"as is 25306 damage": 1200}}
        self.assertIn("did not change it (1)", self.night({**self.READ, **weaker}, weaker)["text"])

    def test_our_change_that_reaches_the_data_later(self):
        self.night(self.READ)
        self.source("SELECT 25306;")
        self.night(self.READ)
        self.rows = {"25306": 2}
        weaker = {"A25306": {"as is 25306 damage": 1200}}
        text = self.night({**self.READ, **weaker}, weaker)["text"]
        self.assertIn("1 more changed because of our own updates", text)

    def test_an_open_pull_request_calls_once(self):
        self.night(self.READ)
        self.plans = {11083}
        self.assertEqual([["T11083"], []], self.due())
        self.night(self.READ)
        self.assertEqual([[], []], self.due())

    def test_weekly_round_and_new_core_release(self):
        self.night(self.READ)
        self.day = 6
        self.assertEqual([[], []], self.due())
        self.day = 7
        self.assertEqual([[], ["A25306", "T11083"]], self.due())
        self.night({"A25306": self.READ["A25306"]})
        self.assertEqual([[], ["T11083"]], self.due())  # what did not fit comes the night after
        self.night(self.READ)
        self.assertEqual([[], []], self.due())
        self.build = "wcme-server-0.2-build9"
        self.assertEqual([[], ["A25306", "T11083"]], self.due())

    def test_our_change_is_remembered_until_it_was_tested_again(self):
        self.night(self.READ)
        self.source("SELECT 25306;")
        weaker = {**self.READ, "A25306": {"as is 25306 damage": 1200}}
        self.assertIn("no time to test", self.night(weaker)["text"])
        self.assertEqual("A25306", self.due()[0][0])
        self.assertIn("because of our own updates", self.night(weaker, {"A25306": weaker["A25306"]})["text"])

    def test_broken_pieces_stay_due(self):
        self.night(self.READ)
        off = {"T11083": {"piece on hero": 0}}
        self.night({**self.READ, **off}, off)
        self.assertEqual([["T11083"], []], self.due())

    def test_a_night_without_changes_is_quiet(self):
        self.night(self.READ)
        self.why = {"called": 0, "weekly": 0}
        quiet = self.night({}, planned=[])
        self.assertFalse(quiet["news"])
        self.assertIn("no patch touched an ability", quiet["text"])

    def test_pull_requests_give_numbers_of_our_own_branches_only(self):
        ours, other = {"repo": {"full_name": scope.REPO}}, {"repo": {"full_name": "someone/copy"}}
        files = {"pulls/1/files": [{"filename": "sql/a.sql", "patch": "@@ -1,2 +3 @@\n 11111\n+22222\n-33333"},
                                   {"filename": "docs/a.md", "patch": "+44444"}],
                 "pulls/2/files": [{"filename": "sql/a.sql", "patch": "+55555"}]}
        call = lambda path: files.get(path.split("?")[0]) or [  # noqa: E731
            {"number": 1, "head": ours}, {"number": 2, "head": other}, {"number": 3, "head": {"repo": None}}]
        self.assertEqual({22222, 33333}, scope.planned(call))


class Posting(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.state = Path(folder.name)
        self.settings = self.state / "signup-settings.json"
        self.settings.write_text(json.dumps({"githubToken": "secret"}), "utf-8")
        self.calls, self.issues, self.one = [], [], {"state": "closed"}

    def github(self, settings, method, path, body=None):
        self.calls.append((method, path.split("?")[0]))
        if path == "issues/9" and method == "GET":
            return self.one
        return self.issues if method == "GET" else {"number": 9}

    def post(self, news=True, skipped=""):
        (self.state / "report.json").write_text(json.dumps({"news": news, "text": "Night of x"}), "utf-8")
        self.calls = []
        report.post(argparse.Namespace(state=self.state, settings=self.settings, skipped=skipped, night="x"), self.github)
        return self.calls

    def test_first_report_opens_the_issue(self):
        self.assertEqual([("GET", "issues"), ("POST", "issues")], self.post())

    def test_comment_only_with_news(self):
        self.issues = [{"title": report.ISSUE_TITLE, "number": 9, "body": ""}]
        self.assertEqual([("GET", "issues"), ("PATCH", "issues/9")], self.post(news=False))
        self.assertIn(("POST", "issues/9/comments"), self.post())

    def test_one_comment_for_a_row_of_skipped_nights(self):
        self.issues = [{"title": report.ISSUE_TITLE, "number": 9, "body": ""}]
        self.assertIn(("POST", "issues/9/comments"), self.post(skipped="Reason: disk"))
        self.issues[0]["body"] = "Night of x: the ability checks did not run. Reason: disk"
        self.assertNotIn(("POST", "issues/9/comments"), self.post(skipped="Reason: disk"))

    def test_the_issue_is_found_without_its_label(self):
        self.post()
        self.assertEqual("9", (self.state / "issue.json").read_text("utf-8"))
        self.one = {"title": report.ISSUE_TITLE, "number": 9, "body": "", "state": "open"}
        self.assertEqual([("GET", "issues/9"), ("PATCH", "issues/9")], self.post(news=False))

    def test_nothing_without_a_token(self):
        self.settings.write_text("{}", "utf-8")
        self.assertEqual([], self.post())


if __name__ == "__main__":
    unittest.main()
