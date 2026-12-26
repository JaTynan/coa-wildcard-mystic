"""Burning Rush (client-patch/burning_rush.py): only the movement marks of the listed Fire spells go.

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "client-patch"))
import burning_rush  # noqa: E402


def row(spell):
    fields = [0] * 234
    fields[0], fields[31], fields[33] = spell, 0x0F, 0x7C0C
    return tuple(fields)


class BurningRush(unittest.TestCase):
    def test_a_cast_keeps_its_other_marks(self):
        after = burning_rush.movable(row(44614))  # Frostfire Bolt
        self.assertEqual((after[31], after[33]), (0x0E, 0x7C0C))

    def test_a_channel_keeps_its_other_marks(self):
        after = burning_rush.movable(row(5740))  # Rain of Fire
        self.assertEqual(after[33], 0x7C04)

    def test_other_spells_are_left_alone(self):
        self.assertEqual(burning_rush.movable(row(116)), row(116))  # Frostbolt


if __name__ == "__main__":
    unittest.main()
