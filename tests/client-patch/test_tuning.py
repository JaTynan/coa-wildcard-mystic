"""The balance numbers (client-patch/tuning_rows.py): the server's table and the client's rows and words agree.

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import struct
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "client-patch"))
import tuning  # noqa: E402


class Tuning(unittest.TestCase):
    def setUp(self):
        self.addCleanup(tuning.BY_SPELL.__delitem__, 1)

    def test_the_sql_file_holds_the_same_rows(self):
        tuning.BY_SPELL[1] = []
        files = [path.read_text('utf-8') for path in (ROOT / 'sql/enchants').glob('*-balance-numbers.sql')]
        self.assertEqual(len(files), 1)
        self.assertIn(tuning.sql(), files[0], 'run python3 client-patch/tuning.py and paste what it prints')

    def test_points_are_what_the_tooltip_shows(self):
        tuning.BY_SPELL[1] = [(0, 12, 3, 1.5, 10, ''), (1, -400, None, None, -200, '')]
        row = [1] + [0] * 233
        row[tuning.DIE_SIDES + 1] = 1
        row = tuning.values(tuple(row))
        self.assertEqual(row[tuning.DIE_SIDES], 3)
        self.assertEqual(row[tuning.BASE_POINTS], 11)
        self.assertEqual(struct.unpack('<f', struct.pack('<I', row[tuning.PER_LEVEL]))[0], 1.5)
        self.assertEqual(row[tuning.BASE_POINTS + 1], 0x100000000 - 401)

    def test_a_number_spelled_out_is_replaced_once(self):
        for was, now, before, after in [(2, 4, 'Hits 2% harder, 12% later.', 'Hits 4% harder, 12% later.'),
                                        (-500, -1000, 'Ready 0.5 sec sooner.', 'Ready 1 sec sooner.'),
                                        (-60000, -120000, 'Ready 1 min sooner.', 'Ready 2 min sooner.'),
                                        (2, 4, 'Hits $s1% harder, or 2%.', 'Hits $s1% harder, or 2%.')]:
            tuning.BY_SPELL[1] = [(0, now, None, None, was, '')]
            self.assertEqual(tuning.words(1, before), after)

    def test_two_numbers_are_replaced_in_one_pass(self):
        tuning.BY_SPELL[1] = [(0, 2, None, None, 1, ''), (1, 3, None, None, 2, '')]
        self.assertEqual(tuning.words(1, 'Ignores 1% armor, 2% faster.'), 'Ignores 2% armor, 3% faster.')


if __name__ == '__main__':
    unittest.main()
