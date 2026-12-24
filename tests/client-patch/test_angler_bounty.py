"""The Anglers' daily board and the Tackle Box (client-patch/angler_bounty.py and patches/E9-angler-bounty.ps1).

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "client-patch"))
import angler_bounty as ab  # noqa: E402
import anglers  # noqa: E402
import custom_spells  # noqa: E402
import sashimi  # noqa: E402
import trophy_fish  # noqa: E402


class AnglerBounty(unittest.TestCase):
    def test_every_zone_has_a_travel_and_a_trophy_bounty(self):
        titles = [title for _, _, _, title, *_ in ab.quests()]
        for _, name, *_ in trophy_fish.ZONES:
            self.assertIn(f'Bounty: {name} Waters', titles)
        self.assertEqual(len(ab.quests()), 2 * len(trophy_fish.ZONES) + len(ab.CONDITIONS) * len(ab.BRACKETS))

    def test_each_bracket_draws_one_bounty_from_each_of_its_two_pools(self):
        self.assertEqual(len(ab.pools()), 2 * len(ab.BRACKETS))
        for pool, bracket in ab.pools():
            members = [quest for quest, quest_pool, quest_bracket, *_ in ab.quests() if quest_pool == pool]
            self.assertTrue(members)
            self.assertTrue(all(b == bracket for _, p, b, *_ in ab.quests() if p == pool))

    def test_brackets_do_not_overlap(self):
        ranges = sorted((low, high) for low, high, _ in ab.BRACKETS.values())
        for (_, high), (low, _) in zip(ranges, ranges[1:]):
            self.assertEqual(low, high + 1)

    def test_rewards(self):
        sql = ab.sql()
        self.assertIn(f'{ab.TACKLE_BOX}, 1, {anglers.FACTION}, {ab.REPUTATION * 100}', sql)
        self.assertIn(f'`spellid_1` = {custom_spells.TACKLE_BOX}', sql)
        self.assertEqual(custom_spells.SCRIPTS[custom_spells.TACKLE_BOX], 'spell_wcme_tackle_box')

    def test_the_quartermaster_gives_quests(self):
        self.assertTrue(anglers.NPC_FLAGS & 2)

    def test_server_patch_knows_the_ids(self):
        patch = (ROOT / 'patches' / 'E9-angler-bounty.ps1').read_text()
        self.assertIn(f'uint32 const TackleBox = {ab.TACKLE_BOX};', patch)
        recipes = [recipe for _, recipe, *_ in sashimi.recipes()]
        self.assertIn(f'uint32 const FirstRecipe = {recipes[0]};', patch)
        self.assertIn(f'uint32 const LastRecipe = {recipes[-1]};', patch)
        self.assertEqual(recipes, list(range(recipes[0], recipes[-1] + 1)))
        self.assertIn('class spell_wcme_tackle_box : public SpellScript', patch)

    def test_generated_file_is_current(self):
        self.assertEqual((ROOT / 'sql' / 'enchants' / '490-angler-bounty.sql').read_text(), ab.sql())


if __name__ == '__main__':
    unittest.main()
