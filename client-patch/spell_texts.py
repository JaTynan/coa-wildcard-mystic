"""Spell texts the client patch changes so a tooltip says what the server does, spell -> {column: text}
(170 the description, 187 the buff's text). Read by racials.text() through racials.TEXTS. Our own wording only.

Blessing of the Divines (talent 273020, sql/enchants/173-blessing-of-the-divines-talent.sql) casts one of five
blessings. Three of their tooltips promised more than the server gives. James, 28 Nov 2026: fix the tooltips to
match the spell data. The numbers below are the core's own sums (SpellEffectInfo::CalcValue: base points, plus the
per-level points times levels above the higher of base level and spell level, plus a roll of 1 to the die sides;
Unit::SpellHealingBonusDone: plus the effect's bonus multiplier times bonus healing).
"""
import re

# Blessing of Creation 273023: 10 base points, 1.2 mana per level above level 1, plus a roll of 1.
CREATION_TEXT = 'Grants ${(($PL-1)*1.2)+$m1} mana, $s2 energy, and $/10;s3 rage to you and your party.'

# Blessing of Mending 273025: 11 to 15, plus 2.5 per level above level 1, plus 20.1% of bonus healing (the spell's
# bonus multiplier 0.201).
MENDING_TEXT = 'Heals party members within 30 yards of you for ${(($PL-1)*2.5+$m1)+($BH*0.201)}.'

# Blessing of the Divines 273026: 11 every 3 sec, plus 18.8% of bonus healing (bonus multiplier 0.188). Its base level
# is 80, so the per-level points never add anything.
DIVINES_TEXT = 'Heals party members within 30 yards of you for ${$m1+($BH*0.188)} every 3 sec for $d.'
DIVINES_BUFF = 'Healing ${$m1+($BH*0.188)} every 3 sec.'

# Frost Bomb 271936 and ranks 2-8 271966-271972 (sql/enchants/178-showcase-trace-data.sql). Each rank's tooltip took
# its damage from the small wave spell its explosion casts on the bomb's target, not from the explosion itself.
# James, 28 Nov 2026: fix the tooltip. When the bomb ends or is dispelled, its rank's explosion hits enemies within 10
# yards (base points plus 9.66 a level for the rank's first eight levels, plus 42.85% of spell power and 27.8% of attack
# power from sql 178) and slows them 60% for 6 sec; the wave hits the bomb's target for its own flat amount and the same
# slow. (bomb, explosion, wave)
FROST_BOMB_RANKS = [(271936, 271949, 271950), (271966, 271959, 271952), (271967, 271960, 271953),
                    (271968, 271961, 271954), (271969, 271962, 271955), (271970, 271963, 271956),
                    (271971, 271964, 271957), (271972, 271965, 271958)]


def frost_bomb_text(explosion, wave):
    scaling = f'${explosion}ppl1+($SP*0.4285)+($AP*0.278)'
    return (f'Places a Frost Bomb on the target for $d. When it ends or is dispelled it explodes, dealing '
            f'${{${explosion}m1+{scaling}}} to ${{${explosion}M1+{scaling}}} Frost damage to enemies within 10 yards '
            f'and slowing them by 60% for 6 sec. The bomb\'s target also takes ${wave}s1 Frost damage and the same slow.')


# Preservation 276259 (talent 276273, patch 55 batch 4 and sql/enchants/180-talent-code-showcase-4.sql). Its extra
# heal 276258 keeps its spell data (James, 28 Nov 2026: go with the spell data and update the tooltip): 12 to 35, plus
# 3.094 per level (its base and spell level are 0), plus 20.1% of bonus healing. The buff also gives the priest's
# heals 20% more crit chance on that ally, which its tooltip did not say.
PRESERVATION_HEAL = '${$276258m1+($PL*3.094)+($BH*0.201)} to ${$276258M1+($PL*3.094)+($BH*0.201)}'
PRESERVATION_TEXT = ('Heals from the priest who gave it are 20% more likely to be critical on this ally. That priest\'s '
                     'next direct heal on this ally uses it up, healing 3 other allies nearby for ' + PRESERVATION_HEAL +
                     ' each, giving this ally Shield of Preservation and taking 3 sec off Prayer of Preservation\'s '
                     'cooldown. Lasts $d.')
PRESERVATION_BUFF = ('Heals from the priest who gave it are 20% more likely to be critical. That priest\'s next direct heal '
                     'on you heals 3 other allies nearby, shields you and shortens Prayer of Preservation\'s cooldown.')

# Deadly Brew 51625 and 51626 (sql/enchants/239-wave2-data-03.sql). James, 6 Dec 2026: Wound Poison keeps setting it
# off, so the tooltip names it with the other three poisons.
DEADLY_BREW_TEXT = ('Applying Instant, Deadly, Wound or Mind-Numbing Poison has a $h% chance to also apply Crippling '
                    'Poison, at most once a second.')

# Beacon of Light, CoA copy 1153563 (the copy a Hero gets): its helper 1153651 now copies 25% of each heal, as the
# rulebook sets for every Beacon (by 6 Dec 2026), while the client text read the spell's own 100. Our own words.
BEACON_COPY_TEXT = ('Makes the target a Beacon of Light for party and raid members within 60 yards. Your direct heals on '
                    'party or raid members also heal the Beacon for 25% of the amount healed. Only one target can be '
                    'your Beacon at a time. Lasts $d.')

# Flamekeeper 281376 (and Mystic Enchant copy 1579788) and Battle Cultist: Firebrand 281515 (copy 1580177): only melee
# ability crits set them off, not auto attacks. James, 7 Dec 2026: keep it that way and say so in the tooltip.
FLAMEKEEPER_TEXT = 'Critical strikes with your melee abilities refresh your Fireball and Pyroblast effects on the target.'
FIREBRAND_TEXT = 'Critical strikes with your melee abilities refresh your Immolate and Shadowflame effects on the target.'
FIREBRAND_COPY_TEXT = 'Critical strikes with your melee abilities refresh your Immolate effect on the target.'

# Counterattack 19306, 19308, 20909, 20910, 27067, 48998, 48999. The tooltip gave 0.6 of (attack power plus spell power), about twice
# Revenge; James, 10 Dec 2026: use 0.3 of each (file 295 spell_bonus_data), so the tooltip gives 0.3.
COUNTERATTACK_TEXT = ('A strike you can use after you parry an attack. It deals ${($AP+$SP)*0.3+$m1} damage and roots the '
                      'target for $d.\n\n@ext:Counterattack cannot be blocked, dodged or parried.:ext@')

# Seal of Light 20165. Its tooltip gave a heal of about 5% of healing power, at most once every 2 sec; the server heals
# for the heal spell's base points plus 15% of attack power and 15% of healing power (core spell_bonus_data 20167),
# about 10 times a minute with no lockout, as in Wrath. James, 9 Dec 2026: keep the Wrath version and fix the tooltip.
# The judgement line uses the core's 54158 coefficients (25% of spell power, 16% of attack power).
SEAL_OF_LIGHT_TEXT = ('Fills you with holy light. Your melee auto attacks have a chance to heal you for '
                      '${$20167m1+0.15*$AP+0.15*$BH}. Only one Seal can be active at a time.\n\n'
                      'Judging this Seal deals ${1+0.25*$SP+0.16*$AP} Holy damage to an enemy.')

# Corrupted Maelstrom Weapon 1576264 (custom Epic card 1576284). James, 9 Dec 2026: plain Chaos Bolt also casts
# faster per stack, like Pure Chaos Bolt (sql/enchants/269-wave2-data-13.sql). The 10% against players is not
# built (file 185).
CORRUPTED_MAELSTROM_TEXT = ('Your next Chaos Bolt, Chaos Burn or Chaos Meteor deals $s1% more direct damage, '
                            'and your next Pure Chaos Bolt $1576263s1% more. Chaos Bolt and Pure Chaos Bolt '
                            'also cast $s2% faster. Stacks up to $u times. Lasts $d.')

# Flare Strike 283151-283155 and the Mystic Enchant copy 417801. The tooltip gave 1.4 times (spell power plus ranged
# attack power), about twice Volley per press. James, 10 Dec 2026: follow the balance review and use 0.7 of each
# (file 278 spell_bonus_data on 417802 and 417816-417819), so the tooltip gives 0.7.
FLARE_STRIKE_BASE = ('Reveals hidden and invisible enemies within $a yards of the target area for $d. When it ends, '
                     'arrows rain down on the area for ${$417802ppl1+$417802m1+($SP+$RAP)*0.7} Physical damage. '
                     'Enemies hit are slowed by $417105s1% and take $417105s2% more damage from you for $417105d.')
FLARE_STRIKE_TEXT = (FLARE_STRIKE_BASE + '\n\n@ext:Volley modifiers also apply to it. It deals $283150s2% more damage '
                     'to the target of your Hunter\'s Mark.:ext@')
FLARE_STRIKE_COPY_TEXT = (FLARE_STRIKE_BASE + '\n\n@ext:Volley modifiers also apply to it. It deals double damage to '
                          'the target of your Hunter\'s Mark.:ext@')

# Power Word: Shield, the 14 stock ranks (17 to 48066). The tooltip gave 21% of spell power; the core's shield script
# (spell_pri_power_word_shield_aura) adds 80.68% of bonus healing, and James kept that (rulebook, by 6 Dec 2026), so
# Flash Heal, the 11 stock ranks (2061 to 48071). The tooltip gave 15.9% of bonus healing; the core's bonus row is
# 0.8057, and James kept that (21 Dec 2026), so the tooltip gives 0.8057 (attack power share 0.072 as before).
FLASH_HEAL_RANKS = (2061, 9472, 9473, 9474, 10915, 10916, 10917, 25233, 25235, 48070, 48071)
FLASH_HEAL_TEXT = ('Restores ${$m1+0.8057*$BH+0.072*$AP} to ${$M1+0.8057*$BH+0.072*$AP} health to a friendly '
                   'target.')

# the tooltip gives 0.8068. The CoA ranks (1100017 chain) show only their base amount and keep their text.
POWER_WORD_SHIELD_RANKS = (17, 592, 600, 3747, 6065, 6066, 10898, 10899, 10900, 10901, 25217, 25218, 48065, 48066)
POWER_WORD_SHIELD_TEXT = ('Shields a friendly target for $d, absorbing ${$m1+0.8068*$BH} damage. Damage taken while '
                          'the shield holds does not interrupt spellcasting. A shielded target cannot be shielded '
                          'again for $6788d.')

# Tranquility, the 8 stock ranks (740 to 48447). The tooltip gave 20% of spell power per pulse; the core's bonus row on the
# pulse spells is 0.538 of bonus healing. James kept that number (22 Dec 2026), so the tooltip gives 0.538
# (attack power share 0.004 as before, sql/enchants/410-review-batch92.sql). (rank, its pulse spell)
TRANQUILITY_RANKS = ((740, 44203), (741, 44209), (8918, 44205), (9862, 44206), (9863, 44207), (26983, 44208),
                     (48446, 48444), (48447, 48445))


def tranquility_text(pulse):
    return (f'Heals party and raid members within 30 yards for ${{${pulse}m1+0.538*$BH+0.004*$AP}} every $t2 sec for '
            f'$d. You must channel to keep it up.')


# Steady Shot, the 8 stock ranks (56641 to 57309). Its shot also adds ranged attack power (the bonus row on 56641 and
# 34120 to 49052), which no rank's text named: the tooltip names it (22 Dec 2026). 10%, 15% and then 18.75% since
# 26 Dec (file 500), 24.375% since 27 Dec.
STEADY_SHOT_RANKS = (56641, 34120, 49051, 49052, 57306, 57307, 57308, 57309)
STEADY_SHOT_TEXT = ('Takes careful aim and deals $s3% weapon damage plus ${$m1+$RAP*0.24375}. A slowed target takes $s2 more '
                    'damage.')


# Disease pull rework (patches/C2-disease-pull-rework.ps1), James, 12 Dec 2026: Pestilence (50842) spreads every disease
# and Glyph of Scourge Strike (stock 58642, Mystic Enchant 118595) extends every disease. Each line is added after the
# client's own text, which stays as it is.


def pestilence_text(client_text):
    return client_text + '\n\nAlso spreads your other diseases on the target, such as Plague Swarm or Lichplague.'


