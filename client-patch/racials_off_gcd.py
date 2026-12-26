#!/usr/bin/env python3
"""Rebuilds patch-ZZW.MPQ from the Spell.dbc already inside it, with the racials in racials.py off the global cooldown
(and its race-kit cooldowns),
our own spells (custom_spells.py) and our rows added to the client's SpellIcon.dbc (custom_spells.ICONS).

Usage: python3 racials_off_gcd.py <Spell.dbc from the current patch-ZZW.MPQ> <the client's SpellIcon.dbc> [output.MPQ]
       --original-texts <the client's own Spell.dbc> [<the Area 52 one>]
       [--icons <folder>] [--charges <the client's SpellCharges.dbc> <the client's SpellChargesCategory.dbc>]
       [--cards <the client's MysticEnchant.dbc> <the client's Item.dbc>] [--families <the client's CreatureFamily.dbc>]
       [--item-addon <the client's ItemAddon.dbc>] [--enchants <the client's SpellItemEnchantment.dbc>]
       [--factions <the client's Faction.dbc> <the client's FactionTemplate.dbc>]
       [--titles <the client's CharTitles.dbc>] [--skill-abilities <the client's SkillLineAbility.dbc>]

--original-texts (required, and last) names the client's own Spell.dbc files: patch-T.MPQ's, then area-52's
patch-D.MPQ's. Every spell's words come from them, so the edits in spell_texts.py start from the client's text and not
from what the last rebuild wrote, where they would be made a second time.
--icons adds every .blp in the folder as Interface\\Icons\\<name>.blp (rend_icons.py makes the Elemental Rend ones).
--charges adds custom_spells.CHARGE_CATEGORIES and CHARGE_LINKS to the client's spell charge tables (Dark Transfusion).
--cards adds custom_cards.CARDS to the client's MysticEnchant.dbc and their scrolls to its Item.dbc (both extracted from
the client: DBFilesClient\\MysticEnchant.dbc and DBFilesClient\\Item.dbc, as the client sees them).
--item-addon adds the client's ItemAddon.dbc with a scroll row for each custom card's scroll (custom_cards.py).
--cards and --item-addon also add the quality tier item copies (quality_tiers.py) and the trophy fish
(trophy_fish.py) and the Anglers' reward items (anglers.py); --enchants adds the client's SpellItemEnchantment.dbc with the quality tier enchant copies.
--factions adds the client's Faction.dbc and FactionTemplate.dbc with Nat Pagle's Anglers (anglers.py).
--titles adds the client's CharTitles.dbc with the fish journal's titles (angler_journal.py).
--skill-abilities adds the client's SkillLineAbility.dbc with the sashimi recipes' Cooking rows (sashimi.py).
--families adds the client's CreatureFamily.dbc with a pet talent tree for every tamed family (pet_families.py).

The result is the client's own data and is not published: copy it into the client's Data folder
(F:\\CoAClient\\Data on the VM, which friends sync from).
"""
import os
import sys

# The server's Python does not put a script's own folder on its search path (the first automatic rebuild, 29 Nov,
# failed with "No module named 'dbc'"), so add it, as rebuild_client_patch.py does.
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dbc import Dbc, OriginalTexts, write_dbc
from mpqwrite import write_mpq
import racials
import burning_rush
import custom_spells
from racials import OFF_GCD, cooldowns, movable, off_gcd, text, values
from forms_qol import usable_in_forms, usable_in_metamorphosis, usable_in_shadow_dance, usable_while_mounted

args = sys.argv[1:]
icon_files = []
if '--icons' in args:
    folder = args.pop(args.index('--icons') + 1)
    args.remove('--icons')
    icon_files = [('Interface\\Icons\\' + name, open(os.path.join(folder, name), 'rb').read())
                  for name in sorted(os.listdir(folder)) if name.lower().endswith('.blp')]
charge_files = []
if '--charges' in args:
    at = args.index('--charges')
    links, categories = Dbc(args[at + 1]), Dbc(args[at + 2])
    del args[at:at + 3]
    link_rows = [rec for spell, rec in sorted(links.rows.items()) if spell not in custom_spells.CHARGE_LINKS]
    link_rows += [(spell, category) for spell, category in sorted(custom_spells.CHARGE_LINKS.items())]
    category_rows = [rec for cat, rec in sorted(categories.rows.items()) if cat not in custom_spells.CHARGE_CATEGORIES]
    category_rows += [(cat, *values) for cat, values in sorted(custom_spells.CHARGE_CATEGORIES.items())]
    write_dbc('SpellCharges.dbc', link_rows, 2, None, string_cols=set())
    write_dbc('SpellChargesCategory.dbc', category_rows, 3, None, string_cols=set())
    charge_files = [('DBFilesClient\\SpellCharges.dbc', open('SpellCharges.dbc', 'rb').read()),
                    ('DBFilesClient\\SpellChargesCategory.dbc', open('SpellChargesCategory.dbc', 'rb').read())]
card_files = []
if '--cards' in args:
    at = args.index('--cards')
    import custom_cards
    import quality_tiers
    import trophy_fish
    import anglers
    import angler_tackle
    import leviathan_tide
    import sashimi
    import angler_bounty
    mystic, items = custom_cards.client_dbcs(open(args[at + 1], 'rb').read(), open(args[at + 2], 'rb').read())
    items = anglers.client_item(trophy_fish.client_item(quality_tiers.client_item(items)))
    card_files = [('DBFilesClient\\MysticEnchant.dbc', mystic),
                  ('DBFilesClient\\Item.dbc',
                   angler_bounty.client_item(
                       sashimi.client_item(leviathan_tide.client_item(angler_tackle.client_item(items)))))]
    del args[at:at + 3]
