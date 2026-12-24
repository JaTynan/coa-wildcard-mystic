"""Zone lures, bait and fish schools (client-patch/angler_tackle.py).

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "client-patch"))
import angler_tackle as at  # noqa: E402
import custom_spells  # noqa: E402
import trophy_fish  # noqa: E402


class AnglerTackle(unittest.TestCase):
    def test_a_lure_and_a_bait_for_every_zone(self):
        items = at.tackle()
        zones = {zone for zone, *_ in trophy_fish.ZONES}
        for kind in (at.LURE, at.BAIT):
            self.assertEqual({zone for _, k, zone, *_ in items if k == kind}, zones)
        self.assertEqual(len({item for item, *_ in items}), 2 * len(zones))
        self.assertEqual(len({item[6] for item in items}), len(items))

    def test_every_zone_names_a_common_fish(self):
        self.assertEqual(set(at.COMMON_FISH), {zone for zone, *_ in trophy_fish.ZONES})

    def test_bait_is_used_up_and_shares_one_cooldown(self):
        for _, kind, *_, spells, changes in at.tackle():
            spell = spells[0]
            if kind == at.BAIT:
                self.assertEqual(spell, (custom_spells.TOSS_BAIT, at.ON_USE, at.BAIT_COOLDOWN_MS, at.USED_UP))
                self.assertEqual(changes['stackable'], at.BAIT_STACK)
            else:
                self.assertEqual(spell[0], custom_spells.ZONE_LURE)
                self.assertEqual(changes['maxcount'], 1)

    def test_server_patch_knows_the_ids(self):
        patch = (ROOT / 'patches' / 'E7-angler-tackle.ps1').read_text()
        schools = ', '.join(str(entry) for entry, *_ in at.SCHOOLS)
        self.assertIn(f'uint32 const Schools[] = {{ {schools} }};', patch)
        self.assertIn(f'uint32 const ZoneLure = {custom_spells.ZONE_LURE};', patch)
        self.assertIn(f'uint32 const PrepareBait = {custom_spells.PREPARE_BAIT};', patch)
        for spell in (custom_spells.ZONE_LURE, custom_spells.TOSS_BAIT, custom_spells.PREPARE_BAIT):
            self.assertIn(f'class {custom_spells.SCRIPTS[spell]} : public SpellScript', patch)

    def test_generated_file_is_current(self):
        self.assertEqual((ROOT / 'sql' / 'enchants' / '487-angler-tackle.sql').read_text(), at.sql())


if __name__ == '__main__':
    unittest.main()
