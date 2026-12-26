#!/usr/bin/env python3
"""Mystic Enchant cards we add (or switch on) for Wildcard: one list, written to the three places that need it.

  - the server: the wcme_mystic_enchant rows the patched world server adds to its enchant list at start-up
    (patches/mystic-enchants-wildcard.patch, LoadExtraCards), and a scroll item for each new card, copied from one of
    the client's own scrolls of the same quality. `python3 custom_cards.py` prints sql/enchants/184-custom-cards.sql.
  - the client: the same cards in its MysticEnchant.dbc and the scrolls in its Item.dbc, or the enchant window and the
    bags can't show them. racials_off_gcd.py --cards adds them to patch-ZZW.MPQ (client_dbcs below).
  - the WildcardEnchants addon: its list of offered enchants (`python3 custom_cards.py --addon` prints the lines for
    addon/WildcardEnchants/EnchantData.lua).

A card's effect is its spell, an aura the player has while the card is in a slot. Most of these spells are
Ascension talents that never had a card; what makes each one work is in its own SQL or C++ (the card's note says
where). Add a card here only once its effect is done: a card offered in rolls that does nothing is worse than none.
"""
import struct
import sys

LIVE = 0x1                 # realm flags: the Wildcard realm offers the cards its live flag is on for
WILDCARD = 1 << (10 - 1)   # class mask: the Wildcard (Hero) class
EPIC, LEGENDARY = 4, 5
QUALITY_NAMES = {EPIC: 'RE_QUALITY_EPIC', LEGENDARY: 'RE_QUALITY_LEGENDARY'}
# A Wildcard card of each quality whose client row and scroll the new ones copy (the client's MysticEnchant.dbc IDs,
# and their scroll items): everything but the id, spell and scroll is the same as theirs.
TEMPLATE_CARD = {EPIC: 91, LEGENDARY: 545}
TEMPLATE_SCROLL = {EPIC: 1175751, LEGENDARY: 1175930}
# Those scrolls' Item.dbc rows (class, subclass, sound, material, display, inventory type, sheath), for the server's
# item_dbc table: the server's own Item.dbc lacks the new scrolls, like the client's before the client patch.
TEMPLATE_ITEM_ROW = {EPIC: (0, 6, -1, 8, 24653, 0, 0), LEGENDARY: (0, 6, -1, 8, 137561, 0, 0)}

