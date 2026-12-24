#!/usr/bin/env python3
"""The Leviathan Tide, lite (fishing spec piece 5; James chose the lite version 24 Dec 2026): Tidewrath rises off the
Booty Bay or the Ratchet coast every 2 hours, and every catch at its storm pools cuts its Fury. The event itself is
patches/E8-leviathan-tide.ps1; its spell is in custom_spells.py.

Usage: python3 leviathan_tide.py   prints sql/enchants/488-leviathan-tide.sql.
The client patch gets the reward item (Item.dbc, ItemAddon.dbc) through racials_off_gcd.py.
"""
import struct

import anglers
import custom_spells
from trophy_fish import ITEM_ADDON_DESCRIPTION, ITEM_ADDON_FIELDS, ITEM_ADDON_NAME, ITEM_ADDON_QUALITY, _add, \
    _quote, _read, _write

TIDEWRATH = 9760011       # creature_template entry, free in the core's world SQL
TIDEWRATH_BASE = 90       # the Sea Giant: the copy keeps its look, twice the size
TIDEWRATH_SCRIPT = 'wcme_tidewrath'
LEVEL = 60
MONSTER = 14
ELITE = 1
NOT_ATTACKABLE = 0x2 | 0x100 | 0x200   # non attackable, immune to players and NPCs: the server lifts the first two
                                       # for the kill
STORM_POOL, TETHER_TOTEM = 9770011, 9770012
OBJECTS = [(STORM_POOL, 'Storm Pool', 6435), (TETHER_TOTEM, 'Tether Totem', 731)]
GENERIC, NOT_SELECTABLE = 5, 0x10

STORMCALLER_LURE = 9311004
STORMCALLER_BASE = 6533
STORMCALLER_LOOK = (7, 3, -1, 9434, 0, 0)   # the client's Item.dbc look of the Aquadynamic Fish Attractor
STORMCALLER_LINE = 'It hums when a storm is coming.'
RARE = 3


def client_item(item):
    """The client's Item.dbc (bytes) with a row for Stormcaller's Lure."""
    _, _, fields, _, _ = struct.unpack_from('<4s4I', item, 0)
    rows, strings = _read(item, fields)
    if STORMCALLER_LURE not in {row[0] for row in rows}:
        item_class, subclass, material, display, inventory, sheath = STORMCALLER_LOOK
        rows.append([STORMCALLER_LURE, item_class, subclass, 0xFFFFFFFF, material & 0xFFFFFFFF, display, inventory,
                     sheath] + [0] * (fields - 8))
    return _write(rows, fields, strings)


def client_item_addon(item_addon):
    """The client's ItemAddon.dbc (bytes) with a row for Stormcaller's Lure, from its base item's row."""
    rows, strings = _read(item_addon, ITEM_ADDON_FIELDS)
    by_item = {row[1]: row for row in rows}
    if STORMCALLER_LURE not in by_item and STORMCALLER_BASE in by_item:
        row = list(by_item[STORMCALLER_BASE])
        row[0], row[1] = max(r[0] for r in rows) + 1, STORMCALLER_LURE
        row[ITEM_ADDON_NAME] = _add(strings, "Stormcaller's Lure")
        row[ITEM_ADDON_DESCRIPTION] = _add(strings, STORMCALLER_LINE)
        row[ITEM_ADDON_QUALITY] = RARE
        rows.append(row)
    return _write(rows, ITEM_ADDON_FIELDS, strings)


def sql():
    objects = ', '.join(str(entry) for entry, *_ in OBJECTS)
    out = ['-- The Leviathan Tide, lite (fishing spec piece 5). client-patch/leviathan_tide.py writes this file; the',
           '-- client patch carries the same item. Tidewrath, its storm pools and tether totems are placed by the',
           "-- build with patches/E8-leviathan-tide.ps1. Ids were checked free in the client's Item.dbc and the",
           "-- core's world SQL. Safe to run again: 000-reset removes the owned creature, objects and item first.",
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES "
           f"('item_template', {STORMCALLER_LURE}), ('item_dbc', {STORMCALLER_LURE}), "
           + ', '.join(f"('gameobject_template', {entry})" for entry, *_ in OBJECTS) + ';',
           '',
           "-- Tidewrath: a copy of the Sea Giant. It can't be attacked until its Fury is spent (patch E8).",
           'CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);',
           f'INSERT INTO `wcme_new_creature` VALUES ({TIDEWRATH});',
           'DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);',
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;",
           'DROP TEMPORARY TABLE IF EXISTS `wcme_tide_creature`;',
           'CREATE TEMPORARY TABLE `wcme_tide_creature` SELECT * FROM `creature_template` WHERE `entry` = '
           f'{TIDEWRATH_BASE} AND {TIDEWRATH} IN (SELECT `id` FROM `wcme_new_creature`);',
           f"UPDATE `wcme_tide_creature` SET `entry` = {TIDEWRATH}, `name` = 'Tidewrath', `subname` = "
           f"'The Leviathan Tide', `minlevel` = {LEVEL}, `maxlevel` = {LEVEL}, `faction` = {MONSTER}, "
           f"`rank` = {ELITE}, `unit_flags` = {NOT_ATTACKABLE}, `lootid` = 0, `pickpocketloot` = 0, `skinloot` = 0, "
           f"`mingold` = 0, `maxgold` = 0, `AIName` = '', `RegenHealth` = 0, `ScriptName` = '{TIDEWRATH_SCRIPT}';",
           'INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tide_creature`;',
           'INSERT IGNORE INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, '
           f'`Probability`, `VerifiedBuild`) SELECT {TIDEWRATH}, `Idx`, `CreatureDisplayID`, 2 * `DisplayScale`, '
           f'`Probability`, `VerifiedBuild` FROM `creature_template_model` WHERE `CreatureID` = {TIDEWRATH_BASE} '
           f'AND {TIDEWRATH} IN (SELECT `id` FROM `wcme_new_creature`);',
           'DROP TEMPORARY TABLE IF EXISTS `wcme_tide_creature`;',
           'DROP TEMPORARY TABLE `wcme_new_creature`;',
           '',
           '-- The storm pools (catches within reach cut the Fury) and tether totems (shelter from the Storm Wave).',
           f'DELETE FROM `gameobject_template` WHERE `entry` IN ({objects});',
           'INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `size`) VALUES',
           ',\n'.join(f'({entry}, {GENERIC}, {display}, {_quote(name)}, 1)' for entry, name, display in OBJECTS) + ';',
           f'DELETE FROM `gameobject_template_addon` WHERE `entry` IN ({objects});',
           'INSERT INTO `gameobject_template_addon` (`entry`, `faction`, `flags`) VALUES',
           ',\n'.join(f'({entry}, 0, {NOT_SELECTABLE})' for entry, *_ in OBJECTS) + ';',
           '',
           "-- Stormcaller's Lure: a Tidewrath Spoils reward, a copy of the Aquadynamic Fish Attractor.",
           'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;',
           'CREATE TEMPORARY TABLE `wcme_angler_item` SELECT * FROM `item_template` WHERE `entry` = '
           f'{STORMCALLER_BASE};',
           anglers._item_update(STORMCALLER_LURE, STORMCALLER_BASE, "Stormcaller's Lure", STORMCALLER_LINE, RARE, 60,
                                0, 0, [], [(custom_spells.STORMCALLER_LURE, 0, 0)], STORMCALLER_LOOK),
           'INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_angler_item`;',
           'INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, '
           '`DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, '
           '`SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_angler_item`;',
           'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;']
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    print(sql(), end='')
