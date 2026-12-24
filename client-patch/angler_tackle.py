#!/usr/bin/env python3
"""Zone lures, bait and fish schools (fishing spec piece 4, James approved 24 Dec 2026): a reusable lure and a bait for
each of the 37 trophy zones, and the three fish schools a bait raises. The server half (the zone checks, Prepare Bait,
the schools' catches) is patches/E7-angler-tackle.ps1; its spells are in custom_spells.py.

Usage: python3 angler_tackle.py   prints sql/enchants/487-angler-tackle.sql.
The client patch gets the items (Item.dbc, ItemAddon.dbc) through racials_off_gcd.py.
"""
import anglers
import custom_spells
from angler_journal import SHORT
from trophy_fish import ITEM_ADDON_DESCRIPTION, ITEM_ADDON_FIELDS, ITEM_ADDON_NAME, ITEM_ADDON_QUALITY, ZONES, _add, \
    _quote, _read, _write

LURE_START = 9312001     # free in the client's Item.dbc and the core's world SQL, as is the bait range
BAIT_START = 9312101
LURE_BASE, BAIT_BASE = 6533, 6530   # the Aquadynamic Fish Attractor and Nightcrawlers: the copies keep their row
LURE_LOOK = (7, 3, -1, 9434, 0, 0)  # the client's Item.dbc look of the Aquadynamic Fish Attractor
BAIT_LOOK = (0, 8, -1, 14166, 0, 0)  # and of Nightcrawlers
LURE_PRICE = 10000                  # 1 gold
BAIT_COOLDOWN_MS = 10 * 60 * 1000
BAIT_STACK = 20
ON_USE, USED_UP = 0, -1

SCHOOLS = [(9770001, 'Teeming School', 6291), (9770002, 'Glimmering School', 6435), (9770003, 'Ancient School', 6482)]
GENERIC, NOT_SELECTABLE = 5, 0x10

BRILLIANT_SMALLFISH, SLITHERSKIN_MACKEREL, LONGJAW_MUD_SNAPPER, BRISTLE_WHISKER_CATFISH = 6291, 6303, 6289, 6308
MITHRIL_HEAD_TROUT, SPOTTED_YELLOWTAIL, WHITESCALE_SALMON, REDGILL, LIGHTNING_EEL = 8365, 4603, 13889, 13758, 13757
COMMON_FISH = {
    1: BRILLIANT_SMALLFISH, 12: BRILLIANT_SMALLFISH, 85: BRILLIANT_SMALLFISH, 38: BRILLIANT_SMALLFISH,
    40: BRILLIANT_SMALLFISH, 130: BRILLIANT_SMALLFISH, 44: LONGJAW_MUD_SNAPPER, 10: LONGJAW_MUD_SNAPPER,
    11: LONGJAW_MUD_SNAPPER, 267: LONGJAW_MUD_SNAPPER, 36: BRISTLE_WHISKER_CATFISH, 45: BRISTLE_WHISKER_CATFISH,
    33: BRISTLE_WHISKER_CATFISH, 8: BRISTLE_WHISKER_CATFISH, 47: MITHRIL_HEAD_TROUT, 28: MITHRIL_HEAD_TROUT,
    41: LIGHTNING_EEL, 46: REDGILL, 139: REDGILL, 14: SLITHERSKIN_MACKEREL, 215: BRILLIANT_SMALLFISH,
    141: BRILLIANT_SMALLFISH, 17: SLITHERSKIN_MACKEREL, 148: SLITHERSKIN_MACKEREL, 331: LONGJAW_MUD_SNAPPER,
    406: LONGJAW_MUD_SNAPPER, 15: BRISTLE_WHISKER_CATFISH, 400: BRISTLE_WHISKER_CATFISH, 405: BRISTLE_WHISKER_CATFISH,
    16: MITHRIL_HEAD_TROUT, 357: MITHRIL_HEAD_TROUT, 361: MITHRIL_HEAD_TROUT, 440: SPOTTED_YELLOWTAIL,
    490: MITHRIL_HEAD_TROUT, 493: MITHRIL_HEAD_TROUT, 618: WHITESCALE_SALMON, 1377: REDGILL,
}
LURE, BAIT = 0, 1


def _short(name):
    short = SHORT[name]
    return short[4:] if short.startswith('the ') else short


def tackle():
    """(item, kind, zone, zone name, base, look, name, line, buy price, spells, changes) for every lure and bait."""
    out = []
    for i, (zone, name, *_) in enumerate(ZONES):
        out.append((LURE_START + i, LURE, zone, name, LURE_BASE, LURE_LOOK, f'{_short(name)} Lure',
                    f'Only bites in {name}.', LURE_PRICE, [(custom_spells.ZONE_LURE, ON_USE, 0)],
                    {'maxcount': 1, 'stackable': 1, 'bonding': 1}))
    for i, (zone, name, *_) in enumerate(ZONES):
        out.append((BAIT_START + i, BAIT, zone, name, BAIT_BASE, BAIT_LOOK, f'{_short(name)} Chum',
                    f'Toss it near open water in {name}.', 0,
                    [(custom_spells.TOSS_BAIT, ON_USE, BAIT_COOLDOWN_MS, USED_UP)],
                    {'maxcount': 0, 'stackable': BAIT_STACK, 'bonding': 0}))
    return out


