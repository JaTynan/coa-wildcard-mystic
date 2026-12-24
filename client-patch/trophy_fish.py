#!/usr/bin/env python3
"""Trophy fish (fishing spec, James 24 Dec 2026): three trophies in each of 37 fishing zones of Eastern Kingdoms and
Kalimdor, one list written to the server and to the client patch.

  - the server: `python3 trophy_fish.py` prints sql/enchants/484-trophy-fish.sql: the wcme_trophy_fish list the
    patched world server rolls from on every catch in the zone (patches/E4-trophy-fish.ps1), and the trophy items,
    copies of a stock raw fish with the trophy's name, quality and line.
  - the client: racials_off_gcd.py adds the items to Item.dbc and ItemAddon.dbc (the client takes an item's name,
    quality and line from ItemAddon.dbc).

Kinds: 0 the zone trophy (any cast), 1 the conditional trophy (night, rain or snow, or the zone's own lure, patch E7),
2 the master trophy (effective fishing skill at the zone's gate). Item ids follow from the order of ZONES: only ever
add to the end.
"""
import struct

ITEM_START = 9310001
ZONE, CONDITIONAL, MASTER = 0, 1, 2
NIGHT, WET, LURE = 1, 2, 3
CONDITION_NAMES = {NIGHT: 'night', WET: 'rain', LURE: 'lure'}
QUALITY = {ZONE: 2, CONDITIONAL: 3, MASTER: 4}
GATES = {'start': 175, 55: 250, 130: 325, 205: 375, 330: 425}
# Stock raw fish (trade goods) the trophies are copied from, in turn, for their look and price.
BASES = [6291, 6303, 6289, 6362, 8365, 4603, 13889, 13758, 13754, 13756, 13760, 6358, 6359, 13422, 6317, 21071]
ITEM_ADDON_FIELDS = 48
ITEM_ADDON_NAME, ITEM_ADDON_DESCRIPTION, ITEM_ADDON_QUALITY = 2, 19, 36

