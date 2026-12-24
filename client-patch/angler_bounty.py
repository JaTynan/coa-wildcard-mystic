#!/usr/bin/env python3
"""The Anglers' daily board and the Tackle Box (fishing spec piece 7): every Angler Quartermaster offers 2 daily
bounties, drawn each day by the core's daily quest pools, so the draw is the same in every capital:

  - a travel bounty: catch 10 fish in a named zone. Each fishing bracket has its own pool and level range, so the
    zone is one of your bracket's;
  - a trophy or condition bounty, from a second pool per bracket: bring the zone trophy of one of the bracket's zones,
    or catch 5 fish at night, in rain or snow, or from a bait school, anywhere.

Each pays 250 Anglers reputation, the bracket's gold and a Tackle Box. Opening one rolls 3 baits of a random zone
(50%), a zone lure you don't have (25%), 5 Aquadynamic Fish Attractors (15%), a sashimi recipe you don't know (6%),
the Magical Crawdad (3%) or the Riding Turtle (1%). A won Leviathan Tide gives 1 to 3 boxes by points.
patches/E9-angler-bounty.ps1 counts the catches and opens the boxes; the box's spell is in custom_spells.py.

Usage: python3 angler_bounty.py   prints sql/enchants/490-angler-bounty.sql.
The client patch gets the Tackle Box (Item.dbc, ItemAddon.dbc) through racials_off_gcd.py.
"""
import struct

import anglers
import custom_spells
import trophy_fish
from trophy_fish import ITEM_ADDON_DESCRIPTION, ITEM_ADDON_FIELDS, ITEM_ADDON_NAME, ITEM_ADDON_QUALITY, _add, \
    _quote, _read, _write

QUEST_START = 9790001       # free in the core's world SQL
POOL_START = 9790001        # pool_template: free in the core's world SQL (its highest is 201212)
CREDIT_START = 9761001      # creature_template: an invisible stalker copy per travel zone, then the 3 conditions
STALKER = 18814             # the core's invisible stalker
CATCHES, CONDITION_CATCHES = 10, 5
REPUTATION = 250
DAILY = 0x1000 | 0x80       # daily, like the stock fishing dailies (11665)
ENABLED_TYPE = 2
REPEATABLE = 1              # quest_template_addon.SpecialFlags: a daily must say so, or the core complains at start

# Fishing bracket -> (lowest level, highest level, gold in copper): each player sees one bracket's bounties.
BRACKETS = {'start': (1, 19, 3000), 55: (20, 29, 10000), 130: (30, 39, 20000), 205: (40, 49, 35000),
            330: (50, 255, 55000)}
CONDITIONS = [('Night Fishing', 'at night (9 pm to 5 am, server time)'), ('Rain on the Water', 'in rain or snow'),
              ('School Run', 'from a fish school raised with bait')]

TACKLE_BOX = 9311031
TACKLE_BOX_BASE = 6351      # the Dented Crate: a fished-up crate
TACKLE_BOX_LOOK = (15, 0, 2, 9342, 0, 0)   # the client's Item.dbc look of the Watertight Trunk
TACKLE_BOX_LINE = 'Rewarded by the Anglers. Right-click to open.'
UNCOMMON = 2


def credits():
    """(credit creature, zone id or 0, condition index or None, name) for every catch the bounties count."""
    out = [(CREDIT_START + i, zone, None, f'Fish caught in {name}') for i, (zone, name, *_) in
           enumerate(trophy_fish.ZONES)]
    out += [(CREDIT_START + len(trophy_fish.ZONES) + i, 0, i, f'Fish caught {where}')
            for i, (_, where) in enumerate(CONDITIONS)]
    return out


def quests():
    """(quest, pool, bracket, title, objective, description, credit or 0, item or 0, count) for every bounty."""
    zone_trophy = {zone: (item, name) for item, _, zone, kind, _, _, name, _ in trophy_fish.trophies()
                   if kind == trophy_fish.ZONE}
    zone_credit = {zone: credit for credit, zone, condition, _ in credits() if condition is None}
    condition_credit = [credit for credit, _, condition, _ in credits() if condition is not None]
    out = []
    for b, bracket in enumerate(BRACKETS):
        travel_pool, second_pool = POOL_START + 2 * b, POOL_START + 2 * b + 1
        zones = [(zone, name) for zone, name, zone_bracket, *_ in trophy_fish.ZONES if zone_bracket == bracket]
        for zone, name in zones:
            out.append((travel_pool, bracket, f'Bounty: {name} Waters', f'Catch {CATCHES} fish in {name}.',
                        f'The Anglers want a fresh count of what bites in {name}. Catch {CATCHES} fish there, then '
                        'report to any Angler Quartermaster.', zone_credit[zone], 0, CATCHES))
        for zone, name in zones:
            item, fish = zone_trophy[zone]
            out.append((second_pool, bracket, f'Bounty: {fish}', f'Bring a {fish} from {name}.',
                        f'A collector has asked the Anglers for a {fish}, caught in {name}. Bring one to any Angler '
                        'Quartermaster.', 0, item, 1))
        for (title, where), credit in zip(CONDITIONS, condition_credit):
            out.append((second_pool, bracket, f'Bounty: {title}', f'Catch {CONDITION_CATCHES} fish {where}.',
                        f'Some fish only show themselves at the right moment. Catch {CONDITION_CATCHES} fish {where}, '
                        'anywhere, then report to any Angler Quartermaster.', credit, 0, CONDITION_CATCHES))
    return [(QUEST_START + i, *quest) for i, quest in enumerate(out)]