def client_item(item):
    """The client's Item.dbc (bytes) with a row for each lure and bait."""
    _, _, fields, _, _ = __import__('struct').unpack_from('<4s4I', item, 0)
    rows, strings = _read(item, fields)
    have = {row[0] for row in rows}
    for new, _, _, _, _, look, *_ in tackle():
        if new in have:
            continue
        item_class, subclass, material, display, inventory, sheath = look
        rows.append([new, item_class, subclass, 0xFFFFFFFF, material & 0xFFFFFFFF, display, inventory, sheath]
                    + [0] * (fields - 8))
    return _write(rows, fields, strings)


def client_item_addon(item_addon):
    """The client's ItemAddon.dbc (bytes) with a row for each lure and bait: its base item's row with the new name
    and line, quality Uncommon."""
    rows, strings = _read(item_addon, ITEM_ADDON_FIELDS)
    by_item = {row[1]: row for row in rows}
    next_id = max(row[0] for row in rows) + 1
    for new, _, _, _, base, _, name, line, *_ in tackle():
        if new in by_item or base not in by_item:
            continue
        row = list(by_item[base])
        row[0], row[1] = next_id, new
        next_id += 1
        row[ITEM_ADDON_NAME] = _add(strings, name)
        row[ITEM_ADDON_DESCRIPTION] = _add(strings, line)
        row[ITEM_ADDON_QUALITY] = 2
        rows.append(row)
    return _write(rows, ITEM_ADDON_FIELDS, strings)


def sql():
    items = tackle()
    out = ['-- Zone lures, bait and fish schools (fishing spec piece 4). client-patch/angler_tackle.py writes this',
           '-- file; the client patch carries the same items. The zone checks, Prepare Bait and the schools need the',
           "-- build with patches/E7-angler-tackle.ps1. Each zone's bait is made from the common fish its own fishing",
           "-- loot drops (Deadwind Pass has none of the 330 bracket's, so it takes Lightning Eel). Ids were checked",
           "-- free in the client's Item.dbc and the core's world SQL. Safe to run again: 000-reset empties",
           "-- wcme_angler_tackle and removes the owned items, school objects and their place in the Quartermaster's",
           '-- wares first.',
           'INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES '
           + ', '.join(f"('item_template', {new}), ('item_dbc', {new})" for new, *_ in items) + ',\n'
           + ', '.join(f"('gameobject_template', {entry})" for entry, *_ in SCHOOLS) + ';',
           'INSERT INTO `wcme_angler_tackle` (`item`, `kind`, `zone`, `fish`) VALUES',
           ',\n'.join(f'({new}, {kind}, {zone}, {COMMON_FISH[zone]})' for new, kind, zone, *_ in items) + ';',
           '',
           '-- The schools: markers in the water. Fishing within reach of one gets its bonus (patch E7).',
           'DELETE FROM `gameobject_template` WHERE `entry` IN (' + ', '.join(str(e) for e, *_ in SCHOOLS) + ');',
           'INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `size`) VALUES',
           ',\n'.join(f'({entry}, {GENERIC}, {display}, {_quote(name)}, 1)' for entry, name, display in SCHOOLS) + ';',
           'DELETE FROM `gameobject_template_addon` WHERE `entry` IN (' + ', '.join(str(e) for e, *_ in SCHOOLS) + ');',
           'INSERT INTO `gameobject_template_addon` (`entry`, `faction`, `flags`) VALUES',
           ',\n'.join(f'({entry}, 0, {NOT_SELECTABLE})' for entry, *_ in SCHOOLS) + ';',
           '',
           '-- The lures, sold by the Angler Quartermaster from Friendly (file 485 lists his other wares).',
           f'DELETE FROM `npc_vendor` WHERE `entry` = {anglers.QUARTERMASTER} AND `item` BETWEEN {LURE_START} AND '
           f'{LURE_START + len(ZONES) - 1};',
           f'DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = {anglers.QUARTERMASTER} '
           f'AND `SourceEntry` BETWEEN {LURE_START} AND {LURE_START + len(ZONES) - 1};',
           'INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`) VALUES',
           ',\n'.join(f'({anglers.QUARTERMASTER}, {100 + i}, {new}, 0, 0, 0)'
                      for i, (new, kind, *_) in enumerate(items) if kind == LURE) + ';',
           'INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, '
           '`ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, '
           '`ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES',
           ',\n'.join(f"(23, {anglers.QUARTERMASTER}, {new}, 0, 0, 5, 0, {anglers.FACTION}, "
                      f"{anglers.rank_mask(anglers.FRIENDLY)}, 0, 0, 0, 0, '', "
                      "'WCME: Angler Quartermaster sells this from Friendly')"
                      for new, kind, *_ in items if kind == LURE) + ';',
           '',
           '-- The items: copies of the Aquadynamic Fish Attractor (lures) and Nightcrawlers (bait), each with its',
           '-- own name, line and spell.',
           'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;']
    for base in (LURE_BASE, BAIT_BASE):
        out.append(f'CREATE TEMPORARY TABLE `wcme_angler_item` SELECT * FROM `item_template` WHERE `entry` = {base};')
        last = base
        for new, _, _, _, item_base, look, name, line, price, spells, changes in items:
            if item_base != base:
                continue
            out.append(anglers._item_update(new, base, name, line, 2, 20, 0, price, [], spells, look, changes, last))
            out.append('INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_angler_item`;')
            last = new
        out += ['INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, '
                '`Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, '
                '`SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `item_template` '
                'WHERE `entry` IN (' + ', '.join(str(new) for new, _, _, _, b, *_ in items if b == base) + ');',
                'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;']
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    print(sql(), end='')
