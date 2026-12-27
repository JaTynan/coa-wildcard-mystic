"""Writes one short test per Wildcard ability, talent and Mystic Enchant for the core's gameplay test runner.

The pieces come from the server's own DBC files, so a new piece is tested without anyone adding it here. Each test
only takes readings (the runner's "snapshot" steps); nothing in it can fail a night by itself. ability_report.py
compares the readings with earlier nights. See tests/gameplay/README.md, "Nightly ability checks".

  python ability_plan.py --dbc <folder> --state <folder> --out <folder> [--minutes N --repo <repository> --build <tag>
                         --night "2026-12-28 03:31" | --again]

With --repo only the pieces that need a test tonight are written (ability_scope.py); without it, all of them.

The state folder is ability_report.py's: which pieces were tested when, which readings a piece can't give (skip.json)
and which pieces need a second look tonight (doubts.json).
"""
import argparse
import json
import re
import struct
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "launcher" / "tooltips"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import ability_scope  # noqa: E402
import build_spell_data  # noqa: E402
import sim_data  # noqa: E402
import wildcard_planner as planner  # noqa: E402
import wildcard_tooltips as tips  # noqa: E402

LEVEL = 60
HERO_BIT = 512  # MysticEnchant.dbc field 13: classes that can get the enchant
C_STANCES, C_TARGET_STATE = 12, 21
C_ITEM_CLASS, C_ITEM_MASK, C_TARGET_A, C_TARGET_B = 68, 69, 86, 89
C_DIE, C_FAMILY, C_FAMILY_FLAGS, C_CLASS_MASK = 74, 208, 209, 122
ENEMY = {6, 7, 8, 15, 16, 24, 25, 28, 53, 54, 63, 77, 87, 104}
CHANCE = r"chance to (grant|cause|trigger|make|give|gain|unleash|deal|increase|reset|summon|empower)"
CASTS, FINISHER = 2, 0x500000
SETTLE = 2500  # the server works out spell power that comes from other stats every so often, not at once
STEALTH_FORM, ONLY_STEALTHED = 1 << 29, 0x20000
LOW_HEALTH_STATES = (2, 13)  # "enemy below 20%" and "below 35%"
PROFICIENCY = [196, 197, 198, 199, 200, 201, 202, 227, 1180, 15590, 264, 266, 5011, 2567, 674, 3018, 2764, 75,
               107, 3127, 9116, 750, 8737, 9077, 9078]
FORM_SPELL = {1: 768, 5: 5487, 8: 5487, 11: 48263, 17: 2457, 18: 71, 19: 2458, 28: 15473, 31: 24858, 20: 701463}
# Weapon sets: slot -> item. The items are the ones the combat sim's level 60 builds wear.
WEAPONS = {"two-hander": {15: 19357}, "dual wield": {15: 21650, 16: 19352}, "daggers": {15: 21522, 16: 19346},
           "shield": {15: 21520, 16: 21485}, "staff": {15: 21452}, "gun": {15: 21635, 17: 19368},
           "thrown": {15: 21650, 16: 19352, 17: 28972}}
WEAPON_MASK = {"two-hander": 0x122, "dual wield": 0x2091, "daggers": 0x8000, "staff": 0x400, "gun": 0x8,
               "thrown": 0x10000}
# Always-on auras of +400 attack power, +100 spell damage and +300 healing, so that a lost share of any of them shows.
# Flasks don't do: some push each other out, and one only counts once the hero learns something.
POWER_AURAS = [43925, 35674, 966472]
FLOAT_COLUMNS = (r"Speed$|EffectRealPointsPerLevel|EffectMultipleValue|EffectPointsPerCombo|EffectChainAmplitude|"
                 r"EffectBonusMultiplier")
