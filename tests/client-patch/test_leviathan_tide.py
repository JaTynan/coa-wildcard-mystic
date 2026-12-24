"""The Leviathan Tide, lite (client-patch/leviathan_tide.py and patches/E8-leviathan-tide.ps1).

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "client-patch"))
import custom_spells  # noqa: E402
import leviathan_tide as lt  # noqa: E402


class LeviathanTide(unittest.TestCase):
    def test_server_patch_knows_the_ids(self):
        patch = (ROOT / 'patches' / 'E8-leviathan-tide.ps1').read_text()
        for name, value in (('Tidewrath', lt.TIDEWRATH), ('StormPool', lt.STORM_POOL),
                            ('TetherTotem', lt.TETHER_TOTEM), ('StormcallerLure', lt.STORMCALLER_LURE)):
            self.assertIn(f'uint32 const {name} = {value};', patch)
        self.assertIn(f'class {lt.TIDEWRATH_SCRIPT} : public CreatureScript', patch)

    def test_the_lure_casts_its_spell(self):
        self.assertIn(f'`spellid_1` = {custom_spells.STORMCALLER_LURE}', lt.sql())
        self.assertIn(custom_spells.STORMCALLER_LURE, custom_spells.SPELLS)

    def test_settings_are_listed(self):
        settings = (ROOT / 'server-settings' / 'server-settings.txt').read_text()
        for name in ('Enable', 'IntervalMinutes', 'DurationMinutes', 'Bots'):
            self.assertIn(f'Fishing.Event.{name} = ', settings)

    def test_generated_file_is_current(self):
        self.assertEqual((ROOT / 'sql' / 'enchants' / '488-leviathan-tide.sql').read_text(), lt.sql())


if __name__ == '__main__':
    unittest.main()
