#!/usr/bin/env python3
"""Quality tiers for crafted consumables and enchants: one list, written to the server and to the client patch.

A potion, elixir, flask, food or bandage made with Alchemy, Cooking or First Aid, and an enchant put on with
Enchanting, can come out at a better quality than the recipe's own: Uncommon, Rare, Epic or Legendary, each a copy
that is Quality.TierPercents (5 10 15 20) percent stronger. The crafter's skill (and Mastery past 300) picks the tier
on the same curve as crafted gear bonuses (patches/E3-quality-tiers.ps1).

  - the server: `python3 quality_tiers.py` prints sql/enchants/483-quality-tiers.sql: the wcme_quality_item and
    wcme_quality_enchant lists the patched world server loads, and the item copies (from item_template). The enchant
    copies are made by the server at start-up from its own SpellItemEnchantment data.
  - the client: racials_off_gcd.py adds the item copies to Item.dbc and ItemAddon.dbc (quality colour and a line
    naming the tier) and the enchant copies to SpellItemEnchantment.dbc (the tier in the name, amounts scaled).

Copy ids follow from the order of the lists below, so only ever add to the end of a list.
  `python3 quality_tiers.py --scan <dbc folder> <Spell.dbc>` prints the lists the client data has today.
"""
import re
import struct
import sys

TIERS = ['Uncommon', 'Rare', 'Epic', 'Legendary']
PERCENTS = [5, 10, 15, 20]  # the default Quality.TierPercents; the client shows these numbers
ITEM_START = 9300001
LEFT_OUT = {2460, 34753, 43015, 43478, 43480, 100626}
ENCHANT_START = 1190001
SKILLS = {171: 'Alchemy', 185: 'Cooking', 129: 'First Aid', 333: 'Enchanting'}
CONSUMABLE_SUBCLASSES = {1, 2, 3, 5, 7}  # potion, elixir, flask, food, bandage
ITEM_ADDON_FIELDS = 48
ITEM_ADDON_NAME, ITEM_ADDON_DESCRIPTION, ITEM_ADDON_QUALITY = 2, 19, 36
ENCHANT_FIELDS = 38
ENCHANT_TYPE, ENCHANT_MIN, ENCHANT_MAX, ENCHANT_NAME = 2, 5, 8, 14
SCALED_ENCHANT_TYPES = {2, 4, 5}  # weapon damage, resistance, stat: the amount is in the enchant itself

