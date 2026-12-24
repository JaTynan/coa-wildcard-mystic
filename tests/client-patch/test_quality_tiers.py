"""Quality tier copies (client-patch/quality_tiers.py) on a made-up client of one potion and one enchant.

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import struct
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "client-patch"))
import quality_tiers as qt  # noqa: E402

POTION, ENCHANT = qt.ITEMS[0], qt.ENCHANTS[0]


def table(rows, fields, texts):
    strings = bytearray(b'\0')
    out = []
    for row in rows:
        row = list(row)
        for col, text in texts.get(row[0], {}).items():
            row[col] = len(strings)
            strings += text.encode() + b'\0'
        out.append(row)
    return (struct.pack('<4s4I', b'WDBC', len(out), fields, fields * 4, len(strings)) +
            b''.join(struct.pack(f'<{fields}I', *row) for row in out) + bytes(strings))


def read(data):
    _, count, fields, size, _ = struct.unpack_from('<4s4I', data, 0)
    strings = data[20 + count * size:]
    rows = {}
    for i in range(count):
        row = struct.unpack_from(f'<{fields}I', data, 20 + i * size)
        rows[row[0]] = row
    return rows, lambda at: strings[at:strings.index(b'\0', at)].decode()


class QualityTiers(unittest.TestCase):
    def test_item_copies(self):
        items, _ = read(qt.client_item(table([(POTION, 0, 1, 0, 0, 1234, 0, 0)], 8, {})))
        for copy, base, _ in qt.item_copies()[:4]:
            self.assertEqual(items[copy][1:], items[base][1:])

    def test_item_addon_quality_and_line(self):
        row = [1, POTION] + [0] * 46
        row[qt.ITEM_ADDON_QUALITY] = 1
        addon = qt.client_item_addon(table([row], 48, {1: {2: 'Potion'}}))
        rows, text = read(addon)
        by_item = {r[1]: r for r in rows.values()}
        for copy, _, tier in qt.item_copies()[:4]:
            self.assertEqual(by_item[copy][qt.ITEM_ADDON_QUALITY], tier + 1)
            self.assertEqual(text(by_item[copy][qt.ITEM_ADDON_NAME]), 'Potion')
            self.assertEqual(text(by_item[copy][qt.ITEM_ADDON_DESCRIPTION]), qt.description(tier))
        self.assertEqual(qt.client_item_addon(addon), addon)

    def test_enchant_copies(self):
        row = [ENCHANT, 0, 5, 3, 0, 15, 0, 0, 15, 0, 0, 0, 777, 0] + [0] * 24
        dbc = qt.client_enchant(table([row], 38, {ENCHANT: {14: '|cff0066ff+15 Agility|r'}}))
        rows, text = read(dbc)
        copies = qt.enchant_copies()[:4]
        self.assertEqual([rows[c][5] for c, _, _ in copies], [16, 17, 17, 18])
        self.assertEqual([rows[c][12] for c, _, _ in copies], [777] * 4)
        self.assertEqual(text(rows[copies[1][0]][14]), '|cff0066ff+17 Agility (Rare)|r')
        self.assertEqual(qt.client_enchant(dbc), dbc)

    def test_rounding_matches_the_server(self):
        self.assertEqual([qt.scaled(10, t) for t in range(1, 5)], [11, 11, 12, 12])
        self.assertEqual([qt.scaled(5, t) for t in range(1, 5)], [5, 6, 6, 6])

    def test_ids_are_unique_and_free(self):
        items = [c for c, _, _ in qt.item_copies()]
        enchants = [c for c, _, _ in qt.enchant_copies()]
        self.assertEqual(len(set(items)), len(items))
        self.assertEqual(len(set(enchants)), len(enchants))
        self.assertEqual(len(set(qt.ITEMS)), len(qt.ITEMS))
        self.assertEqual(len(set(qt.ENCHANTS)), len(qt.ENCHANTS))
        self.assertLess(max(items), 9990001)
        self.assertLess(max(enchants), 1200000)

    def test_sql_is_current(self):
        path = Path(__file__).resolve().parents[2] / 'sql' / 'enchants' / '483-quality-tiers.sql'
        self.assertEqual(path.read_text(), qt.sql())


if __name__ == '__main__':
    unittest.main()
