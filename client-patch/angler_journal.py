#!/usr/bin/env python3
"""The fish journal and its titles (fishing spec piece 3, James approved 24 Dec 2026).

  - python3 angler_journal.py sql     prints sql/enchants/486-angler-titles.sql: which title each zone and continent
    grants (wcme_angler_title, read by patches/E6-angler-journal.ps1) and the title rows the server names them by.
  - python3 angler_journal.py lua     prints addon/WildcardAngler/Data.lua: the journal's zones and trophies.
  - racials_off_gcd.py writes the titles into the client's CharTitles.dbc (client_char_titles).

The client knows 192 title bits and its CharTitles.dbc uses 190 of them. The new titles take the one free bit (a new
row), the 16 rows named "ReuseN", and the 22 Northrend and Outland raid titles that no one can earn on a server without
those continents (James chose the reuse, 24 Dec).
"""
import sys

import trophy_fish
from trophy_fish import CONDITION_NAMES, CONDITIONAL, MASTER, ZONES

EASTERN_KINGDOMS, KALIMDOR, BOTH = 0, 1, 2   # wcme_angler_title zone values for the continent titles
EK_ZONES = 19                                 # ZONES lists the 19 Eastern Kingdoms zones first, then Kalimdor's 18
SALTY = 83                                    # the stock title "Salty %s"
NEW_TITLE, NEW_BIT = 236, 191                 # the free bit, in a new row
REUSE = [182, 183, 184, 185, 186, 187, 188, 189, 190, 226, 227, 231, 232, 233, 234, 235]
RAID = [120, 121, 128, 129, 131, 139, 140, 158, 159, 160, 161, 163, 164, 165, 166, 170, 171, 172, 173, 174, 175, 176]
TITLE_IDS = [NEW_TITLE] + REUSE + RAID
CHAR_TITLES_FIELDS = 37
NAME_MASK = 0xFF01FE
LEGENDS = [(34484, 'Old Ironjaw', 'Ironforge'), (34486, 'Old Crafty', 'Orgrimmar')]

SHORT = {'Dun Morogh': 'Dun Morogh', 'Elwynn Forest': 'Elwynn', 'Tirisfal Glades': 'Tirisfal',
         'Loch Modan': 'Loch Modan', 'Westfall': 'Westfall', 'Silverpine Forest': 'Silverpine',
         'Redridge Mountains': 'Redridge', 'Duskwood': 'Duskwood', 'Wetlands': 'the Wetlands',
         'Hillsbrad Foothills': 'Hillsbrad', 'Alterac Mountains': 'Alterac', 'Arathi Highlands': 'Arathi',
         'Stranglethorn Vale': 'Stranglethorn', 'Swamp of Sorrows': 'the Swamp of Sorrows',
         'The Hinterlands': 'the Hinterlands', 'Western Plaguelands': 'the Western Plaguelands',
         'Deadwind Pass': 'Deadwind', 'Burning Steppes': 'the Burning Steppes',
         'Eastern Plaguelands': 'the Eastern Plaguelands', 'Durotar': 'Durotar', 'Mulgore': 'Mulgore',
         'Teldrassil': 'Teldrassil', 'The Barrens': 'the Barrens', 'Darkshore': 'Darkshore', 'Ashenvale': 'Ashenvale',
         'Stonetalon Mountains': 'Stonetalon', 'Dustwallow Marsh': 'Dustwallow', 'Thousand Needles': 'the Needles',
         'Desolace': 'Desolace', 'Azshara': 'Azshara', 'Feralas': 'Feralas', 'Felwood': 'Felwood',
         'Tanaris': 'Tanaris', "Un'Goro Crater": "Un'Goro", 'Moonglade': 'Moonglade', 'Winterspring': 'Winterspring',
         'Silithus': 'Silithus'}


def continent(index):
    return EASTERN_KINGDOMS if index < EK_ZONES else KALIMDOR


def titles():
    """(title id, wcme_angler_title zone, title text) for the 37 zone titles and the 2 continent titles."""
    out = [(TITLE_IDS[i], zone, f'%s, Angler of {SHORT[name]}') for i, (zone, name, *_) in enumerate(ZONES)]
    out.append((TITLE_IDS[len(ZONES)], EASTERN_KINGDOMS, '%s, Master Angler of the Eastern Kingdoms'))
    out.append((TITLE_IDS[len(ZONES) + 1], KALIMDOR, '%s, Master Angler of Kalimdor'))
    return out


def _quote(text):
    return "'" + text.replace('\\', '\\\\').replace("'", "''") + "'"


