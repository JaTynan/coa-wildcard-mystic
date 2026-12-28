"""Racial abilities taken off the global cooldown. The server makes the same change (patches/52-racials.ps1); the
client needs it too, because the client itself refuses a spell while the global cooldown runs.

Most racials are already off it. These were not: Will of the Forsaken and Gift of the Naaru could not be used while
the global cooldown ran, and Cannibalize started one. Every copy of each (CoA keeps several) is listed.
"""

import re

import tuning

OFF_GCD = [
    7744, 667803, 807744, 807745, 1107744,  # Will of the Forsaken
    20577, 1120577,  # Cannibalize
    28880, 59542, 59543, 59544, 59545, 59547, 59548, 814280, 814281, 814282,  # Gift of the Naaru
    1128880, 1159542, 1159543, 1159544, 1159545, 1159547, 1159548,
]

START_RECOVERY_CATEGORY, START_RECOVERY_TIME = 205, 206
RECOVERY_TIME = 29
INTERRUPT_FLAGS = 31
INTERRUPT_ON_MOVEMENT = 0x01

# Racials that can be cast while moving (the server makes the same change at start-up, while the racial's setting is
# on). Tauren Plainsrunning (patches/54-racial-plainsrunning.ps1): War Stomp, every player copy CoA keeps.
MOVABLE = {20549, 46026, 1120549, 1146026}

# Stock spell texts the race kits change, spell -> {column: text} (170 the description, 187 the buff's text). Troll
# Berserking scales with missing health (patches/58-racial-voodoo-regeneration.ps1), every player copy CoA keeps.
BERSERKING_TEXT = ('Increases your attack and casting speed by 10% to 30% for $d, more the lower your health: 10% at full '
                   'health, 1% more for every 3% missing, up to 30% at 40% health or lower. Does not stack with other '
                   'similar cast speed increasing effects.')
TEXTS = {26297: {170: BERSERKING_TEXT}, 1126297: {170: BERSERKING_TEXT}}

# Dwarf Stoneform (patches/89-racial-stoneform.ps1): its buff lasts 10 sec and gives +20% armour, 20% less chance to be
# critically hit and resistance to every magic school worth about 8% less spell damage; 2 min cooldown. Both copies say
# so (CoA's own text left out the critical strike part).
STONEFORM_TEXT = ('Instantly removes all poison, disease and bleed effects. In addition, for 10 sec your armor is '
                  'increased by 20%, your chance to be critically hit is reduced by 20% and your resistance to all '
                  'magic schools is increased, for about 8% less spell damage taken.')
STONEFORM_BUFF = ('Armor increased by 20%. Chance to be critically hit reduced by 20%. Resistance to all magic schools '
                  'increased.')
TEXTS.update({spell: {170: STONEFORM_TEXT} for spell in (20594, 1120594)})
TEXTS.update({spell: {170: STONEFORM_TEXT, 187: STONEFORM_BUFF} for spell in (65116, 1165116)})

# Stock spell values the race kits change, spell -> {column: value}. Stoneform: the buff lasts 10 sec (duration 1),
# the classless buff's armour is +20% (base points 19, as the stock copy already has), and the classless cleanse has
# the stock copy's 2 min cooldown.
EFFECT_BASE_POINTS, DURATION = 80, 40
VALUES = {1165116: {EFFECT_BASE_POINTS: 19, DURATION: 1}, 65116: {DURATION: 1}, 1120594: {RECOVERY_TIME: 120000}}

# Not a race kit: every Stone Shard has Earth Shock's shared 6 sec shock cooldown (James, 2 Dec 2026; the server side is
# sql/enchants/205-stone-shard-cooldown.sql). The Stone Shard enchant's copy (983049-983058) had none and CoA's copy
# (1588938, 1588940-1588948) its own 16 sec one; both join the shock category 19.
CATEGORY, CATEGORY_RECOVERY_TIME = 1, 30
VALUES.update({spell: {CATEGORY: 19, RECOVERY_TIME: 0, CATEGORY_RECOVERY_TIME: 6000}
               for spell in [*range(983049, 983059), 1588938, *range(1588940, 1588949)]})
# Their descriptions say so (our wording; CoA's copy used to say it does not share the shock cooldown).
STONE_SHARD_ENCHANT_TEXT = ('An instant shard of stone hits the target for $s2 Nature damage, with a very short '
                            'global cooldown. Shares the 6 sec cooldown of your other shocks and counts as Earth '
                            'Shock.')
STONE_SHARD_COA_TEXT = ('An instant shard of stone hits the target for ${($PL*0.5+$m2)+($AP*0.2242)+($SP*0.345)} '
                        'Nature damage, with a very short global cooldown.\n\nShares the 6 sec cooldown of your other '
                        'shocks and counts as Earth Shock. Your Frost, Fire and Nature spells have a 25% chance to '
                        'reset that cooldown.')
TEXTS.update({spell: {170: STONE_SHARD_ENCHANT_TEXT} for spell in range(983049, 983059)})
TEXTS.update({spell: {170: STONE_SHARD_COA_TEXT} for spell in [1588938, *range(1588940, 1588949)]})

# Troll: the stock Regeneration passive (20555 and CoA's copy 1120555) is hidden, since Voodoo Regeneration replaces it
# (patches/58-racial-voodoo-regeneration.ps1 already takes its effect away): "do not display" keeps it out of the
# spellbook, so only Voodoo Regeneration shows there, with the same icon.
ATTRIBUTES, DO_NOT_DISPLAY = 4, 0x80
VALUES.update({spell: {ATTRIBUTES: 0x50 | DO_NOT_DISPLAY} for spell in (20555, 1120555)})