def pools():
    return sorted({(pool, bracket) for _, pool, bracket, *_ in quests()})


def client_item(item):
    """The client's Item.dbc (bytes) with a row for the Tackle Box."""
    _, _, fields, _, _ = struct.unpack_from('<4s4I', item, 0)
    rows, strings = _read(item, fields)
    if TACKLE_BOX not in {row[0] for row in rows}:
        item_class, subclass, material, display, inventory, sheath = TACKLE_BOX_LOOK
        rows.append([TACKLE_BOX, item_class, subclass, 0xFFFFFFFF, material & 0xFFFFFFFF, display, inventory,
                     sheath] + [0] * (fields - 8))
    return _write(rows, fields, strings)


def client_item_addon(item_addon):
    """The client's ItemAddon.dbc (bytes) with a row for the Tackle Box, from its base item's row."""
    rows, strings = _read(item_addon, ITEM_ADDON_FIELDS)
    by_item = {row[1]: row for row in rows}
    if TACKLE_BOX not in by_item and TACKLE_BOX_BASE in by_item:
        row = list(by_item[TACKLE_BOX_BASE])
        row[0], row[1] = max(r[0] for r in rows) + 1, TACKLE_BOX
        row[ITEM_ADDON_NAME] = _add(strings, 'Tackle Box')
        row[ITEM_ADDON_DESCRIPTION] = _add(strings, TACKLE_BOX_LINE)
        row[ITEM_ADDON_QUALITY] = UNCOMMON
        rows.append(row)
    return _write(rows, ITEM_ADDON_FIELDS, strings)


def _quest_row(quest, bracket, title, objective, description, credit, item, count):
    low, _, money = BRACKETS[bracket]
    values = {'ID': quest, 'QuestType': ENABLED_TYPE, 'QuestLevel': -1, 'MinLevel': low, 'RewardMoney': money,
              'Flags': DAILY, 'RewardItem1': TACKLE_BOX, 'RewardAmount1': 1, 'RewardFactionID1': anglers.FACTION,
              'RewardFactionOverride1': REPUTATION * 100, 'LogTitle': _quote(title),
              'LogDescription': _quote(objective), 'QuestDescription': _quote(description),
              'QuestCompletionLog': _quote('Report to an Angler Quartermaster in any capital.')}
    if credit:
        values.update({'RequiredNpcOrGo1': credit, 'RequiredNpcOrGoCount1': count,
                       'ObjectiveText1': _quote(next(name for c, _, _, name in credits() if c == credit))})
    else:
        values.update({'RequiredItemId1': item, 'RequiredItemCount1': count})
    return values


