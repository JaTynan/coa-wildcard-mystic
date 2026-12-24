#!/usr/bin/env python3
"""Sashimi (fishing spec piece 6): 9 Cooking recipes that need no fire, sold by the Angler Quartermaster. Five quick
bites heal what the cooked fish heals, in 10 sec and without Well Fed (from Friendly); four sashimi give 1.5 times the
cooked dish's Well Fed buff for 15 min (from Honored). Their spells are in custom_spells.py (QUICK_BITES, SASHIMI,
SASHIMI_CRAFTS); quality tiers apply (quality_tiers.ITEMS lists the items).

Usage: python3 sashimi.py   prints sql/enchants/489-sashimi.sql.
The client patch gets the items and recipes (Item.dbc, ItemAddon.dbc) and the recipes' Cooking rows
(SkillLineAbility.dbc) through racials_off_gcd.py.
"""
import struct

import anglers
import custom_spells
import quality_tiers
from trophy_fish import ITEM_ADDON_DESCRIPTION, ITEM_ADDON_FIELDS, ITEM_ADDON_NAME, _add, _quote, _read, _write

COOKING = 185
LEARNING = 483              # the stock "learn from a recipe item" spell
LEARN_SPELL_TRIGGER = 6
RECIPE_BASE = 6326          # Recipe: Slitherskin Mackerel: the recipes' look, kind and Cooking requirement
SKILL_LINE_ABILITY_FIELDS = 14
SKILL_LINE_ABILITY_START = 760424  # just past the client's highest SkillLineAbility.dbc id (760423): the server and
                                   # client size their tables by the highest id

# (cooked dish the item copies, Cooking skill, its line, the stock craft's yellow and grey skill, rank, recipe price)
DISHES = [(787, 1, 'Quick to eat.', 45, 85, anglers.FRIENDLY, 10000),
          (4592, 50, 'Quick to eat.', 90, 130, anglers.FRIENDLY, 10000),
          (4594, 175, 'Quick to eat.', 190, 230, anglers.FRIENDLY, 10000),
          (6887, 225, 'Quick to eat.', 250, 275, anglers.FRIENDLY, 10000),
          (13935, 275, 'Quick to eat.', 300, 325, anglers.FRIENDLY, 10000),
          (13934, 275, 'No fire needed.', 300, 325, anglers.HONORED, 40000),
          (13931, 275, 'No fire needed.', 275, 295, anglers.HONORED, 40000),
          (13932, 275, 'No fire needed.', 275, 295, anglers.HONORED, 40000),
          (13928, 275, 'No fire needed.', 265, 290, anglers.HONORED, 40000)]
FOOD_SPELLS = list(custom_spells.QUICK_BITES) + list(custom_spells.SASHIMI)
RECIPE_START = 9311021
VENDOR_SLOT = 200


def recipes():
    """(item, recipe item, craft spell, food spell, name, raw fish, cooked dish, skill, line, yellow, grey, rank,
    price) for each of the 9."""
    return [(item, RECIPE_START + i, craft, food, name, fish, *dish)
            for i, ((name, fish, item), craft, food, dish) in enumerate(zip(
                custom_spells.SASHIMI_RECIPES, custom_spells.SASHIMI_CRAFTS, FOOD_SPELLS, DISHES))]


def skill_line_ability_rows():
    return [[SKILL_LINE_ABILITY_START + i, COOKING, craft, 0, 0, 0, 0, 1, 0, 0, grey, yellow, 0, 0]
            for i, (_, _, craft, _, _, _, _, _, _, yellow, grey, _, _) in enumerate(recipes())]


def client_skill_line_ability(skill_line_ability):
    """The client's SkillLineAbility.dbc (bytes) with a Cooking row for each recipe, so the Cooking window lists it."""
    rows, strings = _read(skill_line_ability, SKILL_LINE_ABILITY_FIELDS)
    have = {row[0] for row in rows}
    rows += [row for row in skill_line_ability_rows() if row[0] not in have]
    return _write(rows, SKILL_LINE_ABILITY_FIELDS, strings)


def client_item(item):
    """The client's Item.dbc (bytes) with the items and recipes (their base item's row under the new id), then the
    items' quality tier copies."""
    _, _, fields, _, _ = struct.unpack_from('<4s4I', item, 0)
    rows, strings = _read(item, fields)
    by_id = {row[0]: row for row in rows}
    for new, base in [(entry, dish) for entry, _, _, _, _, _, dish, *_ in recipes()] + \
            [(recipe, RECIPE_BASE) for _, recipe, *_ in recipes()]:
        if new not in by_id and base in by_id:
            by_id[new] = [new] + list(by_id[base][1:])
            rows.append(by_id[new])
    return quality_tiers.client_item(_write(rows, fields, strings))


def client_item_addon(item_addon):
    """The client's ItemAddon.dbc (bytes) with the items' and recipes' rows (from their base item's row, with the new
    name and line), then the items' quality tier copies."""
    rows, strings = _read(item_addon, ITEM_ADDON_FIELDS)
    by_item = {row[1]: row for row in rows}
    next_id = max(row[0] for row in rows) + 1
    made = [(entry, dish, name, line) for entry, _, _, _, name, _, dish, _, line, *_ in recipes()]
    made += [(recipe, RECIPE_BASE, f'Recipe: {name}', '') for _, recipe, _, _, name, *_ in recipes()]
    for new, base, name, line in made:
        if new in by_item or base not in by_item:
            continue
        row = list(by_item[base])
        row[0], row[1] = next_id, new
        next_id += 1
        row[ITEM_ADDON_NAME] = _add(strings, name)
        row[ITEM_ADDON_DESCRIPTION] = _add(strings, line)
        rows.append(row)
        by_item[new] = row
    return quality_tiers.client_item_addon(_write(rows, ITEM_ADDON_FIELDS, strings))