# Undead Cannibalize (patches/72-racial-grave-defiance.ps1): a 2.5 sec channel (duration 66) healing 4% every half
# second (amplitude 500, base points 3; 2% until 30 November), then Gorged; each tick is two Grave Feast charges.
AMPLITUDE = 98
VALUES[20578] = {DURATION: 66, AMPLITUDE: 500, EFFECT_BASE_POINTS: 3}
CANNIBALIZE_TEXT = ('Feed on a nearby Humanoid or Undead corpse for 2.5 sec, regenerating 4% of total health and 2% '
                    'of mana, rage, energy and runic power every 0.5 sec. Feeding to the end leaves you Gorged: 2% of '
                    'total health every second for 10 sec, which '
                    'moving and fighting don\'t interrupt. Any movement, action or damage taken stops the feeding. '
                    'Each tick of feeding adds two stacks of Grave Feast (10 for a full feed).')
TEXTS.update({spell: {170: CANNIBALIZE_TEXT} for spell in (20577, 1120577)})
TEXTS[20578] = {187: 'Restoring $s1% of total health and 2% of resources every $t1 sec.'}

# Texts for other spells, so their tooltips say what the server does (client-patch/spell_texts.py).
import spell_texts  # noqa: E402
assert not set(spell_texts.TEXTS) & set(TEXTS), 'a spell has texts in both racials.py and spell_texts.py'
TEXTS.update(spell_texts.TEXTS)

# Racial cooldowns changed by the race kits (the server makes the same change at start-up, while the racial's setting
# is on): spell -> cooldown in ms. Blood Elf Arcane Hunger (patches/75-racial-arcane-hunger.ps1): Arcane Torrent 1 min
# instead of 2, every player copy CoA keeps.
COOLDOWNS = {spell: 60000 for spell in (28730, 50613, 814286, 814287, 814288, 814289, 814290, 814291, 814292, 1125046,
                                        1125047, 1128730, 1150613)}
# Night Elf Ambush (patches/57-racial-ambush.ps1): Shadowmeld 1 min instead of 2, every player copy.
COOLDOWNS.update({spell: 60000 for spell in (58984, 59002, 1158984)})


def off_gcd(row):
    """The row with no global cooldown: neither blocked by it (category 133) nor starting one."""
    if row[0] not in OFF_GCD:
        return row
    row = list(row)
    row[START_RECOVERY_CATEGORY] = row[START_RECOVERY_TIME] = 0
    return tuple(row)


def cooldowns(row):
    """The row with its cooldown from COOLDOWNS, if listed."""
    if row[0] not in COOLDOWNS:
        return row
    row = list(row)
    row[RECOVERY_TIME] = COOLDOWNS[row[0]]
    return tuple(row)


def movable(row):
    """The row without the movement interrupt, if listed in MOVABLE: the client lets it be cast on the move."""
    if row[0] not in MOVABLE:
        return row
    row = list(row)
    row[INTERRUPT_FLAGS] &= ~INTERRUPT_ON_MOVEMENT
    return tuple(row)


def text(spell, col, default):
    """A stock spell's text: ours from TEXTS if listed (a function of the client's text adds to it), else the
    client's own."""
    ours = TEXTS.get(spell, {}).get(col, default)
    ours = ours(default) if callable(ours) else ours
    return tuning.words(spell, ours) if col == tuning.DESCRIPTION and ours else ours  # balance numbers it spells out


def values(row):
    """The row with its numbers from VALUES and from the balance list (tuning.py), if listed."""
    row = tuning.values(row)
    if row[0] not in VALUES:
        return row
    row = list(row)
    for col, value in VALUES[row[0]].items():
        row[col] = value
    return tuple(row)


# Not a race kit: the Epic Booming Thunder's buff (272586, +25% per stack on the next Earth Shock) stacks to 5, not 25
# (James, 2 Dec 2026; the server side is sql/enchants/203-booming-thunder.sql). CumulativeAura is field 49.
CUMULATIVE_AURA = 49
VALUES[272586] = {CUMULATIVE_AURA: 5}
# The Legendary Booming Thunder's buff (965306) stacks to 5 as well (James, 14 Dec 2026; server side in
# sql/enchants/318-review-batch3-coefficients.sql).
VALUES[965306] = {CUMULATIVE_AURA: 5}

# Not a race kit: the single-target class buffs that patches/A0-raid-wide-buffs.ps1 changes last 60 min
# (duration 42) instead of 30, so their tooltips say so (James, 10 Dec 2026, WoW Forever style quality of life).
BUFF_DURATIONS = [
    1126, 5232, 6756, 5234, 8907, 9884, 9885, 26990, 48469,  # Mark of the Wild
    1243, 1244, 1245, 2791, 10937, 10938, 25389, 48161,  # Power Word: Fortitude
    1459, 1460, 1461, 10156, 10157, 27126, 42995,  # Arcane Intellect
    14752, 14818, 14819, 27841, 25312, 48073,  # Divine Spirit
    976, 10957, 10958, 25433, 48169,  # Shadow Protection
    19740, 19834, 19835, 19836, 19837, 19838, 25291, 27140, 48931, 48932,  # Blessing of Might
    19742, 19850, 19852, 19853, 19854, 25290, 27142, 48935, 48936,  # Blessing of Wisdom
    20217, 20911,  # Blessing of Kings, Blessing of Sanctuary
]
assert not set(BUFF_DURATIONS) & set(VALUES), 'a buff already has values in VALUES'
VALUES.update({spell: {DURATION: 42} for spell in BUFF_DURATIONS})

# Not a race kit: Sudden Doom procs at 7/14/20% (proc chance, field 35) and Unholy Blight deals 120% of the Grave
# Coil's damage (base points 119) (James, 11 Dec 2026; the server side is sql/enchants/310-sudden-doom-unholy-blight.sql).
# Both tooltips read these numbers, so their texts stay as they are.
PROC_CHANCE = 35
SUDDEN_DOOM_AND_BLIGHT = {49018: {PROC_CHANCE: 7}, 49529: {PROC_CHANCE: 14}, 49530: {PROC_CHANCE: 20},
                          49194: {EFFECT_BASE_POINTS: 119}}
assert not set(SUDDEN_DOOM_AND_BLIGHT) & set(VALUES), 'Sudden Doom or Unholy Blight already has values in VALUES'
VALUES.update(SUDDEN_DOOM_AND_BLIGHT)

