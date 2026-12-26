"""What the website's combat sim (sim.html) needs from Spell.dbc: each Wildcard ability's, talent's and Mystic
Enchant's numbers at level 60, in a compact form the page turns into rotation rows and modifiers.

The page cannot read the world database, so these are DBC values only. Server-side changes (spell_bonus_data, our
sql/enchants rows, C++ scripts) are not seen; the page says so and lets every number be edited. The spell power
coefficient is the effect's bonus multiplier (Spell.dbc 229-231), which this core's Unit::SpellDamageBonusDone uses
as the coefficient when spell_bonus_data has no row.

Standard library only: it runs on the game server's own Python.
"""
import struct

import wildcard_tooltips as tips

LEVEL = tips.LEVEL
C_ATTR_EX = 5
C_CAST, C_RECOVERY, C_CATEGORY_RECOVERY, C_GCD = 28, 29, 30, 206
C_TARGET_A, C_TARGET_B, C_CLASS_MASK = 86, 89, 122
C_FAMILY, C_FAMILY_FLAGS, C_DMG_CLASS, C_SCHOOL, C_BONUS = 208, 209, 213, 225, 229
PASSIVE, CHANNELED, NEXT_SWING = 0x40, 0x44, 0x404

ENEMY_AREA = {7, 8, 15, 16, 24, 54, 104}
ALLY_AREA = {20, 30, 31, 33, 34, 37, 56, 59, 61}
ENEMY_TARGET = 6
DIRECT = {2: "dmg", 10: "heal"}
WEAPON = {58: "wpn", 121: "wpnNorm", 17: "wpn"}
PERIODIC = {3: "dot", 8: "hot", 53: "dot"}
TRIGGER_EFFECTS = {64, 142}
PROC_AURAS = {42, 4}
STAT_AURAS = {13, 22, 29, 47, 49, 51, 52, 54, 55, 57, 65, 69, 71, 79, 87, 99, 101, 137, 138, 142, 150, 158, 163, 166,
              189, 192, 216, 240, 280, 290}
MODIFIER_AURAS = {107: "flat", 108: "pct"}
SHAPESHIFT = 36
# SpellShapeshiftForm.dbc's passive spells per form, which the core casts while the form is on.
FORM_PASSIVES = {1: [3025], 2: [34123], 5: [1178, 21178], 8: [9635, 21178], 11: [61261], 17: [21156], 18: [7376],
                 19: [7381], 28: [49868], 31: [24905]}
# Dummy effects our server scripts turn into a cast (AscensionFreepick.cpp spell_ascension_ghostly_strike).
SCRIPTED_TRIGGERS = {14278: 965819}
# Ghostly Strike's buff: effect 1 dodge with a one-hand weapon, effect 2 parry with a two-hander, same amount.
HAND_CHOICE = {965819: (1, 2)}

# gtCombatRatings.dbc rows (CombatRating enum) and the stat tables the core reads for a level 60 Hero (class 10).
RATINGS = {"defense": 1, "dodge": 2, "parry": 3, "block": 4, "hit": 5, "spellHit": 7, "crit": 8, "spellCrit": 10,
           "haste": 17, "spellHaste": 19, "expertise": 23, "armorPen": 24}
HERO_CLASS = 10


def cast_times(dbc):
    table = tips.DBC(dbc / "SpellCastTimes.dbc")
    return {row[0]: struct.unpack("<i", struct.pack("<I", row[1]))[0] for row in table.rows()}


def level60(dbc):
    """Rating per 1% (per point for expertise) and the Hero's crit tables at level 60, as the core uses them."""
    def floats(name):
        table = tips.DBC(dbc / name)
        return [struct.unpack_from("<f", table.data, 20 + i * table.size)[0] for i in range(table.count)]
    out = {}
    try:
        ratings = floats("gtCombatRatings.dbc")
        out["ratings"] = {name: round(ratings[index * 100 + LEVEL - 1], 3) for name, index in RATINGS.items()}
        at = (HERO_CLASS - 1) * 100 + LEVEL - 1
        melee, spell = floats("gtChanceToMeleeCrit.dbc")[at], floats("gtChanceToSpellCrit.dbc")[at]
        out["agilityPerCrit"] = round(0.01 / melee, 2) if melee else 0
        out["intellectPerSpellCrit"] = round(0.01 / spell, 2) if spell else 0
        out["baseCrit"] = round(floats("gtChanceToMeleeCritBase.dbc")[HERO_CLASS - 1], 4)
        out["baseSpellCrit"] = round(floats("gtChanceToSpellCritBase.dbc")[HERO_CLASS - 1], 4)
    except (OSError, IndexError, ValueError):
        pass
    return out