def glyph_of_scourge_strike_text(client_text):
    return client_text + '\n\nWorks on all your diseases on the target, not only Blood Plague and Frost Fever.'


# Hailstorm 281800-281808 (sql/enchants/402-review-batch84.sql). Its description counts 4 hits, but it lasts 12 sec and
# hits every 1.5 sec, so 8; its debuff showed an unused number instead of the hit. Fire Storm 281840-281846: both texts
# read a number the hits don't use. Shares from sql/enchants/522-every-rank-counts.sql.
HAILSTORM_HITS = {281800 + rank: 281809 + rank for rank in range(9)}
FIRE_STORM_HITS = {281840 + rank: 281847 + rank for rank in range(7)}


def replace_once(client_text, old, new):
    assert client_text.count(old) == 1, f'the client text no longer has {old!r} once'
    return client_text.replace(old, new)


def hailstorm_text(client_text):
    return replace_once(replace_once(client_text, '$SP*0.10725+$AP*0.0697125', '$SP*0.054+$AP*0.035'), ')*4}', ')*8}')


def hailstorm_debuff(hit):
    return lambda client_text: replace_once(client_text, '$s2', f'${{${hit}m1+$SP*0.054+$AP*0.035}}')


def fire_storm_text(hit):
    return lambda client_text: replace_once(client_text, '${$m2*4}', f'${{(${hit}m1+$SP*0.12)*8}}')


def fire_storm_debuff(hit):
    return lambda client_text: replace_once(client_text, '$s2', f'${{${hit}m1+$SP*0.12}}')


# Borrowed Time's rank 1 buff 59887 (sql/enchants/420-review-batch101.sql): the talent says 4% spell haste and the buff
# gives it, but the client's own row for the buff still holds 9.
BORROWED_TIME_BUFF = 'Your next spell with a cast time has 4% spell haste.'


TEXTS = {
    273023: {170: CREATION_TEXT},
    **{spell: {170: COUNTERATTACK_TEXT} for spell in (19306, 19308, 20909, 20910, 27067, 48998, 48999)},
    273025: {170: MENDING_TEXT},
    273026: {170: DIVINES_TEXT, 187: DIVINES_BUFF},
    276259: {170: PRESERVATION_TEXT, 187: PRESERVATION_BUFF},
    51625: {170: DEADLY_BREW_TEXT},
    51626: {170: DEADLY_BREW_TEXT},
    1153563: {170: BEACON_COPY_TEXT},
    281376: {170: FLAMEKEEPER_TEXT},
    1579788: {170: FLAMEKEEPER_TEXT},
    281515: {170: FIREBRAND_TEXT},
    1580177: {170: FIREBRAND_COPY_TEXT},
    20165: {170: SEAL_OF_LIGHT_TEXT},
    1576264: {170: CORRUPTED_MAELSTROM_TEXT},
    417801: {170: FLARE_STRIKE_COPY_TEXT},
    59887: {170: BORROWED_TIME_BUFF, 187: BORROWED_TIME_BUFF},
}
TEXTS.update({bomb: {170: frost_bomb_text(explosion, wave)} for bomb, explosion, wave in FROST_BOMB_RANKS})
TEXTS.update({spell: {170: FLARE_STRIKE_TEXT} for spell in range(283151, 283156)})
TEXTS[50842] = {170: pestilence_text}
TEXTS.update({spell: {170: glyph_of_scourge_strike_text} for spell in (58642, 118595)})
TEXTS.update({spell: {170: POWER_WORD_SHIELD_TEXT} for spell in POWER_WORD_SHIELD_RANKS})
TEXTS.update({spell: {170: FLASH_HEAL_TEXT} for spell in FLASH_HEAL_RANKS})
TEXTS.update({spell: {170: tranquility_text(pulse)} for spell, pulse in TRANQUILITY_RANKS})
TEXTS.update({spell: {170: STEADY_SHOT_TEXT} for spell in STEADY_SHOT_RANKS})
TEXTS.update({spell: {170: hailstorm_text, 187: hailstorm_debuff(hit)} for spell, hit in HAILSTORM_HITS.items()})
TEXTS.update({spell: {170: fire_storm_text(hit), 187: fire_storm_debuff(hit)}
              for spell, hit in FIRE_STORM_HITS.items()})

# Blizzard ranks 8 and 9 (42939, 42940; review batch 103): the description took the damage per wave from rank 1's wave.
BLIZZARD_WAVES = {42939: 42937, 42940: 42938}


def blizzard_text(wave):
    return lambda client_text: replace_once(client_text, '$42208m1', f'${wave}m1')


TEXTS.update({spell: {170: blizzard_text(wave)} for spell, wave in BLIZZARD_WAVES.items()})
# Tame Dragonkin's Mystic Enchant copy (1441634; review batch 103): it read the armor loss from the client's own 91634,
# which still says 100; both copies take 10% on the server (sql/enchants/422-review-batch103.sql).
TEXTS[1441634] = {170: lambda client_text: replace_once(client_text, '$91634s3%', '10%')}

# Seed of Corruption, every rank (review batch 104): the damage that sets it off is 0 in the client data; the numbers are
# the core's own (AscensionHeroWarlock.cpp).
SEED_LIMITS = {27243: 515, 27251: 654, 27252: 846, 27253: 1044, 47835: 1296, 47836: 1518}


def seed_text(limit):
    return lambda client_text: replace_once(client_text, '$s2 total damage', f'{limit} total damage')


# The buff text of ranks 2 to 4 also named the explosion of rank 1.
SEED_EXPLOSIONS = {27251: 27292, 27252: 27293, 27253: 27294}


def seed_buff(spell, limit):
    explosion = SEED_EXPLOSIONS.get(spell, 27285)
    return lambda client_text: seed_text(limit)(client_text).replace('$27285', f'${explosion}')


TEXTS.update({spell: {170: seed_text(limit), 187: seed_buff(spell, limit)} for spell, limit in SEED_LIMITS.items()})

# Mending Tide's aura (James, 25 Dec 2026): the heal is 40% of its original number (patches/F5-mending-tide-cut.ps1).
# The buff's own text left out the level and the power shares; it names them now.
MENDING_TIDE_HEAL = '(($PL-19)*3.16+$272661m1)+($BH*0.02413)+($AP*0.005)'
MENDING_TIDE_CUT = f'${{({MENDING_TIDE_HEAL})*0.4}}'
TEXTS[272658] = {170: lambda client_text: replace_once(client_text, f'${{{MENDING_TIDE_HEAL}}}', MENDING_TIDE_CUT),
                 187: lambda client_text: replace_once(client_text, '$272661s1', MENDING_TIDE_CUT)}

# The Legendary Mending Tide (James, 25 Dec 2026): the talent's and the Reborn enchant's weaker heals rest while it is
# active (patches/F7-one-mending-tide.ps1).
TEXTS[965309] = {170: lambda client_text: replace_once(
    client_text, 'This effect can only be active on one target at a time.',
    'This effect can only be active on one target at a time and replaces weaker Mending Tides.')}

# Blessing of the Divines, the Legendary (25 Dec 2026): at most one blessing a second, like the Epic version
# (sql/enchants/493-tide-light-blessing.sql).
TEXTS[965476] = {170: lambda client_text: replace_once(
    client_text, 'beneficial effect on you or your allies.',
    'beneficial effect on you or your allies. This effect can only occur once every 1 sec.')}

# Kill Shot, every rank (review batch 108): like Steady Shot, the shot also adds ranged attack power (40%), and its 200%
# weapon damage doubles the flat part too; the client's text showed the flat part once and no attack power.
KILL_SHOT_RANKS = (53351, 61005, 61006, 954968, 954969, 954970, 954971)
KILL_SHOT_TEXT = ('A finishing shot for $s2% weapon damage plus ${$m1*2+$RAP*0.4}. Only works on enemies with 20% health '
                  'or less.')
TEXTS.update({spell: {170: KILL_SHOT_TEXT} for spell in KILL_SHOT_RANKS})

# Reign of Dread, every rank (review batch 109): each of its three hits deals the shown amount, one every 0.83 sec.
REIGN_OF_DREAD_RANKS = (288912, 288915, 288917, 288919, 288921, 288923, 288925)


def reign_of_dread_text(client_text):
    return replace_once(client_text, 'damage over 2 sec', 'damage every 0.83 sec for $d')


TEXTS.update({spell: {170: reign_of_dread_text} for spell in REIGN_OF_DREAD_RANKS})

# Shred, Backstab and the elemental copies of Shred (review batch 112): the strike multiplies its flat damage by its weapon
# percentage too, as in the original game, while the client's text showed the flat part once.
SHREDS = (5221, 5222, 6800, 8992, 9829, 9830, 27001, 27002, 48571, 48572) + tuple(
    first + rank for first in range(904240, 904341, 20) for rank in range(10))
BACKSTABS = (53, 2589, 2590, 2591, 8721, 11279, 11280, 11281, 25300, 26863, 48656, 48657)


def shred_text(client_text):
    return replace_once(client_text, 'plus $s1', 'plus ${$m1*$m3/100}')


def backstab_text(client_text):
    return replace_once(client_text, 'plus $m1', 'plus ${$m1*$m2/100}')


TEXTS.update({spell: {170: shred_text} for spell in SHREDS})
TEXTS.update({spell: {170: backstab_text} for spell in BACKSTABS})

# The elemental Revenges and Shadow Counter (review batch 113): one sentence of each text called the ability by another
# name; it says the ability's own name now.
REVENGE_NAMES = {910780: ('Burning Vengeance', 'Flame Revenge'), 910800: ('Icy Vengeance', 'Rime Revenge'),
                 910820: ('Storming Vengeance', 'Storm Revenge'), 910840: ('Dark Vengeance', 'Dusk Revenge'),
                 910860: ('Righteous Vengeance', 'Dawn Revenge'), 910880: ('Arcane Vengeance', 'Aether Revenge')}


def own_name(old, new):
    return lambda client_text: replace_once(client_text, old, new)


TEXTS.update({first + rank: {170: own_name(*names)} for first, names in REVENGE_NAMES.items() for rank in range(9)})
TEXTS.update({spell: {170: own_name('Void Counter', 'Shadow Counter')} for spell in range(911800, 911807)})

# The six elemental Multi-Shots, ranks 2 to 8 (review batch 114): the shot's flat damage is added too, at its weapon
# percentage, while the client's text named the weapon damage only. Rank 1 has no flat damage.
ELEMENTAL_MULTI_SHOTS = tuple(first + rank for first in range(910540, 910641, 20) for rank in range(1, 8))


def elemental_multi_shot_text(client_text):
    return replace_once(client_text, '$s2% weapon damage', '$s2% weapon damage plus ${$m1*$m2/100}')


TEXTS.update({spell: {170: elemental_multi_shot_text} for spell in ELEMENTAL_MULTI_SHOTS})

# Astral Storm, every version (review batch 115): it knocks the target back, which its text left out. The Reborn copy's
# highest hit named other shares than its lowest, and the Legendary's copy named no share of spell or attack power.
ASTRAL_STORM_RANKS = (271626, 271638, 271639, 271640, 271636, 271637)
ASTRAL_STORM_POWER = '+$SP*0.1677+$AP*0.109005'


def astral_storm_text(client_text):
    return replace_once(client_text, 'damage to the target.', 'damage to the target and knocking it back.')


def astral_storm_reborn_text(client_text):
    text = replace_once(client_text, '*64+$M1', '*58+$M1')
    return astral_storm_text(replace_once(text, '($AP*0.07)}', '($AP*0.7)}'))


def astral_storm_legendary_text(client_text):
    return replace_once(client_text, '$s1 ', f'${{$m1{ASTRAL_STORM_POWER}}} to ${{$M1{ASTRAL_STORM_POWER}}} ')


TEXTS.update({spell: {170: astral_storm_text} for spell in ASTRAL_STORM_RANKS})
TEXTS[1569011] = {170: astral_storm_reborn_text}
TEXTS[832616] = {170: astral_storm_legendary_text}

