"""Balance numbers (26 Dec 2026). tuning_rows.py holds one row per spell effect: the points its tooltip shows, its
random roll and its growth per level, an empty cell keeping the spell's own, and in `was` the points before. The server
reads the same rows from `wcme_spell_tuning` (patches/G2-spell-tuning.ps1); `python3 client-patch/tuning.py` prints that
table's SQL.

racials.values() puts the numbers in the client's rows, so a tooltip that reads them ($s1) follows by itself. A tooltip
that spells its number out gets the new one from words().
"""
import csv
import re
import struct

import tuning_rows

DIE_SIDES, PER_LEVEL, BASE_POINTS, PER_COMBO, DESCRIPTION = 74, 77, 80, 119, 170


def load(table):
    number = lambda cell, kind: kind(cell) if cell else None
    return [(int(row['spell']), int(row['effect']), number(row['points'], int), number(row['roll'], int),
             number(row['per_level'], float), number(row['was'], int), row['group'])
            for row in csv.DictReader(table.splitlines())]


ROWS = load(tuning_rows.ROWS)
# What a combo point adds: (effect, amount). The server's copy is in patches/H6-final-pass-changes.ps1.
COMBO = {
    # Compound Shot
    275320: (2, 64), 275330: (2, 64), 275331: (2, 64), 275332: (2, 64),
    275333: (2, 64), 275334: (2, 64), 275335: (2, 64),
    # Deadly Throw
    26679: (0, 23.37), 26803: (0, 79.95), 26804: (0, 81.18), 26805: (0, 129.15),
    48673: (0, 174.66), 48674: (0, 275.52),
    # Mayhem
    285018: (0, 348.66), 285020: (0, 411.84), 285021: (0, 491.4), 285022: (0, 587.6),
    285023: (0, 665.6), 285024: (0, 774.8),
    982941: (0, 348.66), 982942: (0, 411.84), 982943: (0, 491.4), 982944: (0, 587.6),
    982945: (0, 665.6), 982946: (0, 774.8), 1588745: (0, 348.66), 1588746: (0, 411.84),
    1588747: (0, 491.4), 1588748: (0, 587.6), 1588749: (0, 665.6), 1588750: (0, 774.8),
}
BY_SPELL = {}
for _row in ROWS:
    BY_SPELL.setdefault(_row[0], []).append(_row[1:])
assert len({row[:2] for row in ROWS}) == len(ROWS), 'an effect is listed twice in tuning_rows.py'


def values(row):
    """The spell's row with its numbers, as the server sets them."""
    if row[0] not in BY_SPELL and row[0] not in COMBO:
        return row
    row = list(row)
    if row[0] in COMBO:
        effect, amount = COMBO[row[0]]
        row[PER_COMBO + effect] = struct.unpack('<I', struct.pack('<f', amount))[0]
    for effect, points, roll, per_level, _, _ in BY_SPELL.get(row[0], ()):
        if roll is not None:
            row[DIE_SIDES + effect] = roll
        if points is not None:
            row[BASE_POINTS + effect] = (points - (1 if row[DIE_SIDES + effect] > 0 else 0)) & 0xffffffff
        if per_level is not None:
            row[PER_LEVEL + effect] = struct.unpack('<I', struct.pack('<f', per_level))[0]
    return tuple(row)


def amounts(points):
    """How a tooltip may spell the number out: as it is, or as a time."""
    size = abs(points)
    yield rf'(?<![\w.$]){size}(?=%)', f'{size}'
    if size >= 10:
        yield rf'(?<![\w.$]){re.escape(format(size / 1000, "g"))}(?= sec)', f'{size / 1000:g}'
    if size >= 60000:
        yield rf'(?<![\w.$]){re.escape(format(size / 60000, "g"))}(?= min)', f'{size / 60000:g}'


def words(spell, text):
    """The description with each number it spells out replaced, all in one pass, so no new number is taken for an old one.
    A text that reads its numbers from the spell needs nothing; one that does both has its edit in spell_texts.py."""
    if '$s' in text or '$m' in text:
        return text
    edits = {}  # start: (end, new words)
    for effect, points, _, _, was, _ in BY_SPELL.get(spell, ()):
        if points is None or not was or abs(was) == abs(points):
            continue
        for (pattern, _), (_, shown) in zip(amounts(was), amounts(points)):
            found = next((match for match in re.finditer(pattern, text) if match.start() not in edits), None)
            if found:
                edits[found.start()] = found.end(), shown
                break
    for start, (end, shown) in sorted(edits.items(), reverse=True):
        text = text[:start] + shown + text[end:]
    return text


def sql():
    cell = lambda value: 'NULL' if value is None else f'{value:g}' if isinstance(value, float) else str(value)
    lines = [f'({spell}, {effect}, {cell(points)}, {cell(roll)}, {cell(per_level)})'
             for spell, effect, points, roll, per_level, _, _ in ROWS]
    return ('DELETE FROM `wcme_spell_tuning`;\n'
            'INSERT INTO `wcme_spell_tuning` (`spell`, `effect`, `points`, `roll`, `per_level`) VALUES\n'
            + ',\n'.join(lines) + ';')


if __name__ == '__main__':
    print(sql())
