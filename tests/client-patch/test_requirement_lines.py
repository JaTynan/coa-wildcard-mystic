"""The "Requires" lines players read: the client rows that dropped a stance or weapon rule agree with the server's own
rows in sql/enchants, the enchants whose text now names their rule do so before any embedded tooltip, and the website adds
the lines the game adds by itself. Run: python3 tests/client-patch/test_requirement_lines.py"""
import re
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "client-patch"), str(ROOT / "launcher" / "tooltips")]
import racials  # noqa: E402
import wildcard_tooltips as tips  # noqa: E402

NAMES = {1: "Cat Form", 5: "Bear Form", 8: "Dire Bear Form", 18: "Defensive Stance", 24: "Righteous Fury"}


def server_rows(spells):
    """The last sql/enchants row of each spell in spell_dbc, up to the item columns (the text columns come later)."""
    found = {}
    for path in sorted((ROOT / "sql" / "enchants").glob("*.sql")):
        for statement in re.findall(r"^(?:INSERT(?: IGNORE)?|REPLACE) INTO `spell_dbc`.*?;$", path.read_text(encoding="utf-8"), re.S | re.M):
            for match in re.finditer(r"^\((\d+), (.*)$", statement, re.M):
                if int(match[1]) in spells:
                    found[int(match[1])] = [match[1], *match[2].split(", ")[:racials.ITEM_KINDS]]
    return found


def row(**columns):
    values = [0] * 234
    values[tips.C_ITEM_CLASS] = 0xffffffff
    for name, value in columns.items():
        values[getattr(tips, "C_" + name)] = value
    return values


class RequirementLines(unittest.TestCase):
    def test_client_rows_follow_the_server(self):
        listed = {**racials.NO_LONGER_REQUIRED, **racials.TWO_HANDED_WITH_STAVES}
        server = server_rows(listed)
        self.assertEqual(set(listed) - set(server), set())
        for spell, columns in listed.items():
            for column, value in columns.items():
                self.assertEqual(int(server[spell][column]) & 0xffffffff, value, (spell, column))
                self.assertEqual(racials.VALUES[spell][column], value, (spell, column))

    def test_texts_name_their_rule_before_the_embedded_tooltip(self):
        text = racials.text(274318, 170, "Generators grant you a stack.\r\n@s:274266:0@")
        self.assertEqual(text, "Generators grant you a stack.\r\n\r\nRequires a shield.\r\n@s:274266:0@")
        self.assertTrue(racials.text(276007, 170, "Cold.").endswith("Frost Presence or Mana-Forged Barrier."))

    def test_website_adds_the_games_own_lines(self):
        lines = tips.client_requirements
        self.assertEqual(lines(row(FORMS=1 << 17 | 1 << 23), NAMES), ["Defensive Stance or Righteous Fury"])
        self.assertEqual(lines(row(FORMS=0x91), NAMES), ["Cat Form, Bear Form or Dire Bear Form"])
        self.assertEqual(lines(row(FORMS=1, ATTR2=tips.ATTR2_ALSO_WITHOUT_FORM), NAMES), [])
        self.assertEqual(lines(row(ITEM_CLASS=4, ITEM_KINDS=64), NAMES), ["Shields"])
        self.assertEqual(lines(row(ITEM_CLASS=2, ITEM_KINDS=0x562), NAMES), ["Two-Handed Melee Weapon"])
        self.assertEqual(lines(row(ITEM_CLASS=2, ITEM_KINDS=0x8000, TARGETS=tips.TARGET_ITEM), NAMES), [])
        self.assertEqual(lines(row(ITEM_CLASS=2), NAMES), [])
        self.assertEqual(lines(row(), NAMES), [])


if __name__ == "__main__":
    unittest.main()