# Black Widow Strike (review batch 115): the strike's text took the poison's flat damage from its own second effect,
# which holds none; it is in each rank's poison spell. The buff named smaller shares than the text. (rank -> poison)
BLACK_WIDOW_STRIKES = {286387: 286389, 286442: 287853, 286443: 287854, 286444: 287855, 286445: 287856, 286446: 287857,
                       286447: 287858}


def black_widow_text(poison):
    return lambda client_text: replace_once(client_text, '$PL*2+$m2', f'$PL*2+${poison}m1')


def black_widow_buff(poison):
    school = 'Plague' if poison == 286389 else 'Nature'
    return f'Takes ${{($PL*2+${poison}m1)+($SP*0.13)+($RAP*0.13)}} {school} damage every $/1000;t2 seconds.'


TEXTS.update({spell: {170: black_widow_text(poison), 187: black_widow_buff(poison)}
              for spell, poison in BLACK_WIDOW_STRIKES.items()})

# The Epic's version: the debuff is 965696, 6% from everything you do, and the hits take a share of power.
BLACK_WIDOW_EPIC_TEXT = ('Strikes the target for ${($PL-1)*4.375+$m1+($SP*0.325)+($RAP*0.65)} to '
                         '${($PL-1)*4.375+$M1+($SP*0.325)+($RAP*0.65)} Physical damage and poisons it for '
                         '${($PL-1)*2+$979084m1+($SP*0.13)+($RAP*0.13)} to '
                         '${($PL-1)*2+$979084M1+($SP*0.13)+($RAP*0.13)} Nature damage every 3 sec. '
                         'It also takes $965696s1% more damage from you. Lasts $d.')
BLACK_WIDOW_EPIC_BUFF = 'Takes Nature damage every 3 sec and $965696s1% more damage from the caster.'
TEXTS[979087] = {170: BLACK_WIDOW_EPIC_TEXT, 187: BLACK_WIDOW_EPIC_BUFF}

# Bone Spear, ranks 2 to 7 (review batch 116): the text read its tick time from another spell; the spear ticks every 3 sec.
def bone_spear_text(client_text):
    return replace_once(client_text, '$284892t1', '$t2')


TEXTS.update({spell: {170: bone_spear_text} for spell in range(286428, 286434)})

# Clear Mind's Epic enchant (977761; review batch 117): the text read the lower mana cost from the extra charge (1) and
# not from its own third effect (10).
TEXTS[977761] = {170: lambda client_text: replace_once(client_text, '$s1% mana', '$s3% mana')}

# Review batch 121 group A. Flowing's buff said two stacks; the talent asks for three. Frenzyheart Fury's buff stacks up
# to five times, which its text left out. Frostflame Shock's debuff gave other shares than the spell's own text, which
# the server now uses.


def flowing_three(old, new):
    return lambda client_text: replace_once(client_text, old, new)


TEXTS.update({273419: {170: flowing_three('2 stacks', '3 stacks'), 187: flowing_three('2 stacks', '3 stacks')}})


def frenzyheart_stacks(client_text):
    return replace_once(client_text, 'next 10 seconds.', 'next 10 seconds. Stacks up to 5 times.')


TEXTS.update({964994: {170: frenzyheart_stacks}})


def frostflame_shares(client_text):
    client_text = replace_once(client_text, '$SP*0.069', '$SP*0.035')
    return replace_once(client_text, '$AP*0.0448', '$AP*0.0227')


TEXTS.update({spell: {187: frostflame_shares} for spell in (272429, *range(272434, 272442))})

# Heretic of Gul'dan, Reborn enchant (review batch 122): the client's text read an empty value and showed 0 sec; the
# server cuts 2 sec.
TEXTS.update({1577316: {170: lambda client_text: replace_once(client_text, '$/1000;1577323S1', '2')}})

# Jagged Reinforcement (280400; review batch 123): the server raises the whole critical damage by 4%, as a meta gem does, not
# only the bonus part of a critical strike.
TEXTS.update({280400: {170: lambda client_text: replace_once(client_text, 'critical damage bonus', 'critical damage')}})

# Ironsand, Reborn ranks (review batch 124): the card quoted the bleed of the other version of the spell; it now quotes
# the bleed these ranks put on the enemy.


def ironsand_bleed(old, new):
    return lambda client_text: replace_once(client_text, f'@s:{old}:0@', f'@s:{new}:0@')


TEXTS.update({spell: {170: ironsand_bleed(old, new)} for spell, old, new in (
    (1588270, 284840, 1588276), (1588272, 284845, 1588281), (1588273, 284846, 1588282),
    (1588274, 284847, 1588283), (1588275, 284848, 1588284))})

# Psychic Influence (review batch 126): the talent's debuff also raises Devouring Plague, which its text left out.
TEXTS.update({284093: {column: (lambda client_text: replace_once(
    client_text, 'Pain and', 'Pain, Devouring Plague and')) for column in (170, 187)}})

# Review batch 127. Refilling the Well, Epic enchant (1582124): the client's text read an empty value and showed 0 seconds;
# the server cuts 2. Renewed Through Absolution, Epic enchant (1571422): its formula had an unmatched bracket and a level
# factor the server does not have; it shows the base heal plus 70% of spell power, as the server heals.
TEXTS.update({1582124: {170: lambda client_text: replace_once(client_text, '$/1000;1582125S1', '2')}})
TEXTS.update({1571422: {170: lambda client_text: replace_once(
    client_text, '${$1571424m1*$<scalingbp>)+($SP*0.7}', '${$1571424m1+($SP*0.7)}')}})

# Storm of Darkness (299006; review batch 128): the buff text named 3 sec, the talent takes 4 sec off per target.
# Surging Shadows (998830): the buff text quoted the wrong field of the buff; it raises the chance by 40% of itself.
TEXTS.update({
    299006: {187: lambda client_text: replace_once(client_text, 'by 3 sec', 'by 4 sec')},
    998830: {187: lambda client_text: replace_once(
        client_text, 'can grant +$998831h percentage points of Lightning Overload chance for',
        'has a $h% chance to increase your Lightning Overload chance by $998831s1% for')}})

# Testament of Fortitude's buff (review batch 129): it read an empty value and named maximum health; each tick heals 5% of
# base health, as the spell's own text says.


def testament_buff(client_text):
    return replace_once(client_text, '${$w1}% maximum health', '$280371s1% of your base health')


TEXTS.update({280370: {187: testament_buff}})

# Review batch 130 group B. Blood Tap's text leaves out the rage it gives (10, runic power until the server turned it into
# rage). The CoA Blood Presence's buff read the stock spells' numbers instead of its own.


def blood_tap_rage(client_text):
    return client_text.rstrip() + ' Also generates 10 Rage.'


def coa_blood_presence_buff(client_text):
    client_text = replace_once(client_text, '$48266s1', '$1148266s1')
    return replace_once(client_text, '$50371s1', '$1150371s1')


TEXTS.update({spell: {170: blood_tap_rage} for spell in (45529, 1145529)})
TEXTS.update({1148266: {187: coa_blood_presence_buff}})

# Review batch 131 group B. Improved Icy Talons: the stock buff line promised allies ranged haste, but they get melee haste
# only, as the spell's own text says. The CoA copy's text said haste for your own 5%; it is melee and ranged haste, as the
# stock text says.


def icy_talons_ally_buff(client_text):
    return replace_once(client_text, 'melee and range haste', 'melee haste')


def icy_talons_own_haste(client_text):
    return replace_once(client_text, 'your haste by', 'your melee and ranged haste by')


TEXTS.update({55610: {187: icy_talons_ally_buff}, 1155610: {170: icy_talons_own_haste}})

# Review batch 132 group A. Anti-Magic Shell's rage was given as a fifth of the damage absorbed; the server gives 1 rage per
# 50 absorbed (its number counts tenths of a point). The CoA copy speaks of runic power, which a Hero gets as rage. The CoA
# Runic Power Mastery raises both maximums.


def anti_magic_shell_rage(client_text):
    return replace_once(client_text, '20% of the absorbed damage by Anti-Magic Shell is granted as additional rage.',
                        'You gain 1 rage for every 50 damage it absorbs.')


def coa_anti_magic_shell_rage(client_text):
    return replace_once(client_text, 'additional runic power.', '1 rage for every 50 damage absorbed.')


def runic_power_and_rage(client_text):
    return replace_once(client_text, 'maximum Runic Power', 'maximum Runic Power and rage')


TEXTS.update({48707: {170: anti_magic_shell_rage}, 1148707: {170: coa_anti_magic_shell_rage}})
TEXTS.update({spell: {170: runic_power_and_rage} for spell in (1149455, 1150147)})


# Bone Shield loses at most one bone every 2 seconds, as in the original game; the text did not say so.
def bone_shield_pace(client_text):
    return replace_once(client_text, 'consumes 1 bone.', 'consumes 1 bone, at most one every 2 sec.')


TEXTS.update({spell: {170: bone_shield_pace} for spell in (49222, 1149222)})

# Review batch 133 group A. The CoA Unholy Presence shortens the global cooldown of death knight abilities, as the stock one
# does and says; its text and buff said all abilities.


def dk_abilities_global_cooldown(client_text):
    return replace_once(client_text, 'on all abilities', 'on all Death Knight abilities')


TEXTS.update({1148265: {170: dk_abilities_global_cooldown, 187: dk_abilities_global_cooldown}})

# Review batch 133 group B. Moonfire's ranks 2 to 14 burn for 12 sec, four times its number per tick; the text counted
# three. Rank 1 lasts 9 sec and is right. Improved Moonkin Form's buff gives spell haste, as the talent says. The crossover
# enchant for Nature's Majesty raises Starsurge too, as the talent does; its text left that out.
def moonfire_four_ticks(client_text):
    return replace_once(client_text, '$m1*3*', '$m1*4*')


def moonkin_presence_spell_haste(client_text):
    return replace_once(client_text, 'Increases haste', 'Increases spell haste')


def natures_majesty_starsurge(client_text):
    return replace_once(client_text, 'Starfall, Nourish', 'Starfall, Starsurge, Nourish')


TEXTS.update({spell: {170: moonfire_four_ticks} for spell in (8924, 8925, 8926, 8927, 8928, 8929, 9833, 9834, 9835, 26987,
                                                              26988, 48462, 48463)})
TEXTS.update({spell: {187: moonkin_presence_spell_haste} for spell in (50170, 50171, 50172)})
TEXTS.update({1335364: {170: natures_majesty_starsurge}})

# Review batch 135 group A. Pounce's bleed takes 3% of attack power per tick over six ticks, which no text showed, and the
# stock ranks 2 to 5 printed rank 1's bleed.
def pounce_bleed(shown, bleed):
    def fix(client_text):
        fixed = replace_once(client_text, f'${shown}o1', f'${{${bleed}m1*6+$AP*0.18}}')
        return fixed if shown == bleed else replace_once(fixed, f'${shown}d', f'${bleed}d')
    return fix


TEXTS.update({spell: {170: pounce_bleed(9007, bleed)} for spell, bleed in (
    (9005, 9007), (9823, 9824), (9827, 9826), (27006, 27007), (49803, 49804))})
TEXTS.update({spell: {170: pounce_bleed(bleed, bleed)} for spell, bleed in (
    (1109005, 1109007), (1109823, 1109824), (1109827, 1109826), (1127006, 1127007), (1149803, 1149804))})

# Shred, the CoA ranks 1 to 6 (review batch 135): a fixed number stood for the flat part; it is worked out from the rank's own
# data now, as on the ranks above and the stock ones, so it matches what the strike adds.


def coa_shred_text(number):
    return lambda client_text: replace_once(client_text, f'damage plus {number} to', 'damage plus ${$m1*$m3/100} to')


COA_SHRED_FIXED = {1105221: 54, 1106800: 72, 1108992: 99, 1109829: 144, 1109830: 180, 1127001: 236}
TEXTS.update({spell: {170: coa_shred_text(number)} for spell, number in COA_SHRED_FIXED.items()})

# Review batch 136 group A. The 15 CoA Healing Touch ranks gave 96% of bonus healing at every rank. The core's rows on them
# (spell_bonus_data) and the client's own spell data say 23.1%, 59%, 104.2%, 161.1%, then 161%; the server keeps those, and
# ranks 1 to 3 also lose the core's penalty for spells learned before level 20 (71.25%, 45% and 22.5% of their share).
COA_HEALING_TOUCH_SHARES = {1105185: '0.0664', 1105186: '0.3245', 1105187: '0.8076', 1105188: '1.611'}
COA_HEALING_TOUCH_SHARES.update({spell: '1.61' for spell in (
    1105189, 1106778, 1108903, 1109758, 1109888, 1109889, 1125297, 1126978, 1126979, 1148377, 1148378)})