# Every consumable an Alchemy, Cooking or First Aid recipe makes, below Rare quality (the Distilled and Pure flasks and
# the Endless potions are Rare or better already and stay as they are). Not the feasts (eaten from a table they put
# down, so no tier reaches the meal) or the unused Elixir of Tongues: 2460, 34753, 43015, 43478, 43480, 100626.
ITEMS = [
    118, 724, 733, 787, 858, 929, 1017, 1082, 1251, 1710, 2454, 2455, 2456, 2457, 2458, 2459, 2581, 2679, 2680, 2681,
    2682, 2683, 2684, 2685, 2687, 2888, 3220, 3382, 3383, 3384, 3385, 3386, 3387, 3388, 3389, 3390, 3391, 3530, 3531,
    3662, 3663, 3664, 3665, 3666, 3726, 3727, 3728, 3729, 3823, 3825, 3826, 3827, 3828, 3928, 4457, 4592, 4593, 4594,
    4596, 4623, 5095, 5472, 5473, 5474, 5476, 5477, 5478, 5479, 5480, 5525, 5526, 5527, 5631, 5633, 5634, 5996, 5997,
    6000, 6002, 6004, 6006, 6038, 6048, 6049, 6050, 6051, 6052, 6149, 6290, 6316, 6372, 6373, 6450, 6451, 6657, 6662,
    6887, 6888, 6890, 7676, 8364, 8544, 8545, 8827, 8949, 8951, 9030, 9036, 9088, 9144, 9154, 9155, 9172, 9179, 9187,
    9197, 9206, 9224, 9233, 9264, 10592, 10841, 12190, 12209, 12210, 12212, 12213, 12214, 12215, 12216, 12217, 12218,
    12224, 12820, 13442, 13443, 13444, 13445, 13446, 13447, 13452, 13453, 13454, 13455, 13456, 13457, 13458, 13459,
    13460, 13461, 13462, 13506, 13510, 13511, 13512, 13513, 13851, 13927, 13928, 13929, 13930, 13931, 13932, 13933,
    13934, 13935, 14529, 14530, 16766, 17197, 17198, 17222, 17708, 18045, 18253, 18254, 18294, 20002, 20004, 20007,
    20008, 20074, 20452, 21023, 21072, 21217, 21546, 21990, 21991, 22645, 22823, 22824, 22825, 22826, 22827, 22828,
    22829, 22830, 22831, 22832, 22833, 22834, 22835, 22836, 22837, 22838, 22839, 22840, 22841, 22842, 22844, 22845,
    22846, 22847, 22848, 22849, 22850, 22851, 22853, 22854, 22861, 22866, 22871, 24105, 27635, 27636, 27651, 27655,
    27656, 27657, 27658, 27659, 27660, 27661, 27662, 27663, 27664, 27665, 27666, 27667, 28100, 28101, 28102, 28103,
    28104, 30155, 30816, 31672, 31673, 31676, 31677, 31679, 32062, 32063, 32067, 32068, 33004, 33048, 33052, 33053,
    33208, 33447, 33448, 33825, 33866, 33867, 33872, 33874, 33924, 34411, 34440, 34721, 34722, 34747, 34748, 34749,
    34750, 34751, 34752, 34754, 34755, 34756, 34757, 34758, 34759, 34760, 34761, 34762, 34763, 34764, 34765, 34766,
    34767, 34768, 34769, 34832, 35563, 35565, 39520, 39666, 39671, 40067, 40068, 40070, 40072, 40073, 40076, 40077,
    40078, 40079, 40081, 40087, 40093, 40097, 40109, 40211, 40212, 40213, 40214, 40215, 40216, 40217, 42942, 42993,
    42994, 42995, 42996, 42997, 42998, 42999, 43000, 43001, 43004, 43005, 43268, 43488, 43490, 43491, 43492, 44325,
    44327, 44328, 44329, 44330, 44331, 44332, 44836, 44837, 44838, 44839, 44840, 44939, 44953, 45621, 45932, 46376,
    46377, 46378, 46379, 46691, 100583, 100597, 100598, 100599, 100601, 100602, 100603, 100604, 100605, 100606,
    100607, 100608, 100609, 339073, 354079, 354149, 354287, 354290, 354311, 515542, 663003, 716756, 734932, 813931,
    # the sashimi and quick bites (sashimi.py): file 489 makes their copies, once it has made the items
    9311011, 9311012, 9311013, 9311014, 9311015, 9311016, 9311017, 9311018, 9311019,
]