addon_files = []
if '--item-addon' in args:
    at = args.index('--item-addon')
    import custom_cards
    import quality_tiers
    import trophy_fish
    import anglers
    import angler_tackle
    import leviathan_tide
    import sashimi
    import angler_bounty
    addon = custom_cards.client_item_addon(open(args[at + 1], 'rb').read())
    addon = anglers.client_item_addon(trophy_fish.client_item_addon(quality_tiers.client_item_addon(addon)))
    addon = leviathan_tide.client_item_addon(angler_tackle.client_item_addon(addon))
    addon = sashimi.client_item_addon(addon)
    addon_files = [('DBFilesClient\\ItemAddon.dbc', angler_bounty.client_item_addon(addon))]
    del args[at:at + 2]
enchant_files = []
if '--enchants' in args:
    at = args.index('--enchants')
    import quality_tiers
    enchant_files = [('DBFilesClient\\SpellItemEnchantment.dbc',
                      quality_tiers.client_enchant(open(args[at + 1], 'rb').read()))]
    del args[at:at + 2]
faction_files = []
if '--factions' in args:
    at = args.index('--factions')
    import anglers
    faction_files = [('DBFilesClient\\Faction.dbc', anglers.client_faction(open(args[at + 1], 'rb').read())),
                     ('DBFilesClient\\FactionTemplate.dbc',
                      anglers.client_faction_template(open(args[at + 2], 'rb').read()))]
    del args[at:at + 3]
title_files = []
if '--titles' in args:
    at = args.index('--titles')
    import angler_journal
    title_files = [('DBFilesClient\\CharTitles.dbc',
                    angler_journal.client_char_titles(open(args[at + 1], 'rb').read()))]
    del args[at:at + 2]
skill_files = []
if '--skill-abilities' in args:
    at = args.index('--skill-abilities')
    import sashimi
    skill_files = [('DBFilesClient\\SkillLineAbility.dbc',
                    sashimi.client_skill_line_ability(open(args[at + 1], 'rb').read()))]
    del args[at:at + 2]
family_files = []
if '--families' in args:
    at = args.index('--families')
    import pet_families
    family_files = [('DBFilesClient\\CreatureFamily.dbc', pet_families.client_dbc(open(args[at + 1], 'rb').read()))]
    del args[at:at + 2]
visual_files = []
if '--visuals' in args:
    at = args.index('--visuals')
    import visuals
    visual_files = visuals.build(args[at + 1], args[at + 2])
    del args[at:at + 3]
if '--original-texts' not in args[:-1]:
    raise SystemExit("--original-texts <the client's own Spell.dbc> is needed: our edits start from the client's words")
at = args.index('--original-texts')
originals = OriginalTexts(args[at + 1:])
del args[at:]
MOST_SKIPPED = 10  # more than this is the wrong Spell.dbc or a big client update: keep the patch in use
skipped = set()


def spell_text(spell, col):
    """The spell's text with our edit. An edit that no longer fits the client's words (a CoA client update reworded or
    dropped the spell) is left out and named at the end, so it can't stop the rest of the patch."""
    words = originals.string(spell, col)
    if words is None:  # only the patch has it: its words may already be edited
        words = spells.string(spells.rows[spell][col])
        if callable(racials.TEXTS.get(spell, {}).get(col)):
            skipped.add(spell)
            return words
    try:
        return text(spell, col, words)
    except AssertionError:
        skipped.add(spell)
        return words


spells = Dbc(args[0])
rows = [custom_spells.with_icon(usable_in_metamorphosis(usable_in_shadow_dance(usable_while_mounted(usable_in_forms(
    values(burning_rush.movable(movable(cooldowns(off_gcd(spells.rows[spell])))))))), spells.rows)) for spell in sorted(spells.rows)
    if spell not in custom_spells.SPELLS]
rows += [custom_spells.row(spell, spells.fields) for spell in sorted(custom_spells.SPELLS)]  # our buff icons
write_dbc('Spell.dbc', rows, spells.fields, lambda rec, col: custom_spells.string_of(rec[0], col)
          if rec[0] in custom_spells.SPELLS else spell_text(rec[0], col))
if len(skipped) > MOST_SKIPPED:
    raise SystemExit(f'{len(skipped)} text edits no longer fit the client words, too many to leave out: '
                     f'{", ".join(map(str, sorted(skipped)[:10]))} ...')
icon_rows, icon_string = custom_spells.icon_dbc(Dbc(args[1]))
write_dbc('SpellIcon.dbc', icon_rows, 2, icon_string, string_cols={1})
write_mpq(args[2] if len(args) > 2 else 'patch-ZZW.MPQ', [('DBFilesClient\\Spell.dbc', open('Spell.dbc', 'rb').read()),
                                                       ('DBFilesClient\\SpellIcon.dbc', open('SpellIcon.dbc', 'rb').read())]
          + charge_files + card_files + addon_files + enchant_files + faction_files
          + title_files + skill_files + visual_files + family_files + icon_files)
print(f'{sum(1 for s in OFF_GCD if s in spells.rows)} racials off the global cooldown; {len(rows)} spells in all.')
if skipped:
    print(f'{len(skipped)} text edit(s) skipped, the client words no longer fit: {", ".join(map(str, sorted(skipped)))}')