def coa_healing_touch_share(share):
    return lambda client_text: replace_once(client_text, '$BH*0.96', f'$BH*{share}')


TEXTS.update({spell: {170: coa_healing_touch_share(share)} for spell, share in COA_HEALING_TOUCH_SHARES.items()})

# Review batch 136 group B. Regrowth, CoA ranks 1 and 2 (1108936, 1108938): the direct heal gains 32% of bonus healing, less the
# core's penalty for spells learned before level 20 (70% and 92.5% are left).
COA_REGROWTH_SHARES = {1108936: '0.224', 1108938: '0.296'}


def coa_regrowth_share(share):
    return lambda client_text: replace_once(client_text, '$BH*0.32', f'$BH*{share}')


TEXTS.update({spell: {170: coa_regrowth_share(share)} for spell, share in COA_REGROWTH_SHARES.items()})

# Review batch 137 group A. The buff Aspect of the Beast puts on your pet spoke of 5%; it gives the spell's own number, 10%.


def aspect_of_the_beast_pet_buff(client_text):
    return replace_once(client_text, '5%', '$s2%')


TEXTS.update({61669: {187: aspect_of_the_beast_pet_buff}})


# Aspect of the Fox ends your other aspect, as every aspect does; its text and the enchant's did not say so.
def aspect_of_the_fox_exclusive(client_text):
    return client_text.rstrip() + '\r\n\r\nCounts as an aspect: only one of your aspects can be active at a time.'


TEXTS.update({spell: {170: aspect_of_the_fox_exclusive} for spell in (1143166, 1143164)})

# Review batch 138 group A. These taunts promised a shared cooldown with other taunts and Distracting Shot. Distracting Shot
# shares none. Taunt, Hand of Reckoning and two of the Dark Apotheosis taunts have 8 seconds of their own, so the sentence goes.
# Growl and the third one (990235) do share a cooldown, with the spells of category 82, so they name those.


def taunt_own_cooldown(client_text):
    start = client_text.index('Shares a cooldown with')
    end = client_text.index('.', start) + 1
    rest = client_text[end:].lstrip(' ')
    return client_text[:start].rstrip() + (' ' if rest and not rest[0].isspace() else '') + rest


def taunt_shared_cooldown(client_text):
    return replace_once(client_text, 'Shares a cooldown with other single target taunt abilities and Distracting Shot.',
                        'Shares a cooldown with some other taunt and threat abilities: the reworked Taunt, Growl, '
                        'Dark Command, Fade and Feint.')


TEXTS.update({spell: {170: taunt_own_cooldown} for spell in (355, 62124, 275588, 277420)})
TEXTS.update({spell: {170: taunt_shared_cooldown} for spell in (6795, 990235)})

# Review batch 139 group B. Every Hunter trap said that only one trap can be active. The server keeps one trap of each kind,
# as the original game does: one frost trap, one fire trap and one creature trap can lie side by side.


def one_trap_of_its_kind(kind):
    return lambda client_text: replace_once(client_text, 'Only one trap can be active at a time',
                                            f'Only one {kind} can be active at a time')


FROST_TRAPS = (1499, 14310, 14311, 13809, 60192, 60202, 60210, 271849, 860192, 1101499, 1114310, 1114311, 1113809,
               1160192, 1160202, 1160210, 1569395, 601499, 613809)
FIRE_TRAPS = (13795, 14302, 14303, 14304, 14305, 27023, 49055, 49056, 13797, 14298, 14299, 14300, 14301, 27024, 49053,
              49054, 13813, 14316, 14317, 27025, 49066, 49067, 13812, 14314, 14315, 27026, 49064, 49065, 613795, 613813)
CREATURE_TRAPS = (34600, 1134600, 634600, 92376, 285854, 1590527)

TEXTS.update({spell: {170: one_trap_of_its_kind('Freezing, Frost or Barbed Snare Trap (Freezing Arrow included)')}
              for spell in FROST_TRAPS})
TEXTS.update({copy: {170: one_trap_of_its_kind('Immolation or Explosive Trap')}
              for spell in FIRE_TRAPS for copy in ((spell, spell + 1100000) if spell < 100000 else (spell,))})
TEXTS.update({spell: {170: one_trap_of_its_kind('Snake or Maggot Trap')} for spell in CREATURE_TRAPS})

# Review batch 140 group A. The CoA Clearcasting pays for the next spell with a mana cost, heals included, as the talent's
# own text says; the Mystic Enchant and the buff spoke of a damage spell.


def clearcasting_any_spell(client_text):
    return replace_once(client_text, 'next damage spell', 'next spell')


TEXTS.update({1312577: {170: clearcasting_any_spell}, 1112536: {170: clearcasting_any_spell, 187: clearcasting_any_spell}})

# Review batch 140 group B. Arcane Intellect also reaches the caster's party and raid; its text named the target only.


def arcane_intellect_party(client_text):
    return replace_once(client_text, "Increases the target's Intellect",
                        "Increases the Intellect of the target and of your party and raid members within 50 yards of you")


TEXTS.update({spell: {170: arcane_intellect_party} for spell in (1459, 1460, 1461, 10156, 10157, 27126, 42995)})

# Review batch 141 group B.
# Blazing Speed, Rare (931641): the rank of Blazing Speed that has a cooldown cannot be learned here.


def blazing_speed_no_cooldown(client_text):
    return replace_once(client_text, 'Reduces the cooldown of Blazing Speed by 3 sec.',
                        'Would shorten the cooldown of Blazing Speed, but Blazing Speed has no cooldown on this realm. '
                        'This enchantment has no effect.')


# Brand of the Pyromaniac (1590832): the time it takes off is limited to once a second, so that area spells do not bring
# Combustion back at once.
def brand_of_the_pyromaniac(client_text):
    return replace_once(client_text, '${$1590834m1/-1000} seconds.',
                        '${$1590834m1/-1000} seconds, at most once a second.')


TEXTS.update({931641: {170: blazing_speed_no_cooldown}, 1590832: {170: brand_of_the_pyromaniac}})

# Review batch 142 group A.
# Flame Alignment (1180860): the critical strike chance after Cauterize read an empty number; the buff gives 50 percent.


def flame_alignment_crit(client_text):
    return replace_once(client_text, '$1181414s2%', '$1181414s1%')


TEXTS.update({1180860: {170: flame_alignment_crit}})

# Review batch 142 group B. The buff of the CoA Molten Armor named the damage of the stock ranks (40 to attackers), not its
# own (75 at the first rank).


def molten_armor_own_damage(stock, coa):
    return lambda client_text: replace_once(client_text, f'${stock}s1', f'${coa}s1')


TEXTS.update({1130482: {187: molten_armor_own_damage(34913, 1134913)},
              1143045: {187: molten_armor_own_damage(43043, 1143043)},
              1143046: {187: molten_armor_own_damage(43044, 1143044)}})

# Review batch 144 group A. The CoA Holy Light and Flash of Light said 100% and 60% of bonus healing. The core's rows and the
# client's own spell data say 48.1%, 79.6%, 130%, then 166% for Holy Light and 100% for Flash of Light; the server keeps
# those. Holy Light ranks 1 to 3 also lose the core's penalty for spells learned before level 20 (71.25%, 52.5% and 22.5%).
COA_HOLY_LIGHT_SHARES = {1100635: '0.1383', 1100639: '0.3781', 1100647: '1.0075'}
COA_HOLY_LIGHT_SHARES.update({spell: '1.66' for spell in (
    1101026, 1101042, 1103472, 1110328, 1110329, 1125292, 1127135, 1127136, 1148781, 1148782)})


def coa_holy_light_share(share):
    return lambda client_text: replace_once(client_text, '$BH*1}', f'$BH*{share}}}')


TEXTS.update({spell: {170: coa_holy_light_share(share)} for spell, share in COA_HOLY_LIGHT_SHARES.items()})
TEXTS.update({spell: {170: lambda client_text: replace_once(client_text, '$BH*0.6', '$BH*1')} for spell in (
    1119750, 1119939, 1119940, 1119941, 1119942, 1119943, 1127137, 1148784, 1148785)})

# Review batch 144 group B. Purify shares Cleanse's spell flag: Purifying Power makes it cheaper and Sacred Cleansing works
# from it, but these texts named Cleanse only.


def purifying_power_purify(client_text):
    return replace_once(client_text, 'Cleanse, Holy Wrath', 'Cleanse, Purify, Holy Wrath')


def sacred_cleansing_purify(client_text):
    return replace_once(client_text, 'Your Cleanse spell has a', 'Your Cleanse and Purify spells have a')


TEXTS.update({spell: {170: purifying_power_purify} for spell in (31825, 31826)})
TEXTS.update({spell: {170: sacred_cleansing_purify} for spell in (53551, 53552, 53553, 1153551, 1153552, 1153553)})

# Review batch 145 group A. The four stock Blessings also reach the caster's party; their texts named the target only. The CoA
# copies reach the target only, as they say.


def blessing_reaches_party(client_text):
    return replace_once(client_text, 'Places a Blessing on the friendly target,',
                        'Places a Blessing on the friendly target and on your party members within 50 yards of you,')


def blessing_of_sanctuary_party(client_text):
    return replace_once(blessing_reaches_party(client_text),
                        'when the target blocks, parries, or dodges a melee attack the target will gain',
                        'anyone with the Blessing who blocks, parries, or dodges a melee attack gains')


# Greater Blessing of Kings and the CoA Greater Blessing of Sanctuary reach the whole raid, not one class.
def greater_blessing_whole_raid(client_text):
    return replace_once(client_text, ' that share the same class with the target', '')


BLESSINGS_FOR_PARTY = (
    19740, 19834, 19835, 19836, 19837, 19838, 25291, 27140, 48931, 48932,  # Blessing of Might
    19742, 19850, 19852, 19853, 19854, 25290, 27142, 48935, 48936,  # Blessing of Wisdom
    20217)  # Blessing of Kings

TEXTS.update({spell: {170: blessing_reaches_party} for spell in BLESSINGS_FOR_PARTY})
TEXTS.update({20911: {170: blessing_of_sanctuary_party}})
TEXTS.update({25898: {170: greater_blessing_whole_raid}, 1125899: {170: greater_blessing_whole_raid}})

# Review batch 146 group B. Three stock texts left out what the server keeps on purpose.


# Retribution Aura: the damage has always taken a share of the caster's spell power (0.025, counted when the aura goes up
# and again on the hit).
def retribution_aura_spell_power(client_text):
    return replace_once(client_text, 'Holy damage to any', "Holy damage, plus 5% of the caster's spell power, to any")


# Pursuit of Justice, stock ranks: mounted speed counts as well, as the CoA ranks say.
def pursuit_of_justice_mounted(client_text):
    return replace_once(client_text, 'increases your movement speed by',
                        'increases your movement speed and mounted speed, flying included, by')


# Divine Spirit, stock ranks: it reaches the caster's raid (patches/A0-raid-wide-buffs.ps1).
def divine_spirit_raid(client_text):
    return replace_once(client_text, 'infuses the target, increasing their Spirit',
                        'infuses the target and your party and raid members within 50 yards of you, '
                        'increasing their Spirit')


TEXTS.update({spell: {170: retribution_aura_spell_power} for spell in (
    7294, 10298, 10299, 10300, 10301, 27150, 54043, 1107294, 1110298, 1110299, 1110300, 1110301, 1127150, 1154043)})
TEXTS.update({26022: {170: pursuit_of_justice_mounted}, 26023: {170: pursuit_of_justice_mounted}})
TEXTS.update({spell: {170: divine_spirit_raid} for spell in (14752, 14818, 14819, 27841, 25312, 48073)})

# Review batch 147 group B. Power Word: Fortitude and Mark of the Wild also reach the caster's party and raid
# (patches/A0-raid-wide-buffs.ps1); their texts named the target only. The CoA copies reach the target only, as they say.


