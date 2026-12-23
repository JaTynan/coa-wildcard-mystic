"""How the wiki files changes under pages (launcher/tooltips/wiki_history.py).

Run from the repository root: python3 -m unittest discover -s tests/website
"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "launcher" / "tooltips"))
import wiki_history as wiki  # noqa: E402

ENTRIES = [{"id": 1, "name": "Frost Nova", "class": "Mage"}, {"id": 2, "name": "Charge", "class": "Warrior"},
           {"id": 3, "name": "Swipe", "class": "Druid"}, {"id": 4, "name": "Swipe", "class": "General"},
           {"id": 5, "name": "Barrage", "class": "Hunter"}]
ENCHANTS = [{"spell": 100, "name": "Barrage"}, {"spell": 101, "name": "Compound Power"},
            {"spell": 102, "name": "Pure Shadow", "quality": "Epic"}, {"spell": 103, "name": "Pure Shadow", "quality": "Legendary"}]
RACES = [{"race": "Undead", "words": ["Cannibalize"]}]


def row(subject, detail="", area="abilities", group="General", **more):
    return {"date": "2026-12-01", "number": 1, "type": "fix", "area": area, "group": group,
            "subject": subject, "detail": detail, **more}


class Matching(unittest.TestCase):
    def setUp(self):
        self.names = wiki.Names(ENTRIES, ENCHANTS, RACES)

    def pages(self, *args, **more):
        return {kind: ids for kind, ids in self.names.pages(row(*args, **more)).items() if ids}

    def test_exact_name_and_curly_apostrophes(self):
        self.assertEqual(self.pages("Frost  nova"), {"entries": [1]})

    def test_the_class_tag_picks_between_two_abilities_of_one_name(self):
        self.assertEqual(self.pages("Swipe", group="Druid"), {"entries": [3]})
        self.assertEqual(self.pages("Swipe", group="Mage"), {"entries": [3, 4]})

    def test_an_enchant_and_an_ability_of_one_name(self):
        self.assertEqual(self.pages("Barrage", area="enchants", group=""), {"enchants": [100]})
        self.assertEqual(self.pages("Barrage", group="Hunter"), {"entries": [5]})
        self.assertEqual(self.pages("Barrage (Legendary Mystic Enchant)", group="Hunter"), {"enchants": [100]})

    def test_a_named_quality_picks_the_enchant(self):
        self.assertEqual(self.pages("Pure Shadow (Epic)", area="enchants", group=""), {"enchants": [102]})
        self.assertEqual(self.pages("Legendary Pure Shadow", area="enchants", group=""), {"enchants": [103]})
        self.assertEqual(self.pages("Pure Shadow", "The Epic enchant now works", area="enchants", group=""), {"enchants": [102]})
        self.assertEqual(self.pages("Pure Shadow", area="enchants", group=""), {"enchants": [102, 103]})

    def test_a_line_about_several_names(self):
        self.assertEqual(self.pages("Frost Nova and Charge"), {"entries": [1, 2]})

    def test_a_single_word_inside_a_sentence_is_not_a_name(self):
        self.assertEqual(self.pages("Bots now charge less often"), {})

    def test_racials(self):
        self.assertEqual(self.pages("Cannibalize", group="Racials"), {"races": ["Undead"]})


class History(unittest.TestCase):
    def test_a_corrected_pull_request_replaces_its_archived_lines(self):
        archived, fresh = [row("Frost Nova", "old")], [row("Frost Nova", "new")]
        self.assertEqual([r["detail"] for r in wiki.merge(archived, fresh)], ["new"])

    def test_the_same_change_counts_once_on_a_page(self):
        data, _ = wiki.build([row("Frost Nova", "works"), row("Frost Nova", "works")], wiki.Names(ENTRIES, ENCHANTS, RACES))
        self.assertEqual(data["entries"], {"1": [0]})

    def test_unmatched_lines_are_reported_and_guides_catch_their_topics(self):
        names = wiki.Names(ENTRIES, ENCHANTS, RACES)
        topics = wiki.topic_finders([{"slug": "manastorm", "topics": ["Manastorm"]}])
        data, unmatched = wiki.build([row("Forst Nova"), row("Manastorm loot", area="dungeons", group="")], names, topics)
        self.assertEqual([r["subject"] for r in unmatched], ["Forst Nova"])
        self.assertEqual(data["guides"], {"manastorm": [0]})

    def test_checking_a_description(self):
        names = wiki.Names(ENTRIES, ENCHANTS, RACES)
        body = "Text\nChangelog: fix: [Mage] Frost Nova | works\nChangelog: fix: [Mage] [With the next server build] Forst Nova | works\n" \
               "Changelog: site: Home | faster\nChangelog: internal: tools\n"
        self.assertEqual([(lands, lost) for _, lands, lost in wiki.check_lines(body, names, {}, {"mage"})],
                         [("entries 1", False), ("", True), ("", False)])


if __name__ == "__main__":
    unittest.main()