# (zone id, zone, fishing bracket, zone trophy, conditional trophy, its condition, master trophy). A rain trophy only
# where the zone has weather (game_weather): Swamp of Sorrows, The Barrens, Stonetalon and Azshara have none.
ZONES = [
    (1, 'Dun Morogh', 'start', 'Frostgill Trout', 'Glimmerscale Char', NIGHT, 'King Bristlefin'),
    (12, 'Elwynn Forest', 'start', 'Goldshire Perch', 'Crystal Lake Moonfish', NIGHT, 'Old Bramblejaw'),
    (85, 'Tirisfal Glades', 'start', 'Brill Mudsucker', 'Gloomwater Eel', WET, 'The Drowned Bishop'),
    (38, 'Loch Modan', 'start', 'Dam Breaker Carp', 'Thelsamar Rainbow Trout', WET, 'Stonejaw the Elder'),
    (40, 'Westfall', 'start', 'Moonbrook Mullet', "Saldean's Sunfish", LURE, 'The Jangolode Pike'),
    (130, 'Silverpine Forest', 'start', 'Pyrewood Pike', 'Shadowfang Lamprey', NIGHT, "Greymane's Leviathan"),
    (44, 'Redridge Mountains', 55, 'Lakeshire Bass', 'Stonewatch Sunfish', LURE, 'Redridge Monarch'),
    (10, 'Duskwood', 55, 'Raven Hill Catfish', 'Darkshire Ghostfin', NIGHT, 'The Hollow Gar'),
    (11, 'Wetlands', 55, 'Menethil Mudskipper', 'Thandol Sea Bream', WET, 'Grim Batol Sturgeon'),
    (267, 'Hillsbrad Foothills', 55, 'Southshore Flounder', 'Durnholde Crayfish King', LURE, 'Tarren Mill Pike'),
    (36, 'Alterac Mountains', 130, 'Snowmelt Trout', 'Lordamere Iceback', WET, 'Old Silverscale'),
    (45, 'Arathi Highlands', 130, 'Refuge Pointe Perch', 'Thandol Span Eel', NIGHT, 'Stromgarde Kingfish'),
    (33, 'Stranglethorn Vale', 130, 'Booty Bay Barracuda', 'Jaguero Moonray', NIGHT, 'Gurubashi Swordfish'),
    (8, 'Swamp of Sorrows', 130, 'Stonard Bogfish', 'Misty Reed Lantern Eel', NIGHT, "Atal'ai Serpentfish"),
    (47, 'The Hinterlands', 205, 'Aerie Peak Salmon', 'Seradane Glowfin', NIGHT, "Jintha'Alor Gulper"),
    (28, 'Western Plaguelands', 205, 'Andorhal Bonefish', 'Darrowmere Wraithfin', NIGHT, 'The Plaguefin Patriarch'),
    (41, 'Deadwind Pass', 330, 'Karazhan Shadowcarp', "Ariden's Spectral Eel", NIGHT, 'The Watcher Below'),
    (46, 'Burning Steppes', 330, 'Ash-Coated Snapper', 'Blackrock Magma Eel', LURE, 'Molten Kingfin'),
    (139, 'Eastern Plaguelands', 330, 'Stratholme Bloater', "Corin's Crossing Lightfin", WET, 'Darrowshire Ghostgar'),
    (14, 'Durotar', 'start', 'Razor Hill Snapper', 'Echo Isles Tidefin', NIGHT, "The Sen'jin Marauder"),
    (215, 'Mulgore', 'start', 'Bloodhoof Minnow', 'Red Rocks Spiritfish', WET, 'Old Thunderhorn Catfish'),
    (141, 'Teldrassil', 'start', 'Dolanaar Moonminnow', 'Starbreeze Silverfin', NIGHT, 'Elder Glimmerjaw'),
    (17, 'The Barrens', 'start', 'Ratchet Grouper', 'Lushwater Oasis Gar', LURE, 'The Northwatch Brute'),
    (148, 'Darkshore', 'start', 'Auberdine Herring', 'Moonshrine Glowfin', NIGHT, "The Mist's Edge Tyrant"),
    (331, 'Ashenvale', 55, 'Astranaar Perch', 'Mystral Lake Spiritfin', NIGHT, 'Silverwing Sturgeon'),
    (406, 'Stonetalon Mountains', 55, 'Sun Rock Trout', 'Windshear Rainbow Char', NIGHT, 'Mirkfallon Monster'),
    (15, 'Dustwallow Marsh', 130, 'Brackenwall Bogeel', 'Tidefury Lightning Eel', WET, 'Theramore Grand Marlin'),
    (400, 'Thousand Needles', 130, 'Freewind Cliffjumper', 'Shimmering Flats Salt Gar', LURE, 'The Needlerock Pike'),
    (405, 'Desolace', 130, 'Shadowprey Bonefish', "Sar'theris Ghostfin", NIGHT, 'Desolace Deepjaw'),
    (16, 'Azshara', 205, 'Talrendis Snapper', 'Bay of Storms Thunderfin', LURE, 'The Highborne Leviathan'),
    (357, 'Feralas', 205, 'Feathermoon Ahi', 'Twin Colossals Sunfin', LURE, 'Sardor Isle Swordfish'),
    (361, 'Felwood', 205, 'Bloodvenom Lamprey', 'Jadefire Glowgill', NIGHT, 'The Irontree Corruptor'),
    (440, 'Tanaris', 205, 'Gadgetzan Sandfish', 'Lost Rigger Cove Pearlfin', LURE, 'Steamwheedle Marlin'),
    (490, "Un'Goro Crater", 205, 'Golakka Hotspring Carp', "Marshal's Refuge Raptorfish", WET, 'The Devilsaur Gar'),
    (493, 'Moonglade', 205, "Lake Elune'ara Moonfin", 'Nighthaven Dreamfish', NIGHT, "The Moonkin's Bane"),
    (618, 'Winterspring', 330, 'Everlook Icefin', 'Frostfire Steamfish', LURE, 'The Frostsaber Sturgeon'),
    (1377, 'Silithus', 330, 'Cenarion Hold Sandeel', 'Twilight Ripplefin', NIGHT, 'The Qiraji Leviathan'),
]


def trophies():
    """(item, base item, zone id, kind, condition, gate, name, line) for every trophy."""
    out = []
    for index, (zone, zone_name, bracket, common, conditional, condition, master) in enumerate(ZONES):
        gate = GATES[bracket]
        lines = {ZONE: f'Trophy fish of {zone_name}.',
                 CONDITIONAL: f'Trophy fish of {zone_name}. Bites only ' +
                 {NIGHT: 'at night.', WET: 'in rain or snow.', LURE: 'on a lure.'}[condition],
                 MASTER: f'Trophy fish of {zone_name}. Bites only for {gate} fishing or more.'}
        for kind, name in ((ZONE, common), (CONDITIONAL, conditional), (MASTER, master)):
            item = ITEM_START + 3 * index + kind
            out.append((item, BASES[(3 * index + kind) % len(BASES)], zone, kind,
                        condition if kind == CONDITIONAL else 0, gate if kind == MASTER else 0, name, lines[kind]))
    return out


def _quote(text):
    return "'" + text.replace("'", "''") + "'"