def fortitude_raid(client_text):
    return replace_once(client_text, 'infuses the target, increasing their Stamina',
                        'infuses the target and your party and raid members within 50 yards of you, '
                        'increasing their Stamina')


def mark_of_the_wild_raid(client_text):
    return replace_once(client_text, "Increases the friendly target's armor by",
                        'Increases the armor of the friendly target and of your party and raid members within 50 yards '
                        'of you by')


TEXTS.update({spell: {170: fortitude_raid} for spell in (1243, 1244, 1245, 2791, 10937, 10938, 25389, 48161)})
TEXTS.update({spell: {170: mark_of_the_wild_raid} for spell in (
    1126, 5232, 6756, 5234, 8907, 9884, 9885, 26990, 48469)})

# Review batch 148 group A. Greater Heal and Binding Heal, CoA ranks: their texts gave 0.958 and 0.48 of bonus healing; the
# server's bonus rows are 1.611 and 0.8057, the same as the stock spells (James kept 0.8057 for Flash Heal, 21 Dec 2026).
COA_GREATER_HEAL_RANKS = (1102060, 1110963, 1110964, 1110965, 1125314, 1125210, 1125213, 1148062, 1148063)
COA_BINDING_HEAL_RANKS = (1132546, 1148119, 1148120)


def coa_heal_share(old, new):
    return lambda client_text: replace_once(client_text, f'$BH*{old}', f'$BH*{new}')


TEXTS.update({spell: {170: coa_heal_share('0.958', '1.611')} for spell in COA_GREATER_HEAL_RANKS})
TEXTS.update({spell: {170: coa_heal_share('0.48', '0.8057')} for spell in COA_BINDING_HEAL_RANKS})
# The same for the CoA Flash Heal (0.48), Heal (0.815) and Lesser Heal (0.5): the server gives each rank its own share.
COA_FLASH_HEAL_RANKS = (1102061, 1109472, 1109473, 1109474, 1110915, 1110916, 1110917, 1125233, 1125235, 1148070, 1148071)
COA_HEAL_SHARES = {1102054: '1.371', 1102055: '1.611', 1106063: '1.611', 1106064: '1.611'}
COA_LESSER_HEAL_SHARES = {1102050: '0.231', 1102052: '0.431', 1102053: '0.839'}
TEXTS.update({spell: {170: coa_heal_share('0.48', '0.8057')} for spell in COA_FLASH_HEAL_RANKS})
TEXTS.update({spell: {170: coa_heal_share('0.815', share)} for spell, share in COA_HEAL_SHARES.items()})
TEXTS.update({spell: {170: coa_heal_share('0.5', share)} for spell, share in COA_LESSER_HEAL_SHARES.items()})

# Review batch 148 group B. Prayer of Healing, CoA ranks: their texts gave 0.313 of bonus healing; the server's bonus rows are
# 0.526, the same as the stock spell.
COA_PRAYER_OF_HEALING_RANKS = (1100596, 1100996, 1110960, 1110961, 1125308, 1125316, 1148072)
TEXTS.update({spell: {170: lambda client_text: replace_once(client_text, '$BH*0.313', '$BH*0.526')}
    for spell in COA_PRAYER_OF_HEALING_RANKS})

# Review batch 149 group B. Shadow Protection, stock ranks: patch A0 already gives it to your group, as it does the other
# long buffs. Shadowform, stock: it also lowers threat (49868), and its buff text named a damage cut of 0%.
def shadow_protection_group_text(client_text):
    return replace_once(client_text, "Increases the target's resistance to Shadow spells",
                        'Increases the Shadow resistance of the target and of your party and raid members within 50 yards '
                        'of you')


def shadowform_threat_text(client_text):
    return replace_once(client_text, 'increasing your Shadow damage by $s2%',
                        'increasing your Shadow damage by $s2% and lowering the threat you cause by 30%')


def shadowform_buff_text(client_text):
    return replace_once(client_text, ' and reduces all damage taken by $s3%', ' and threat caused lowered by 30%')


TEXTS.update({spell: {170: shadow_protection_group_text} for spell in (976, 10957, 10958, 25433, 48169)})
TEXTS[15473] = {170: shadowform_threat_text, 187: shadowform_buff_text}

# Review batch 150 group A.
# CoA Ambush keeps its own text: the core makes the total its number times 2.75.

# Review batch 150 group B: no text changes.

# Review batch 151 group A.
# Phantom Stab: the cooldown part shows 0 sec, its reduction (2414020) is 2 sec.
# Rushed Judgement: the bonus is 25% against players, as its helper 983550 says.


def phantom_stab(client_text):
    return replace_once(client_text, '$/1000;1181173s1', '2')


def rushed_judgement(client_text):
    return replace_once(client_text, '50% increased damage', '50% increased damage (25% against players)')


TEXTS.update({1181170: {170: phantom_stab}, 983556: {170: rushed_judgement}})

# Review batch 151 group B: no text changes.

# Review batch 152 group A: no text changes.

# Review batch 152 group B: no text changes.

# Review batch 153 group A.
# Shadowstep, stock: its hidden buff (44373) also raises the next Rogue strike, which the text left out.
# Slaughter from the Shadows, stock: the Shadow Dance cut comes at most once a second.
# Vanish, stock ranks 2 and 3: they share no cooldown with Invisibility (the client's own categories differ).
# Waylay's debuff, stock: the attack time number was the movement number.


def shadowstep_bonus_text(client_text):
    return replace_once(client_text, 'for $36554d.', 'for $36554d. Your next Rogue strike within 10 sec deals 20% more '
                        'damage and causes 50% less threat.')


def slaughter_limit_text(client_text):
    return replace_once(client_text, '$/1000;851710S1 seconds', '$/1000;851710S1 second, at most once every second')


def vanish_cooldown_text(client_text):
    return replace_once(client_text, ' Shares a cooldown with Invisibility.', '')


def waylay_debuff_text(client_text):
    return replace_once(client_text, 'increased by $s2%', 'increased by $s1%, movement speed reduced by $s2%')


TEXTS[36554] = {170: shadowstep_bonus_text}
TEXTS.update({spell: {170: slaughter_limit_text} for spell in (51708, 51709, 51710)})
TEXTS.update({spell: {170: vanish_cooldown_text} for spell in (1857, 26889)})
TEXTS[51693] = {187: waylay_debuff_text}

# Review batch 153 group B.
# Elemental Devastation, CoA ranks, the crossover enchant and their buffs: the bonus counts for ranged attacks too.


def devastation_melee_and_ranged(client_text):
    return replace_once(client_text, 'with melee attacks', 'with melee and ranged attacks')


TEXTS.update({spell: {170: devastation_melee_and_ranged} for spell in (1130160, 1129179, 1129180, 1329180)})
TEXTS.update({spell: {170: devastation_melee_and_ranged, 187: devastation_melee_and_ranged}
              for spell in (1130165, 1129177, 1129178)})

# Review batch 154 group B.
# Stoneclaw (Mystic Enchant 1590422): the sum in its text and buff text does not come out as the number it stands for, and
# the bonus is there while Earthen Guardian is active.


def stoneclaw_armour(client_text):
    text = replace_once(client_text, '${$10000-$m1} armor you have', '301 armor you have')
    return replace_once(text, 'Increases your attack power', 'While Earthen Guardian is active, increases your attack power')


def stoneclaw_armour_buff(client_text):
    return replace_once(client_text, 'per $s1 armor', 'per 301 armor')


TEXTS.update({1590422: {170: stoneclaw_armour, 187: stoneclaw_armour_buff}})

# Review batch 155 group A: no text changes.

# Review batch 155 group B.
# Flametongue Weapon, stock ranks 2 to 10: every rank showed the fire damage of rank 1; each has its own.
FLAMETONGUE_RANK_DAMAGE = {8027: 8028, 8030: 8029, 16339: 10445, 16341: 16343, 16342: 16344, 25489: 25488, 58785: 58786,
                           58789: 58787, 58790: 58788}


def flametongue_rank_damage(damage_spell):
    def change(client_text):
        client_text = replace_once(client_text, '$/77;8026m1', f'$/77;{damage_spell}m1')
        return replace_once(client_text, '$/25;8026M1', f'$/25;{damage_spell}M1')
    return change


TEXTS.update({spell: {170: flametongue_rank_damage(damage)} for spell, damage in FLAMETONGUE_RANK_DAMAGE.items()})


# Frost Resistance Totem, last rank: its resistance and radius named the wrong spell.
def frost_resistance_last_rank(client_text):
    client_text = replace_once(client_text, '$587451', '$58744s1')
    return replace_once(client_text, '$58745a1', '$58744a1')


TEXTS[58745] = {170: frost_resistance_last_rank}


# Improved Stormstrike, stock ranks: every Stormstrike that gives the mana also makes the target take more elemental damage
# from you, which the text did not say.
def improved_stormstrike_damage(client_text):
    return client_text.rstrip() + ('\n\nA Stormstrike that does so also raises the Nature, Fire and Frost damage the target takes '
                                   'from you by $965660s1% for $965660d.')


TEXTS.update({spell: {170: improved_stormstrike_damage} for spell in (51521, 51522)})

# Review batch 156 group A.
# Stormborn (Epic Mystic Enchant): the cooldown cut read an empty helper and showed 0; the real one is 2414038.


def stormborn_cooldown_cut(client_text):
    return replace_once(client_text, '$/1000;1572912s1', '$/1000;2414038S1')


# Shamanistic Rage's buff: ranged attacks count too.
def shamanistic_rage_buff(client_text):
    return replace_once(client_text, 'melee attacks', 'melee and ranged attacks')


TEXTS[1572909] = {170: stormborn_cooldown_cut}
TEXTS[30823] = {187: shamanistic_rage_buff}

# Review batch 156 group B.
# Healing Stream Totem, stock ranks 7 to 9: each showed the healing of rank 4; each has its own.
HEALING_STREAM_RANK_HEAL = {58755: 58759, 58756: 58760, 58757: 58761}


def healing_stream_rank_heal(heal_spell):
    def change(client_text):
        return replace_once(client_text, '$10460s1', f'${heal_spell}s1')
    return change


TEXTS.update({spell: {170: healing_stream_rank_heal(heal)} for spell, heal in HEALING_STREAM_RANK_HEAL.items()})

# Review batch 157 group A. The CoA Healing Wave and Lesser Healing Wave gave 96% and 48% of bonus healing at every rank. The
# core's rows and the client's own spell data say 23.1%, 51%, 94%, 149.1%, then 161.1%, and 80.7%; the server keeps those.
# Healing Wave ranks 1 to 4 also lose the core's penalty for spells learned before level 20 (71.25%, 52.5%, 30% and 7.5%).
COA_HEALING_WAVE_SHARES = {1100331: '0.0664', 1100332: '0.2423', 1100547: '0.658', 1100913: '1.379'}
COA_HEALING_WAVE_SHARES.update({spell: '1.611' for spell in (
    1100939, 1100959, 1108005, 1110395, 1110396, 1125357, 1125391, 1125396, 1149272, 1149273)})
COA_LESSER_HEALING_WAVE_SHARES = {1108004: '0.807', 1108008: '0.807', 1108010: '0.807'}
COA_LESSER_HEALING_WAVE_SHARES.update({spell: '0.8057' for spell in (
    1110466, 1110467, 1110468, 1125420, 1149275, 1149276)})


def healing_wave_share(old, new):
    return lambda client_text: replace_once(client_text, f'$BH*{old}', f'$BH*{new}')


TEXTS.update({spell: {170: healing_wave_share('0.96', share)} for spell, share in COA_HEALING_WAVE_SHARES.items()})
TEXTS.update({spell: {170: healing_wave_share('0.48', share)} for spell, share in COA_LESSER_HEALING_WAVE_SHARES.items()})

# The CoA Chain Heal and Riptide: the same fault. Their first heal gets 134.28% (text 80%) and 40.2% (text 23.8%).
TEXTS.update({spell: {170: healing_wave_share('0.8', '1.3428')} for spell in (
    1101064, 1110622, 1110623, 1125422, 1125423, 1155458, 1155459)})
TEXTS.update({spell: {170: healing_wave_share('0.238', '0.402')} for spell in (1161295, 1161299, 1161300, 1161301)})