# id (the client's MysticEnchant.dbc ID), spell, scroll item, quality, class mask, name, where its effect is.
# New card IDs follow straight on from the client's highest MysticEnchant.dbc ID (1725429): with IDs from 9990001 their
# scrolls never showed in the enchant window's scroll list (issue #466). Scroll items from 9990001 are free in Item.dbc
# (highest 9200851).
CARDS = [
    # An Ascension card that the client has but offers on no realm, and only to Warriors: offered to Wildcard.
    (1235411, 1571194, 403833, EPIC, 0x1 | WILDCARD, 'Echoing Warcry', 'sql/enchants/185-custom-card-effects-1.sql'),
    (1725430, 275043, 9990001, EPIC, WILDCARD, 'Assault and Battery', 'sql/enchants/185-custom-card-effects-1.sql'),
    (1725431, 1576284, 9990002, EPIC, WILDCARD, 'Corrupted Maelstrom Weapon', 'sql/enchants/185-custom-card-effects-1.sql'),
    (1725432, 277850, 9990003, EPIC, WILDCARD, 'Arcanesworn', 'patches/55-talent-fixes.ps1, sql/enchants/186-custom-card-effects-2.sql'),
    (1725433, 275462, 9990004, EPIC, WILDCARD, 'Arcane Divinity', 'patches/55-talent-fixes.ps1, sql/enchants/186-custom-card-effects-2.sql'),
    (1725434, 277880, 9990005, LEGENDARY, WILDCARD, 'Arcane Crusade', 'patches/55-talent-fixes.ps1, sql/enchants/186-custom-card-effects-2.sql'),
    (1725435, 9990069, 9990006, EPIC, WILDCARD, 'Virulent Harvest', 'mystic-enchants-scripts.patch (wcme_virulent_harvest)'),
    (1725436, 9990071, 9990007, EPIC, WILDCARD, 'Feeding Frenzy', 'mystic-enchants-scripts.patch (spell_wcme_feeding_frenzy)'),
    (1725437, 9990073, 9990008, EPIC, WILDCARD, 'Accelerated Decay', 'mystic-enchants-scripts.patch, sql/enchants/238-dk-enchant-code.sql'),
    (1725438, 9990075, 9990009, EPIC, WILDCARD, 'Blighted Earth', 'patches/C2-disease-pull-rework.ps1'),
    (1725439, 9990076, 9990010, EPIC, WILDCARD, 'Polarity Shift', 'patches/D0-arcane-shield-enchants.ps1, sql/enchants/316-arcane-shield-enchants.sql'),
    (1725440, 9990079, 9990011, EPIC, WILDCARD, 'Arcane Reactor', 'patches/D0-arcane-shield-enchants.ps1, sql/enchants/316-arcane-shield-enchants.sql'),
    (1725441, 9990084, 9990012, EPIC, WILDCARD, 'Twilight Maelstrom', 'sql/enchants/324-twilight-maelstrom.sql'),
    (1725442, 9990086, 9990013, LEGENDARY, WILDCARD, 'Phaseblade Vanguard', 'patches/D2-phaseblade-vanguard.ps1, sql/enchants/327-phaseblade-vanguard.sql'),
    (1725443, 9990099, 9990014, EPIC, WILDCARD, 'Second Companion', 'patches/D3-stable-companions.ps1'),
    (1725444, 9990100, 9990015, EPIC, WILDCARD, 'Third Companion', 'patches/D3-stable-companions.ps1'),
    # Cards the client marks as found in the world only (Worldforged), so no scroll could give them (James, 26 Dec 2026).
    (4073, 982567, 132581, EPIC, WILDCARD, "Abjurer's Ward: Arcane", 'sql/enchants/499-hidden-enchants.sql'),
    (4074, 982572, 132582, EPIC, WILDCARD, "Abjurer's Ward: Fire", 'sql/enchants/499-hidden-enchants.sql'),
    (4078, 982605, 132586, EPIC, WILDCARD, "Abjurer's Ward: Frost", 'sql/enchants/499-hidden-enchants.sql'),
    (4152, 983600, 134890, EPIC, WILDCARD, "Ol' Bloodsurge", 'sql/enchants/499-hidden-enchants.sql'),
    (4249, 997217, 134409, EPIC, WILDCARD, 'Consumed By Shadows', 'sql/enchants/499-hidden-enchants.sql'),
]
WEIGHT = 100.0
# Scrolls the client calls "Worldforged Scroll": its ItemAddon.dbc row becomes a normal Mystic Scroll's.
WORLDFORGED_SCROLLS = {132581, 132582, 132586, 134409, 134890}
EXISTING_ITEMS = {403833} | WORLDFORGED_SCROLLS  # scrolls the client and the server already have; no copy is made
# Stock cards whose scroll item the client's Item.dbc types as something else, so the enchant window's scroll list and
# right-click skip it: item -> (card spell, quality, name). Each becomes a consumable item-enhancement scroll (class 0, subclass 6,
# material 8) like every other scroll; sql/enchants/307-soul-of-ascension-scroll.sql does the same on the server.
# 9200838 (Icy Onslaught) is typed as an orange reagent, "Soul of Ascension" (James, 10 Dec 2026).
SCROLL_TYPE_FIXES = {9200838: (299100, EPIC, 'Icy Onslaught')}
# The client takes a scroll's name, quality, scroll flag and enchant tag (@re:<spell>:0@) from its ItemAddon.dbc, not
# from the server: our new scrolls had no row there and 9200838's row is the reagent's, so neither listed (#466, #511).
ITEM_ADDON_FIELDS = 48
ITEM_ADDON_NAME, ITEM_ADDON_DESCRIPTION = 2, 19