# What these effects gain from level 1 to 60, for the simulator: their texts spell the growth out, so the patched client
# rows carry none (SPELLED_OUT_GROWTH in client-patch/racials.py). Effect: {spell: amount}.
SPELLED_OUT = {
    0: {64801: 60, 81401: 30, 81413: 131, 92583: 360, 270355: 81, 270356: 30, 270767: 210, 270768: 60, 272661: 12,
        272887: 180, 272888: 168, 272993: 720, 273023: 71, 273025: 147, 273057: 72, 273089: 90, 273091: 180, 273123:
        127, 274204: 108, 274478: 50, 275705: 11, 275740: 60, 275761: 45, 276013: 240, 276218: 420, 276258: 186,
        276473: 240, 276920: 43, 276921: 73, 277181: 150, 278113: 510, 281370: 100, 281633: 12, 281676: 24, 281696:
        120, 281951: 87, 282013: 264, 282883: 120, 282984: 60, 282987: 120, 283283: 42, 283450: 177, 283472: 120,
        283510: 24, 283536: 18, 283572: 18, 283890: 360, 284143: 166, 284295: 180, 284297: 93, 284505: 270, 284553:
        168, 284644: 48, 284689: 75, 284938: 60, 284952: 173, 284980: 156, 285079: 240, 285149: 180, 285276: 240,
        285309: 87, 285730: 30, 285900: 30, 285932: 600, 286387: 420, 286389: 120, 902163: 960, 954258: 180, 954637:
        240, 978855: 214, 979084: 118, 979087: 258, 984433: 540, 984624: 198, 986010: 420, 986043: 90, 997060: 180,
        997290: 120, 997487: 24},
    1: {273123: 68, 273347: 2, 276218: 90, 281669: 30, 282013: 80, 282273: 180, 284689: 37, 284803: 60, 285071: 126,
        984447: 24, 986010: 90, 997290: 300},
    2: {284803: 60},
}


def value(spell, index):
    low, high = tips.effect_min(spell, index), tips.effect_max(spell, index)
    return round((low + high) / 2 + tips.level_bonus(spell, index) +
                 SPELLED_OUT.get(index, {}).get(spell.id, 0), 2)


def is_area(spell, index, area):
    return spell.row[C_TARGET_A + index] in area or spell.row[C_TARGET_B + index] in area


def channeled(spell):
    return bool(spell.row[C_ATTR_EX] & CHANNELED)


def bonus(spell, index):
    return round(struct.unpack("<f", struct.pack("<I", spell.row[C_BONUS + index]))[0], 4)