# Mana Spring Totem, both versions: the text took its range (30 yards) from an unused spell; the buff itself reaches 50
# yards, like the other totem buffs.
MANA_SPRING_RANGES = {5675: (52031, 5677), 10495: (52033, 10491), 10496: (52034, 10493), 10497: (52035, 10494),
                      25570: (52036, 25569), 58771: (58778, 58775), 58773: (58779, 58776), 58774: (58780, 58777)}
MANA_SPRING_RANGES.update({totem + 1100000: (old + 1100000, new + 1100000)
                           for totem, (old, new) in tuple(MANA_SPRING_RANGES.items())})


def mana_spring_range(old, new):
    return lambda client_text: replace_once(client_text, f'${old}a1', f'${new}a1')


TEXTS.update({totem: {170: mana_spring_range(old, new)} for totem, (old, new) in MANA_SPRING_RANGES.items()})


# Mana Tide Totem, the CoA version: its pulse gives 6% (7% with the glyph); the text read the stock pulse, 5%.
def coa_mana_tide_share(client_text):
    return replace_once(client_text, '$<mana>%', '$?s55441[${$1116191m1+1}][${$1116191m1}]%')


TEXTS[1116190] = {170: coa_mana_tide_share}

# Review batch 157 group B.
# Amplify Curse, all versions: the game keeps every global cooldown at 1 sec or more, so Curse of Weakness (stock, 1 sec)
# gains nothing.
def amplify_curse_floor(client_text):
    return replace_once(client_text, '}.1 sec.', '}.1 sec, down to 1 sec at the lowest.')


TEXTS.update({18288: {170: amplify_curse_floor}, 1118288: {170: amplify_curse_floor, 187: amplify_curse_floor},
    1318288: {170: amplify_curse_floor, 187: amplify_curse_floor}})

# Review batch 158 group A.
# Everlasting Affliction (stock ranks): Drain Life and Drain Soul refresh Corruption too, although they are not direct
# damage.
def everlasting_affliction_drains(client_text):
    return replace_once(client_text, 'Direct shadow damage has a', 'Direct Shadow damage, Drain Life and Drain Soul each have a')


TEXTS.update({spell: {170: everlasting_affliction_drains} for spell in (47201, 47202, 47203)})

# Review batch 158 group B.
# Malediction, all versions: periodic damage only rolls for a critical strike when something, such as Pandemic, allows it.
def malediction_needs_periodic_crits(client_text):
    return client_text + '\n\nCorruption and Unstable Affliction can only critically hit with an effect such as Pandemic.'


TEXTS.update({spell: {170: malediction_needs_periodic_crits}
    for spell in (32477, 32483, 32484, 932477, 1132477, 1132483, 1132484)})

# Review batch 159 group A. The CoA Create Firestone and Create Spellstone make the stock stones, which last 2 hours; a
# Firestone raises every spell's damage. The texts read the numbers of the stock stones' buffs.
COA_FIRESTONES = {1106366: 55146, 1117951: 55147, 1117952: 55148, 1117953: 55149, 1127250: 55150, 1160219: 54718,
                  1160220: 55151}
COA_SPELLSTONES = {1102362: 55172, 1117727: 55176, 1117728: 55180, 1128172: 55189, 1147886: 55191, 1147888: 55195}


def coa_stone_text(kind, percent, rating, buff):
    return (f'While on your weapon, this stone raises the damage of your {kind} by {percent} and your spell {rating} '
            f'rating by ${buff}s3. It lasts 2 hours, and only one Firestone or Spellstone can work at a time.')


TEXTS.update({spell: {170: coa_stone_text('spells', '1%', 'critical strike', buff)}
    for spell, buff in COA_FIRESTONES.items()})
TEXTS.update({spell: {170: coa_stone_text('damage over time spells', f'${buff}s1%', 'haste', buff)}
    for spell, buff in COA_SPELLSTONES.items()})

# Review batch 159 group B.
# Wrecking Crew: the buff of rank 1 and of the CoA ranks (1157520) raises all damage, as the talent says; its own text named
# Physical damage.
# CoA Improved Immolate rank 3 also lets Conflagrate's damage over time crit.
def wrecking_crew_buff(client_text):
    return replace_once(client_text, 'Physical damage increased', 'All damage increased')


def improved_immolate_conflagrate(client_text):
    return client_text.rstrip() + " The damage over time of your Conflagrate can critically hit."


TEXTS[1157520] = {187: wrecking_crew_buff}
TEXTS[1117834] = {170: improved_immolate_conflagrate}

# Balance pass, 26 Dec 2026 (James approved the list from the combat sim). Numbers the tooltips spell out themselves; the ones
# they read from the spell follow tuning_rows.py (tuning.py). Server side: sql/enchants/496-balance-numbers.sql.
def swap(old, new):
    return lambda client_text: replace_once(client_text, old, new)


# The elemental Smashes take Thunder Clap's 12% of attack power, on every rank.
SMASHES = [*range(907380, 907389), *range(907400, 907409), *range(907420, 907429), *range(907440, 907449),
           *range(907460, 907469), *range(907480, 907489)]
TEXTS.update({spell: {170: swap('dealing $s1 ', 'dealing ${$m1+$AP*0.12} ')} for spell in SMASHES})
TEXTS.update({spell: {170: swap('$AP*0.5', '$AP*0.25')} for spell in range(289090, 289096)})  # Fracture
TEXTS.update({spell: {170: swap('$AP*0.3+$SP*0.3', '$AP*0.45+$SP*0.45')} for spell in range(280230, 280235)})  # Sever
TEXTS[272624] = {170: swap('0.0935', '0.04675')}  # Molten Earth
TEXTS[957810] = {170: swap('by 1%', 'by 2%')}  # Genesis: its healing
TEXTS[1134989] = {170: swap('by 3%', 'by 6%')}  # Protection Mastery: its damage taken
TEXTS[916934] = {170: swap('by 1 Rage', 'by 2 Rage')}  # Ferocity
# Round two, 26 Dec 2026: the shares of sql/enchants/500-balance-round-two.sql.
def swap_all(*edits):
    """Every edit at once, wherever its old words stand, so no new number is taken for an old one."""
    def edit(client_text):
        for old, _ in edits:
            assert old in client_text, f'{old!r} is not in the client text'
        new = dict(edits)
        return re.sub('|'.join(re.escape(old) for old in sorted(new, key=len, reverse=True)),
                      lambda match: new[match.group()], client_text)
    return edit


ARCANE_SHOTS = [3044, *range(14281, 14288), 27019, 49044, 49045]
TEXTS.update({spell: {170: swap('$RAP*0.15', '$RAP*0.1875')} for spell in ARCANE_SHOTS})
TEXTS.update({spell: {170: swap_all(('$SP*0.46', '$SP*0.598'), ('$AP*0.299', '$AP*0.3887'), ('$SP*0.02', '$SP*0.026'),
                                    ('$AP*0.013', '$AP*0.0169'))} for spell in [276743, *range(276763, 276774)]})  # Arctis
TEXTS.update({spell: {170: swap_all(('$sps*0.5', '$sps*0.75'), ('$AP*0.2', '$AP*0.3'), ('$sp*0.2', '$sp*0.3'),
                                    ('$ap*0.1', '$ap*0.15'))} for spell in range(280971, 280980)})  # Gaze of C'Thun
TEXTS[280970] = {170: swap_all(('$sps*0.625', '$sps*0.9375'), ('$AP*0.25', '$AP*0.375'), ('$sp*0.25', '$sp*0.375'),
                               ('$ap*0.125', '$ap*0.1875'))}  # its rank 1
TEXTS.update({spell: {170: swap('($AP+$SP)*0.12', '($AP+$SP)*0.174')}
              for spell in [284559, *range(286054, 286061)]})  # Razorlash
TEXTS[284920] = {170: swap_all(('0.20*$AP', '0.26*$AP'), ('0.20*$SP', '0.26*$SP'))}  # Bone Toss
TEXTS.update({spell: {170: swap_all(('0.14*$AP', '0.182*$AP'), ('0.14*$SP', '0.182*$SP'))}
              for spell in range(286422, 286428)})
TEXTS[285309] = {170: swap_all(('*2.25', '*3.375'), ('$BH*0.2660125', '$BH*0.399'), ('$AP*0.12', '$AP*0.18'))}  # Cleric's Light
TEXTS.update({spell: {170: swap_all(('$SP*0.135', '$SP*0.081'), ('$AP*0.135', '$AP*0.081'))}
              for spell in [285647, *range(285652, 285661)]})  # Mechanical Arm
TEXTS.update({spell: {170: swap('$RAP*.3', '$RAP*0.48'), 187: swap('$RAP*.3', '$RAP*0.48')}
              for spell in range(289330, 289337)})  # Snapseed
TEXTS.update({spell: {170: swap_all(('$SP*0.4285', '$SP*0.857'), ('$AP*0.278525', '$AP*0.55705'))}
              for spell in [274171, 274174]})  # Shadow Lance and its talent Fingers of Death
TEXTS[272806] = {170: swap('($PL-60)*9', '($PL-60)*27')}  # Shadow Nova
TEXTS.update({spell: {170: swap('115%', '$s2%')} for spell in [271781, *range(271785, 271791)]})  # Titanic Mutilate's hits
TEXTS.update({spell: {170: swap('for $s1', 'for ${$m1+$BH*0.15}')} for spell in [760106, *range(760134, 760142)]})  # Light of Dawn
TEXTS[273597] = {170: swap('once every 16 sec', 'once every 8 sec')}  # Southpaw Strike
TEXTS[984828] = {187: swap('Causes damage', 'Bleeds, growing with your attack power,')}  # Barbed Shot
TEXTS[2304587] = {187: swap('Causes damage', 'Bleeds, growing with your attack power,')}  # the Legendary's
# The worldforged Rare "Power" buffs count double (patches/G2-spell-tuning.ps1).
for power, edits in {781000: [('Grants 10', 'Grants 20'), ('${1*$PL}', '${2*$PL}')],
                     781300: [('4% base', '8% base'), ('0.4*1', '0.8*1')],
                     781600: [('1.7*1', '3.4*1'), ('0.3*1', '0.6*1')],
                     781900: [('by 2%', 'by 4%')], 782200: [('by 3%', 'by 6%')], 782500: [('by 3%', 'by 6%')],
                     782800: [('by 2%', 'by 4%')], 783100: [('by 3%', 'by 6%'), ('by 2%', 'by 4%')]}.items():
    def doubled(client_text, edits=edits):
        for old, new in edits:
            client_text = replace_once(client_text, old, new)
        return client_text
    TEXTS[power] = {170: doubled}

# Faults the test-server sweep confirmed, 26 Dec 2026. Server side: sql/enchants/497-confirmed-faults.sql.
# Conduit: ranks 2 to 11 named rank 1's damage.
TEXTS.update({spell: {col: swap('$278407m1+$278407ppl1', f'${hit}m1+${hit}ppl1') for col in (170, 187)}
    for spell, hit in zip(range(278597, 278607), range(278482, 278492))})
# Their text gave every tick the share of the whole channel.
TEXTS.update({spell: {170: swap('$sp*1.44+$ap*0.93', '$sp*0.144+$ap*0.093')}
    for spell in (902186, *range(902205, 902210))})  # Beam of Hatred
# Ray of Frost: the text read the number of the slow, not of the damage.
TEXTS[984513] = {170: swap_all(('0.7475*$AP+1.15*$SP*5', '0.1495*$AP+0.23*$SP'),
                               ('$984514m1+$984514ppl1', '$984514m3+$984514ppl3'))}
TEXTS[84675] = {170: swap('have a chance', 'have a 15% chance')}  # Enforcer
# Viper Sting deals no damage: these raise the mana it drains.
TEXTS[90496] = {170: 'Your Viper Sting drains 2% more mana.'}
TEXTS[90497] = {170: 'Your Viper Sting drains 3% more mana.'}

# Troll Sweat's reward and Caltrops' gear share, 26 Dec 2026 (James). Server side: sql/enchants/498-troll-sweat-caltrops.sql.
def troll_sweat_reward(client_text):
    client_text = replace_once(client_text, 'Killing a player gives', 'Killing a player who is worth honor gives')
    return replace_once(client_text, 'Accumulate enough sweat and reap the rewards.',
                        'With 10 or more stacks, each kill that yields experience or honor heals you for 10% of your '
                        'health. This can happen once every 10 sec.')


