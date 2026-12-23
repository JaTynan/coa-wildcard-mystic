"""What an ability's wiki page shows beside its tooltip (wiki-details.json): every rank a level 60 character can have,
with the level it is learned at, and the strongest rank's cost, cast time, cooldown, range and school."""
import struct

import sim_data
import wildcard_tooltips as tips

C_POWER, C_COST, C_COST_PCT, C_CHANNEL = 41, 42, 204, 5  # C_CHANNEL: AttributesEx, 0x4 and 0x40 mark a channel
POWERS = {0: "mana", 1: "rage", 2: "focus", 3: "energy", 6: "runic power"}
TENTHS = {1, 6}  # rage and runic power are stored in tenths
SCHOOLS = {1: "Physical", 2: "Holy", 4: "Fire", 8: "Nature", 16: "Frost", 32: "Shadow", 64: "Arcane"}
MELEE_RANGE = 5
UNLIMITED = 50000


def ranges(dbc):
    """Range id -> (shortest, longest) distance to an enemy in yards."""
    table = tips.DBC(dbc / "SpellRange.dbc")
    return {row[0]: tuple(struct.unpack("<f", struct.pack("<I", v))[0] for v in (row[1], row[3])) for row in table.rows()}


def seconds(ms):
    if ms >= 60000 and ms % 60000 == 0:
        return f"{ms // 60000} min"
    return f"{ms / 1000:g} sec"


def facts(spell, casts, reach):
    row, out = spell.row, {}
    power = POWERS.get(row[C_POWER])
    if power and row[C_COST_PCT]:
        out["cost"] = f"{row[C_COST_PCT]}% of base {power}"
    elif power and row[C_COST]:
        out["cost"] = f"{row[C_COST] // 10 if row[C_POWER] in TENTHS else row[C_COST]} {power}"
    if row[C_CHANNEL] & 0x44:
        out["cast"] = "Channelled"
    else:
        cast = max(casts.get(row[sim_data.C_CAST], 0), 0)
        out["cast"] = seconds(cast) if cast else "Instant"
    cooldown = max(row[sim_data.C_RECOVERY], row[sim_data.C_CATEGORY_RECOVERY])
    if cooldown:
        out["cooldown"] = seconds(cooldown)
    shortest, longest = reach.get(row[tips.C_RANGE], (0, 0))
    if 0 < longest < UNLIMITED:
        out["range"] = "Melee" if longest <= MELEE_RANGE else f"{shortest:g} to {longest:g} yards" if shortest else f"{longest:g} yards"
    schools = [name for bit, name in SCHOOLS.items() if row[sim_data.C_SCHOOL] & bit]
    if schools and len(schools) < len(SCHOOLS):
        out["school"] = " and ".join(schools)
    return out


def details(dbc, spells, renderer, entries, pool_ranks):
    """{entry id: {"facts": {...}, "ranks": [[level, lines], ...]}} for every ability; ranks only when it has several.
    entries: wildcard-tooltips.json's; pool_ranks: entry id -> its spell ids (wildcard_planner's pool)."""
    chains, casts, reach = sim_data.rank_chains(dbc), sim_data.cast_times(dbc), ranges(dbc)
    out = {}
    for entry in entries:
        ids = pool_ranks.get(entry["id"], [])
        if entry["talent"] or not ids:
            continue
        ranks = [s for s in map(spells.get, chains.get(ids[0], ids)) if s and s.row[tips.C_SPELL_LEVEL] <= tips.LEVEL]
        top = sim_data.rank_at_level(spells, chains.get(ids[0], ids))
        if not top:
            continue
        passive = top.row[tips.C_ATTR] & 0x40
        item = {"facts": {} if passive else facts(top, casts, reach)}
        if len(ranks) > 1:
            item["ranks"] = [[s.row[tips.C_SPELL_LEVEL], renderer.tooltip(s)["lines"]] for s in ranks]
        out[str(entry["id"])] = item
    return out