def _copy(new, base, sets):
    return ['DELETE FROM `wcme_sashimi_item`;',
            f'INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = {base};',
            f'UPDATE `wcme_sashimi_item` SET `entry` = {new}, {", ".join(sets)};',
            'INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;',
            'INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, '
            '`DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, '
            '`SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;']


def sql():
    made = recipes()
    items = [entry for entry, *_ in made] + [recipe for _, recipe, *_ in made]
    abilities = skill_line_ability_rows()
    out = ['-- Sashimi (fishing spec piece 6). client-patch/sashimi.py writes this file; the client patch carries the',
           "-- same items, recipes and Cooking rows, and file 150 the spells. Ids were checked free in the client's",
           "-- Item.dbc and SkillLineAbility.dbc and the core's world SQL. Safe to run again: 000-reset removes the",
           '-- owned items, Cooking rows and Well Fed group rows first, and the vendor rows with the Quartermaster.',
           'INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES '
           + ', '.join(f"('item_template', {i}), ('item_dbc', {i})" for i in items) + ',\n'
           + ', '.join(f"('skilllineability_dbc', {row[0]})" for row in abilities) + ';',
           '',
           "-- The recipes' Cooking rows: listed in the Cooking window, they raise Cooking and roll a tier.",
           f'DELETE FROM `skilllineability_dbc` WHERE `ID` IN ({", ".join(str(row[0]) for row in abilities)});',
           'INSERT INTO `skilllineability_dbc` (`ID`, `SkillLine`, `Spell`, `RaceMask`, `ClassMask`, `ExcludeRace`, '
           '`ExcludeClass`, `MinSkillLineRank`, `SupercededBySpell`, `AcquireMethod`, `TrivialSkillLineRankHigh`, '
           '`TrivialSkillLineRankLow`, `CharacterPoints_1`, `CharacterPoints_2`) VALUES',
           ',\n'.join('(' + ', '.join(map(str, row)) + ')' for row in abilities) + ';',
           '',
           "-- The sashimi's buffs share the core's Well Fed group (1001): one food buff at a time.",
           f'DELETE FROM `spell_group` WHERE `id` = 1001 AND `spell_id` IN '
           f'({", ".join(map(str, custom_spells.SASHIMI))});',
           'INSERT INTO `spell_group` (`id`, `spell_id`) VALUES '
           + ', '.join(f'(1001, {spell})' for spell in custom_spells.SASHIMI) + ';',
           '',
           '-- The items: each a copy of its cooked dish (look, stack, food cooldown) with its own name and spell; the',
           '-- recipes: copies of Recipe: Slitherskin Mackerel that teach the craft.',
           'DROP TEMPORARY TABLE IF EXISTS `wcme_sashimi_item`;',
           'CREATE TEMPORARY TABLE `wcme_sashimi_item` SELECT * FROM `item_template` WHERE 0;']
    # The sashimi leave the food category: bots stock up on food by it and would sit eating them for no health.
    for entry, recipe, craft, food, name, fish, dish, skill, line, _, _, _, price in made:
        sets = [f'`name` = {_quote(name)}', f'`description` = {_quote(line)}', f'`spellid_1` = {food}']
        if food in custom_spells.SASHIMI:
            sets += ['`spellcategory_1` = 0', '`spellcategorycooldown_1` = -1']
        out += _copy(entry, dish, sets)
        out += _copy(recipe, RECIPE_BASE, [f'`name` = {_quote("Recipe: " + name)}',
                                           f'`description` = {_quote("Teaches you how to prepare " + name + ".")}',
                                           f'`RequiredSkillRank` = {skill}', f'`spellid_2` = {craft}',
                                           f'`BuyPrice` = {price}', f'`SellPrice` = {price // 4}'])
    out += ['DROP TEMPORARY TABLE IF EXISTS `wcme_sashimi_item`;',
            '',
            "-- The items' quality tier copies (file 483 lists them; the items didn't exist yet when it ran).",
            *quality_tiers.copy_lines([entry for entry, *_ in made]),
            '',
            '-- The recipes, sold by the Angler Quartermaster: quick bites from Friendly, sashimi from Honored.',
            f'DELETE FROM `npc_vendor` WHERE `entry` = {anglers.QUARTERMASTER} AND `item` BETWEEN {RECIPE_START} AND '
            f'{RECIPE_START + len(made) - 1};',
            f'DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = '
            f'{anglers.QUARTERMASTER} AND `SourceEntry` BETWEEN {RECIPE_START} AND {RECIPE_START + len(made) - 1};',
            'INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`) VALUES',
            ',\n'.join(f'({anglers.QUARTERMASTER}, {VENDOR_SLOT + i}, {recipe}, 0, 0, 0)'
                       for i, (_, recipe, *_) in enumerate(made)) + ';',
            'INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, '
            '`ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, '
            '`ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES',
            ',\n'.join(f"(23, {anglers.QUARTERMASTER}, {recipe}, 0, 0, 5, 0, {anglers.FACTION}, "
                       f"{anglers.rank_mask(rank)}, 0, 0, 0, 0, '', "
                       f"'WCME: Angler Quartermaster sells this from rank {rank}')"
                       for _, recipe, *_, rank, _ in made) + ';']
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    print(sql(), end='')
