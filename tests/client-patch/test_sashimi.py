"""Sashimi (client-patch/sashimi.py, its spells in custom_spells.py).

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "client-patch"))
import custom_spells  # noqa: E402
import quality_tiers  # noqa: E402
import sashimi  # noqa: E402

STOCK_FOOD = [(17, 18), (58, 21), (162, 27), (232, 30), (358, 30)]  # amount per 5 sec, seconds: 433 ... 1131
STOCK_BUFFS = [10, 10, 6, 10]  # 18191, 18194, 18222, 18192


class Sashimi(unittest.TestCase):
    def test_quick_bites_heal_the_stock_total_in_10_sec(self):
        for spell, (per_5_sec, seconds) in zip(custom_spells.QUICK_BITES, STOCK_FOOD):
            row = custom_spells.row(spell)
            self.assertEqual(row[40], custom_spells.LASTS_10_SEC)
            self.assertAlmostEqual(2 * (row[80] + 1), per_5_sec * seconds / 5, delta=1)

    def test_sashimi_buffs_are_one_and_a_half_times_stock_for_15_min(self):
        for spell, stock in zip(custom_spells.SASHIMI, STOCK_BUFFS):
            row = custom_spells.row(spell)
            self.assertEqual(row[80] + 1, stock * 3 // 2)
            self.assertEqual(row[40], custom_spells.LASTS_15_MIN)
        for spell in custom_spells.SASHIMI:
            self.assertIn(f'(1001, {spell})', sashimi.sql())
            self.assertIn(f'`spellid_1` = {spell}, `spellcategory_1` = 0', sashimi.sql())

    def test_crafts_need_no_fire_and_make_their_item(self):
        for entry, _, craft, food, _, fish, *_ in sashimi.recipes():
            row = custom_spells.row(craft)
            self.assertEqual((row[18], row[52], row[71], row[107]), (0, fish, custom_spells.CREATE_ITEM, entry))
            self.assertIn(f'`entry` = {entry}, ', sashimi.sql())
            self.assertIn(f'`spellid_1` = {food}', sashimi.sql())

    def test_recipes_are_sold_from_their_rank(self):
        ranks = [rank for *_, rank, _ in sashimi.recipes()]
        self.assertEqual(ranks, [sashimi.anglers.FRIENDLY] * 5 + [sashimi.anglers.HONORED] * 4)
        for _, recipe, craft, *_ in sashimi.recipes():
            self.assertIn(f'`spellid_2` = {craft}', sashimi.sql())

    def test_quality_tiers_cover_the_items(self):
        self.assertEqual(quality_tiers.ITEMS[-9:], [entry for entry, *_ in sashimi.recipes()])

    def test_generated_file_is_current(self):
        self.assertEqual((ROOT / 'sql' / 'enchants' / '489-sashimi.sql').read_text(), sashimi.sql())


if __name__ == '__main__':
    unittest.main()