TEXTS = {tips.C_NAME, tips.C_RANK, tips.C_DESC, tips.C_TOOLTIP}
HERO_METRICS = [("max_health", {}), ("max_power", {"power": 0}), ("armor", {}), ("attack_power", {}),
                ("ranged_attack_power", {}), ("melee_crit_chance", {}), ("dodge_chance", {}), ("parry_chance", {}),
                ("block_chance", {}), ("block_value", {}), ("cast_speed_multiplier", {}), ("attack_time_ms", {}),
                ("run_speed_rate", {}), ("expertise", {}), ("threat_multiplier", {}),
                ("applied_aura_count", {})] + \
    [("stat", {"stat": i}) for i in range(5)] + [("spell_power", {"school": i}) for i in range(1, 7)] + \
    [("spell_crit_chance", {"school": i}) for i in (1, 2, 5)]


class DatabaseSpell(tips.Spell):
    """A spell from the world database's spell_dbc table, whose texts are in the row itself."""
    __slots__ = ("texts",)
    name = property(lambda self: self.texts[tips.C_NAME])
    rank = property(lambda self: self.texts[tips.C_RANK])
    description = property(lambda self: self.texts[tips.C_DESC])
    aura_text = property(lambda self: self.texts[tips.C_TOOLTIP])


class ServerSpells(tips.Spells):
    """Spells as the server sees them: Spell.dbc with the world database's spell_dbc rows on top. About 1,200 of our
    enchants exist only in that table."""

    def __init__(self, dbc, table):
        super().__init__(dbc, None, None)
        self.rows = {}
        if not table:
            return
        lines = table.split("\n")
        floats = {i for i, name in enumerate(lines[0].split("\t")) if re.match(FLOAT_COLUMNS, name)}
        for line in lines[1:]:
            if line:
                self.rows[int(line.split("\t", 1)[0])] = line
        self.floats = floats

    def get(self, spell_id):
        if spell_id in self.rows and spell_id not in self._cache:
            row, texts = [], {}
            for i, value in enumerate(self.rows[spell_id].split("\t")):
                if i in TEXTS:
                    texts[i] = "" if value == "NULL" else value
                    row.append(0)
                elif i in self.floats:
                    row.append(struct.unpack("<I", struct.pack("<f", float(value)))[0])
                else:
                    row.append(int(value) & 0xFFFFFFFF if re.fullmatch(r"-?\d+", value) else 0)
            spell = DatabaseSpell(spell_id, tuple(row), self)
            spell.texts = texts
            self._cache[spell_id] = spell
        return super().get(spell_id)


def spell_table(mysql, login, world):
    """The spell_dbc table as text. The login file is only handed to mysql, never read here."""
    return subprocess.run([str(mysql), f"--defaults-file={login}", "--batch", "--default-character-set=utf8mb4",
                           "-e", "SELECT * FROM spell_dbc", world], check=True, stdout=subprocess.PIPE,
                          timeout=120).stdout.decode("utf-8", "replace").replace("\r\n", "\n")


def enchants(dbc, spells, taken):
    """Every Mystic Enchant a Hero can get: {spell id: name}."""
    found = {}
    for row in tips.DBC(dbc / "MysticEnchant.dbc").rows():
        spell = spells.get(row[1])
        if row[13] & HERO_BIT and row[1] not in taken and spell and spell.name:
            found[row[1]] = spell.name
    return found