def sql():
    made = quests()
    ids = ', '.join(str(quest) for quest, *_ in made)
    rows = [_quest_row(quest, bracket, *rest) for quest, _, bracket, *rest in made]
    columns = list(dict.fromkeys(column for row in rows for column in row))
    out = ["-- The Anglers' daily board and the Tackle Box (fishing spec piece 7). client-patch/angler_bounty.py",
           '-- writes this file; the client patch carries the box. Needs the build with patches/E9-angler-bounty.ps1,',
           "-- which counts the catches and opens the box. Ids were checked free in the client's Item.dbc and the",
           "-- core's world SQL. Safe to run again: 000-reset removes the owned quests, pools, creatures and item",
           '-- first.',
           'INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES '
           f"('item_template', {TACKLE_BOX}), ('item_dbc', {TACKLE_BOX}),\n"
           + ', '.join(f"('pool_template', {pool})" for pool, _ in pools()) + ';',
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES "
           + ', '.join(f"('quest_template', {quest})" for quest, *_ in made) + ';',
           '',
           "-- The catches the bounties count: invisible stalker copies, never spawned (the server credits them).",
           'CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);',
           'INSERT INTO `wcme_new_creature` VALUES ' + ', '.join(f'({c})' for c, *_ in credits()) + ';',
           'DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);',
           "INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;",
           'DROP TEMPORARY TABLE IF EXISTS `wcme_bounty_creature`;',
           'CREATE TEMPORARY TABLE `wcme_bounty_creature` SELECT * FROM `creature_template` WHERE `entry` = '
           f'{STALKER};']
    for credit, _, _, name in credits():
        out += [f'UPDATE `wcme_bounty_creature` SET `entry` = {credit}, `name` = {_quote(name)};',
                'INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN '
                '(SELECT `id` FROM `wcme_new_creature`);']
    out += ['INSERT IGNORE INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, '
            '`Probability`, `VerifiedBuild`) SELECT `n`.`id`, `m`.`Idx`, `m`.`CreatureDisplayID`, `m`.`DisplayScale`, '
            '`m`.`Probability`, `m`.`VerifiedBuild` FROM `creature_template_model` `m` JOIN `wcme_new_creature` `n` '
            f'WHERE `m`.`CreatureID` = {STALKER};',
            'DROP TEMPORARY TABLE IF EXISTS `wcme_bounty_creature`;',
            'DROP TEMPORARY TABLE `wcme_new_creature`;',
            '',
            "-- Which catches count where (patch E9 loads it).",
            'DELETE FROM `wcme_angler_bounty`;',
            'INSERT INTO `wcme_angler_bounty` (`credit`, `zone`, `condition`) VALUES',
            ',\n'.join(f'({credit}, {zone}, {0 if condition is None else condition + 1})'
                       for credit, zone, condition, _ in credits()) + ';',
            '',
            '-- The bounties: daily, at your own level, given and taken by every Angler Quartermaster.',
            f'DELETE FROM `quest_template` WHERE `ID` IN ({ids});',
            'INSERT INTO `quest_template` (' + ', '.join(f'`{c}`' for c in columns) + ') VALUES',
            ',\n'.join('(' + ', '.join(str(row.get(c, "''" if c.startswith(('Objective', 'Log', 'Quest')) else 0))
                                       for c in columns) + ')' for row in rows) + ';',
            f'DELETE FROM `quest_template_addon` WHERE `ID` IN ({ids});',
            'INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `SpecialFlags`) VALUES',
            ',\n'.join(f'({quest}, {BRACKETS[bracket][1]}, {REPEATABLE})' for quest, _, bracket, *_ in made) + ';',
            f'DELETE FROM `creature_queststarter` WHERE `quest` IN ({ids});',
            'INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES',
            ',\n'.join(f'({anglers.QUARTERMASTER}, {quest})' for quest, *_ in made) + ';',
            f'DELETE FROM `creature_questender` WHERE `quest` IN ({ids});',
            'INSERT INTO `creature_questender` (`id`, `quest`) VALUES',
            ',\n'.join(f'({anglers.QUARTERMASTER}, {quest})' for quest, *_ in made) + ';',
            '',
            "-- Two pools per bracket, one bounty a day from each: the bracket's travel bounties, then its trophy and",
            '-- condition bounties.',
            f'DELETE FROM `pool_quest` WHERE `entry` IN ({ids});',
            'DELETE FROM `pool_template` WHERE `entry` IN (' + ', '.join(str(p) for p, _ in pools()) + ');',
            'INSERT INTO `pool_template` (`entry`, `max_limit`, `description`) VALUES',
            ',\n'.join(f"({pool}, 1, 'WCME: Angler bounties, "
                       f"{'travel' if (pool - POOL_START) % 2 == 0 else 'trophy or condition'}, bracket {bracket}')"
                       for pool, bracket in pools()) + ';',
            'INSERT INTO `pool_quest` (`entry`, `pool_entry`, `description`) VALUES',
            ',\n'.join(f'({quest}, {pool}, {_quote(title)})' for quest, pool, _, title, *_ in made) + ';',
            '',
            '-- The Tackle Box: opened with its own spell (patch E9 rolls what is inside).',
            'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;',
            'CREATE TEMPORARY TABLE `wcme_angler_item` SELECT * FROM `item_template` WHERE `entry` = '
            f'{TACKLE_BOX_BASE};',
            anglers._item_update(TACKLE_BOX, TACKLE_BOX_BASE, 'Tackle Box', TACKLE_BOX_LINE, UNCOMMON, 20, 0, 0, [],
                                 [(custom_spells.TACKLE_BOX, 0, -1, -1)], TACKLE_BOX_LOOK,
                                 {'maxcount': 0, 'stackable': 20}),
            'INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_angler_item`;',
            'INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, '
            '`DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, '
            '`SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_angler_item`;',
            'DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;']
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    print(sql(), end='')