# Not a race kit: the Legendary Lava Sweep's spell shares Lava Lash's 6 sec cooldown with Upheaval and the other Lava
# Sweeps, as the Lava Lash it replaces does (26 Dec 2026; the server side is sql/enchants/522-every-rank-counts.sql).
LAVA_SWEEP = {spell: {CATEGORY: 3768, CATEGORY_RECOVERY_TIME: 6000} for spell in (1568910, 2568910)}
assert not set(LAVA_SWEEP) & set(VALUES), 'Lava Sweep already has values in VALUES'
VALUES.update(LAVA_SWEEP)

# Not a race kit: Forbidden Ritual ranks 8 to 10 (280077-280079) ask for a Cultist Insanity marker (680601) as their
# caster aura state, which no Hero has, so the client greys them out. The server clears it at load (patches/55, batch
# 45 group E, wcme_b45e_spell_data); the client needs the same, or it refuses the cast before asking the server.
CASTER_AURA_STATE = 20
FORBIDDEN_RITUAL_TOP_RANKS = {spell: {CASTER_AURA_STATE: 0} for spell in (280077, 280078, 280079)}
assert not set(FORBIDDEN_RITUAL_TOP_RANKS) & set(VALUES), 'a Forbidden Ritual rank already has values in VALUES'
VALUES.update(FORBIDDEN_RITUAL_TOP_RANKS)

# Not a race kit: the Throw every Hero learns (2764) is a classless spell, so the client never applied Throwing
# Specialization's range (Rogue family, class mask word 0 0x1) to it and refused a throw past 30 yards. It gets the
# family and class mask the CoA Throw (1102764) already carries. The server keeps 2764 classless and adds the range in
# patches/55-talent-fixes.ps1 (batch 66 group A, wcme_b66a_throw_range); the client only needs it for its own range
# check and tooltip.
FAMILY, FAMILY_FLAGS_0 = 208, 209
THROW = {2764: {FAMILY: 8, FAMILY_FLAGS_0: 0x1}}
assert not set(THROW) & set(VALUES), 'Throw already has values in VALUES'
VALUES.update(THROW)

# Not a race kit: the CoA Ritual of Doom (1118540) lacks the class flag (mask word 2, 0x100000) that Nemesis's cooldown
# cut looks for on the stock ritual, so the client would show the full 30 minutes and refuse an earlier cast. The server
# has the same row in the batch 73 sql/enchants file.
FAMILY_FLAGS_2 = 211
RITUAL_OF_DOOM = {1118540: {FAMILY_FLAGS_2: 0x100040}}
assert not set(RITUAL_OF_DOOM) & set(VALUES), 'Ritual of Doom already has values in VALUES'
VALUES.update(RITUAL_OF_DOOM)

# Not a race kit: the CoA Shadowburn (1117877 chain), the Shadowburn a Mystic Enchant teaches (1467877 chain) and the CoA
# Soul Fire (1106353 chain) ask for a Soul Shard item (1106265) the server does not have, so the client refuses the cast
# before asking the server. The stock Hero versions ask for none; now these do not either (the server side is batch 76
# in sql/enchants).
REAGENT_1, REAGENT_COUNT_1 = 52, 60
NO_SHARD_COST = {spell: {REAGENT_1: 0, REAGENT_COUNT_1: 0} for spell in [
    1117877, 1118867, 1118868, 1118869, 1118870, 1118871, 1127263, 1130546, 1147826, 1147827,
    1467877, 1468867, 1468868, 1468869, 1468870, 1468871, 1477263, 1480546, 1497826, 1497827,
    1106353, 1117924, 1106265, 1130545, 1147824, 1147825]}
assert not set(NO_SHARD_COST) & set(VALUES), 'a Shadowburn or Soul Fire rank already has values in VALUES'
VALUES.update(NO_SHARD_COST)

# The same for the CoA Create Firestone, Create Spellstone, Create Soulstone and Summon Felguard, the Soul Harvest a
# Mystic Enchant teaches (1436395), and the CoA Summon Voidwalker, Succubus and Felhunter, Create Healthstone, Ritual of
# Summoning and Soulshatter (sql/enchants/479-review-batch159.sql).
NO_SHARD_STONES = {spell: {REAGENT_1: 0, REAGENT_COUNT_1: 0} for spell in [
    1106366, 1117951, 1117952, 1117953, 1127250, 1160219, 1160220,
    1102362, 1117727, 1117728, 1128172, 1147886, 1147888,
    1100693, 1120752, 1120755, 1120756, 1120757, 1127238, 1147884, 1130146,
    1436395, 1100697, 1100712, 1100691, 1100698, 1129858,
    1106201, 1106202, 1105699, 1111729, 1111730, 1127230, 1147871, 1147878]}
assert not set(NO_SHARD_STONES) & set(VALUES), 'a spell freed from the Soul Shard already has values in VALUES'
VALUES.update(NO_SHARD_STONES)

# Not a race kit: Shield Mastery, Critical Block, Damage Shield and Improved Spell Reflection carried a Defensive Stance
# requirement their texts do not name, so the tooltip could ask for it. The server works in every stance (batch 82 in
# sql/enchants and patch 55), as the CoA copies do.
STANCES = 12
SHIELD_TALENTS = {spell: {STANCES: 0} for spell in (29598, 29599, 47294, 47295, 47296, 58872, 58874, 59088, 59089)}
assert not set(SHIELD_TALENTS) & set(VALUES), 'a shield talent already has values in VALUES'
VALUES.update(SHIELD_TALENTS)

# Not a race kit: Tactical Mastery also works in Frost Presence (form 11), as in patches/K2-tactical-mastery-shield.ps1:
# the forms Frost Presence, Defensive Stance and Righteous Fury.
TACTICAL_MASTERY = {spell: {STANCES: 1 << 10 | 1 << 17 | 1 << 23} for spell in (12295, 12676, 12677, 20231)}
assert not set(TACTICAL_MASTERY) & set(VALUES), 'a Tactical Mastery rank already has values in VALUES'
VALUES.update(TACTICAL_MASTERY)