def sql():
    rows = titles()
    out = ["-- The fish journal's titles (fishing spec piece 3). client-patch/angler_journal.py writes this",
           '-- file; the client patch carries the same names. wcme_angler_title says which title a zone grants once',
           '-- its 3 trophies are caught, and which a continent grants once all its zones are (zone 0 Eastern',
           '-- Kingdoms, 1 Kalimdor, 2 both: the stock Salty), read by the build with patches/E6-angler-journal.ps1.',
           "-- The titles reuse the client's 16 ReuseN rows and 22 Northrend and Outland raid titles, which keep",
           "-- their bits in the server's own CharTitles.dbc; the one new row (the free bit 191) is in",
           '-- chartitles_dbc. Safe to run again: 000-reset empties wcme_angler_title and removes that row first.',
           'INSERT INTO `wcme_angler_title` (`zone`, `continent`, `title`, `name`) VALUES',
           ',\n'.join([f'({zone}, 0, {title}, {_quote(text)})' for title, zone, text in rows[:len(ZONES)]] +
                      [f'({zone}, 1, {title}, {_quote(text)})' for title, zone, text in rows[len(ZONES):]] +
                      [f"({BOTH}, 1, {SALTY}, 'Salty %s')"]) + ';',
           "-- Stock achievements still name the reused raid titles; a login would grant an angler title from one.",
           *[f'UPDATE `achievement_reward` SET `{column}` = 0 WHERE `{column}` IN\n    ({", ".join(map(str, RAID))});'
             for column in ('TitleA', 'TitleH')],
           'DELETE FROM `achievement_reward` WHERE `TitleA` = 0 AND `TitleH` = 0 AND `ItemID` = 0 AND `Sender` = 0'
           ' AND `MailTemplateID` = 0;',
           f"INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('chartitles_dbc', {NEW_TITLE});",
           f'DELETE FROM `chartitles_dbc` WHERE `ID` = {NEW_TITLE};',
           'INSERT INTO `chartitles_dbc` VALUES ('
           + ', '.join(_server_row(NEW_TITLE, {title: text for title, _, text in rows})) + ');']
    return '\n'.join(out) + '\n'


def _server_row(title, texts):
    name = ', '.join([_quote(texts[title])] + ['NULL'] * 15)
    return [str(title), '0', name, str(NAME_MASK), name, str(NAME_MASK), str(NEW_BIT)]


def client_char_titles(char_titles):
    """The client's CharTitles.dbc (bytes) with the reused rows renamed and the new row on the free bit."""
    rows, strings = trophy_fish._read(char_titles, CHAR_TITLES_FIELDS)
    by_id = {row[0]: row for row in rows}
    missing = [title for title in REUSE + RAID if title not in by_id]
    if missing:
        raise SystemExit('CharTitles.dbc lacks the titles to reuse: ' + ', '.join(map(str, missing)))
    if NEW_TITLE not in by_id:
        if any(row[36] == NEW_BIT for row in rows):
            raise SystemExit(f'CharTitles.dbc already uses title bit {NEW_BIT}')
        row = [0] * CHAR_TITLES_FIELDS
        row[0], row[18], row[35], row[36] = NEW_TITLE, NAME_MASK, NAME_MASK, NEW_BIT
        rows.append(row)
        by_id[NEW_TITLE] = row
    for title, _, text in titles():
        at = trophy_fish._add(strings, text)
        by_id[title][2] = by_id[title][19] = at
    return trophy_fish._write(rows, CHAR_TITLES_FIELDS, strings)


def _lua(text):
    return '"' + text.replace('\\', '\\\\').replace('"', '\\"') + '"'


def lua():
    """addon/WildcardAngler/Data.lua: every zone's trophies, in journal order."""
    by_zone = {}
    for item, _, zone, kind, condition, gate, name, _ in trophy_fish.trophies():
        by_zone.setdefault(zone, []).append((item, kind, condition, gate, name))
    out = ['-- Generated by client-patch/angler_journal.py from trophy_fish.py: do not edit by hand.',
           'WildcardAnglerData = {', '\tcontinents = { "Eastern Kingdoms", "Kalimdor" },', '\tzones = {']
    for index, (zone, name, *_) in enumerate(ZONES):
        fish = ', '.join(f'{{ item = {item}, kind = {kind}, name = {_lua(fish_name)}'
                         + (f', when = {_lua(CONDITION_NAMES[condition])}' if kind == CONDITIONAL else '')
                         + (f', gate = {gate}' if kind == MASTER else '') + ' }'
                         for item, kind, condition, gate, fish_name in by_zone[zone])
        title = titles()[index][2].replace('%s, ', '')
        out.append(f'\t\t{{ id = {zone}, name = {_lua(name)}, continent = {continent(index) + 1}, '
                   f'title = {_lua(title)}, fish = {{ {fish} }} }},')
    out += ['\t},', '\tlegends = {']
    out += [f'\t\t{{ item = {item}, name = {_lua(name)}, where = {_lua(city)} }},' for item, name, city in LEGENDS]
    out += ['\t},', '}']
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    print({'sql': sql, 'lua': lua}[sys.argv[1]](), end='')
