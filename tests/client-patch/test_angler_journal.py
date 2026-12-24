"""The fish journal (client-patch/angler_journal.py): its titles, the client's CharTitles rows and the addon's data.

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "client-patch"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import angler_journal as aj  # noqa: E402
import trophy_fish  # noqa: E402
from test_trophy_fish import read, table  # noqa: E402


def char_titles(ids, bits):
    return table([[title] + [0] * 35 + [bit] for title, bit in zip(ids, bits)], aj.CHAR_TITLES_FIELDS)


class AnglerJournal(unittest.TestCase):
    def test_a_title_for_every_zone_and_continent(self):
        rows = aj.titles()
        self.assertEqual(len(rows), len(trophy_fish.ZONES) + 2)
        self.assertEqual(len({title for title, *_ in rows}), len(rows))
        self.assertEqual(len({text for *_, text in rows}), len(rows))
        self.assertTrue(all(text.startswith('%s, ') for *_, text in rows))
        self.assertEqual(sum(aj.continent(i) == aj.EASTERN_KINGDOMS for i in range(len(trophy_fish.ZONES))), 19)
        self.assertNotIn(aj.SALTY, aj.TITLE_IDS)

    def test_client_rows(self):
        reused = aj.REUSE + aj.RAID
        data = char_titles(reused + [aj.SALTY], list(range(1, len(reused) + 1)) + [51])
        rows, text = read(aj.client_char_titles(data))
        by_id = {row[0]: row for row in rows}
        self.assertEqual(by_id[aj.NEW_TITLE][36], aj.NEW_BIT)
        for title, _, name in aj.titles():
            self.assertEqual(text(by_id[title][2]), name)
            self.assertEqual(text(by_id[title][19]), name)
        self.assertEqual(by_id[aj.REUSE[0]][36], 1)
        with self.assertRaises(SystemExit):
            aj.client_char_titles(char_titles([aj.REUSE[0]], [1]))
        with self.assertRaises(SystemExit):
            aj.client_char_titles(char_titles(reused + [999], list(range(1, len(reused) + 1)) + [aj.NEW_BIT]))

    def test_server_patch_knows_the_legends(self):
        patch = (ROOT / 'patches' / 'E6-angler-journal.ps1').read_text()
        legends = ', '.join(str(item) for item, *_ in aj.LEGENDS)
        self.assertIn(f'uint32 const Legends[] = {{ {legends} }};', patch)

    def test_generated_files_are_current(self):
        self.assertEqual((ROOT / 'sql' / 'enchants' / '486-angler-titles.sql').read_text(), aj.sql())
        self.assertEqual((ROOT / 'addon' / 'WildcardAngler' / 'Data.lua').read_text(), aj.lua())


if __name__ == '__main__':
    unittest.main()