class Pieces:
    def __init__(self, dbc, table=""):
        self.spells = ServerSpells(dbc, table)
        self.casts = sim_data.cast_times(dbc)
        chains = sim_data.rank_chains(dbc)
        self.list, self.abilities, talents = [], [], set()
        self.ranks = {}  # the spell that is tested -> every rank of it: our files often name another rank
        for entry in planner.pool(dbc):
            if entry["talent"]:
                spell = entry["spells"][-1]
                talents.add(spell)
                self.ranks[spell] = entry["spells"]
                self.list.append({"key": f"T{spell}", "kind": "talent", "name": entry["name"], "spell": spell})
                continue
            ranks = chains.get(entry["spells"][0], entry["spells"])
            ranks = ranks if len(ranks) >= len(entry["spells"]) else entry["spells"]
            best = sim_data.rank_at_level(self.spells, ranks)
            if best:
                self.ranks[best.id] = sorted({*ranks, *entry["spells"]})
                self.list.append({"key": f"A{best.id}", "kind": "ability", "name": entry["name"], "spell": best.id})
                self.abilities.append((entry["name"], best))
        for spell, name in enchants(dbc, self.spells, talents).items():
            self.list.append({"key": f"E{spell}", "kind": "enchant", "name": name, "spell": spell})
        seen, unique = set(), []
        for piece in self.list:
            if piece["key"] not in seen and self.spells.get(piece["spell"]):
                seen.add(piece["key"])
                unique.append(piece)
        self.list = unique
        self.family = defaultdict(list)
        self.by_name = {}
        for name, spell in self.abilities:
            self.by_name.setdefault(name, spell)
            if spell.row[C_FAMILY]:
                self.family[spell.row[C_FAMILY]].append(spell)
        names = sorted((n for n in self.by_name if len(n) > 3), key=len, reverse=True)
        self.name_text = re.compile(r"(?<![\w'])(" + "|".join(map(re.escape, names)) + r")(?![\w])")

    def linked(self, spell, limit=3):
        """The abilities a talent or enchant works on: named in its text, then matched by its class masks."""
        found = {}
        for name in self.name_text.findall((spell.description or "").replace(spell.name, "")):
            found.setdefault(self.by_name[name].id, self.by_name[name])
        for i in range(3):
            mask = spell.row[C_CLASS_MASK + 3 * i:C_CLASS_MASK + 3 * i + 3]
            if spell.row[tips.C_EFFECT + i] and any(mask):
                for ability in self.family[spell.row[C_FAMILY]]:
                    if any(a & b for a, b in zip(mask, ability.row[C_FAMILY_FLAGS:C_FAMILY_FLAGS + 3])):
                        found.setdefault(ability.id, ability)
        return [s for s in found.values() if not s.row[tips.C_ATTR] & sim_data.PASSIVE][:limit]

    def triggered(self, spell):
        """Spells the piece casts or applies by itself, as its data names them."""
        found = []
        for i in range(3):
            other = spell.row[tips.C_TRIGGER + i]
            if spell.row[tips.C_EFFECT + i] and other and self.spells.get(other) and other not in found:
                found.append(other)
        return found

    def partners(self, piece):
        """The abilities its test uses."""
        spell = self.spells.get(piece["spell"])
        passive = bool(spell.row[tips.C_ATTR] & sim_data.PASSIVE) or piece["kind"] != "ability"
        return passive, self.linked(spell) if passive else [spell]

    def ids(self, piece):
        """Every spell whose change can show in its test: itself and its partners in every rank, what those trigger, and
        what their texts take numbers from."""
        found = set()
        for spell in [self.spells.get(piece["spell"]), *self.partners(piece)[1]]:
            found.update([spell.id], self.ranks.get(spell.id, ()), self.triggered(spell),
                         map(int, re.findall(r"\$(\d{3,8})[a-zA-Z]", spell.description or "")))
        return found

    def fingerprints(self):
        """{spell id: a checksum of its numbers}; texts are left out."""
        found = {}
        for row in self.spells.dbc.rows():
            found[str(row[0])] = ability_scope.crc(row[:tips.C_NAME] + row[tips.C_TOOLTIP + 17:])
        for spell, line in self.spells.rows.items():
            values = line.split("\t")
            found[str(spell)] = ability_scope.crc(values[:tips.C_NAME] + values[tips.C_TOOLTIP + 17:])
        return found


def hostile(spell):
    used = [i for i in range(3) if spell.row[tips.C_EFFECT + i]]
    kinds = {spell.row[C_TARGET_A + i] for i in used} | {spell.row[C_TARGET_B + i] for i in used}
    return bool(kinds & ENEMY)