# Not a race kit: Burning Resolve asked for Dark Apotheosis, which its text does not. The server works in every form
# (sql/enchants/423-review-batch104.sql).
BURNING_RESOLVE = {spell: {STANCES: 0} for spell in (901314, 901315, 901316)}
assert not set(BURNING_RESOLVE) & set(VALUES), 'a Burning Resolve rank already has values in VALUES'
VALUES.update(BURNING_RESOLVE)

# Not a race kit: the Lightning Overload enchant (930675) adds 3 points to the talent's chance, not 15% of it
# (sql/enchants/424-review-batch105.sql). Aura 107 is a flat modifier.
EFFECT_AURA = 95
assert 930675 not in VALUES
VALUES[930675] = {EFFECT_AURA: 107, EFFECT_BASE_POINTS: 2}

# Not a race kit: Power Surge asked for Mana-forged Barrier, which its text does not. The server works in every form
# (sql/enchants/426-review-batch107.sql).
POWER_SURGE = {spell: {STANCES: 0} for spell in (828574, 828575, 828576, 828577)}
assert not set(POWER_SURGE) & set(VALUES), 'a Power Surge spell already has values in VALUES'
VALUES.update(POWER_SURGE)

# Not a race kit: Sacred Duty asked for Righteous Fury, which its text does not. The server works at all times
# (sql/enchants/427-review-batch108.sql).
SACRED_DUTY = {spell: {STANCES: 0} for spell in (31848, 31849, 831849)}
assert not set(SACRED_DUTY) & set(VALUES), 'a Sacred Duty rank already has values in VALUES'
VALUES.update(SACRED_DUTY)

# Not a race kit: Shimmer (760216) keeps the other Blinks on cooldown for 8 seconds, as its text says, not 15
# (sql/enchants/450-review-batch130.sql).
SHIMMER = {760216: {CATEGORY_RECOVERY_TIME: 8000}}
assert not set(SHIMMER) & set(VALUES), 'Shimmer already has values in VALUES'
VALUES.update(SHIMMER)

# Seething Flames (84515) ignites at 20% (proc chance, field 35), balance pass 26 Dec 2026.
VALUES[84515] = {PROC_CHANCE: 20}

# Not a race kit: these spells' texts spell their growth per level out ("level x 2 plus the base"), and the client and
# the website add the row's own growth on top, so the text showed too much. The client rows carry no growth of their
# own; the server keeps it. Found by comparing every text with the server's numbers (26 Dec 2026).
EFFECT_PER_LEVEL = 77
SPELLED_OUT_GROWTH = {
    0: [64801, 81401, 270356, 270767, 270768, 271490, 272887, 272993, 273057, 273089, 273091, 275705, 275740,
        276013, 276218, 276473, 276920, 276921, 277181, 281633, 281676, 281696, 281951, 282883, 283283, 283450,
        283472, 283510, 283536, 283572, 283890, 284143, 284295, 284297, 284505, 284553, 284644, 284689,
        284952, 284980, 285079, 285149, 285276, 285309, 285730, 285932, 286387, 286389, 830445, 954258, 954637,
        272034, 272661, 275761, 984674, 984698, 986043, 997290,
        81413, 92583, 270355, 272888, 273023, 273025, 273123, 274204, 274478, 276258, 278113,
        281370, 282013, 282984, 282987, 284938, 285900, 902163, 978855, 979084, 979087, 984433, 984624,
        986010, 997060, 997487],
    1: [273347, 276218, 281669, 282273, 284689, 284803, 285071, 955107, 984447, 997290,
        273123, 282013, 986010],
    2: [284803],
}
for _effect, _spells in SPELLED_OUT_GROWTH.items():
    for _spell in _spells:
        assert EFFECT_PER_LEVEL + _effect not in VALUES.get(_spell, {}), f'{_spell} already has a growth per level'
        VALUES.setdefault(_spell, {})[EFFECT_PER_LEVEL + _effect] = 0

# The texts of these spells read the number itself ($s1) and lose the growth with the row, so they spell it out as well:
# spell: (growth per level, effect).
READS_GROWTH = {
    270768: ((0.7, 1),), 273057: ((0.72, 1),), 273347: ((0.03, 2),), 275705: ((0.18, 1),), 276920: ((0.72, 1),),
    277181: ((0.875, 1),), 282883: ((2, 1),), 283283: ((0.7, 1),), 283510: ((0.4, 1),), 283536: ((0.3, 1),),
    283572: ((0.3, 1),), 284143: ((2.768, 1),), 284295: ((3, 1),), 284505: ((4.5, 1),), 284644: ((0.8, 1),),
    285071: ((2.1, 2),), 285079: ((4, 1),), 997290: ((2, 1), (5, 2)),
    81413: ((2.1875, 1),), 273123: ((2.12, 1), (1.137, 2)), 284938: ((1, 1),), 978855: ((3.575, 1),),
}


def spell_out(growth):
    def words(text):
        if '$PL' in text.upper():
            return text
        for per_level, effect in growth:
            text = re.sub(rf'\$[sm]{effect}(?!\d)', f'${{$PL*{per_level}+$m{effect}}}', text)
        return text
    return words


for _spell, _growth in READS_GROWTH.items():
    for _col in (170, 187):  # description, buff text
        assert _col not in TEXTS.get(_spell, {}), f'{_spell} already has a text of ours'
        TEXTS.setdefault(_spell, {})[_col] = spell_out(_growth)


def reword(spell, col, *edits):
    """Edits a text of the client, or ours if there is one. An edit whose words are gone leaves the text out of the
    patch and names the spell (racials_off_gcd.spell_text)."""
    ours = TEXTS.get(spell, {}).get(col)

    def words(text):
        text = text if ours is None else ours(text) if callable(ours) else ours
        for old, new in edits:
            assert old in text, f'{spell}: the text no longer says {old}'
            text = text.replace(old, new)
        return text
    TEXTS.setdefault(spell, {})[col] = words


