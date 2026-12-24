#!/usr/bin/env python3
"""Nat Pagle's Anglers (fishing spec piece 2, James approved 24 Dec 2026): the faction, its Quartermaster in each of the
six capitals, the Quartermaster's rank-gated wares and the three new reward items. The server half (trophy hand-ins,
first catches, Angler's Bounty) is patches/E5-anglers.ps1; its spells are in custom_spells.py.

Usage: python3 anglers.py   prints sql/enchants/485-anglers.sql.
The client patch gets the faction (Faction.dbc, FactionTemplate.dbc) and the items (Item.dbc, ItemAddon.dbc) through
racials_off_gcd.py.
"""
import math
import struct

import custom_spells
from trophy_fish import ITEM_ADDON_DESCRIPTION, ITEM_ADDON_FIELDS, ITEM_ADDON_NAME, ITEM_ADDON_QUALITY, _add, _quote, \
    _read, _write

FACTION = 2290            # free in the client's Faction.dbc (its highest is 2248)
REPUTATION_INDEX = 119    # free reputation list slot (the client's highest is 118)
FACTION_PARENT = 1118     # the "Classic" header, where Steamwheedle Cartel sits
FACTION_TEMPLATE = 2600   # free in the client's FactionTemplate.dbc (its highest is 2541)
FACTION_NAME = "Nat Pagle's Anglers"
FACTION_LINE = 'Anglers of every race who prize a trophy catch. Their Quartermasters wait in each capital.'
ALL_RACES = 1791          # the playable races, as Steamwheedle Cartel's row has them
NAME_MASK = 0xFF01FE      # the string flags the client's own rows carry
FACTION_FIELDS = 57
FACTION_TEMPLATE_FIELDS = 14

QUARTERMASTER = 9760001   # creature_template entry
QUARTERMASTER_BASE = 3497  # Kilxx, a goblin fisherman: the copy keeps his look and stats
QUARTERMASTER_SCRIPT = 'wcme_angler_quartermaster'
NPC_FLAGS = 1 | 2 | 128   # gossip, quest giver (the daily bounties, angler_bounty.py), vendor
LEVEL = 60

# guid, map, zone, the capital, and the fishing trainer the Quartermaster stands beside (that trainer's spawn)
CAPITALS = [
    (9760001, 0, 1519, 'Stormwind', 'Arnold Leland', -8802.57, 767.463, 96.4213, 1.6057),
    (9760002, 0, 1537, 'Ironforge', 'Grimnur Stonebrand', -4605.72, -1093.62, 511.731, 0.05236),
    (9760003, 1, 1657, 'Darnassus', 'Astaia', 9838.5, 2431.55, 1315.81, 5.58505),
    (9760004, 1, 1637, 'Orgrimmar', 'Lumak', 2000.62, -4659.66, 26.7387, 5.3058),
    (9760005, 0, 1497, 'Undercity', 'Armand Cromwell', 1677.83, 99.0023, -61.9458, 2.11185),
    (9760006, 1, 1638, 'Thunder Bluff', 'Kah Mistrunner', -1172.76, -69.2332, 162.284, 3.26377),
]
AHEAD, ASIDE = 2.5, 2.0   # yards in front of the trainer and to the trainer's right

FRIENDLY, HONORED, REVERED, EXALTED = 4, 5, 6, 7

CHARM, CLOAK, MARK = 9311001, 9311002, 9311003
WATER_WALKING = 11319     # the Elixir of Water Walking's 10 min spell
ON_USE, ON_EQUIP = 0, 1
ITEM_MOD_STAMINA = 7
# item, base item (the server copies its row), name, line, quality, item level, required level, buy price, stats,
# spells [(spell, trigger, cooldown ms)]. Their kind and look are set in LOOKS, for the client and the server alike.
NEW_ITEMS = [
    (CHARM, 34955, "Angler's Waterwalking Charm", 'Never sold to anyone who was not already wet.', 3, 45, 0, 50000,
     [], [(WATER_WALKING, ON_USE, 30 * 60 * 1000)]),
    (CLOAK, 9512, "Seafarer's Cloak", 'Smells faintly of kelp, whatever you wash it in.', 3, 50, 40, 100000,
     [], [(custom_spells.SEAFARER, ON_EQUIP, 0)]),
    (MARK, 19947, 'Mark of the Master Angler', 'Given only to those the Anglers call master.', 4, 65, 60, 250000,
     [(ITEM_MOD_STAMINA, 16)], [(custom_spells.MASTER_ANGLER, ON_USE, 2 * 60 * 1000),
                       (custom_spells.MASTER_ANGLER_HEALING, ON_USE, 2 * 60 * 1000)]),
]
# item -> class, subclass, material, display (the client's Item.dbc look), inventory type, sheath
LOOKS = {
    CHARM: (15, 0, -1, 9434, 0, 0),    # miscellaneous, the Aquadynamic Fish Attractor's picture
    CLOAK: (4, 1, 7, 17847, 16, 0),    # cloth cloak, the Blackmetal Cape's look
    MARK: (4, 0, 1, 16111, 12, 0),     # trinket, Nat Pagle's Broken Reel's look
}