def new_scrolls():
    return [(card_id, spell, item, quality, name) for card_id, spell, item, quality, _, name, _ in CARDS
            if item not in EXISTING_ITEMS]


def sql():
    out = ["-- Mystic Enchant cards we add or switch on for Wildcard (client-patch/custom_cards.py writes this file; the",
           "-- client patch carries the same cards and scrolls). Needs the build with LoadExtraCards in",
           "-- patches/mystic-enchants-wildcard.patch; a server without it ignores wcme_mystic_enchant. Safe to run again:",
           "-- 000-reset empties wcme_mystic_enchant and removes the scroll items listed in wcme_owned first.",
           "INSERT INTO `wcme_mystic_enchant` (`id`, `spell`, `item`, `weight`, `quality`, `required_level`, `realms`, "
           "`class_mask`, `comment`) VALUES"]
    out.append(",\n".join(f"({card_id}, {spell}, {item}, {WEIGHT}, {quality}, 0, {LIVE}, {mask}, "
                          f"'{name.replace(chr(39), chr(39) * 2)}: {note}')"
                          for card_id, spell, item, quality, mask, name, note in CARDS) + ";")
    scrolls = new_scrolls()
    if scrolls:
        out.append("-- Each new card's scroll: a copy of a Wildcard scroll of the same quality, renamed. INSERT IGNORE leaves an")
        out.append("-- item that already has the number alone (the card then rolls as that item: check the number is free).")
        out.append("INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES " +
                   ", ".join(f"('item_template', {item}), ('item_dbc', {item})" for _, _, item, _, _ in scrolls) + ";")
        out.append("INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, "
                   "`DisplayInfoID`, `InventoryType`, `SheatheType`) VALUES " +
                   ", ".join(f"({item}, " + ", ".join(map(str, TEMPLATE_ITEM_ROW[quality])) + ")"
                             for _, _, item, quality, _ in scrolls) + ";")
        for _, _, item, quality, name in scrolls:
            safe = name.replace("'", "''")
            out.append("DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;")
            out.append(f"CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = "
                       f"{TEMPLATE_SCROLL[quality]};")
            out.append(f"UPDATE `wcme_card_scroll` SET `entry` = {item}, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), "
                       f"': {safe}');")
            out.append("INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;")
        out.append("DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;")
    return "\n".join(out) + "\n"


def addon_lines():
    return [f"\t{{{spell},{quality},0,{mask}}},  -- {name} (custom_cards.py)"
            for _, spell, _, quality, mask, name, _ in CARDS]


def _table(data):
    _, count, fields, size, strsize = struct.unpack_from('<4s4I', data, 0)
    rows = [list(struct.unpack_from(f'<{fields}I', data, 20 + i * size)) for i in range(count)]
    return rows, fields, data[20 + count * size:20 + count * size + strsize]


def _pack(rows, fields, strings):
    return (struct.pack('<4s4I', b'WDBC', len(rows), fields, fields * 4, len(strings)) +
            b''.join(struct.pack(f'<{fields}I', *row) for row in rows) + strings)


