"""Nat Pagle's Anglers (client-patch/anglers.py) on a made-up client, and its agreement with patches/E5-anglers.ps1.

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import re
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "client-patch"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import anglers  # noqa: E402
import custom_spells  # noqa: E402
from test_trophy_fish import read, table  # noqa: E402


class Anglers(unittest.TestCase):
    def test_faction_rows(self):
        faction = table([(169, 10) + (0,) * 55], anglers.FACTION_FIELDS)
        rows, text = read(anglers.client_faction(faction))
        row = {r[0]: r for r in rows}[anglers.FACTION]
        self.assertEqual(row[1], anglers.REPUTATION_INDEX)
        self.assertEqual(row[18], anglers.FACTION_PARENT)
        self.assertEqual(text(row[23]), anglers.FACTION_NAME)
        once = anglers.client_faction(faction)
        self.assertEqual(anglers.client_faction(once), once)
        taken = table([(169, anglers.REPUTATION_INDEX) + (0,) * 55], anglers.FACTION_FIELDS)
        with self.assertRaises(SystemExit):
            anglers.client_faction(taken)
        templates, _ = read(anglers.client_faction_template(table([(35, 31) + (0,) * 12], 14)))
        self.assertIn((anglers.FACTION_TEMPLATE, anglers.FACTION) + (0,) * 12, templates)

    def test_item_rows(self):
        bases = [base for _, base, *_ in anglers.NEW_ITEMS]
        items, _ = read(anglers.client_item(table([(b, 4, 1, 0, 0, 100 + b, 0, 0) for b in bases], 8)))
        by_id = {row[0]: row for row in items}
        addon, text = read(anglers.client_item_addon(
            table([[i + 1, b] + [0] * 34 + [1] + [0] * 11 for i, b in enumerate(bases)], 48)))
        by_item = {row[1]: row for row in addon}
        for new, base, name, _, quality, *_ in anglers.NEW_ITEMS:
            self.assertEqual(list(by_id[new]), anglers.item_row(new))
            self.assertEqual(text(by_item[new][anglers.ITEM_ADDON_NAME]), name)
            self.assertEqual(by_item[new][anglers.ITEM_ADDON_QUALITY], quality)

    def test_wares_and_ranks(self):
        self.assertEqual(anglers.rank_mask(anglers.EXALTED), 128)
        self.assertEqual(anglers.rank_mask(anglers.FRIENDLY), 16 + 32 + 64 + 128)
        items = [item for item, _ in anglers.WARES]
        self.assertEqual(len(set(items)), len(items))
        self.assertTrue({new for new, *_ in anglers.NEW_ITEMS} <= set(items))
        self.assertEqual(len({guid for guid, *_ in anglers.CAPITALS}), 6)

    def test_server_patch_uses_the_same_ids(self):
        patch = (ROOT / 'patches' / 'E5-anglers.ps1').read_text()
        self.assertIn(f'uint32 const Faction = {anglers.FACTION};', patch)
        self.assertIn(f'uint32 const BountySpell = {custom_spells.ANGLERS_BOUNTY};', patch)
        self.assertIn(f'CreatureScript("{anglers.QUARTERMASTER_SCRIPT}")', patch)
        cities = dict(re.findall(r'case (\d+): return "([^"]+)";', patch))
        self.assertEqual(set(map(int, cities)), {zone for _, _, zone, *_ in anglers.CAPITALS})

    def test_sql_is_current(self):
        path = ROOT / 'sql' / 'enchants' / '485-anglers.sql'
        self.assertEqual(path.read_text(), anglers.sql())


if __name__ == '__main__':
    unittest.main()