# item, the rank it needs (the zone lures are in angler_tackle.py; recipes come with fishing piece 6)
WARES = [
    (6533, FRIENDLY),    # Aquadynamic Fish Attractor
    (6367, FRIENDLY),    # Big Iron Fishing Pole
    (19972, HONORED),    # Lucky Fishing Hat
    (19969, HONORED),    # Nat Pagle's Extreme Anglin' Boots
    (CHARM, HONORED),
    (19970, REVERED),    # Arcanite Fishing Pole
    (CLOAK, REVERED),
    (19947, REVERED),    # Nat Pagle's Broken Reel
    (27445, REVERED),    # Magical Crawdad Box
    (23720, EXALTED),    # Riding Turtle
    (MARK, EXALTED),
]


def rank_mask(rank):
    return sum(1 << r for r in range(rank, EXALTED + 1))


def spot(x, y, z, facing):
    """A place beside a trainer: AHEAD yards along the trainer's facing and ASIDE to its right, facing the same way."""
    return (round(x + AHEAD * math.cos(facing) + ASIDE * math.sin(facing), 3),
            round(y + AHEAD * math.sin(facing) - ASIDE * math.cos(facing), 3), z, facing)


def faction_row(name_at, line_at):
    row = [0] * FACTION_FIELDS
    row[0], row[1], row[2] = FACTION, REPUTATION_INDEX, ALL_RACES
    row[18] = FACTION_PARENT
    row[23], row[39] = name_at, NAME_MASK
    row[40], row[56] = line_at, NAME_MASK
    return row


def faction_template_row():
    row = [0] * FACTION_TEMPLATE_FIELDS
    row[0], row[1] = FACTION_TEMPLATE, FACTION
    return row


def client_faction(faction):
    rows, strings = _read(faction, FACTION_FIELDS)
    if any(row[0] == FACTION for row in rows):
        return faction
    if any(row[1] == REPUTATION_INDEX for row in rows):
        raise SystemExit(f'Faction.dbc already uses reputation slot {REPUTATION_INDEX}')
    rows.append(faction_row(_add(strings, FACTION_NAME), _add(strings, FACTION_LINE)))
    return _write(rows, FACTION_FIELDS, strings)


def client_faction_template(template):
    rows, strings = _read(template, FACTION_TEMPLATE_FIELDS)
    if not any(row[0] == FACTION_TEMPLATE for row in rows):
        rows.append(faction_template_row())
    return _write(rows, FACTION_TEMPLATE_FIELDS, strings)


def item_row(new):
    item_class, subclass, material, display, inventory, sheath = LOOKS[new]
    return [new, item_class, subclass, 0xFFFFFFFF, material & 0xFFFFFFFF, display, inventory, sheath]


def client_item(item):
    """The client's Item.dbc (bytes) with a row for each new item, as LOOKS has it."""
    _, _, fields, _, _ = struct.unpack_from('<4s4I', item, 0)
    rows, strings = _read(item, fields)
    have = {row[0] for row in rows}
    rows += [item_row(new) + [0] * (fields - 8) for new, *_ in NEW_ITEMS if new not in have]
    return _write(rows, fields, strings)


def client_item_addon(item_addon):
    """The client's ItemAddon.dbc (bytes) with a row for each new item: its base item's row with the new name,
    line and quality."""
    rows, strings = _read(item_addon, ITEM_ADDON_FIELDS)
    by_item = {row[1]: row for row in rows}
    next_id = max(row[0] for row in rows) + 1
    for new, base, name, line, quality, *_ in NEW_ITEMS:
        if new in by_item or base not in by_item:
            continue
        row = list(by_item[base])
        row[0], row[1] = next_id, new
        next_id += 1
        row[ITEM_ADDON_NAME] = _add(strings, name)
        row[ITEM_ADDON_DESCRIPTION] = _add(strings, line)
        row[ITEM_ADDON_QUALITY] = quality
        rows.append(row)
        by_item[new] = row
    return _write(rows, ITEM_ADDON_FIELDS, strings)