# Every enchant an Enchanting recipe puts on an item.
ENCHANTS = [
    24, 41, 44, 63, 65, 66, 241, 242, 243, 246, 247, 248, 249, 250, 254, 255, 256, 351, 373, 684, 723, 724, 744, 783,
    803, 804, 805, 823, 843, 844, 845, 846, 847, 848, 849, 850, 851, 852, 853, 854, 856, 857, 863, 865, 866, 884, 903,
    904, 905, 906, 907, 908, 909, 910, 911, 912, 913, 923, 924, 925, 926, 927, 928, 929, 930, 931, 943, 963, 1071,
    1075, 1099, 1103, 1119, 1128, 1144, 1147, 1257, 1262, 1354, 1400, 1441, 1446, 1593, 1594, 1597, 1600, 1603, 1606,
    1790, 1791, 1792, 1883, 1884, 1885, 1886, 1887, 1888, 1889, 1890, 1891, 1892, 1893, 1894, 1896, 1897, 1898, 1899,
    1900, 1903, 1904, 1905, 1951, 1952, 1953, 2322, 2326, 2332, 2381, 2443, 2463, 2504, 2505, 2563, 2564, 2565, 2567,
    2568, 2603, 2613, 2614, 2615, 2616, 2617, 2619, 2620, 2621, 2622, 2646, 2647, 2648, 2649, 2650, 2653, 2654, 2655,
    2656, 2657, 2658, 2659, 2661, 2662, 2664, 2666, 2667, 2668, 2669, 2670, 2671, 2672, 2673, 2674, 2675, 2679, 2735,
    2903, 2928, 2929, 2930, 2931, 2933, 2934, 2935, 2937, 2938, 2939, 2940, 3150, 3222, 3225, 3229, 3230, 3231, 3232,
    3233, 3234, 3236, 3238, 3239, 3241, 3243, 3244, 3245, 3246, 3247, 3249, 3251, 3252, 3253, 3256, 3273, 3294, 3296,
    3297, 3309, 3788, 3789, 3790, 3791, 3824, 3825, 3826, 3827, 3828, 3829, 3830, 3831, 3832, 3833, 3834, 3839, 3840,
    3844, 3845, 3846, 3850, 3851, 3854, 3855, 3858, 3869, 3870, 3880, 4932, 4933, 4934, 4935, 4936, 4937, 4938, 5045,
    5046, 5047, 5048, 5049, 5050, 5105, 5109, 5112, 5115, 5118, 5121, 5124, 5127, 5130, 5132, 6020, 6021, 6022, 20910,
    22564, 22613, 22621, 22622, 22735, 25150, 25151, 25152, 25153, 25154, 25155, 25156, 25157, 25158, 25159, 25160,
    25161, 25162, 25163, 25164, 25165, 25166, 25167, 25171, 26160, 26161, 26162, 26163, 26164, 26165, 26166, 26167,
    33531, 103225, 105105, 105107, 105109, 105110, 105112, 105113, 105115, 105116, 105118, 105119, 105121, 105122,
    105124, 105125, 105127, 105128, 105130, 105131, 105132, 105133, 414022, 901430, 901432,
]


def copies(bases, start):
    return [(start + 4 * index + tier, base, tier + 1) for index, base in enumerate(bases) for tier in range(4)]


def scaled(value, tier):
    return int(value * (100 + PERCENTS[tier - 1]) / 100 + 0.5)


def item_copies():
    return copies(ITEMS, ITEM_START)


def enchant_copies():
    return copies(ENCHANTS, ENCHANT_START)


def description(tier):
    return f'{TIERS[tier - 1]} quality: {PERCENTS[tier - 1]}% stronger.'


def _values(rows):
    lines = []
    for at in range(0, len(rows), 8):
        lines.append(', '.join(f'({copy}, {base}, {tier})' for copy, base, tier in rows[at:at + 8]))
    return ',\n'.join(lines) + ';'


def sql():
    out = ['-- Quality tiers for crafted consumables and enchants (client-patch/quality_tiers.py writes this file; the',
           '-- client patch carries the same copies). Needs the build with patches/E3-quality-tiers.ps1; a server',
           '-- without it ignores both lists. Safe to run again: 000-reset empties the lists and removes the item',
           '-- copies listed in wcme_owned first.',
           'INSERT INTO `wcme_quality_item` (`item`, `base`, `tier`) VALUES',
           _values(item_copies()),
           'INSERT INTO `wcme_quality_enchant` (`enchant`, `base`, `tier`) VALUES',
           _values(enchant_copies()),
           '-- Each item copy: the base item with the tier\'s quality (never below its own) and a line naming the',
           '-- tier.',
           '-- INSERT IGNORE leaves an item that already has the number alone (the server then skips that copy).',
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'item_template', `item` FROM `wcme_quality_item`;",
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'item_dbc', `item` FROM `wcme_quality_item`;",
           ] + copy_lines()
    return '\n'.join(out) + '\n'