def mechanics(spell, casts):
    """The compact sim record for one spell: n name, s school mask, d damage class (0 none, 1 magic, 2 melee,
    3 ranged), c cast ms, cd cooldown ms, g global cooldown ms, du duration ms, t max targets, p passive, ch channeled,
    sw on the next swing (replaces an auto attack),
    f family and family flags, e effects."""
    cast = 0 if channeled(spell) else max(casts.get(spell.row[C_CAST], 0), 0)
    record = {"n": spell.name, "s": spell.row[C_SCHOOL], "d": spell.row[C_DMG_CLASS], "c": cast,
              "cd": max(spell.row[C_RECOVERY], spell.row[C_CATEGORY_RECOVERY]), "g": spell.row[C_GCD],
              "du": max(tips.duration_ms(spell), 0), "f": [spell.row[C_FAMILY]] +
              [spell.row[C_FAMILY_FLAGS + k] for k in range(3)], "e": []}
    if spell.row[tips.C_MAX_TARGETS]:
        record["t"] = spell.row[tips.C_MAX_TARGETS]
    if spell.row[tips.C_ATTR] & PASSIVE:
        record["p"] = 1
    if channeled(spell):
        record["ch"] = 1
    if spell.row[tips.C_ATTR] & NEXT_SWING:
        record["sw"] = 1
    for i in range(3):
        effect, aura = spell.row[tips.C_EFFECT + i], spell.row[tips.C_AURA + i]
        if not effect:
            continue
        item = None
        if effect in DIRECT:
            item = {"k": DIRECT[effect], "v": value(spell, i), "co": bonus(spell, i)}
        elif effect in WEAPON:
            item = {"k": WEAPON[effect], "v": value(spell, i)}
        elif effect == 31:
            item = {"k": "wpct", "v": value(spell, i)}
        elif effect in TRIGGER_EFFECTS:
            item = {"k": "trig", "s": spell.row[tips.C_TRIGGER + i]}
        elif effect in (6, 35, 65, 119, 128, 143):
            if aura in PERIODIC:
                item = {"k": PERIODIC[aura], "v": value(spell, i), "a": spell.row[tips.C_AMPLITUDE + i],
                        "co": bonus(spell, i)}
            elif aura in MODIFIER_AURAS:
                item = {"k": "mod", "m": MODIFIER_AURAS[aura], "op": spell.col(tips.C_MISC + i), "v": value(spell, i),
                        "mask": [spell.row[C_CLASS_MASK + 3 * i + k] for k in range(3)]}
            elif aura in STAT_AURAS:
                item = {"k": "aura", "a": aura, "v": value(spell, i), "m": spell.col(tips.C_MISC + i)}
            elif aura in PROC_AURAS and spell.row[tips.C_TRIGGER + i]:
                item = {"k": "proc", "s": spell.row[tips.C_TRIGGER + i]}
            elif aura == 23 and spell.row[tips.C_TRIGGER + i]:
                item = {"k": "tick", "s": spell.row[tips.C_TRIGGER + i], "a": spell.row[tips.C_AMPLITUDE + i]}
        if item is None and effect == 3 and spell.id in SCRIPTED_TRIGGERS:
            item = {"k": "trig", "s": SCRIPTED_TRIGGERS[spell.id]}
        if item is None and aura == SHAPESHIFT and effect in (6, 35):
            record["fm"] = spell.col(tips.C_MISC + i)
            record["fp"] = FORM_PASSIVES.get(record["fm"], [])
        if item is None:
            item = {"k": "other", "x": effect, "a": aura}
        if is_area(spell, i, ENEMY_AREA):
            item["aoe"] = 1
        if item["k"] == "aura" and is_area(spell, i, ENEMY_AREA | {ENEMY_TARGET}):
            item["foe"] = 1
        if is_area(spell, i, ALLY_AREA):
            item["group"] = 1
        chain = spell.row[tips.C_CHAIN + i]
        if chain > 1:
            item["chain"] = chain
        record["e"].append(item)
    if spell.id in HAND_CHOICE:
        one, two = HAND_CHOICE[spell.id]
        amount = value(spell, one)
        record["e"][one] = {"k": "aura", "a": 49, "v": amount, "m": 0, "hand": 1}
        record["e"][two] = {"k": "aura", "a": 47, "v": amount, "m": 0, "hand": 2}
    return record


def rank_chains(dbc):
    """First rank spell id -> every rank's spell id in rank order (SpellRank.dbc: id, first spell, spell, rank)."""
    chains = {}
    path = dbc / "SpellRank.dbc"
    if path.is_file():
        for _, first, spell_id, rank in sorted(tips.DBC(path).rows(), key=lambda row: (row[1], row[3])):
            chains.setdefault(first, []).append(spell_id)
    return chains


def rank_at_level(spells, ids):
    """The highest rank a level 60 character has: the last rank whose spell level is at most 60."""
    ranks = [spell for spell in (spells.get(spell_id) for spell_id in ids) if spell]
    reachable = [spell for spell in ranks if spell.row[tips.C_SPELL_LEVEL] <= LEVEL]
    return (reachable or ranks or [None])[-1 if reachable else 0]


def sim_data(dbc, spells, wildcard_entries, pool_ranks, enchant_ids):
    """sim-data.json's content. pool_ranks: entry id -> its rank spell ids (wildcard_planner's pool order)."""
    casts = cast_times(dbc)
    chains = rank_chains(dbc)
    records, entries = {}, {}

    def add(spell, depth=0):
        if not spell or str(spell.id) in records:
            return
        record = mechanics(spell, casts)
        records[str(spell.id)] = record
        if depth < 2:
            for item in record["e"]:
                if item["k"] in ("trig", "proc", "tick") and item["s"]:
                    add(spells.get(item["s"]), depth + 1)
            for passive in record.get("fp", []):
                add(spells.get(passive), depth + 1)

    for entry in wildcard_entries:
        ids = pool_ranks.get(entry["id"], [])
        if entry["talent"]:
            chosen = [spells.get(i) for i in ids]
            entries[entry["id"]] = [s.id for s in chosen if s]
            for spell in chosen:
                add(spell)
        else:
            spell = rank_at_level(spells, chains.get(ids[0], ids) if ids else ids)
            if spell:
                entries[entry["id"]] = [spell.id]
                add(spell)
    for spell_id in enchant_ids:
        add(spells.get(int(spell_id)))
    return {"level60": level60(dbc), "entries": entries, "spells": records}