def _signed(v):
    return struct.unpack('<i', struct.pack('<I', v & 0xFFFFFFFF))[0]


def _item_update(new, base, name, line, quality, item_level, required_level, price, stats, spells, looks=None,
                 changes=None, where=None):
    item_class, subclass, material, display, inventory, sheath = looks or LOOKS[new]
    sets = [f'`entry` = {new}', f'`class` = {item_class}', f'`subclass` = {subclass}', '`SoundOverrideSubclass` = -1',
            f'`Material` = {material}', f'`displayid` = {display}', f'`InventoryType` = {inventory}',
            f'`sheath` = {sheath}',
            f'`name` = {_quote(name)}', f'`description` = {_quote(line)}', f'`Quality` = {quality}',
            '`Flags` = 0', '`FlagsExtra` = 0', '`flagsCustom` = 0', f'`BuyPrice` = {price}',
            f'`SellPrice` = {price // 4}',
            f'`ItemLevel` = {item_level}', f'`RequiredLevel` = {required_level}', '`AllowableClass` = -1',
            '`AllowableRace` = -1', '`RequiredSkill` = 0', '`RequiredSkillRank` = 0', '`requiredspell` = 0',
            '`RequiredReputationFaction` = 0', '`RequiredReputationRank` = 0', '`maxcount` = 1', '`stackable` = 1',
            '`bonding` = 1', '`RandomProperty` = 0', '`RandomSuffix` = 0', '`itemset` = 0', '`startquest` = 0',
            '`ScriptName` = \'\'', '`duration` = 0', '`ItemLimitCategory` = 0', '`HolidayId` = 0',
            '`BagFamily` = 0', '`ScalingStatDistribution` = 0', '`ScalingStatValue` = 0']
    for i in range(10):
        kind, value = stats[i] if i < len(stats) else (0, 0)
        sets += [f'`stat_type{i + 1}` = {kind}', f'`stat_value{i + 1}` = {value}']
    for i in range(5):
        spell, trigger, cooldown, *charges = spells[i] if i < len(spells) else (0, 0, -1)
        sets += [f'`spellid_{i + 1}` = {spell}', f'`spelltrigger_{i + 1}` = {trigger}',
                 f'`spellcharges_{i + 1}` = {charges[0] if charges else 0}',
                 f'`spellppmRate_{i + 1}` = 0', f'`spellcooldown_{i + 1}` = {cooldown}', f'`spellcategory_{i + 1}` = 0',
                 f'`spellcategorycooldown_{i + 1}` = -1']
    for column, value in (changes or {}).items():
        sets = [f'`{column}` = {value}' if part.startswith(f'`{column}` = ') else part for part in sets]
    return f'UPDATE `wcme_angler_item` SET {", ".join(sets)} WHERE `entry` = {base if where is None else where};'


