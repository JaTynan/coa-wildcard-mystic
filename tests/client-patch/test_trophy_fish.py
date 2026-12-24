"""Trophy fish (client-patch/trophy_fish.py) on a made-up client of the stock fish the trophies copy.

Run from the repository root: python3 -m unittest discover -s tests/client-patch
"""
import struct
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "client-patch"))
import trophy_fish as tf  # noqa: E402


def table(rows, fields, strings=b'\0'):
    return (struct.pack('<4s4I', b'WDBC', len(rows), fields, fields * 4, len(strings)) +
            b''.join(struct.pack(f'<{fields}I', *row) for row in rows) + strings)


def read(data):
    _, count, fields, size, _ = struct.unpack_from('<4s4I', data, 0)
    strings = data[20 + count * size:]
    rows = [struct.unpack_from(f'<{fields}I', data, 20 + i * size) for i in range(count)]
    return rows, lambda at: strings[at:strings.index(b'\0', at)].decode()


class TrophyFish(unittest.TestCase):
    def test_three_per_zone_with_free_ids(self):
        rows = tf.trophies()
        self.assertEqual(len(rows), 3 * len(tf.ZONES))
        self.assertEqual(len(tf.ZONES), 37)
        self.assertEqual(len({zone for zone, *_ in tf.ZONES}), 37)
        items = [row[0] for row in rows]
        self.assertEqual(len(set(items)), len(items))
        self.assertTrue(all(9310001 <= item < 9990001 for item in items))
        self.assertEqual(len({row[6] for row in rows}), len(rows))

    def test_kinds_carry_their_rule(self):
        for item, _, _, kind, condition, gate, _, line in tf.trophies():
            self.assertEqual(bool(condition), kind == tf.CONDITIONAL, item)
            self.assertEqual(bool(gate), kind == tf.MASTER, item)
            if kind == tf.MASTER:
                self.assertIn(str(gate), line)

    def test_client_rows(self):
        bases = sorted(set(tf.BASES))
        items, _ = read(tf.client_item(table([(b, 7, 8, 0, 0, 100 + b, 0, 0) for b in bases], 8)))
        by_id = {row[0]: row for row in items}
        addon = tf.client_item_addon(table([[i + 1, b] + [0] * 34 + [1] + [0] * 11 for i, b in enumerate(bases)], 48))
        rows, text = read(addon)
        by_item = {row[1]: row for row in rows}
        for item, base, _, kind, _, _, name, line in tf.trophies():
            self.assertEqual(by_id[item][1:], by_id[base][1:])
            self.assertEqual(text(by_item[item][tf.ITEM_ADDON_NAME]), name)
            self.assertEqual(text(by_item[item][tf.ITEM_ADDON_DESCRIPTION]), line)
            self.assertEqual(by_item[item][tf.ITEM_ADDON_QUALITY], tf.QUALITY[kind])
        self.assertEqual(tf.client_item_addon(addon), addon)

    def test_sql_is_current(self):
        path = Path(__file__).resolve().parents[2] / 'sql' / 'enchants' / '484-trophy-fish.sql'
        self.assertEqual(path.read_text(), tf.sql())


if __name__ == '__main__':
    unittest.main()