def client_dbcs(mystic_enchant, item):
    """The client's MysticEnchant.dbc and Item.dbc (bytes) with our cards and scrolls in them. The cards only use
    strings the file already has (the quality names, NONE), so its string block is kept as it is."""
    rows, fields, strings = _table(mystic_enchant)
    by_id = {row[0]: row for row in rows}
    by_spell = {row[1]: row for row in rows}

    def offset(text):
        at = strings.find(text.encode() + b'\0')
        while at > 0 and strings[at - 1] != 0:  # must start a string, not end one
            at = strings.find(text.encode() + b'\0', at + 1)
        if at < 0:
            raise SystemExit(f'MysticEnchant.dbc has no string {text}')
        return at

    for card_id, spell, scroll, quality, mask, name, _ in CARDS:
        row = by_spell.get(spell)
        if row is None:
            row = list(by_id[TEMPLATE_CARD[quality]])
            rows.append(row)
            by_spell[spell] = row
        row[0], row[1], row[2], row[6], row[7] = card_id, spell, struct.unpack('<I', struct.pack('<f', WEIGHT))[0], scroll, 0
        row[3] = offset(QUALITY_NAMES[quality])
        row[5] = 0
        for realm in range(5):
            row[8 + realm] = (LIVE >> realm) & 1
        row[13], row[14] = mask & 0xFFFFFFFF, mask >> 32
    mystic = _pack(rows, fields, strings)

    items, item_fields, item_strings = _table(item)
    by_item = {row[0]: row for row in items}
    for _, _, scroll, quality, _ in new_scrolls():
        if scroll not in by_item:
            copy = list(by_item[TEMPLATE_SCROLL[quality]])
            copy[0] = scroll
            items.append(copy)
            by_item[scroll] = copy
    for scroll in SCROLL_TYPE_FIXES:
        row = by_item[scroll]
        row[1], row[2], row[4] = 0, 6, 8
    items.sort(key=lambda r: r[0])
    return mystic, _pack(items, item_fields, item_strings)


def addon_scrolls():
    return ([(item, spell, quality, name) for _, spell, item, quality, name in new_scrolls()] +
            [(item, spell, quality, name) for item, (spell, quality, name) in SCROLL_TYPE_FIXES.items()] +
            [(item, spell, quality, name) for _, spell, item, quality, _, name, _ in CARDS if item in WORLDFORGED_SCROLLS])


def client_item_addon(item_addon):
    """The client's ItemAddon.dbc (bytes) with a scroll row for each new scroll, SCROLL_TYPE_FIXES item and worldforged
    scroll: a copy of a Wildcard scroll of the same quality, with the card's name and enchant tag."""
    _, count, fields, size, strsize = struct.unpack_from('<4s4I', item_addon, 0)
    if fields != ITEM_ADDON_FIELDS or size != fields * 4:
        raise SystemExit(f'ItemAddon.dbc has {fields} fields, expected {ITEM_ADDON_FIELDS}')
    base = 20 + count * size
    records = bytearray(item_addon[20:base])
    strings = bytearray(item_addon[base:base + strsize])
    at_item = {struct.unpack_from('<I', records, i * size + 4)[0]: i for i in range(count)}
    next_id = max(struct.unpack_from('<I', records, i * size)[0] for i in range(count)) + 1

    def string(text):
        strings.extend(text.encode('utf-8') + b'\0')
        return len(strings) - len(text.encode('utf-8')) - 1

    added = bytearray()
    for item, spell, quality, name in addon_scrolls():
        row = list(struct.unpack_from(f'<{fields}I', records, at_item[TEMPLATE_SCROLL[quality]] * size))
        row[1] = item
        row[ITEM_ADDON_NAME] = string(f'Mystic Scroll: {name}')
        row[ITEM_ADDON_DESCRIPTION] = string(f'@re:{spell}:0@')
        if item in at_item:
            row[0] = struct.unpack_from('<I', records, at_item[item] * size)[0]
            struct.pack_into(f'<{fields}I', records, at_item[item] * size, *row)
        else:
            row[0] = next_id
            next_id += 1
            added += struct.pack(f'<{fields}I', *row)
    records += added
    return (struct.pack('<4s4I', b'WDBC', count + len(added) // size, fields, size, len(strings)) + bytes(records) +
            bytes(strings))


if __name__ == '__main__':
    if '--addon' in sys.argv:
        print("\n".join(addon_lines()))
    else:
        print(sql(), end='')
