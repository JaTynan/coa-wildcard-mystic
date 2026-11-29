#!/usr/bin/env python3
"""Builds patch-ZZW.MPQ: the client's Wildcard spell list plus the Mystic Enchant spells it lacks.

Usage: python3 build_client_patch.py <wildcard Spell.dbc> <area-52 Spell.dbc> <tracker.csv> [output.MPQ]

The Wildcard list comes from Data/patch-T.MPQ, the Area 52 list from Data/area-52/patch-D.MPQ (both inside the
client; extract DBFilesClient\\Spell.dbc from each). Every enchant in the tracker that the Wildcard list lacks
is copied from the Area 52 list, without its class family and class flags: the
character-creation screen crashed with them (it gathers spells by class), and the client only needs the
spells' names, icons and tooltips; their effects run on the server. The result is the client's own data and is not published: copy it into the
client's Data folder by hand.
"""
import csv
import sys

import os
# The server's Python does not put a script's own folder on its search path (the first automatic rebuild, 29 Nov,
# failed with "No module named 'dbc'"), so add it, as rebuild_client_patch.py does.
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dbc import Dbc, write_dbc
from mpqwrite import write_mpq
import custom_spells
from racials import cooldowns, off_gcd

wildcard, area52 = Dbc(sys.argv[1]), Dbc(sys.argv[2])
enchants = {int(row['spell']) for row in csv.DictReader(open(sys.argv[3]))}
added = sorted(spell for spell in enchants if spell not in wildcard.rows and spell in area52.rows)
source = {spell: wildcard for spell in wildcard.rows}
source.update({spell: area52 for spell in added})
added_set = set(added)


def client_row(spell):
    row = list(source[spell].rows[spell])
    if spell in added_set:
        row[208] = row[209] = row[210] = row[211] = 0
    return custom_spells.with_icon(cooldowns(off_gcd(tuple(row))))  # racials off the global cooldown and race-kit cooldowns (racials.py), our icons


rows = [client_row(spell) for spell in sorted(source) if spell not in custom_spells.SPELLS]
rows += [custom_spells.row(spell, wildcard.fields) for spell in sorted(custom_spells.SPELLS)]  # our buff icons
write_dbc('Spell.dbc', rows, wildcard.fields, lambda rec, col: custom_spells.string_of(rec[0], col)
          if rec[0] in custom_spells.SPELLS else source[rec[0]].string(source[rec[0]].rows[rec[0]][col]))
write_mpq(sys.argv[4] if len(sys.argv) > 4 else 'patch-ZZW.MPQ', [('DBFilesClient\\Spell.dbc', open('Spell.dbc', 'rb').read())])
print(f'Added {len(added)} enchant spells; {len(rows)} spells in all.')