# Texts with a rate the server does not use, or that count the growth twice in their own way: Mending Tide's heal is cut
# to 0.4 (tuning_rows.py), Arcane Aiming's shots grow 2.768 a level, and the bleeds of Razorlash and Hell Scream
# stop growing at level 18.
DESCRIPTION, BUFF = 170, 187
for _col in (DESCRIPTION, BUFF):
    reword(272661, _col, ('$s1', '${(($PL-19)*3.16+$m1)*0.4}'))
reword(271490, BUFF, ('$<total>', '${(($PL*1+$m1)+($BH*0.12)+($AP*0.024))*3}'))  # Light of Life, three heals
reword(273089, DESCRIPTION, ('($PL)*0.5+', '($PL)*1.5+'))  # Take Life
reword(273092, DESCRIPTION, ('$273091ppl1+', '$PL*3+'))  # Draining Strikes reads Steal Life
reword(284140, DESCRIPTION, ('$PL*1.8+', '$PL*2.768+'))
reword(978875, DESCRIPTION, ('$978858s1%', '$978874s1%'))  # its own number, not solar's
reword(284564, DESCRIPTION, ('$PL*2+', '$ppl1+'))
reword(285694, DESCRIPTION, ('$PL*1.7+', '$ppl1+'))
reword(92276, DESCRIPTION, ('$PL*10+', '$92276ppl1+'))  # Totemic Shatter
reword(92279, DESCRIPTION, ('$PL*10+', '$92279ppl1+'))
reword(270806, DESCRIPTION, ('$PL*2.736+', '$ppl1+'))  # Arcane Burst
reword(281745, DESCRIPTION, ('$PL-28*4.2+', '$ppl1+'))  # Echoed Incinerate
reword(1590873, BUFF, ('$PL*2+', '$1590874ppl1+'))  # Black Widow Strike
reword(1590874, DESCRIPTION, ('$PL*2+', '$ppl1+'))
reword(954048, DESCRIPTION, ('$m1*$PL*3 ', '$ppl1+$m1 '))  # Overloaded Froststorm, one hit
reword(282987, DESCRIPTION, ('($PL-10)*2.4+$m1', '($PL-10)*2.4+$M1'), ('($PL-10)*1+$M1', '($PL-10)*2.4+$m1'))
reword(282987, BUFF, ('$PL*2.4+', '($PL-10)*2.4+'))  # Hammer from the Heavens
reword(284170, DESCRIPTION,  # Poison Bomb
       ('$284166m1+15*($PL)+0.3$AP+0.195$SPN', '$284166ppl1+$284166m1+0.3*$AP+0.195*$SPN'))
reword(273521, DESCRIPTION, ('$273526m1*3', '($273526ppl1+$273526m1)*3'))  # Crimson Defender
# These read a number whose growth went with the row above.
reword(270355, DESCRIPTION, ('${$m1+0.05', '${$m1+1.63*($PL-10)+0.05'))
reword(274478, BUFF, ('$s1', '${($PL-50)*5+$m1}'))
reword(275705, BUFF, ('$s2', '${$PL*0.18+$m1}'))
reword(997060, DESCRIPTION, ('$m1+0+$sp*0.255+$ap*0.166', '$m1+1.95*$PL+$sp*0.195+$ap*0.1268'))
reword(300135, DESCRIPTION, ('$997060m1+3*$pl+$sp*0.3+$ap*0.195', '$997060m1+1.95*$pl+$sp*0.195+$ap*0.1268'))
reword(276198, BUFF, ('$276218s2', '${$PL*1.5+$276218m2}'), ('$276218s1', '${$PL*7+$276218m1}'), ('\n${$PL}', ''))
reword(986009, BUFF, ('$986010s2', '${$PL*1.5+$986010m2}'), ('$986010s1', '${$PL*7+$986010m1}'), ('\n${$PL}', ''))
reword(284553, BUFF, ('$m3', '$m1'))

# Texts of abilities that a talent or enchant teaches, and of their ranks, compared with the server on 27 Dec 2026.
# The growth a spell gains per level is $ppl; a level written out counts from the wrong level or uses another rate.
def reword_ranks(spells, col, *edits):
    for spell in spells:
        reword(spell, col, *edits)


for _spell, _old in ((1580666, '$PL*2+$m1'), (1587587, '$PL*3+$m1'), (1587588, '$PL*2+$m1'), (1588371, '$PL*6+$m1'),
                     (1589094, '$PL*3+$m1'), (274232, '$PL*3.575+$274232m1'), (272806, '($PL-60)*27+$m1'),
                     (1588372, '$PL*2+$m1'), (284892, '$PL*2+$m1'), (1587502, '$PL*4.5+$m1'), (1580397, '$PL*1.25+$m1'),
                     (1583252, '($PL-30)*2+$m1'), (273455, '$PL*32+$m1'), (285938, '($PL-16)*6+$m2'),
                     (1590611, '($PL-16)*6+$m2')):
    reword(_spell, DESCRIPTION, (_old, '$ppl1+$m1'))
reword(1587587, DESCRIPTION, ('$PL*2+$1587588m1', '$1587588ppl1+$1587588m1'))
reword(1589093, DESCRIPTION, ('$PL*3+$1589094m1', '$1589094ppl1+$1589094m1'))  # Absolute Zero
reword(965939, DESCRIPTION, ('$PL*6+$966753m1', '$966753ppl2+$966753m2'))  # Bloom
reword(1584421, DESCRIPTION, ('$max($PL-60,1)*15+$1584423m1', '$1584423ppl1+$1584423m1'))  # Chaos Meteor
reword(1572102, DESCRIPTION, ('($PL-40)*2.2+$m2', '$ppl2+$m2'))  # Crimson Champion
reword(1590319, DESCRIPTION, ('($PL-30)*2.2+$m2', '$ppl2+$m2'))  # Curse of the Swamp Witch
reword(1583232, DESCRIPTION, ('($PL-30)*1+', '$ppl1+'))  # Hammer from the Heavens
reword(1583232, BUFF, ('$PL*1+', '$ppl1+'))
reword(1568346, DESCRIPTION, ('($PL*7+$m1)+1.1$AP)+', '($ppl1+$m1)+1.1*$AP+'))  # Fel Strike
reword(275047, DESCRIPTION,  # Lightning Blade, 3% more a level from level 20 on
       ('$275051s2%', '${$min($max($pl-10,10),60-10)*3+$275051m2}%'))