def sql():
    rows = trophies()
    out = ['-- Trophy fish (client-patch/trophy_fish.py writes this file; the client patch carries the same items).',
           '-- Needs the build with patches/E4-trophy-fish.ps1; a server without it ignores wcme_trophy_fish. Safe to',
           '-- run again: 000-reset empties the list and removes the items listed in wcme_owned first.',
           'INSERT INTO `wcme_trophy_fish` (`item`, `zone`, `kind`, `condition`, `gate`) VALUES',
           ',\n'.join(f'({item}, {zone}, {kind}, {condition}, {gate})'
                      for item, _, zone, kind, condition, gate, _, _ in rows) + ';',
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'item_template', `item` FROM `wcme_trophy_fish`;",
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'item_dbc', `item` FROM `wcme_trophy_fish`;",
           '-- Each trophy: a copy of a stock raw fish with its own name, quality and line. INSERT IGNORE leaves an',
           '-- item that already has the number alone.',
           'DROP TEMPORARY TABLE IF EXISTS `wcme_trophy_copy`;',
           'CREATE TEMPORARY TABLE `wcme_trophy_copy` (`item` INT UNSIGNED NOT NULL, `base` INT UNSIGNED NOT NULL, '
           '`quality` TINYINT UNSIGNED NOT NULL, `name` VARCHAR(255) NOT NULL, `line` VARCHAR(255) NOT NULL);',
           'INSERT INTO `wcme_trophy_copy` (`item`, `base`, `quality`, `name`, `line`) VALUES',
           ',\n'.join(f'({item}, {base}, {QUALITY[kind]}, {_quote(name)}, {_quote(line)})'
                      for item, base, _, kind, _, _, name, line in rows) + ';',
           'DROP TEMPORARY TABLE IF EXISTS `wcme_trophy_item`;',
           'CREATE TEMPORARY TABLE `wcme_trophy_item` AS SELECT `c`.`item` AS `copy_entry`, `c`.`quality` AS '
           '`copy_quality`, `c`.`name` AS `copy_name`, `c`.`line` AS `copy_line`, `i`.* FROM `item_template` `i` '
           'JOIN `wcme_trophy_copy` `c` ON `c`.`base` = `i`.`entry`;',
           'UPDATE `wcme_trophy_item` SET `entry` = `copy_entry`, `Quality` = `copy_quality`, `name` = `copy_name`, '
           '`description` = `copy_line`, `SellPrice` = 50 * POW(4, `copy_quality` - 1), `stackable` = 1, '
           '`spellid_1` = 0, `spelltrigger_1` = 0, `spellid_2` = 0, `spelltrigger_2` = 0, `spellid_3` = 0, '
           '`spelltrigger_3` = 0, `spellid_4` = 0, `spelltrigger_4` = 0, `spellid_5` = 0, `spelltrigger_5` = 0;',
           'ALTER TABLE `wcme_trophy_item` DROP COLUMN `copy_entry`, DROP COLUMN `copy_quality`, '
           'DROP COLUMN `copy_name`, DROP COLUMN `copy_line`;',
           'INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_trophy_item`;',
           'INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, '
           '`DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, '
           '`SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_trophy_item`;',
           'DROP TEMPORARY TABLE IF EXISTS `wcme_trophy_item`;',
           'DROP TEMPORARY TABLE IF EXISTS `wcme_trophy_copy`;']
    return '\n'.join(out) + '\n'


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


def _add(strings, text):
    strings.extend(text.encode('utf-8') + b'\0')
    return len(strings) - len(text.encode('utf-8')) - 1


def client_item(item):
    """The client's Item.dbc (bytes) with a row for each trophy: its base fish's row under the trophy's id."""
    _, count, fields, size, strsize = struct.unpack_from('<4s4I', item, 0)
    rows, strings = _read(item, fields)
    by_id = {row[0]: row for row in rows}
    for trophy, base, *_ in trophies():
        if trophy not in by_id and base in by_id:
            row = list(by_id[base])
            row[0] = trophy
            rows.append(row)
            by_id[trophy] = row
    return _write(rows, fields, strings)


def client_item_addon(item_addon):
    """The client's ItemAddon.dbc (bytes) with a row for each trophy: its base fish's row with the trophy's name,
    quality and line."""
    rows, strings = _read(item_addon, ITEM_ADDON_FIELDS)
    by_item = {row[1]: row for row in rows}
    next_id = max(row[0] for row in rows) + 1
    for trophy, base, _, kind, _, _, name, line in trophies():
        if trophy in by_item or base not in by_item:
            continue
        row = list(by_item[base])
        row[0], row[1] = next_id, trophy
        next_id += 1
        row[ITEM_ADDON_NAME] = _add(strings, name)
        row[ITEM_ADDON_DESCRIPTION] = _add(strings, line)
        row[ITEM_ADDON_QUALITY] = QUALITY[kind]
        rows.append(row)
        by_item[trophy] = row
    return _write(rows, ITEM_ADDON_FIELDS, strings)


if __name__ == '__main__':
    print(sql(), end='')