def weapons(spell):
    if spell.col(C_ITEM_CLASS) == 4 and spell.row[C_ITEM_MASK] & 0x40:
        return "shield"
    if spell.row[7] & 0x01000000:
        return "dual wield"
    mask = spell.row[C_ITEM_MASK]
    if spell.col(C_ITEM_CLASS) == 2 and mask:
        for name in ("two-hander", "dual wield", "daggers", "gun", "thrown", "staff"):
            if mask & WEAPON_MASK[name]:
                return name
    return "two-hander"


def bare(label):
    """A reading's name without "without" or "with": a reading that can't be taken is left out of both halves."""
    return re.sub(r"^(without|with) ", "", label)


class Test:
    def __init__(self, pieces, skip, luck):
        self.pieces, self.skip = pieces, skip
        self.luck = " (rolled)" if luck else ""
        self.steps, self.names = [], set()

    def do(self, action, **fields):
        self.steps.append({"action": action, **({} if action == "wait" else {"actor": "hero"}), **fields})

    def read(self, label, metric, actor="hero", **fields):
        if label in self.names or bare(label) in self.skip:
            return
        self.names.add(label)
        self.steps.append({"action": "snapshot", "actor": actor, "metric": metric, **fields,
                           "label": label, "save_as": f"r{len(self.names)}"})

    def hero_values(self, when):
        for metric, fields in HERO_METRICS:
            self.read(f"{when} hero {metric}" + "".join(f" {v}" for v in fields.values()), metric, **fields)
        self.read(f"{when} hero melee_damage_done", "melee_damage_done", target="foe")
        self.read(f"{when} hero melee_damage_taken", "melee_damage_taken", target="foe")

    def spell_values(self, when, spell):
        at = f"{when} {spell.id}"
        self.read(f"{at} cost", "spell_power_cost", spell=spell.id)
        self.read(f"{at} cast time", "spell_cast_time_ms", spell=spell.id)
        self.read(f"{at} duration", "spell_duration_ms", spell=spell.id)
        self.read(f"{at} cooldown", "spell_modifier", spell=spell.id, op=11, base=100000)
        self.read(f"{at} damage", "spell_damage_done", spell=spell.id, target="foe", base=1000)
        self.read(f"{at} weapon damage", "melee_spell_damage_done_scripted", spell=spell.id, target="foe")
        self.read(f"{at} healing{self.luck}", "spell_healing_done", spell=spell.id, target="hero")
        self.read(f"{at} crit{self.luck}", "spell_done_crit_chance", spell=spell.id, target="foe")
        self.read(f"{at} crit damage", "spell_critical_damage", spell=spell.id, target="foe")
        for i in range(3):
            if spell.row[tips.C_EFFECT + i]:
                rolled = " (rolled)" if spell.row[C_DIE + i] > 1 else ""
                self.read(f"{at} effect {i}{rolled}", "spell_effect_value", spell=spell.id, effect=i)

    def refill(self):
        for power, value in ((0, 2200), (1, 1000), (3, 100)):
            if f"power {power}" not in self.skip:
                self.do("set_power", power=power, value=value, label=f"power {power}")

    def use(self, spell, label):
        """Casts the ability with everything it needs, and reads what it did."""
        mechanics = sim_data.mechanics(spell, self.pieces.casts)
        aim = "foe" if hostile(spell) else "hero"
        finisher = spell.row[5] & FINISHER
        settle = max(1600, mechanics["c"] + 700)
        if mechanics.get("ch"):
            settle = max(settle, min(mechanics["du"], 10000) + 500)
        for turn in range(CASTS):
            if finisher:
                for _ in range(3):
                    self.refill()
                    self.do("cast", spell=11294, target="foe")
                    self.do("wait", ms=1600)
            self.refill()
            self.do("reset_cooldown", spell=spell.id)
            if spell.row[C_STANCES] & STEALTH_FORM or spell.row[tips.C_ATTR] & ONLY_STEALTHED:
                self.do("set_aura", spell=1784, stacks=1)
            if spell.row[C_TARGET_STATE] in LOW_HEALTH_STATES:
                self.do("set_health", actor="foe", value=400000)
            if turn == 0:
                self.read(f"{label} foe health before", "health", actor="foe")
                self.do("set_health", value=1000)
            self.do("cast", spell=spell.id, target=aim)
            self.do("wait", ms=settle)
            if turn == 0:
                self.read(f"{label} refused", "cast_failure", spell=spell.id)
                self.read(f"{label} aura on hero", "aura", spell=spell.id)
                self.read(f"{label} aura on foe", "aura", actor="foe", spell=spell.id)
                self.read(f"{label} cooldown started", "cooldown_ms", spell=spell.id)
                for i in range(3):
                    if spell.row[tips.C_EFFECT + i] in (28, 56) and spell.row[tips.C_MISC + i]:
                        self.read(f"{label} summoned", "owned_creature_count", entry=spell.row[tips.C_MISC + i])
        self.do("wait", ms=3000)
        self.read(f"{label} casts", "spell_go_count", spell=spell.id)
        self.read(f"{label} foe health after", "health", actor="foe")
        self.read(f"{label} hero health after", "health")
        for other in self.pieces.triggered(spell):
            self.read(f"{label} set off {other}", "spell_go_count", spell=other)