reword(277945, DESCRIPTION, ('$h%', '$277944h%'))  # Viscera

# Devour Mind: one tick's damage, not three times the base and the shares; doubled on 27 Dec (tuning_rows.py).
for _spell, _helper in zip((285133, *range(285135, 285143)), (287860, *range(287861, 287869))):
    reword(_spell, DESCRIPTION, (f'(${_helper}PL*2+${_helper}m1*3)+($AP*0.065*3)+($SP*0.1*3)',
                                 f'(${_helper}ppl1+${_helper}m1)+($AP*0.13)+($SP*0.2)'))
reword_ranks((1589063, *range(1589065, 1589073)), DESCRIPTION,
             ('($PL*2+$m1*3)+($AP*0.065*3)+($SP*0.1*3)', '($ppl1+$m1)+($AP*0.13)+($SP*0.2)'))
reword_ranks((1589063, 1589065), BUFF, ('($PL*2+$m1)+($AP*0.065)+($SP*0.1)', '($ppl1+$m1)+($AP*0.13)+($SP*0.2)'))
# The Epic's own version, which Devouring Plague turns into: all three ticks, with their shares.
reword_ranks((*range(983121, 983130), 991294), DESCRIPTION,
             ('$S1 Shadow damage over $d', '${(($ppl1+$m1)+($AP*0.13)+($SP*0.2))*3} Shadow damage over $d'))
reword_ranks((*range(287860, 287869), *range(983121, 983130), 991294, *range(1589066, 1589073)), BUFF,
             ('Causes $s1 damage', 'Causes ${($ppl1+$m1)+($AP*0.13)+($SP*0.2)} damage'))

# Kingsbane: seven ticks, each with the base damage and the growth of the poison itself.
for _col in (DESCRIPTION, BUFF):
    reword(277581, _col, *((('$277581o1+', '($277581ppl1+$277581m1)*7+'),) if _col == DESCRIPTION else
                           (('($max(($PL-60),0)*10+$m1)+($SP*0.188)+($AP*0.188)',
                             '($ppl1+$m1)+($SP*0.12)+($AP*0.12)'),)))
reword(277580, DESCRIPTION, ('${$277581m1+', '${($277581ppl1+$277581m1)*7+'))
reword(984683, DESCRIPTION, ('($max(($PL-60),0)*10+$m1)+($SP*0.188*7)', '($984684ppl1+$984684m1)*7+($SP*0.188*7)'),
       ('($max(($PL-60),0)*10+$m1)', '($ppl1+$m1)'))
reword(984684, DESCRIPTION, ('($max(($PL-60),0)*10+$m1)+($SP*0.188*7)', '($ppl1+$m1)*7+($SP*0.188*7)'),
       ('($max(($PL-60),0)*10+$m1)', '($984683ppl1+$984683m1)'))
reword(984684, BUFF, ('$max(($PL-60),0)*10+$m1', '$ppl1+$m1'))

# Bone Spear: its own damage (the texts read an empty effect of the first rank) and the bleed's own growth.
_spear = '${{($ppl1+${0})+($AP*0.1)+($SP*0.1)}}'
reword_ranks((983250, *range(983268, 983276)), DESCRIPTION,
             ('${(0+$983250m2)+($AP*0.1)+($SP*0.1)}', f"{_spear.format('m1')} to {_spear.format('M1')}"))
_spear = '${{($983250ppl1+$983250{0})+($AP*0.1)+($SP*0.1)}}'
reword(983247, DESCRIPTION,
       ('${($PL*6+$983250m2)+($AP*0.1)+($SP*0.1)}', f"{_spear.format('m1')} to {_spear.format('M1')}"),
       ('$PL*1+$983251m1', '$983251ppl1+$983251m1'))
reword_ranks((983251, *range(983260, 983268)), DESCRIPTION, ('$PL*1+', '$ppl1+'))
reword_ranks((983251, *range(983260, 983268)), BUFF, ('$PL*2+', '$ppl1+'))

reword(1590611, DESCRIPTION, ('silencing them for $d', 'silencing them for $1590612d'))

# Damage or healing "over" the duration counts every tick: five for Thrash (Bear) and Savage Barbs, six for Frostflame
# Shock, eight for Earthpulse Agony, eleven for Medicinal Sting (one at once, ten in 15 seconds).
reword_ranks((*range(291026, 291032), 291041, 291056), DESCRIPTION,
             ('${$AP*0.0125+$m2+0}', '${($AP*0.0125+$m2+$ppl2)*5}'))
reword_ranks(range(990171, 990180), DESCRIPTION, ('$ap*0.07)*4}', '$ap*0.07)*6}'))
reword(92277, DESCRIPTION, ('($92277m1)+($AP*0.15)+($SP*0.15)*5', '(($ppl1+$m1)+($AP*0.15)+($SP*0.15))*5'))
reword(92277, BUFF, ('($92277m1)+($AP*0.15)+($SP*0.15)*5', '($ppl1+$m1)+($AP*0.15)+($SP*0.15)'),
       ('every $t1.', 'every $t1 seconds.'))
reword(92488, DESCRIPTION,  # Totemic Shatter: Savage Barbs
       ('$92277o1', '${(($92277ppl1+$92277m1)+($AP*0.15)+($SP*0.15))*5}'))
reword(902129, DESCRIPTION, ('($m1+0+0.125*$AP+0.193*$SP)*7', '($ppl1+$m1+0.0375*$AP+0.058*$SP)*8'))
reword_ranks(range(273872, 273884), DESCRIPTION, (')*5} damage', ')*10} damage'))  # four ticks, 150% more (file 552)
reword_ranks(range(92737, 92749), DESCRIPTION, ('$RAP*0.3+$m1*$d/3', '$RAP*0.33+$m1*11'))
reword_ranks(range(1586136, 1586143), DESCRIPTION, ('$BH*0.0.085085', '$BH*0.282'))  # Flow of Life