def sql():
    items = [new for new, *_ in NEW_ITEMS]
    strings = ', '.join([_quote(FACTION_NAME)] + ['NULL'] * 15)
    lines = ', '.join([_quote(FACTION_LINE)] + ['NULL'] * 15)
    faction = faction_row(0, 0)
    numbers = ', '.join(str(_signed(v)) for v in faction[:23])
    out = ["-- Nat Pagle's Anglers (fishing spec piece 2). client-patch/anglers.py writes this file; the client",
           '-- patch carries the same faction and items. Trophy hand-ins, first-catch reputation and Angler\'s Bounty',
           '-- need the build with patches/E5-anglers.ps1; without it the Quartermasters still sell their wares.',
           "-- Ids were checked free in the client's Faction.dbc, FactionTemplate.dbc and Item.dbc and in the core's",
           "-- world SQL. Each Quartermaster stands beside the capital's fishing trainer (2.5 yards ahead and 2 to the",
           "-- side of the trainer's spawn); not placed in game. Guids 9760001-9760006 are in a range no core file",
           '-- uses. Safe to run again: 000-reset removes the owned faction, template, creature, spawns, wares and',
           '-- items first.',
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES "
           f"('faction_dbc', {FACTION}), ('factiontemplate_dbc', {FACTION_TEMPLATE}), "
           + ', '.join(f"('item_template', {i}), ('item_dbc', {i})" for i in items) + ';',
           f'DELETE FROM `faction_dbc` WHERE `ID` = {FACTION};',
           f'INSERT INTO `faction_dbc` VALUES ({numbers}, {strings}, {NAME_MASK}, {lines}, {NAME_MASK});',
           f'DELETE FROM `factiontemplate_dbc` WHERE `ID` = {FACTION_TEMPLATE};',
           'INSERT INTO `factiontemplate_dbc` VALUES (' + ', '.join(map(str, faction_template_row())) + ');',
           '',
           '-- The Quartermaster: a copy of Kilxx with the Anglers\' faction, gossip and wares. INSERT IGNORE leaves a',
           '-- creature that already has the number alone.',
           'CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);',
           f'INSERT INTO `wcme_new_creature` VALUES ({QUARTERMASTER});',
           'DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);',
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;",
           'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_creature`;',
           'CREATE TEMPORARY TABLE `wcme_angler_creature` SELECT * FROM `creature_template` WHERE `entry` = '
           f'{QUARTERMASTER_BASE} AND {QUARTERMASTER} IN (SELECT `id` FROM `wcme_new_creature`);',
           f"UPDATE `wcme_angler_creature` SET `entry` = {QUARTERMASTER}, `name` = 'Angler Quartermaster', `subname` = "
           f"{_quote(FACTION_NAME)}, `IconName` = NULL, `gossip_menu_id` = 0, `minlevel` = {LEVEL}, "
           f"`maxlevel` = {LEVEL}, `faction` = {FACTION_TEMPLATE}, `npcflag` = {NPC_FLAGS}, `unit_flags` = 0, "
           "`lootid` = 0, `pickpocketloot` = 0, "
           f"`skinloot` = 0, `mingold` = 0, `maxgold` = 0, `AIName` = '', `ScriptName` = '{QUARTERMASTER_SCRIPT}';",
           'INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_angler_creature`;',
           'INSERT IGNORE INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, '
           f'`Probability`, `VerifiedBuild`) SELECT {QUARTERMASTER}, `Idx`, `CreatureDisplayID`, `DisplayScale`, '
           '`Probability`, `VerifiedBuild` FROM `creature_template_model` '
           f'WHERE `CreatureID` = {QUARTERMASTER_BASE} AND '
           f'{QUARTERMASTER} IN (SELECT `id` FROM `wcme_new_creature`);',
           'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_creature`;',
           'DROP TEMPORARY TABLE `wcme_new_creature`;',
           'INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES '
           + ', '.join(f"('creature', {guid})" for guid, *_ in CAPITALS) + ';',
           'START TRANSACTION;',
           'DELETE FROM `creature` WHERE `guid` IN (' + ', '.join(str(guid) for guid, *_ in CAPITALS) + ');',
           'INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `spawnMask`, `phaseMask`, `position_x`, '
           '`position_y`, '
           '`position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`, `Comment`) VALUES']
    spawns = []
    for guid, map_id, zone, city, trainer, x, y, z, facing in CAPITALS:
        sx, sy, sz, so = spot(x, y, z, facing)
        spawns.append(f"({guid}, {QUARTERMASTER}, {map_id}, {zone}, 1, 1, {sx}, {sy}, {sz}, {so}, 300, 0, 0, "
                      f"{_quote(f'WCME: Angler Quartermaster, {city}, beside {trainer}')})")
    out += [',\n'.join(spawns) + ';', 'COMMIT;', '']
    out += ['-- The wares, each hidden until the rank it needs (the core checks the same condition when buying).',
            f'DELETE FROM `npc_vendor` WHERE `entry` = {QUARTERMASTER};',
            'INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`) VALUES',
            ',\n'.join(f'({QUARTERMASTER}, {slot}, {item}, 0, 0, 0)' for slot, (item, _) in enumerate(WARES)) + ';',
            f'DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = {QUARTERMASTER};',
            'INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, '
            '`ElseGroup`, '
            '`ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, '
            '`NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES',
            ',\n'.join(f"(23, {QUARTERMASTER}, {item}, 0, 0, 5, 0, {FACTION}, {rank_mask(rank)}, 0, 0, 0, 0, '', "
                       f"'WCME: Angler Quartermaster sells this from rank {rank}')" for item, rank in WARES) + ';',
            '',
            '-- The new reward items: copies of a stock item of the same kind (its look and armor), with their',
            '-- own name, quality, stats and spells.',
            'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;',
            'CREATE TEMPORARY TABLE `wcme_angler_item` SELECT * FROM `item_template` WHERE `entry` IN ('
            + ', '.join(str(base) for _, base, *_ in NEW_ITEMS) + ');']
    for new, base, name, line, quality, item_level, required_level, price, stats, spells in NEW_ITEMS:
        out.append(_item_update(new, base, name, line, quality, item_level, required_level, price, stats, spells))
    out += ['INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_angler_item`;',
            'INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, '
            '`DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, '
            '`SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_angler_item`;',
            'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;']
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    print(sql(), end='')