def copy_lines(bases=None):
    """SQL that makes the item copies of the listed bases (all of them by default) from item_template."""
    only = f' AND `q`.`base` IN ({", ".join(map(str, bases))})' if bases else ''
    return ['DROP TEMPORARY TABLE IF EXISTS `wcme_quality_copy`;',
            'CREATE TEMPORARY TABLE `wcme_quality_copy` AS SELECT `q`.`item` AS `copy_entry`, '
            '`q`.`tier` AS `copy_tier`, `i`.* FROM `item_template` `i` '
            f'JOIN `wcme_quality_item` `q` ON `q`.`base` = `i`.`entry`{only};',
            'UPDATE `wcme_quality_copy` SET `entry` = `copy_entry`, `Quality` = GREATEST(`Quality`, `copy_tier` + 1), '
            '`description` = ELT(`copy_tier`, ' + ', '.join(f"'{description(t)}'" for t in range(1, 5)) + ');',
            'ALTER TABLE `wcme_quality_copy` DROP COLUMN `copy_entry`, DROP COLUMN `copy_tier`;',
            'INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_quality_copy`;',
            'INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, '
            '`DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, '
            '`SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_quality_copy`;',
            'DROP TEMPORARY TABLE IF EXISTS `wcme_quality_copy`;']


def _read(data, fields):
    _, count, have, size, strsize = struct.unpack_from('<4s4I', data, 0)
    if have != fields or size != fields * 4:
        raise SystemExit(f'expected {fields} fields, the file has {have}')
    base = 20 + count * size
    rows = [list(struct.unpack_from(f'<{fields}I', data, 20 + i * size)) for i in range(count)]
    return rows, bytearray(data[base:base + strsize])


def _write(rows, fields, strings):
    rows.sort(key=lambda row: row[0])
    return (struct.pack('<4s4I', b'WDBC', len(rows), fields, fields * 4, len(strings)) +
            b''.join(struct.pack(f'<{fields}I', *row) for row in rows) + bytes(strings))


def _text(strings, offset):
    return strings[offset:strings.index(b'\0', offset)].decode('utf-8', 'replace') if 0 < offset < len(strings) else ''


def _add(strings, text):
    strings.extend(text.encode('utf-8') + b'\0')
    return len(strings) - len(text.encode('utf-8')) - 1


def client_item(item):
    """The client's Item.dbc (bytes) with a row for each item copy: the base item's row under the copy's id."""
    _, count, fields, size, strsize = struct.unpack_from('<4s4I', item, 0)
    rows, strings = _read(item, fields)
    by_id = {row[0]: row for row in rows}
    for copy, base, _ in item_copies():
        if copy not in by_id and base in by_id:
            row = list(by_id[base])
            row[0] = copy
            rows.append(row)
            by_id[copy] = row
    return _write(rows, fields, strings)


def client_item_addon(item_addon):
    """The client's ItemAddon.dbc (bytes) with a row for each item copy: the base item's row with the tier's quality
    (never below its own) and the tier line added to its description."""
    rows, strings = _read(item_addon, ITEM_ADDON_FIELDS)
    by_item = {row[1]: row for row in rows}
    next_id = max(row[0] for row in rows) + 1
    for copy, base, tier in item_copies():
        if copy in by_item or base not in by_item:
            continue
        row = list(by_item[base])
        row[0], row[1] = next_id, copy
        next_id += 1
        row[ITEM_ADDON_QUALITY] = max(row[ITEM_ADDON_QUALITY], tier + 1)
        own = _text(strings, row[ITEM_ADDON_DESCRIPTION])
        row[ITEM_ADDON_DESCRIPTION] = _add(strings, f'{own} {description(tier)}' if own else description(tier))
        rows.append(row)
        by_item[copy] = row
    return _write(rows, ITEM_ADDON_FIELDS, strings)