# "X% weapon damage plus Y": where the plain number's effect comes before the percentage's, the server multiplies it as
# well (Spell::EffectWeaponDmg), as in the game's own texts ($m1*$m2/100). Where it comes after, as for Devastate, the
# text is right as it stands. Spells whose number is added afterwards (AscensionFlatAfterWeaponPercent in the patches)
# and the Reborn hunter and rogue shots keep their texts. (effect of the number, effect of the percentage): spells.
FLAT_TIMES_WEAPON = {
    (1, 2): (*range(907878, 907883), *range(907886, 907891), *range(903190, 903195), *range(903198, 903203),
             *range(903206, 903211), *range(903222, 903227), 983072, 983073, 983075, 983076, 983078, 983079, 983081,
             983082, 1575822, 1575823, 275850, 275851, *range(275853, 275857), 275868, 275869, 275655,
             *range(275663, 275667), 275675, 986236, *range(986331, 986337), 982891),
    (1, 3): (*range(903000, 903008), *range(903012, 903020), *range(903024, 903032), *range(903036, 903044),
             *range(903048, 903056), *range(907894, 907902), 19434),
    (2, 3): (947486,),
}


def flat_times_weapon(flat, percent):
    def words(text):
        text, changed = re.subn(rf'\$\d*[sm]{flat}(?!\d)', f'${{$m{flat}*$m{percent}/100}}', text)
        assert changed == 1, f'{changed} plain numbers in: {text}'
        return text
    return words


for (_flat, _percent), _spells in FLAT_TIMES_WEAPON.items():
    for _spell in _spells:
        assert DESCRIPTION not in TEXTS.get(_spell, {}), f'{_spell} already has a text of ours'
        TEXTS.setdefault(_spell, {})[DESCRIPTION] = flat_times_weapon(_flat, _percent)
reword_ranks((*range(20900, 20905), 27065, 49049, 49050, *range(982378, 982383)), DESCRIPTION,
             ('$RAP*0.20+$m1', '$RAP*0.20+$m1*$m3/100'))  # Aimed Shot, Big Game Shot
reword_ranks((*range(14288, 14291), 25294, 27021, 49047), DESCRIPTION, ('${$m1+', '${$m1*$m2/100+'))  # Multi-Shot
reword_ranks(range(284520, 284525), DESCRIPTION, ('($m1)+', '($m1*$m3/100)+'))  # Big Game Shot, the ability
# Razzashi Talon: each rank's own weapon percentage.
reword_ranks((983072, 983073, 983075, 983076, 983078, 983079, 983081, 983082, 1575822, 1575823), DESCRIPTION,
             ('135% weapon damage', '$s2% weapon damage'))
reword_ranks((275850, 275851, *range(275853, 275857), 275869), DESCRIPTION, ('$275868s2%', '$s2%'))
# Syndicate Sniper Shot, Reborn: the core scales its number to 275% as it does for the Reborn Ambush.
reword_ranks(range(1588673, 1588683), DESCRIPTION, ('plus $s1.', 'plus ${$m1*275/$m2}.'))
reword(1588638, DESCRIPTION, ('plus $s1 ', 'plus ${$m1*2.75} '))

# Shares of attack and spell power as the server's own rows (spell_bonus_data) have them.
reword(273455, DESCRIPTION, ('($AP*2.275)+($SP*3.5)', '($AP*0.13)+($SP*0.2)'))  # Shadow Crash
reword(281070, DESCRIPTION, ('$spfi*0.34364', '$spfi*0.3124'))  # Pillar of Flame, the outer ring
reword(1567159, DESCRIPTION, ('+($AP*0.076)', ''), ('$BH*0.3787', '$BH*0.303'))  # Holy Supernova, the heal
reword(1585745, DESCRIPTION, ('$SP*0.585', '$SP*0.468'))  # Spirit of the Forest
reword_ranks(range(272971, 272977), DESCRIPTION, ('$AP*0.975+$SP*1.4', '$AP*0.3+$SP*0.5'))  # Grasp of Darkness
reword(273487, BUFF, ('($SP*0.11)+($AP*0.07)', '($SP*0.15)+($AP*0.10)'))  # Primordial Fury
reword(289021, BUFF, ('$SP*0.193333', '$SP*0.1+$AP*0.065'))  # Malediction
reword(283100, BUFF, ('($SP*0.08)+($AP*0.052)', '($SP*0.017)+($AP*0.01)'))  # Twilight Shock
reword(281213, BUFF, ('$AP*.25', '$SP*0.1'))  # Grove Guardian
reword(13549, DESCRIPTION, ('$RAP*0.3+', '$RAP*0.2+'))  # Serpent Sting, rank 2
reword_ranks((8679, 8680, 8686, 8688, 11338, 11339, 11340, 57967, 57968), DESCRIPTION,
             ('0.1*$AP', '0.06*$AP'))  # Instant Poison
reword_ranks((8685, 8689, 11335, 11336, 11337, 57964, 57965), DESCRIPTION, ('0.069*$AP', '0.06*$AP'))
reword_ranks((2818, 2823, 2824, 11355, 11356, 25351), DESCRIPTION, ('0.03*$AP', '0.015*$AP'))  # Deadly Poison

# Formulas the client can't work out: a missing sign, a doubled point.
reword_ranks((277020, 277030), DESCRIPTION,  # Blurred Blade lasts as long as Slice and Dice
             *((f'${{({6 + 3 * _points}+$<glyph>)(100+$<mult>)/100}}', f'${{$d+3*{_points}}}')
               for _points in range(1, 6)))
reword(983636, DESCRIPTION, ('${100+0.5*$AP)100+0.5*SP}', '${$m1+0.5*$AP+0.5*$SP}'))  # Tectonic Shockwave
reword(1590509, DESCRIPTION, ('$AP*0..05', '$AP*0.05'))  # Hazardous Escape