TEXTS.update({spell: {170: troll_sweat_reward} for spell in (982870, 284972, 1588582)})


def caltrops_strikes(client_text):
    client_text = replace_once(client_text, '$RAP*.25+$SP*0.12', '$AP*.005+$SP*0.0025')
    return replace_once(client_text, 'Physical damage and', 'Physical damage twice a second from each trap they touch, and')


TEXTS[280745] = {170: caltrops_strikes}

# Abilities that Mystic Enchants hand over, 26 Dec 2026. Server side: sql/enchants/506-abilities-handed-over.sql.
TEXTS[92490] = {170: swap('dealing $s1 Frost', 'dealing $92279s1 Frost')}  # Totemic Shatter: Frigid Rain

# Two enchant cuts, 26 Dec 2026: the shares of sql/enchants/511-two-enchant-cuts.sql and patch H4.
TEXTS[978862] = {170: swap_all(('$SP*0.72', '$SP*0.15'), ('$RAP*0.72', '$RAP*0.15'))}  # Arcane Bullet
TEXTS.update({spell: {170: swap_all(('$SP*0.648', '$SP*0.15'), ('$RAP*0.648', '$RAP*0.15'))}
              for spell in range(978863, 978871)})
TEXTS[978624] = {170: swap('${$RAP*0.20+$m1}', '${$978862m1+($SP*0.15)+($RAP*0.15)}')}  # as the enchant shows it
TEXTS[984170] = {170: swap_all(('$984171m1+$984171ppl1+0.47*$AP+0.47*$SP', '$PL*25/60+0.05*$AP+0.05*$SP'),
                               ('activate the Emberstorm Capstone,', 'take 1 sec off Chaos Bolt, Chaos Burn and Chaos Meteor,'))}

# Three enchant cuts, 26 Dec 2026: the numbers that the texts spell out. The rest follow client-patch/tuning_rows.py.
TEXTS[965858] = {170: swap('reduced by 3 seconds', 'reduced by 1 second')}  # Holy Ascension
TEXTS[965859] = {column: swap('50% (25% to players)', '25%') for column in (170, 187)}
TEXTS[966252] = {column: swap('increased by 50%', 'increased by 25%') for column in (170, 187)}
TEXTS[983843] = {187: swap('$s1% ($s2% vs players)', '$983844s1% ($983844s2% vs players)')}  # each enemy hit gives Divine Power

# Heavyweight's Crush, 26 Dec 2026: the tooltip added one level's growth on top of the number (977703,
# client-patch/tuning_rows.py), which the buff's text and the server don't.
TEXTS[977706] = {170: swap('${$977703m1+$977703ppl1}%', '$977703s1%')}

# Three more, James 26 Dec 2026: Wind Rager, Curse of Arugal and Thunder Slam. Shares from sql/enchants/521.
WIND_STRIKES = [978945, 978946, 978947, *range(979920, 979941)]
TEXTS.update({spell: {170: swap('0.54*$AP', '0.15*$AP')} for spell in WIND_STRIKES})
HURRICANE_STRIKES = [983982, 983983, 983984, *range(984046, 984050), *range(984073, 984077), *range(984083, 984087)]
TEXTS.update({spell: {170: swap_all(('${0.9*', '${(0.25*'), ('+0.9*SP}', '+0.25*$SP}') if spell in
                                    (983983, *range(984073, 984077)) else ('+0.9*$', '+0.25*$'))}
              for spell in HURRICANE_STRIKES})
TORNADO = swap('${(($878939m1)+0.2*$AP)+0.18*$SP}', '${8*(3+$PL*0.5)+0.1*$AP+0.09*$SP}')  # eight hits
TEXTS[978939] = {column: TORNADO for column in (170, 187)}
TEXTS[878939] = {column: swap('8*($m1+0.2*$AP)+$m1+0.2*$SP', '8*(3+$PL*0.5)+0.1*$AP+0.09*$SP') for column in (170, 187)}
# The Reborn tornado reads its own hit, not the one that was cut.
TEXTS.update({spell: {column: swap('$878939m1', '$1574142m1') for column in (170, 187)} for spell in (1574119, 1574171)})
# The server counts the levels above 24; written out, so no renderer adds them twice.
GIFT = ('$982812m1+$982812ppl1+$SP*0.066+$AP*0.066', '2+($PL-24)*0.42+$SP*0.0165+$AP*0.0165')
TEXTS[982812] = {column: swap(*GIFT) for column in (170, 187)}  # Arugal's Gift
TEXTS[982811] = {170: swap_all(GIFT, ('Shadow damage over $982812d.', 'Shadow damage every $982812t1 sec for $982812d.'))}

# Warden of Demonreach's barrage: a missile deals 20% of the Fuego or Arctis, the text read its own data's 1%.
TEXTS.update({spell: {column: swap('each dealing $s1%', 'each dealing 20%') for column in (170, 187)}
              for spell in (997404, 997405)})

# Fourteen enchant cuts (James, 26 Dec 2026): the parts of the texts that don't follow client-patch/tuning_rows.py.
# The shares are the ones in sql/enchants/522-every-rank-counts.sql.
TEXTS[954253] = {170: swap('by 5 seconds', 'by 3 seconds')}  # Dragon Fury
TEXTS[954289] = {column: swap(' (10% vs players)', '') for column in (170, 187)}  # Draconic Might
TEXTS.update({spell: {170: swap('*0.864}', '*0.15}')} for spell in (954250, *range(954716, 954721))})  # Dragon Roar
TEXTS.update({spell: {column: swap(' ($s3% versus players)', '') for column in columns}
              for spell, columns in {997401: (170, 187), 997403: (170, 187), 984666: (170,)}.items()})
TEXTS.update({spell: {170: swap('*0.06}', '*0.036}')}
              for spell in (92584, *range(94064, 94071), 283006, *range(286153, 286160))})  # Venom Belch
TEXTS[997177] = {170: swap('$s1 Shadow', '${$m1+($SP+$AP)*0.04} to ${$M1+($SP+$AP)*0.04} Shadow'),  # Shattered Veil
                 187: swap('$S1 Shadow', '${$m1+($SP+$AP)*0.04} to ${$M1+($SP+$AP)*0.04} Shadow')}
TEXTS.update({spell: {170: swap('*1.05153}', '*0.68}')} for spell in (1569556, *range(1569560, 1569566))})  # Frost Bomb
TEXTS.update({spell: {170: swap('*0.06375}', '*0.016}'), 187: swap('$285446s1', f'${{${hit}m1+($SP+$AP)*0.016}}')}
              for spell, hit in {285444: 285446, 285456: 285450, 285457: 285451, 285458: 285452}.items()})  # Hammerstorm
KNIFE = ('($SP*0.08379)+($AP*0.08379)', '($SP*0.063)+($AP*0.063)')
TEXTS.update({spell: {170: swap(*KNIFE), 187: swap(f'${hit}s1', f'${{${hit}m1+($SP+$AP)*0.063}}')}
              for spell, hit in {285915: 285916, 285918: 285922, 285919: 285923, 285920: 285924,
                                 285921: 285925}.items()})  # Knifestorm
TEXTS.update({spell: {column: swap(f'${hit}s1', f'${{${hit}m1+$SP*0.09}}') for column in (170, 187)}
              for spell, hit in {286201: 286207, 286203: 286208, 286204: 286209, 286205: 286210,
                                 286206: 286213}.items()})  # Localized Storm

# Weak shots, hits and enchants raised (James, 27 Dec 2026): the shares that the texts spell out. The shares are the
# ones in sql/enchants/513-weak-shares-raised.sql, the other numbers are in client-patch/tuning_rows.py.
TEXTS.update({spell: {170: swap_all(('$SP*0.21', '$SP*0.273'), ('$RAP*0.21', '$RAP*0.273'))}
              for spell in range(284908, 284919)})  # Oil Dipped Arrow
TEXTS[2643] = {170: swap('$s2% weapon damage', '$s2% weapon damage plus ${$RAP*0.44}')}  # Multi-Shot
TEXTS.update({spell: {170: swap('plus $s1', 'plus ${$m1+$RAP*0.44}')}
              for spell in (14288, 14289, 14290, 25294, 27021, 49047, 49048)})
TEXTS[57755] = {170: swap('$AP*.50', '$AP*1.25')}  # Heroic Throw
TEXTS.update({spell: {170: swap_all(('0.338*$AP', '0.507*$AP'), ('0.52*$SPS', '0.78*$SPS'))}
              for spell in (277900, 277913, 277914, 277915)})  # Entropy
TEXTS.update({spell: {170: swap_all(('$SP*0.325', '$SP*0.52'), ('$AP*0.21', '$AP*0.336'))}
              for spell in (274977, *range(274991, 275000))})  # Astral Flare
TEXTS.update({spell: {170: swap_all(('$SP*0.15', '$SP*0.21'), ('$RAP*0.15', '$RAP*0.21'))}
              for spell in range(280425, 280431)})  # Gravity Bomb
TEXTS[986409] = {170: swap('by 100% (50% with', 'by 350% (175% with')}  # Frenzied Growth

# The final balance pass (James, 27 Dec 2026): the numbers that the texts spell out. The shares are the ones in
# sql/enchants/514-final-pass-shares.sql, the rest is in patches/I9-final-pass-changes.ps1.
TEXTS.update({spell: {170: swap_all(('causing 65% of', 'causing 49% of'), ('into 65% of', 'into 49% of'))}
              for spell in range(913070, 913080)})  # Frozen Execution
TEXTS.update({spell: {170: swap_all(('$SP*0.398328', '$SP*0.2788'), ('$AP*0.258888', '$AP*0.1812'))}
              for spell in (274357, *range(274397, 274406))})  # Devil's Ignition
TEXTS.update({spell: {170: swap('0.064064', '0.0897')} for spell in (276995, *range(276997, 277003))})  # Shadow Mend
TEXTS.update({spell: {170: swap_all(('$BH*0.13247', '$BH*0.2384'), ('$AP*0.006)', '$AP*0.0108)'),
                                    ('$BH*0.02586', '$BH*0.0465'), ('$AP*0.06)', '$AP*0.108)'))}
              for spell in (285228, *range(286450, 286463))})  # Potion Toss
TEXTS.update({spell: {170: swap_all(('$RAP*0.4', '$RAP*0.8'), ('$spfi*.4', '$spfi*.8'))}
              for spell in range(289140, 289146)})  # Rocket Launcher
TEXTS.update({spell: {170: swap_all(('$SP*0.121', '$SP*0.1815'), ('$AP*0.079', '$AP*0.1185'))}
              for spell in (275796, *range(275805, 275817))})  # Shadow Missiles
MAYHEM = [('$SP*0.1495)+($AP*0.097175', '$SP*0.299)+($AP*0.19435'), ('$SP*0.299)+($AP*0.19435', '$SP*0.598)+($AP*0.3887'),
          ('$SP*0.4485)+($AP*0.291525', '$SP*0.897)+($AP*0.58305'), ('$SP*0.598)+($AP*0.3887', '$SP*1.196)+($AP*0.7774'),
          ('$SP*0.7475)+($AP*0.485875', '$SP*1.495)+($AP*0.97175')]
TEXTS.update({spell: {170: swap_all(*reversed(MAYHEM))} for spell in (285018, *range(285020, 285025))})  # Mayhem
# Its two copies also compared themselves with Soul Fire, which no longer holds.
TEXTS.update({spell: {170: swap_all(*reversed(MAYHEM), (
    'At 5 combo points, Mayhem deals 30% more damage than Soul Fire and uses its modifiers.',
    'This uses Soul Fire modifiers.'))} for spell in (*range(982941, 982947), *range(1588745, 1588751))})
# Three weak abilities raised (27 Dec 2026): the shares that the texts spell out. The server's are in sql/enchants/272,
# 275 and 547-cauterizing-fire-heal.sql, the other numbers are in client-patch/tuning_rows.py.
TEXTS.update({spell: {170: swap_all(('$SP*0.2856', '$SP*0.4284'), ('$AP*0.18564', '$AP*0.27846'))}
              for spell in (274732, *range(274743, 274756))})  # Energy Bolt