def scenario(pieces, piece, skip=()):
    """The test, and what ability_report.py needs to put it into words."""
    spell = pieces.spells.get(piece["spell"])
    passive, linked = pieces.partners(piece)
    lead = linked[0] if linked else spell
    kit = weapons(lead)
    if passive and kit == "two-hander":
        kit = weapons(spell)
    distance = 3
    ranges = getattr(pieces.spells, "ranges", {})
    if hostile(lead) and not lead.row[5] & FINISHER and ranges.get(lead.row[tips.C_RANGE], 0) >= 20:
        distance = 14
    # Asking for the critical chance or the healing already rolls the dice of a "has a chance to grant you" enchant.
    test = Test(pieces, set(skip), passive and re.search(CHANCE, spell.description or ""))
    test.do("wait", ms=3000)
    for known in PROFICIENCY:
        test.do("learn", spell=known)
    for slot, item in WEAPONS[kit].items():
        test.do("add_item", item=item)
        test.do("equip", item=item, slot=slot)
    for aura in POWER_AURAS:
        test.do("set_aura", spell=aura, stacks=1)
    stances = lead.row[C_STANCES]
    if stances and not lead.row[6] & 0x80000:
        form = next((f for f in (17, 18, 19, 1, 5, 8, 28, 31, 20, 11) if stances & (1 << (f - 1))), None)
        if form and "form" not in skip:
            test.do("learn", spell=FORM_SPELL[form])
            test.do("cast", spell=FORM_SPELL[form], label="form")
            test.do("wait", ms=1600)
    test.do("learn", spell=11294)
    for ability in linked:
        if f"learn {ability.id}" not in skip:
            test.do("learn", spell=ability.id, label=f"learn {ability.id}")
    test.do("wait", ms=SETTLE)
    if passive:
        test.hero_values("without")
        for ability in linked:
            test.spell_values("without", ability)
        if "learn piece" not in skip:
            test.do("learn", spell=spell.id, label="learn piece")
        else:
            test.do("set_aura", spell=spell.id, stacks=1, label="wear piece")
        test.do("wait", ms=SETTLE)
        test.read("piece on hero", "aura", spell=spell.id)
        test.hero_values("with")
        for ability in linked:
            test.spell_values("with", ability)
        if linked:
            test.use(lead, "fight")
        else:
            test.do("attack", target="foe")
            test.do("wait", ms=8000)
            test.do("stop_attack")
        for other in pieces.triggered(spell):
            test.read(f"piece set off {other}", "spell_go_count", spell=other)
            test.read(f"piece gave {other}", "aura_apply_count", spell=other)
    else:
        test.spell_values("as is", spell)
        test.use(spell, "fight")
    # The runner wants at least one assertion; this one only says that the test got to its end.
    test.do("assert", metric="health", min=0, label="reached the end")
    about = {**piece, "linked": {s.id: s.name for s in linked if s.id != spell.id},
             "ids": sorted(pieces.ids(piece))}
    return about, {
            "schema": 1, "name": f"{piece['key']} {piece['name']}", "timeout_ms": 240000,
            "players": [{"id": "hero", "race": 1, "class": 10, "level": LEVEL, "spell_hit_rating": 5000, "melee_hit_rating": 5000,
                         "ranged_hit_rating": 5000, "expertise_rating": 5000}],
            "creatures": [{"id": "foe", "owner": "hero", "entry": 25346, "level": LEVEL, "health": 3000000,
                           "distance": distance, "reaction": 0, "stationary": True}],
            "steps": test.steps}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dbc", type=Path)
    parser.add_argument("--server", type=Path, help="the server's folder, to find its DBC files")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--mysql", type=Path, help="mysql client; with --login and --world, adds our own spells")
    parser.add_argument("--login", type=Path)
    parser.add_argument("--world")
    parser.add_argument("--state", type=Path, required=True)
    parser.add_argument("--minutes", type=float, help="as many pieces as fit, the longest untested first")
    parser.add_argument("--repo", type=Path, help="this repository: test only what its changes call for")
    parser.add_argument("--night", default="")
    parser.add_argument("--build", default="", help="the installed server build's tag")
    parser.add_argument("--again", action="store_true", help="only the pieces in doubts.json, three times each")
    options = parser.parse_args()
    pieces = Pieces(options.dbc or build_spell_data.dbc_folder(options.server), spell_table(options.mysql, options.login, options.world) if options.mysql else "")
    skip = load(options.state / "skip.json", {})
    chosen, why = pieces.list, {"called": 0, "weekly": len(pieces.list)}
    if options.again:
        doubts = load(options.state / "doubts.json", {})
        chosen = [piece for piece in chosen if piece["key"] in doubts]
    elif options.repo:
        try:
            plans = ability_scope.planned()
        except Exception as error:  # GitHub is a help here, not a need
            print(f"open pull requests not read: {type(error).__name__}")
            plans = None
        scope = ability_scope.update(options.state, options.repo, options.night, options.build, pieces.fingerprints(), plans)
        called, weekly = ability_scope.due(chosen, pieces.ids, scope, load(options.state / "seen.json", {}),
                                           load(options.state / "broken.json", {}))
        chosen = called + weekly
        why = {"called": len(called), "weekly": len(weekly)}
    if options.minutes:
        chosen = chosen[:int(options.minutes * 60 * load(options.state / "rate.json", 5))]  # tests a second; 5 until measured
        why["left"] = why["called"] + why["weekly"] - len(chosen)
    cases = options.out / "cases"
    cases.mkdir(parents=True)
    index, files = {}, []
    for piece in chosen:
        about, test = scenario(pieces, piece, skip.get(piece["key"], ()))
        index[piece["key"]] = about
        for copy in range(3 if options.again else 1):
            path = cases / f"{piece['key']}{'-' + str(copy) if copy else ''}.json"
            path.write_text(json.dumps(test, separators=(",", ":")), "utf-8")
            files.append(str(path.resolve()))
    (options.out / "index.json").write_text(json.dumps({"all": [p["key"] for p in pieces.list], "pieces": index, "why": why}), "utf-8")
    (options.out / "list.txt").write_text("\n".join(files) + "\n", "utf-8")
    print(f"{len(files)} checks written for {len(chosen)} of {len(pieces.list)} pieces"
          + ("" if options.again else f" ({why['called']} called for by a change, {why['weekly']} for the weekly round)"))


def load(path, default):
    return json.loads(path.read_text("utf-8")) if path.is_file() else default


if __name__ == "__main__":
    main()