# Texts that read an empty helper: the seconds are in the spell that shortens the cooldown.
reword(1181310, DESCRIPTION, ('$/1000;1181311s1', '$/1000;2414023s1'))  # Stellar Convergence
reword(1583657, DESCRIPTION, ('$/1000;1583655s1', '$/1000;2414048s1'))  # Massacre
reword(1556004, DESCRIPTION, ('$/1000;1556021S1', '$/1000;2414030s1'))  # Revitalizing Revenge
reword(1569490, DESCRIPTION, ('$1569470m1/-1000', '$2414033m1/-1000'))  # Dragon Warrior
reword(1578857, DESCRIPTION, ('$/1000;1578866S', '$/1000;2414044s1'))  # Cataclysmic Sundering
reword(1577445, DESCRIPTION, ('$/1000;S3', '$/1000;1577468s1'))  # Elemental Air
reword(1571793, DESCRIPTION, ('$1571795s1%', '$1571794s1%'))  # Devastating Blademaster
reword(760040, BUFF, ('$/1000;760041t2', '$/1000;760042t2'))  # Meteor burns every two seconds
for _col in (DESCRIPTION, BUFF):
    reword(985957, _col, (" and the critical strike chance of |cFFFFFFFFCrusader's Justice|r by $s2%", ''))

# Not a race kit: texts whose number the server changed and the client did not follow: Poison Bomb's strike grows 15 a
# level from level 1 (sql/enchants/353), Darting Shadows gives 50% speed (405), Heavyweight 4% damage a stack (181),
# Hellish Pursuit burns until Burning Rush ends (442), Shockwave's two waves stun 4 and 5 seconds (400), Inferno's
# meteor deals 200 (patches/55), an Empowered Light stack takes 33% and Tame Dragonkin costs 10%
# armour. Gloomblade's hit grows past level 34, Bloom's heal 6 a level, Moment of Clarity gives 15% attack speed and
# Elemental Lava resets Lava Burst at 20% (510). Ice Age and Absolute Zero start 20 and 30 higher at level 10.
MAX_LEVEL, BASE_LEVEL, SPELL_LEVEL, FIFTEEN = 37, 38, 39, 0x41700000
SERVER_NUMBERS = {
    284166: {BASE_LEVEL: 0, SPELL_LEVEL: 0, EFFECT_PER_LEVEL: FIFTEEN},
    965347: {EFFECT_BASE_POINTS: 49},
    273379: {72: 6, 75: 1, 81: 3, 87: 1, EFFECT_AURA: 138, EFFECT_AURA + 1: 79, 111: 1},
    983066: {DURATION: 21},
    846968: {DURATION: 35},
    846969: {DURATION: 28},
    22703: {EFFECT_BASE_POINTS: 199},
    275362: {EFFECT_BASE_POINTS: -34 & 0xffffffff},
    91634: {EFFECT_BASE_POINTS + 2: -11 & 0xffffffff},
    760193: {MAX_LEVEL: 0},
    966753: {EFFECT_PER_LEVEL + 1: 0x40C00000},
    983563: {EFFECT_BASE_POINTS: 14},
    990207: {PROC_CHANCE: 20},
    277863: {PROC_CHANCE: 40},  # Enhanced Marksmanship (file 552)
    1580666: {EFFECT_BASE_POINTS: 41},
    1589094: {EFFECT_BASE_POINTS: 55},
}
assert not set(SERVER_NUMBERS) & set(VALUES), 'a spell with the server numbers already has values in VALUES'
VALUES.update(SERVER_NUMBERS)

# The spells above that count from level 1 gain one level less than the texts' "level x growth" says: the base takes it
# off, so text and server agree from level 1 to the cap (spell: base points).
FROM_LEVEL_ONE = {
    0: {64801: -1, 270356: -2, 270767: 15, 270768: 1, 272887: 1, 273089: 1, 273091: -2, 275740: 5, 281633: -1,
        281676: 2, 281951: 14, 282883: 2, 283283: 1, 283472: -1, 283510: 0, 283572: 0, 284143: -3, 284297: -1,
        275761: -14, 284505: -4, 284689: 2, 284980: 17, 285276: -3, 954258: 1, 986043: -1, 997290: -1, 275705: 7,
        81413: 15, 272888: -2, 273023: 9, 273123: 10, 274204: 13, 276258: 10,
        284938: 139, 285900: 0, 984433: -8, 984624: 3, 986010: 1, 997060: -1, 997487: 3},
    1: {281669: 3, 282273: 0, 284689: -1, 285071: 10, 984447: 13, 997290: -4, 273123: 18, 273347: 1,
        986010: -2},
}
for _effect, _bases in FROM_LEVEL_ONE.items():
    for _spell, _base in _bases.items():
        VALUES[_spell][EFFECT_BASE_POINTS + _effect] = _base & 0xffffffff

# "Requires" lines the game adds by itself from the client's row, where the server dropped the rule because the text never
# stated it (sql/enchants/273, 301, 314, 406, 408, 439 and 454): the client's row follows. Mark of Blood is the one you
# cast; the client itself refused it outside Frost Presence.
FORMS, ITEM_CLASS, ITEM_KINDS, NO_ITEM = 12, 68, 69, 0xffffffff
NO_LONGER_REQUIRED = {spell: {FORMS: 0} for spell in (
    293200,  # Eternal Inferno
    277990, 277991,  # Fatal Vanguard
    33872, 33873,  # Nurturing Instinct
    49027, 49542, 49543,  # Bloodworms
    49145, 49495, 49497,  # Spell Deflection
    49005,  # Mark of Blood
)}
NO_LONGER_REQUIRED.update({spell: {FORMS: 0, ITEM_CLASS: NO_ITEM, ITEM_KINDS: 0} for spell in (276302, 276306)})  # Relentless Reflexes
# Two-Handed Weapon Specialization counts staves too on the server; the line left them out.
TWO_HANDED_WITH_STAVES = {spell: {ITEM_KINDS: 0x562} for spell in (
    12163, 12711, 12712, 20111, 20112, 20113, 55107, 55108, 1312712)}
for _rows in (NO_LONGER_REQUIRED, TWO_HANDED_WITH_STAVES):
    for _spell, _columns in _rows.items():
        VALUES[_spell] = {**VALUES.get(_spell, {}), **_columns}