def enchant_name(name, tier):
    """The enchant's name with each +N and "by N" scaled to the tier, and the tier after it (inside a colour code)."""
    name = re.sub(r'(\+|by )(\d+)', lambda m: m.group(1) + str(scaled(int(m.group(2)), tier)), name)
    suffix = f' ({TIERS[tier - 1]})'
    return name[:-2] + suffix + '|r' if name.endswith('|r') else name + suffix


def client_enchant(enchant):
    """The client's SpellItemEnchantment.dbc (bytes) with each enchant copy: the base row with damage, resistance and
    stat amounts scaled (the server does the same) and the tier in its name. Equip, proc and use spells keep their
    spell; the server scales what they do."""
    rows, strings = _read(enchant, ENCHANT_FIELDS)
    by_id = {row[0]: row for row in rows}
    for copy, base, tier in enchant_copies():
        if copy in by_id or base not in by_id:
            continue
        row = list(by_id[base])
        row[0] = copy
        for effect in range(3):
            if row[ENCHANT_TYPE + effect] in SCALED_ENCHANT_TYPES:
                row[ENCHANT_MIN + effect] = scaled(row[ENCHANT_MIN + effect], tier)
                row[ENCHANT_MAX + effect] = scaled(row[ENCHANT_MAX + effect], tier)
        row[ENCHANT_NAME] = _add(strings, enchant_name(_text(strings, row[ENCHANT_NAME]), tier))
        rows.append(row)
        by_id[copy] = row
    return _write(rows, ENCHANT_FIELDS, strings)


def scan(folder, spell_path):
    """The ITEMS and ENCHANTS lists from the client's data (dbc folder: Item, ItemAddon, SkillLineAbility)."""
    def table(name, path=None):
        data = open(path or f'{folder}/{name}.dbc', 'rb').read()
        _, count, fields, size, _ = struct.unpack_from('<4s4I', data, 0)
        return data, count, fields, size
    data, count, fields, size = table('Item')
    item = {row[0]: row for row in (struct.unpack_from(f'<{fields}I', data, 20 + i * size) for i in range(count))}
    data, count, fields, size = table('ItemAddon')
    quality = {struct.unpack_from('<I', data, 20 + i * size + 4)[0]:
               struct.unpack_from('<I', data, 20 + i * size + 4 * ITEM_ADDON_QUALITY)[0] for i in range(count)}
    data, count, fields, size = table('SkillLineAbility')
    skill = {}
    for i in range(count):
        line, spell = struct.unpack_from('<2I', data, 20 + i * size + 4)
        if line in SKILLS:
            skill.setdefault(spell, line)
    data, count, fields, size = table('Spell', spell_path)
    items, enchants = set(), set()
    for i in range(count):
        at = 20 + i * size
        spell, = struct.unpack_from('<I', data, at)
        if spell not in skill:
            continue
        effects = struct.unpack_from('<3I', data, at + 71 * 4)
        made = struct.unpack_from('<3I', data, at + 107 * 4)
        misc = struct.unpack_from('<3i', data, at + 110 * 4)
        for k in range(3):
            if effects[k] in (24, 157) and skill[spell] != 333 and made[k] in item and item[made[k]][1] == 0 and \
                    item[made[k]][2] in CONSUMABLE_SUBCLASSES and quality.get(made[k], 1) < 3:
                items.add(made[k])
            if effects[k] == 53 and skill[spell] == 333 and misc[k] > 0:
                enchants.add(misc[k])
    return sorted(items), sorted(enchants)


if __name__ == '__main__':
    if '--scan' in sys.argv:
        at = sys.argv.index('--scan')
        found_items, found_enchants = scan(sys.argv[at + 1], sys.argv[at + 2])
        print('new items:', [i for i in found_items if i not in ITEMS and i not in LEFT_OUT])
        print('new enchants:', [e for e in found_enchants if e not in ENCHANTS])
    else:
        print(sql(), end='')