TEXTS.update({spell: {170: swap_all(('$ap*0.078', '$ap*0.117'), ('$sp*0.12', '$sp*0.18'))}
              for spell in range(275434, 275447)})  # Divine Missiles
# Ranks 4 and 5 named each other's missile; the server fires the right one (sql/enchants/273-wave2-data-14-spells.sql).
TEXTS.update({spell: {170: swap_all(('$ap*0.078', '$ap*0.117'), ('$sp*0.12', '$sp*0.18'), (f'${old}m1', f'${new}m1'),
                                    (f'${old}ppl1', f'${new}ppl1'))}
              for spell, old, new in ((275437, 275451, 275452), (275438, 275452, 275451))})
TEXTS.update({spell: {170: swap(f'${heal}s1 Radiant', f'${{${heal}m1+$BH*0.6}} to ${{${heal}M1+$BH*0.6}} Radiant')}
              for spell, heal in zip((271205, *range(271213, 271228)),
                                     (271212, *range(271235, 271264, 2)))})  # Cauterizing Fire
# Three texts that named the wrong spell or a broken number (sql/enchants/528-gear-shares-and-ranks.sql).
TEXTS[1579429] = {170: swap('$1570530m1', '$1579430m1')}  # Kingsbane: the damage of its own ticks
TEXTS[954048] = {170: swap('$AP*0.0434 + $SP*0.0667', '$AP*0.0282 + $SP*0.0434')}  # Overloaded Froststorm, 65%
TEXTS[954049] = {170: swap('$AP*0.71 + $SP*0.11', '$AP*0.142 + $SP*0.022')}  # Astral Tempest, a fifth
TEXTS[92442] = {170: swap_all(('0.0.41', '0.041'), ('0.0.12', '0.012'))}  # Fiery Trail
TEXTS.update({spell: {170: swap('${$m1+0+$SP*0.075+$AP*0.0488}', '${($m1+$SP*0.075+$AP*0.0488)*6}'),
                      187: swap('$s1', '${$m1+$SP*0.075+$AP*0.0488}')}
              for spell in (990021, *range(990290, 990296))})  # Insect Swarm (Plague): all six ticks
# Pure Shadow: two stacks, for balance (sql/enchants/446-review-batch126.sql).
TEXTS[977715] = {170: swap('Stacks up to 10 times', 'Stacks up to 2 times')}
TEXTS[977925] = {170: swap('Seed of Corruption by 20%', 'Seed of Corruption by 10%')}  # Growing Corruption's second version
# Bone Arrow: the chance James chose (sql/enchants/530-bone-arrow-rapid-killing.sql).
TEXTS.update({spell: {170: swap('with a chance to trigger your Rapid Killing', 'with a 20% chance to trigger your Rapid Killing')}
              for spell in (284879, *range(286188, 286195))})
# Servant of the Old Gods: 40%, for balance (patches/I8-last-silent-pieces.ps1).
TEXTS[278113] = {170: swap('${$m1+$PL*15+($SP+$AP)}', '${($m1+$PL*15+$SP+$AP)*0.4}')}
# Two limits James chose (sql/enchants/542-modifier-copies.sql, patches/J7-wave-of-despair-corruption.ps1); patch J9
# makes the Corruption from Seed of Corruption as short.
TEXTS[283922] = {170: swap("Seed of Corruption's explosion applies Corruption to targets it hits.",
                           "Seed of Corruption's explosion and Wave of Despair apply Corruption to targets they hit "
                           'for 6 sec.')}
TEXTS[273056] = {170: swap_all(
    ('have a chance to unleash lightning,', 'have a chance, at most once every 0.5 sec, to unleash lightning,'),
    ('$PL*1.2+', '$PL*0.72+'), ('$SP*0.08', '$SP*0.048'), ('$AP*0.08', '$AP*0.048'), ('$PL*2.2+$m1', '$PL*1.32+6'),
    ('$SP*0.02', '$SP*0.012'), ('$AP*0.02', '$AP*0.012'))}  # Stormbringer
# Three Legendary enchants that went off on almost every hit (sql/enchants/015-runaway-procs.sql).
TEXTS[965500] = {field: swap('spells have a chance to strike', 'spells have a chance, at most once every 4 sec, to strike')
                 for field in (170, 187)}  # Stormbringer
TEXTS[84512] = {170: swap('have a chance to call forth', 'have a chance, at most once every 4 sec, to call forth')}
TEXTS[84508] = {170: swap('chance to exorcise your target,', 'chance, at most once every 2 sec, to exorcise your target,')}
# Texts that the last comparison with the server found wrong (27 Dec 2026): each read the wrong part of its spell, or
# counted one level of growth too many.
TEXTS.update({spell: {170: swap_all(('dealing ${($m1)', 'dealing ${($m2+$ppl2)'),
                                    ('additional ${($m1)', 'additional ${($1590293m1+$1590293ppl1)'))}
              for spell in (1590292, 1590294, 1590295, 1590296)})  # Chaos Burn
TEXTS[982726] = {170: swap('causing $s1 Frost damage', 'causing $s2 Frost damage')}  # Hydricles
TEXTS[283449] = {170: swap('$PL*3+$283450m1', '($PL-1)*3+$283450m1')}  # Scattered Burst
TEXTS[1588893] = {170: swap('$PL*1.5+$1588894m2', '$1588894ppl2+$1588894m2')}  # Shredding Shot
# Higher ranks that still named shares the server does not use, or another rank's Mushroom.
TEXTS.update({spell: {170: swap('($SP+$RAP)*1.4', '($SP+$RAP)*0.7')} for spell in range(417812, 417816)})  # Flare Strike
TEXTS.update({spell: {170: swap('$spfi*0.34364', '$spfi*0.3124')} for spell in range(281071, 281076)})  # Pillar of Flame
TEXTS.update({spell: {170: swap_all(('$spn*.2+$AP*0.13', '$spn*.12+$AP*0.08'), ('$807153t1', '$281097t1'),
                                    ('$504543m1', '$281099m1'), ('$spn*.25', '$spn*.2'))}
              for spell in range(281091, 281097)})  # Spore
# A helper's text that still named old shares (Divine Missiles, one missile).
TEXTS.update({spell: {170: swap('$ap*0.0835673+$sp*0.128565', '$ap*0.117+$sp*0.18')} for spell in range(275448, 275461)})
# The full check of every piece (27 Dec 2026): cuts whose numbers a text spells out. The numbers themselves are in
# tuning_rows.py, the shares of spell and attack power beside each spell, the rules in sql/enchants/549-full-check-cuts.sql.
TEXTS[270766] = {170: swap_all(('have a chance', 'have a 15% chance'), ('$PL*3.5', '$PL*2.45'), ('$SP*0.09', '$SP*0.063'),
                               ('$AP*0.09', '$AP*0.063'), ('$PL*1+', '$PL*0.7+'), ('$SP*0.05', '$SP*0.035'),
                               ('$AP*0.0325', '$AP*0.02275'))}  # Purification By Light
TEXTS[277180] = {170: swap_all(('$PL*2.5', '$PL*0.875'), ('$SP*0.1', '$SP*0.035'),
                               ('$AP*0.065', '$AP*0.02275'))}  # Cataclysmic Sundering
TEXTS[284689] = {170: swap_all(('$PL*1.25', '$PL*1.0625'), ('$SP*0.25', '$SP*0.2125'), ('$AP*0.25', '$AP*0.2125'),
                               ('$PL*0.625', '$PL*0.53125'), ('$SP*0.0625', '$SP*0.053125'),
                               ('$AP*0.0625', '$AP*0.053125'))}  # Fiery Bash
TEXTS[84459] = {170: swap('your Victory Rush heals for 50% less.',
                          'your Victory Rush heals for 50% less, and your Victory Rush and Battle Charge deal 55% less '
                          'damage.')}  # Battle Fervor
TEXTS[102214] = {170: swap('100% of initial heal', '65% of initial heal')}  # Shining Beacon
SHIELD_STRIKES = (978533, *range(978901, 978908))
TEXTS.update({spell: {170: swap_all(*((f'${{$m2+(0.82*$AP)+(($b2*1)+$AP*0.04*{points})}}',
                                       f'${{($m2+(0.82*$AP)+(($b2*1)+$AP*0.04*{points}))*0.6}}')
                                      for points in range(1, 6)))} for spell in SHIELD_STRIKES})  # Hoplite
# Raises from the same check (sql/enchants/551-full-check-raises.sql).
TEXTS[978703] = {field: swap('${$PL * 1}', '${$PL * 3}') for field in (170, 187)}  # Twisted Mind
TEXTS[81158] = {170: swap('but deals 30% reduced damage', 'and it deals 10% increased damage'),
                187: swap('but deals reduced damage', 'and it deals increased damage')}  # Avatar of Earth
TEXTS[978713] = {170: swap('critical strike chance by 7%', 'critical strike chance by 15%')}  # Good Fortune
TEXTS[275462] = {170: swap('causing them to deal Divine damage.',
                           'causing them to deal Divine damage and 12% more damage.')}  # Arcane Divinity
TEXTS[275749] = {170: swap('$PL*0.75+($SP+$AP)*0.075', '$PL*1.5+($SP+$AP)*0.15')}  # Lycan Claws
TEXTS[275761] = {170: swap('$PL*0.75+($SP+$AP)*0.075', '$PL*1.5+($SP+$AP)*0.15')}
TEXTS[978715] = {187: swap('chance increased by 7%', 'chance increased by 15%')}
# What these need to work, in words: the game adds its own "Requires" line to a talent, but a Mystic Enchant is shown by
# its scroll, which quotes the description alone. The rules are the server's own (stances and shield or dagger in its data).
def also_says(sentence):
    """The sentence as a last line, before any tooltip the text embeds."""
    def edit(client_text):
        body, embed, rest = client_text.partition('@s:')
        return body.rstrip() + '\r\n\r\n' + sentence + ('\r\n' + embed + rest if embed else '')
    return edit


TEXTS[276007] = {170: also_says('Works only in Frost Presence or Mana-Forged Barrier.')}  # Bitter Cold
TEXTS[276308] = {170: also_says('Works only in Defensive Stance, Righteous Fury, Frost Presence, Mana-Forged Barrier or '
                                'Dark Apotheosis.')}  # Violent Combo
TEXTS[274318] = {170: also_says('Requires a shield.')}  # Phalanx Strike
TEXTS[274681] = {170: also_says('Requires a dagger.')}  # Elemental Daggers

# Two weak builds raised (sql/enchants/552-gutripper-storm-archer-raises.sql). Disembowel's own ranks are in racials.py.
TEXTS.update({spell: {170: swap_all((')*5} damage', ')*12.5} damage'))} for spell in range(947470, 947482)})
TEXTS.update({spell: {170: swap_all((')*3} damage', ')*7.5} damage'))} for spell in range(1572620, 1572632)})
TEXTS[277863] = {170: lambda client_text: client_text.rstrip().replace('chance grant', 'chance to grant') + (
    ' It also makes your Lava Burst, Chain Lightning and Lightning Bolt deal 200% more damage to monsters for 4 sec.')}
# Tactical Mastery, every rank (James, 28 Dec 2026: say clearly where it can be used). The old first line, "Requires a
# Single Two-Handed or One-Handed Weapon", named no stance and read as if two one-handers did not count. The stagger
# alone stops with Titan's Grip, Touched by the Light and the Spirit path (patches/K2-tactical-mastery-shield.ps1).
# Gladiator Stance (1180851) shares Defensive Stance's form and says so in its own text, hence no "only" here.
TACTICAL_MASTERY_WHERE = ('Works in |cffFFFFFFDefensive Stance, Righteous Fury or Frost Presence|r, with a two-handed '
                          'weapon, one one-handed weapon or two one-handed weapons. Gives nothing while you have a '
                          '|cffFFFFFFshield|r equipped.')
TEXTS.update({spell: {170: swap_all(
    ('Requires a |cffFFFFFFSingle Two-Handed or One-Handed Weapon|r.', TACTICAL_MASTERY_WHERE),
    ("Does not work with Titan's Grip", "The stagger does not work with Titan's Grip"))}
              for spell in (12295, 12676, 12677)})
