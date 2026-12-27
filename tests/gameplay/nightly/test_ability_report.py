"""python -B -m unittest discover -s tests/gameplay/nightly"""
import argparse
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ability_report as report  # noqa: E402

FIREBALL = {"key": "A25306", "kind": "ability", "name": "Fireball", "spell": 25306, "linked": {}, "ids": [25306]}
TALENT = {"key": "T11083", "kind": "talent", "name": "Fire Power", "spell": 11083, "linked": {"25306": "Fireball"},
          "ids": [11083, 25306]}


class Nights(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)
        self.state, self.repo = self.root / "state", self.root / "repo"
        self.state.mkdir()
        (self.repo / "sql").mkdir(parents=True)
        self.source("SELECT 1000;")
        self.day = 0

    def source(self, text):
        (self.repo / "sql" / "a.sql").write_text(text, "utf-8")

    def folder(self, name, pieces, runs):
        plan, results = self.root / f"{name}-plan", self.root / f"{name}-results"
        (plan / "cases").mkdir(parents=True)
        (plan / "index.json").write_text(json.dumps({"all": list(pieces), "pieces": pieces}), "utf-8")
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

    def night(self, runs, again=None, pieces=None):
        """One night; runs = {key: readings}, again = {key: readings of the second look}. Returns the report."""
        self.day += 1
        pieces = pieces or {"A25306": FIREBALL, "T11083": TALENT}
        pieces = {key: about for key, about in pieces.items()}
        plan, results = self.folder(f"n{self.day}", pieces, {key: [values] for key, values in runs.items()})
        options = argparse.Namespace(plan=plan, results=results, state=self.state, repo=self.repo, tests=None, build="",
                                     night=f"2026-12-{self.day:02}", again=None)
        report.judge(options)
        self.doubts = json.loads((self.state / "doubts.json").read_text("utf-8"))
        if again:
            options.again = self.folder(f"again{self.day}", pieces, {key: [v] * 3 for key, v in again.items()})[1]
        report.finish(options)
        return json.loads((self.state / "report.json").read_text("utf-8"))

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
        self.night(good)
        broke = self.night(bad, bad)
        self.assertTrue(broke["news"])
        self.assertIn("### Stopped working (1)", broke["text"])
        still = self.night(bad)
        self.assertEqual({}, self.doubts)
        self.assertFalse(still["news"])
        self.assertIn("Still broken from earlier nights", still["text"])
        self.assertIn("### Working again (1)", self.night(good)["text"])
        self.assertNotIn("Fire Power", self.night(good)["text"])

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
