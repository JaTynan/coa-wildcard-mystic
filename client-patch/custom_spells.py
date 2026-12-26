#!/usr/bin/env python3
"""Our own spells (buff icons for server-side features): the same row goes into the client's Spell.dbc (patch-ZZW.MPQ,
via build_client_patch.py and racials_off_gcd.py) and the server's spell_dbc table (sql/enchants/150-custom-spells.sql).

Usage: python3 custom_spells.py <Spell.dbc>   prints the SQL for sql/enchants/150-custom-spells.sql.
IDs 9990001 and up are free in the client's spell list.
"""
import struct
import sys

PLAINSRUNNING = 9990001
BLOODRUSH = 9990002
BLOODRUSH_SPEED = 9990003
AMBUSH = 9990004
VOODOO = 9990005
VOODOO_BURST = 9990006
VOODOO_COOLDOWN = 9990007
RADIANT = 9990008
BARRIER_SHIELD = 9990009
BARRIER_PENALTY = 9990010
BARRIER_MINDSET = 9990011
ANGLERS_BOUNTY = 9990111           # Angler's Bounty: the city buff a master trophy hand-in gives (anglers.py)
SEAFARER = 9990112                 # Seafarer's Cloak, on equip: faster swimming and water breathing
MASTER_ANGLER = 9990113            # Mark of the Master Angler, on use: attack power and spell damage for 20 sec
MASTER_ANGLER_HEALING = 9990114    # hidden, cast with it: the healing half of its spell power
ZONE_LURE = 9990115                # a zone lure, on use: +50 fishing for 10 min in its own zone (angler_tackle.py)
TOSS_BAIT = 9990116                # a zone bait, on use: raises a fish school in open water nearby
PREPARE_BAIT = 9990117             # spellbook: 5 of the zone's common fish into its bait
STORMCALLER_LURE = 9990118         # Stormcaller's Lure, on use: +50 fishing for 10 min anywhere (leviathan_tide.py)
QUICK_BITES = range(9990119, 9990124)  # the quick bites' food (sashimi.py): the cooked fish's health over 10 sec
SASHIMI = range(9990124, 9990128)      # the sashimi's Well Fed: 1.5 times the cooked dish's buff for 15 min
SASHIMI_CRAFTS = range(9990128, 9990137)  # Cooking, no fire: the 9 recipes, in sashimi.RECIPES order
TACKLE_BOX = 9990137               # Tackle Box, on use: the server rolls what is inside (angler_bounty.py)
PHASE_MARK = 9990109              # Phaseblade's mark: the enemy deals 3% less damage per stack until popped (James 19 Dec)
MARK_BURST = 9990110              # popping a Phase Mark: Arcane damage from attack or spell power (the server sets it)
BARRIER_LOOK = 9990108            # hidden: the Barrier's shield look, moved off the stance (Vanguard's ward wears it instead)
POWER_SURGE = 9990012
# Spellbook entries for the signature racials (patches/62-racial-spellbook.ps1 teaches them): passive, they do nothing
# themselves; hovering one explains the racial.
BOOK_PLAINSRUNNING = 9990013
BOOK_BLOODRUSH = 9990014
BOOK_AMBUSH = 9990015
BOOK_VOODOO = 9990016
BOOK_RADIANT = 9990017
# Mystic Enchant helpers (sql/enchants/150 carries the server rows; scripts in mystic-enchants-scripts.patch)
TEMPORAL_STORE = 9990018    # Temporal Shift: a cancelled Temporal Blast's cast time, taken off the next one
HOT_HANDS_MARK = 9990019    # Hot Hands: +8% spell crit for the Mage whose Living Bomb is on the target
ABYSSAL_HUNGER = 9990020    # Feeding the Abyss: the hidden physical absorb that stores damage for Life Tap
SURGEONS_OATH = 9990021     # Dark Surgeon: 30% less healing taken
RESONANCE_PENALTY = {9990022: 28, 9990023: 88, 9990024: 76, 9990025: 84}  # Legacy of the Arcanist: Arcane, Fire,
# Frost and Nature Resonance lower the other three elements' damage by 30% (school masks of those three)
HIDDEN = 0x80000080  # can't be cancelled, and not shown on the buff bar
APOSTATE_HOLY_FIRE_HIT = 9990026  # Cauterizing Flames: Flames of the Apostate gives Holy Fire 6% more hit chance
SPELLMOD_RESIST_MISS_CHANCE = 16
# Undead Grave Defiance (patches/72-racial-grave-defiance.ps1)
GRAVE_DEFIANCE = 9990027           # below 35% health: stacks = bonus damage and healing in percent
GRAVE_DEFIANCE_COOLDOWN = 9990028  # a debuff for 1 min after the bonus ends
GRAVE_GHOUL = 9990029              # risen as a ghoul for 10 sec
GRAVE_GHOUL_COOLDOWN = 9990030     # retired (21 November): the old 10 min debuff, kept so worn copies load and go
BOOK_GRAVE_DEFIANCE = 9990031      # its spellbook entry
TRANSFORM = 56                     # aura: look like the creature in misc
RISEN_ALLY = 30230                 # Raise Ally's ghoul (creature), so the same four ghoul models
NO_IMMUNITIES = 0x20000000         # Attributes: shows over a shapeshift form's model too; immunities (Divine Shield, Ice
                                   # Block) don't strip it
DEBUFF = 0x04000000                # Attributes: shown and treated as a debuff (the stock Sated and Forbearance)
KEPT_THROUGH_DEATH = 0x00100000    # AttributesEx3 (column 7): death doesn't remove it
# Human Spellsword (patches/73-racial-spellsword.ps1): the server sets every amount
SPELLSWORD = 9990032               # the buff: at work
SPELLSWORD_IDLE = 9990033          # the buff when the build converts power, critical strike and hit already
SPELLSWORD_SPELL_POWER = 9990034   # hidden: spell damage, spell healing
SPELLSWORD_ATTACK_POWER = 9990035  # hidden: melee, ranged attack power
SPELLSWORD_SPELL_RATINGS = 9990036  # hidden: spell critical strike rating, spell hit rating
SPELLSWORD_MELEE_CRIT = 9990037    # hidden: melee, ranged critical strike rating
SPELLSWORD_MELEE_HIT = 9990038     # hidden: melee, ranged hit rating
BOOK_SPELLSWORD = 9990039          # its spellbook entry
MOD_DAMAGE_DONE, MOD_ATTACK_POWER, MOD_RANGED_ATTACK_POWER, MOD_HEALING_DONE, MOD_RATING = 13, 99, 124, 135, 189
CR_HIT_MELEE, CR_HIT_RANGED, CR_HIT_SPELL, CR_CRIT_MELEE, CR_CRIT_RANGED, CR_CRIT_SPELL = 5, 6, 7, 8, 9, 10
# Gnome Overclock (patches/74-racial-overclock.ps1)
OVERCLOCK = 9990040                # +5% maximum mana, rage and energy
OVERCLOCK_RUNIC = 9990041          # hidden: +5% maximum runic power
OVERCLOCK_STEPS = 9990042          # stacks = steps: costs 1% less, blood and unholy runes 1% faster per step
OVERCLOCK_STEPS_FROST = 9990043    # hidden, same stacks: frost runes 1% faster per step
OVERCLOCK_ESCAPE = 9990044         # Escape Artist: +60% movement speed for 3 sec
BOOK_OVERCLOCK = 9990045           # its spellbook entry
MOD_POWER_REGEN_PERCENT, MOD_INCREASE_ENERGY_PERCENT = 110, 132
POWER_MANA, POWER_RAGE, POWER_ENERGY, POWER_RUNE, POWER_RUNIC_POWER = 0, 1, 3, 5, 6
RUNE_BLOOD, RUNE_UNHOLY, RUNE_FROST = 0, 1, 2
# Blood Elf Arcane Hunger (patches/75-racial-arcane-hunger.ps1)
ARCANE_HUNGER = 9990046            # stacks: +1.5% damage and healing done (the server sets it), +2% ability costs each
BOOK_ARCANE_HUNGER = 9990047       # its spellbook entry
ARCANE_HUNGER_WARD = 9990048       # hidden: 0.5% less damage taken per stack (the server sets it)
# Dwarf Prospector's Spirit (patches/76-racial-prospectors-spirit.ps1): 3 stacks, 2 hours, kept through death
PROSPECT_MINING = 9990049          # +2% Stamina per stack
PROSPECT_HERBALISM = 9990050       # +2% Intellect and Spirit per stack
PROSPECT_SKINNING = 9990051        # +2% Strength and Agility per stack
PROSPECT_TREASURE = 9990052        # +2% damage and healing per stack
PROSPECT_FISHING = 9990053         # +3% running and swim speed per stack
PROSPECT_WATER_BREATHING = 9990054  # hidden: with 3 stacks of the fishing buff
BOOK_PROSPECTOR = 9990055          # its spellbook entry
# Orc Bloodrush's Rush (patches/56-racial-bloodrush.ps1): BLOODRUSH_SPEED's stacks
BLOODRUSH_RECKLESS = 9990056       # hidden: 1% more damage taken per stack of Rush (kept at Rush's stacks)
# Blood Elf Arcane Hunger (patches/75-racial-arcane-hunger.ps1): after Arcane Torrent
# Tauren Plainsrunning (patches/54-racial-plainsrunning.ps1): what group members near a running Tauren get
PLAINSRUNNING_HERD = 9990058       # stacks: the bonus running speed in percent (the server sets it)
# Night Elf Elune's Veil, formerly Ambush (patches/57-racial-ambush.ps1): its 20 sec, shown
AMBUSH_RECHARGING = 9990059        # debuff while Ambush can't be readied again (the server sets the duration)
# Tauren War Stomp (patches/54-racial-plainsrunning.ps1): moving while it casts
PLAINSRUNNING_STOMPING = 9990060   # hidden: 80% slower while War Stomp casts
GRAVE_FEAST = 9990061              # stacks: Cannibalize charges, up to 100; rising needs 10, revives at stacks % health
GORGED = 9990062                   # after a full Cannibalize: 2% of maximum health a second for 10 sec
OBS_MOD_HEALTH = 20                # aura: heal a percent of maximum health each tick
# Tauren Juggernaut (patches/54-racial-plainsrunning.ps1): tiers by how full Plainsrunning is (the server keeps them)
MOMENTUM = 9990063                 # a third: stuns, fears and roots 15% shorter
UNSTOPPABLE = 9990064              # two thirds: 25% shorter (its guard below: damage taken, slows)
JUGGERNAUT = 9990065               # full: 40% shorter (its guard below: damage taken, slows and roots)
UNSTOPPABLE_GUARD = 9990066        # hidden: 5% less damage taken, immune to slows
JUGGERNAUT_GUARD = 9990067         # hidden: 10% less damage taken, immune to slows and roots
IMPACT = 9990068                   # full: the next damaging attack or spell deals 30% more (the server adds the knockback and its cost)
# Virulent Harvest (Mystic Enchant card, client-patch/custom_cards.py): wcme_virulent_harvest in mystic-enchants-scripts.patch
# gives a stack of Virulence for each tick of your damage over time effects and makes them stronger per stack
VIRULENT_HARVEST = 9990069            # the card: a passive marker the server script looks for
VIRULENCE = 9990070                # buff on you: stacks = 0.5% more damage over time damage each, up to 200 (+100%)
VIRULENCE_MAX_STACKS = 200
LASTS_5_SEC = 28                   # duration index: each tick renews it, so it ends 5 sec after your DoTs stop
# Feeding Frenzy (Mystic Enchant card, client-patch/custom_cards.py; spell_wcme_feeding_frenzy in
# mystic-enchants-scripts.patch counts your DoTs every second and sets the pet buff's stacks)
FEEDING_FRENZY_CARD = 9990071      # the card: a hidden 1 sec pulse the server script runs on
FEEDING_FRENZY = 9990072           # on your pet: stacks = your DoTs on enemies within 30 yards, 5% damage and attack speed each
PERIODIC_DUMMY, MOD_MELEE_HASTE = 226, 138  # aura types
ONE_SECOND = 1000                  # effect amplitude in ms (column 98)
LASTS_3_SEC = 27                   # duration index: the script renews the pet buff every second, so it ends soon after
                                   # the card or the pet's owner stops feeding it (it is saved with the pet)
# Accelerated Decay (Mystic Enchant card, client-patch/custom_cards.py; spell_wcme_accelerated_decay in
# mystic-enchants-scripts.patch, its Scourge Strike proc in sql/enchants/238-dk-enchant-code.sql)
ACCELERATED_DECAY = 9990073        # the card: Scourge Strike makes your DoTs on the target tick twice at once
ACCELERATED_DECAY_COOLDOWN = 9990074  # hidden: 10 sec between uses
# Blighted Earth (Mystic Enchant card, client-patch/custom_cards.py; patches/C2-disease-pull-rework.ps1 reads it in the
# stock Death and Decay script)
BLIGHTED_EARTH = 9990075           # the card: Death and Decay gives enemies it hits your missing Blood Plague and Frost Fever
# Polarity Shift and Arcane Reactor (Mystic Enchant cards, client-patch/custom_cards.py; patches/D0-arcane-shield-enchants.ps1
# and sql/enchants/316-arcane-shield-enchants.sql)
POLARITY_SHIFT_CARD = 9990076      # the card: teaches Polarity Shift (wcme_enchant_teach)
POLARITY_SHIFT = 9990077           # the cooldown: 15 sec in Mana-forged Barrier, each enemy hit on you is answered
POLARITY_MISSILE = 9990078         # its answer to ranged attacks and spells: Arcane Missiles' look (stock rank 8 numbers)
ARCANE_REACTOR = 9990079           # the card: in Mana-forged Barrier, absorbed damage fills Containment
REACTOR_VENT = 9990080             # at 10 Containment: Arcane damage within 10 yards, 2% mana back per enemy hit
CONTAINMENT = 9990081              # shown: one stack per 5% of maximum health absorbed (the server sets the stacks)
POLARITY_STRIKE = 9990082          # Polarity Shift's answer to melee hits
COLLAPSE = 9990083                 # Polarity Shift ending: pulls enemies within 30 yards to you (not bosses)
TWILIGHT_MAELSTROM_CARD = 9990084  # the card: weapon hits give Twilight Maelstrom (sql/enchants/324)
TWILIGHT_MAELSTROM = 9990085       # stacks: 20% faster next Shadow or Holy damage spell each, up to 5 (instant)
# Phaseblade Vanguard (Legendary card, client-patch/custom_cards.py; patches/D2-phaseblade-vanguard.ps1 and
# sql/enchants/327-phaseblade-vanguard.sql): Mana-forged Barrier becomes a melee tank stance (any weapons) with a pre-paid ward
VANGUARD_CARD = 9990086            # the card: auto attacks shorten Ward Drained; the hidden absorb the ward works through
VANGUARD_ARMED = 9990087           # shown: the ward is ready to fire
VANGUARD_WARD = 9990088            # shown, 10 sec: an automatic Mana Shield that stops all damage and fades (James 19 Dec)
VANGUARD_DRAINED = 9990089         # debuff, 20 sec: the ward's cooldown, shortened by your hits
PHASE_LUNGE = 9990090              # dash out, strike, blink back (the server moves you)
LUNGE_STRIKE = 9990091             # main hand strike on each enemy in the lunge's path
LUNGE_STRIKE_OFF_HAND = 9990092    # off hand strike on each enemy in the lunge's path
PHASING = 9990093                  # shown while dashing: attacks against you miss
LUNGING = 9990094                  # hidden: the whole lunge (Twin Strikes waits for it)
TWIN_STRIKES = 9990095             # your weapons swing at once
PHASE_SWAP = 9990096               # swap places with an enemy, interrupting it
DISRUPTING_PULSE = 9990097         # 3 min: blast and Phase Mark near your target, then marked enemies lose hit chance
DISRUPTED = 9990098                # Disrupting Pulse's debuff: 5% less hit chance per stack of your mark
PULSE_BLAST = 9990104             # Disrupting Pulse's small Arcane blast on each enemy (high threat, sql 327)
SWAP_TAUNT = 9990105              # Phase Swap's taunt on the swapped enemy only
TWIN_READY = 9990107              # Twin Strikes' buff: the next weapon attack is followed up
RANGE_10_YARDS = 7                 # SpellRange.dbc index (Blind's)
TWIN_FOLLOW_UP = 9990106          # Twin Strikes' main hand follow-up strike (off hand: LUNGE_STRIKE_OFF_HAND)
MOD_TAUNT, ATTACK_ME = 11, 114
VISUAL_STORMSTRIKE, VISUAL_ARCANE_BLAST = 7660, 7749
# Second and Third Companion (Epic cards, client-patch/custom_cards.py; patches/D3-stable-companions.ps1): while your
# pet is out, the pet in stable slot 1 (2) follows you as a guardian copy, and you deal and heal less
SECOND_COMPANION = 9990099         # the card: stable slot 1
THIRD_COMPANION = 9990100          # the card: stable slot 2
SECOND_COMPANION_TOLL = 9990102    # shown while the slot 1 companion is out (9990101 is left free: a visual has that id)
THIRD_COMPANION_TOLL = 9990103     # shown while the slot 2 companion is out
COMPANION_TOLL_PCT = 30            # less damage and healing done per companion out (two multiply: 49% less)
ICON_CALL_STABLED_PET, ICON_BESTIAL_WRATH = 1522, 1680
WEAPON_PERCENT_DAMAGE, EFFECT_DUMMY, MOD_HIT_CHANCE, MOD_SPELL_HIT_CHANCE = 31, 3, 54, 55
MOD_ATTACKER_MELEE_HIT_CHANCE, MOD_ATTACKER_RANGED_HIT_CHANCE, MOD_ATTACKER_SPELL_HIT_CHANCE = 184, 185, 186
REQUIRES_OFF_HAND = 0x01000000     # AttributesEx3 (column 7)
ALWAYS_HIT = 0x00040000            # AttributesEx3 (column 7): can't miss, be resisted or be dodged
STACKS_PER_CASTER = 0x00000080     # AttributesEx3 (column 7): each caster keeps their own copy on a target
TARGET_CASTER, RANGE_SELF, RANGE_MELEE, RANGE_20_YARDS, RANGE_40_YARDS = 1, 1, 2, 3, 5
LASTS_3_SEC_EXACT, LASTS_4_SEC, LASTS_6_SEC, LASTS_20_SEC = 27, 35, 32, 18
GLOBAL_COOLDOWN = 133              # start recovery category (column 205)
MELEE, MAGIC = 2, 1                # damage classes (column 213)
ICON_BLINK, ICON_BLADE_FLURRY, ICON_SHADOWSTEP, ICON_PSYCHIC_SCREAM = 1499, 1477, 2363, 1488
VISUAL_POWER_WORD_SHIELD, VISUAL_BLINK = 784, 263
VISUAL_MANAFORGED_BARRIER = 52091  # Mana-forged Barrier's (701463) shield look
PULL_TOWARDS = 124                 # effect type
STANCE_MANAFORGED_BARRIER = 1 << (20 - 1)  # stance mask: Mana-forged Barrier is form 20
LASTS_15_SEC, RANGE_100_YARDS, RADIUS_30_YARDS = 8, 6, 10
SCHOOL_DAMAGE, TARGET_ENEMY, TARGET_SOURCE, TARGET_AREA_ENEMY = 2, 6, 22, 15  # effect and target types
ARCANE = 64
LASTS_30_SEC, RANGE_30_YARDS, RADIUS_10_YARDS = 9, 4, 13
ICON_ARCANE_MISSILES, ICON_MANA_SHIELD, ICON_ARCANE_EXPLOSION = 225, 209, 122
VISUAL_ARCANE_MISSILE, VISUAL_AEGIS_EXPLOSION = 270, 965
TAKEN_HITS = 0x8 | 0x20 | 0x80 | 0x200 | 0x2000 | 0x20000  # melee, ranged and spell hits taken, not periodic


def as_float(value):
    return struct.unpack('<I', struct.pack('<f', value))[0]
LASTS_10_SEC = 1                   # duration index
MECHANIC_IMMUNITY, MECHANIC_DURATION_MOD = 77, 232  # aura types; misc = the mechanic
MECHANIC_FEAR, MECHANIC_ROOT, MECHANIC_SNARE, MECHANIC_STUN = 5, 7, 11, 12
ICON_DEADLY_MOMENTUM, ICON_BULL_RUSH, ICON_IRON_JUGGERNAUT, ICON_OX_CHARGE = 5808, 5722, 5480, 5337
ARCANE_SATIATED = 9990057          # debuff: Arcane Hunger can't build for 15 sec (the server sets the duration)
MOD_INCREASE_SWIM_SPEED, WATER_BREATHING, MOD_SPEED_ALWAYS, MOD_TOTAL_STAT_PERCENTAGE = 58, 82, 129, 137
STAT_STRENGTH, STAT_AGILITY, STAT_STAMINA, STAT_INTELLECT, STAT_SPIRIT = 0, 1, 2, 3, 4

ADD_FLAT_MODIFIER, MOD_CRIT_CHANCE_AGAINST_TARGET, SPELLMOD_CASTING_TIME = 107, 330, 10
SCHOOL_ABSORB, PHYSICAL, MOD_HEALING_PCT = 69, 1, 118
MOD_DECREASE_SPEED = 33
# Spell visuals (column 131) for the racials' buffs (James chose them in game, 20 November). Existing client visuals,
# except VISUAL_AMBUSH_READY, which client-patch/visuals.py adds.
VISUAL_DEATH_WISH = 4599      # Rush: Death Wish's looping red hands (its flash, kit 4010, the server plays)
VISUAL_DARK_BANISH = 9652     # Risen Ghoul: Teleport Other's visual, whose looping part is Dark Banish (kit 7427)
VISUAL_ROCKET_BOOTS = 1223    # Escape Artist's speed: Gnomish Rocket Boots' fire hands and trail (kit 1164)
VISUAL_AMBUSH_READY = 9990101 # Ambush ready: the starlight hands without their beam sound (visuals.py)
MOD_THREAT, PERIODIC_ENERGIZE, EFFECT_IMMUNITY, MANA_SHIELD, MOD_ATTACKER_MELEE_CRIT_CHANCE = 10, 24, 37, 97, 187
DUMMY, MOD_INCREASE_SPEED, MOD_POWER_COST_PCT, MOD_DAMAGE_PERCENT_DONE, MOD_DAMAGE_PERCENT_TAKEN, \
    MOD_HEALTH_REGEN_PERCENT, MOD_HEALING_DONE_PERCENT, HASTE_ALL = 4, 31, 72, 79, 87, 88, 136, 193  # aura types
PASSIVE = 0x80000040  # can't be cancelled, and passive: never shown on the buff bar
# The next ability: any spell hit (melee, ranged, magic or none damage class; harmful or helpful), not auto attacks
NEXT_ABILITY = 0x10 | 0x100 | 0x400 | 0x1000 | 0x4000 | 0x10000
ALL_SCHOOLS = 127
MAGIC_SCHOOLS = 126  # every school but Physical
ONE = struct.unpack('<I', struct.pack('<f', 1.0))[0]  # 1.0 as a float column
HIDE_DURATION = 0x400  # AttributesEx5 (column 9): the client shows no timer
BOOK_PASSIVE = 0x80000050  # a spellbook passive like the stock racials (ability, passive, can't be cancelled)

# Our own rows in the client's SpellIcon.dbc: pictures that are in the game (items use them) but not in its spell-icon
# list. IDs 9990001 and up are free there (the client's highest is 954750). Only the client needs them.
ICON_BANNER_DRAENEI = 9990001
# The Elemental Rend icons (rend_icons.py makes them from the client's Rend icon; racials_off_gcd.py --icons adds them)
ICON_REND_FROST, ICON_REND_FIRE, ICON_REND_NATURE = 9990002, 9990003, 9990004
ICON_SPELLSWORD, ICON_SPELLSWORD_IDLE = 9990005, 9990006  # Human Spellsword (James's picks, 14 November)
ICON_OVERCLOCK, ICON_OVERCLOCK_STEPS, ICON_ROCKET_BOOTS = 9990007, 9990008, 9990009  # Gnome Overclock (James's picks)
# Troll Voodoo Regeneration (James, 21 November): the stock Regeneration icon for the racial and its burst, and this
# red copy of it (regen_icons.py makes it; racials_off_gcd.py --icons adds it) for the cooldown.
ICON_REGENERATION = 149  # Spell_Nature_Regenerate, the client's own
ICON_REGEN_COOLDOWN = 9990010
ICONS = {
    ICON_BANNER_DRAENEI: 'Interface\\Icons\\inv_misc_tournaments_banner_draenei',
    ICON_REND_FROST: 'Interface\\Icons\\wcme_rend_frost',
    ICON_REND_FIRE: 'Interface\\Icons\\wcme_rend_fire',
    ICON_REND_NATURE: 'Interface\\Icons\\wcme_rend_nature',
    ICON_SPELLSWORD: 'Interface\\Icons\\inv_sword_144',
    ICON_SPELLSWORD_IDLE: 'Interface\\Icons\\inv_axe_39',
    ICON_OVERCLOCK: 'Interface\\Icons\\inv_misc_enggizmos_23',
    ICON_OVERCLOCK_STEPS: 'Interface\\Icons\\achievement_bg_tophealer_wsg',
    ICON_ROCKET_BOOTS: 'Interface\\Icons\\inv_gizmo_rocketboot_destroyed_02',
    ICON_REGEN_COOLDOWN: 'Interface\\Icons\\wcme_regen_cooldown',
}
# Client spells that get one of our icons in place of their own: spell -> icon (both the icon and the active icon)
ICON_OVERRIDES = {
    978693: ICON_REND_FROST,   # Elemental Rend (Frost), Spell Shredder
    978694: ICON_REND_FIRE,    # Elemental Rend (Fire)
    978695: ICON_REND_NATURE,  # Elemental Rend (Nature)
    20589: ICON_ROCKET_BOOTS,     # Escape Artist (Gnome racial; Overclock adds its speed)
    1120589: ICON_ROCKET_BOOTS,   # CoA's copies of Escape Artist
    830589: ICON_ROCKET_BOOTS,
}
# Client spells that get another visual (SpellVisual.dbc) in place of their own: spell -> visual
VISUAL_OVERRIDES = {
    701463: 0,  # Mana-forged Barrier: its shield look is on BARRIER_LOOK, so Phaseblade Vanguard can show it only on its ward
}


def with_icon(row):
    """A client Spell.dbc row with its icon and visual replaced if ICON_OVERRIDES or VISUAL_OVERRIDES lists it."""
    if row[0] not in ICON_OVERRIDES and row[0] not in VISUAL_OVERRIDES:
        return row
    row = list(row)
    if row[0] in ICON_OVERRIDES:
        row[133] = row[134] = ICON_OVERRIDES[row[0]]
    if row[0] in VISUAL_OVERRIDES:
        row[131] = VISUAL_OVERRIDES[row[0]]
    return tuple(row)

# id -> name, description, aura text, icon id (SpellIcon.dbc), max stack, effects [(aura, amount per stack, misc)],
# and optionally {column: value} for anything else. Every one lasts until the server removes it (it sets a timer where
# one is needed).
SPELLS = {
    PLAINSRUNNING: ('Plainsrunning',
                    'While you keep moving on foot, your running speed builds over 60 sec up to your level + 40% '
                    '(100% at level 60), on top of other speed effects. When you stop it holds for 3 sec, then drains '
                    'over 10 sec. As it builds you become Unstoppable: see the spellbook entry. Not while '
                    'mounted; held while carrying a flag. Group members within 10 yards run with you at the same '
                    'bonus, and each other Tauren running with you builds yours faster (up to 4). War Stomp adds 30% '
                    'more for 5 sec, past your cap, and can be cast on the move.',
                    'Running faster. The number is your bonus running speed in percent.',
                    3542, 200, [(DUMMY, 0, 0)]),
    PLAINSRUNNING_STOMPING: ('War Stomp', 'Moving 80% slower while War Stomp casts.', '', 129, 0,
                             [(MOD_DECREASE_SPEED, -80, 0)], {4: HIDDEN}),  # Interface\Icons\Achievement_Zone_ArathiHighlands_01
    MOMENTUM: ('Momentum',
               'Plainsrunning a third of the way to full: stuns, fears and roots on you are 15% shorter.',
               'Stuns, fears and roots on you are 15% shorter. Keep running: Unstoppable at two thirds.',
               ICON_DEADLY_MOMENTUM, 0, [(MECHANIC_DURATION_MOD, -15, MECHANIC_STUN), (MECHANIC_DURATION_MOD, -15, MECHANIC_FEAR),
                                         (MECHANIC_DURATION_MOD, -15, MECHANIC_ROOT)]),
    UNSTOPPABLE: ('Unstoppable',
                  'Plainsrunning two thirds of the way to full: stuns, fears and roots on you are 25% shorter, you '
                  'take 5% less damage and can\'t be slowed.',
                  'Stuns, fears and roots on you are 25% shorter, 5% less damage taken, immune to slows. Juggernaut '
                  'at full speed.',
                  ICON_BULL_RUSH, 0, [(MECHANIC_DURATION_MOD, -25, MECHANIC_STUN), (MECHANIC_DURATION_MOD, -25, MECHANIC_FEAR),
                                      (MECHANIC_DURATION_MOD, -25, MECHANIC_ROOT)]),
    JUGGERNAUT: ('Juggernaut',
                 'Plainsrunning at full speed: stuns, fears and roots on you are 40% shorter, you take 10% less damage '
                 'and can\'t be slowed or rooted.',
                 'Stuns, fears and roots on you are 40% shorter, 10% less damage taken, immune to slows and roots.',
                 ICON_IRON_JUGGERNAUT, 0, [(MECHANIC_DURATION_MOD, -40, MECHANIC_STUN), (MECHANIC_DURATION_MOD, -40, MECHANIC_FEAR),
                                           (MECHANIC_DURATION_MOD, -40, MECHANIC_ROOT)]),
    UNSTOPPABLE_GUARD: ('Unstoppable', '5% less damage taken, immune to slows.', '', ICON_BULL_RUSH, 0,
                        [(MOD_DAMAGE_PERCENT_TAKEN, -5, ALL_SCHOOLS), (MECHANIC_IMMUNITY, 0, MECHANIC_SNARE)], {4: HIDDEN}),
    JUGGERNAUT_GUARD: ('Juggernaut', '10% less damage taken, immune to slows and roots.', '', ICON_IRON_JUGGERNAUT, 0,
                       [(MOD_DAMAGE_PERCENT_TAKEN, -10, ALL_SCHOOLS), (MECHANIC_IMMUNITY, 0, MECHANIC_SNARE),
                        (MECHANIC_IMMUNITY, 0, MECHANIC_ROOT)], {4: HIDDEN}),
    IMPACT: ('Impact',
             'At full Plainsrunning speed: your next attack or spell that deals damage deals 30% more and knocks the '
             'target back (never a boss). It spends 10 sec of the run: you drop back to Unstoppable and run back up '
             'to full for the next.',
             'Your next attack or spell that deals damage deals $s1% more and knocks the target back.',
             ICON_OX_CHARGE, 0, [(MOD_DAMAGE_PERCENT_DONE, 30, ALL_SCHOOLS)]),
    PLAINSRUNNING_HERD: ('Running with the Herd',
                         'Running with a Tauren: within 10 yards of a group member\'s Plainsrunning, you run faster by '
                         'as much as they do. On foot only.',
                         'Running with the herd. The number is your bonus running speed in percent.',
                         3542, 200, [(DUMMY, 0, 0)]),
    BLOODRUSH: ('Bloodrush',
                'For each enemy in combat with you, +2% damage, up to 5 enemies. The stacks go out of combat.',
                'Damage increased by $s1%. One stack per enemy in combat with you.',
                6200, 5, [(MOD_DAMAGE_PERCENT_DONE, 2, ALL_SCHOOLS)]),  # achievement_bg_interruptx_flagcapture_attempts_1game
    BLOODRUSH_SPEED: ('Rush',
                      'Each killing blow (and Blood Fury) adds a stack, up to 5, and each stack lasts its own 15 sec: 10% more movement '
                      'speed on foot and 2% more haste per stack, and 1% more damage taken. At 5 stacks a kill renews the oldest.',
                      'Movement speed increased by $s1% and haste by $s2%. Damage taken increased by 1% per stack. '
                      'Each stack lasts its own 15 sec; another killing blow adds one.',
                      516, 5, [(MOD_SPEED_ALWAYS, 10, 0), (HASTE_ALL, 2, 0)], {131: VISUAL_DEATH_WISH}),  # Ability_Rogue_Sprint
    BLOODRUSH_RECKLESS: ('Rush', 'Damage taken increased by 1% per stack of Rush.', '', 516, 5,
                         [(MOD_DAMAGE_PERCENT_TAKEN, 1, ALL_SCHOOLS)], {4: HIDDEN}),
    AMBUSH: ("Elune's Veil",
             'Elune\'s light gathers while you are stealthed, a stack every 1.2 sec up to 20. Each ability that deals damage or heals '
             'spends up to 5 stacks: 5% more damage or healing per stack spent, and half the threat (passed to your pet '
             'or a group member the enemy is attacking; none cut when it is attacking you). Casting Shadowmeld gives 10 '
             'stacks at once. Fades 15 sec after stealth ends.',
             'Your next abilities deal or heal more and cause less threat: up to 5 stacks each, 5% per stack.',
             3701, 20, [(MOD_DAMAGE_PERCENT_DONE, 0, ALL_SCHOOLS), (MOD_HEALING_DONE_PERCENT, 0, 0),
                        (MOD_THREAT, 0, ALL_SCHOOLS)],
             {4: 0, 131: VISUAL_AMBUSH_READY}),  # achievement_profession_fishing_findfish; the server sets the effects when it spends stacks; right-click cancels it
    AMBUSH_RECHARGING: ('Ambush Recharging',
                        'Ambush was readied recently: entering stealth won\'t ready it again until this runs out.',
                        'Entering stealth won\'t ready Ambush again until this runs out.',
                        3701, 0, [(DUMMY, 0, 0)], {4: 0x80000000 | DEBUFF | NO_IMMUNITIES, 7: KEPT_THROUGH_DEATH}),
    VOODOO: ('Voodoo Regeneration',
             'Health regenerates 50% faster out of combat. In combat, regenerate 0.3% of maximum health per second '
             '(half while the burst is on cooldown). Below 35% health, regenerate 28% of maximum health over '
             '5 sec, once every 2 min.',
             'Health regeneration increased by $s1% out of combat.',
             ICON_REGENERATION, 0, [(MOD_HEALTH_REGEN_PERCENT, 50, 0)], {4: PASSIVE}),
    VOODOO_BURST: ('Voodoo Regeneration',
                   'Regenerating 28% of maximum health over 5 sec.',
                   'Regenerating 28% of maximum health over 5 sec.',
                   ICON_REGENERATION, 0, [(DUMMY, 0, 0)]),
    VOODOO_COOLDOWN: ('Voodoo Regeneration (cooldown)',
                      'The burst can\'t happen again until this ends, and in-combat regeneration is halved.',
                      'The burst is on cooldown; in-combat regeneration halved.',
                      ICON_REGEN_COOLDOWN, 0, [(DUMMY, 0, 0)]),  # the Regeneration icon in red
    RADIANT: ('Radiant Presence',
              'In combat, the Draenei gains a stack of Light every 6 sec, up to 5. Each stack gives them and allies '
              'within 30 yards +1% damage and healing and 1% less damage taken. Fades 10 sec after combat. A second '
              'Draenei doesn\'t add more. Their auras and totems reach 50% further.',
              'Damage and healing done increased by $s1% and damage taken reduced by $s1%. Each stack of Light '
              'adds 1%.',
              ICON_BANNER_DRAENEI, 5, [(MOD_DAMAGE_PERCENT_DONE, 1, ALL_SCHOOLS), (MOD_HEALING_DONE_PERCENT, 1, 0),
                                       (MOD_DAMAGE_PERCENT_TAKEN, -1, ALL_SCHOOLS)]),  # the server sets the timer
    # Mana-forged Barrier (patches/60-manaforged-barrier.ps1); icons from the stance (_D3energyarmor) and Power Surge
    BARRIER_SHIELD: ('Mana-forged Barrier',
                     'Absorbs up to 90% of damage taken (45% with Phaseblade Vanguard), less as your mana runs low (half as much against magic), '
                     'draining 1 mana per point absorbed. Threat from Magic damage increased by 160%. Immune to '
                     'interrupts.',
                     'Absorbing damage with mana. Threat from Magic damage increased. Immune to interrupts.',
                     27330, 0, [(MANA_SHIELD, -1, ALL_SCHOOLS), (MOD_THREAT, 160, MAGIC_SCHOOLS), (EFFECT_IMMUNITY, 0, 68)],
                     {4: PASSIVE, 101: ONE}),  # infinite amount: the script sets each absorb; 1 mana per point
    BARRIER_PENALTY: ('Mana-forged Barrier',
                      'Damage done reduced by 30% and healing done by 40%. 6% less chance to be critically hit by '
                      'melee attacks.',
                      'Damage done reduced by 30% and healing done by 40%.',
                      27330, 0, [(MOD_DAMAGE_PERCENT_DONE, -30, ALL_SCHOOLS), (MOD_HEALING_DONE_PERCENT, -40, 0),
                                 (MOD_ATTACKER_MELEE_CRIT_CHANCE, -6, 0)], {4: PASSIVE}),
    BARRIER_LOOK: ('Mana-forged Barrier', '', '', 27330, 0, [(DUMMY, 0, 0)],
                   {4: HIDDEN, 12: STANCE_MANAFORGED_BARRIER, 131: VISUAL_MANAFORGED_BARRIER}),  # not passive, so the client gets it and plays its look; the stance mask keeps it off saved auras
    BARRIER_MINDSET: ('Mana-forged Mindset',
                      'You are no longer in Mana-forged Barrier, but your damage and healing haven\'t returned to '
                      'normal yet.',
                      'Damage done reduced by 20% and healing done by 10%.',
                      27330, 0, [(MOD_HEALING_DONE_PERCENT, -10, 0), (MOD_DAMAGE_PERCENT_DONE, -20, ALL_SCHOOLS)]),
    POWER_SURGE: ('Power Surge',
                  'Restoring 30% of your missing mana over 4 sec.',
                  'Restoring mana.',
                  5356, 0, [(PERIODIC_ENERGIZE, 0, 0)], {98: 1000}),  # every 1 sec; the script sets the amount
    # Spellbook entries ("Racial Passive", RANKS below)
    BOOK_PLAINSRUNNING: ('Plainsrunning',
                         'While you keep moving on foot, your running speed builds over 60 sec up to your level + 40% '
                         '(100% at level 60), on top of other speed effects. When you stop, it holds for 3 sec, then '
                         'drains over 10 sec. Not while mounted; paused while carrying a battleground flag. Group members within 10 yards '
                         'run with you at the same bonus. Tauren build faster together: each other Tauren running in '
                         'your group within 10 yards adds the normal rate again, up to 4 (two reach full speed in 30 '
                         'sec, five in 12). War Stomp adds 30% more for 5 sec, past your cap: a running start or a '
                         'boost mid run. It can be cast on the move, at 80% less speed while it casts. Juggernaut, as '
                         'the run builds (Tauren only): a third of the way, stuns, fears and roots are 15% shorter '
                         '(Momentum); two thirds, 25% shorter, 5% less damage taken and immune to slows '
                         '(Unstoppable); at full speed, 40% shorter, 10% less damage taken, immune to slows and roots '
                         '(Juggernaut), and your next attack or spell that deals damage deals 30% more and knocks the '
                         'target back, never a boss (Impact). Impact spends 10 sec of the run: you drop back to '
                         'Unstoppable and run back up to full for the next.',
                         '', 3542, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    BOOK_BLOODRUSH: ('Bloodrush',
                     'Relentless but reckless. For each enemy in combat with you, +2% damage, up to 5 enemies, gone '
                     'when combat ends. Each killing blow adds a stack of Rush, up to 5, each lasting its own 15 '
                     'sec: per stack, 10% more movement speed on foot and 2% more haste, but you take 1% more damage. '
                     'Blood Fury adds a stack too, and while it lasts Bloodrush stays on (at least one stack).',
                     '', 6200, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    BOOK_AMBUSH: ("Elune's Veil",
                  'While you are veiled in shadow (Shadowmeld or a class stealth), Elune\'s light gathers: a stack every '
                  '1.2 sec up to 20 (24 sec). Each '
                  'ability that deals damage or heals spends up to 5: 5% more per stack spent (+25% for 5), so a full '
                  'Elune\'s Veil powers your next 4 abilities. They cause half the threat, passed to your pet or a group member '
                  'the enemy is attacking; full threat against an enemy attacking you. Casting Shadowmeld gives 10 stacks '
                  'at once, and its cooldown is 1 min. Unused stacks fade 15 sec after stealth ends. Standing still out '
                  'of combat for 15 sec slips you into Shadowmeld without using its cooldown (not while carrying a flag); '
                  'stacks then build from none.',
                  '', 3701, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    BOOK_VOODOO: ('Voodoo Regeneration',
                  'Health regenerates 50% faster out of combat. In combat, regenerate 0.3% of maximum health per '
                  'second (half while the burst is on cooldown). Below 35% health, regenerate 28% of maximum health '
                  'over 5 sec, once every 2 min. Berserking gives more haste the lower your health: 10% at full, '
                  'up to 30% at 40% health or lower.',
                  '', ICON_REGENERATION, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    BOOK_RADIANT: ('Radiant Presence',
                   'In combat, gain a stack of Light every 6 sec, up to 5. Each stack gives you and every ally within '
                   '30 yards (pets and guardians too) +1% damage and healing and 1% less damage taken. The Light '
                   'fades 10 sec after combat. A second Draenei doesn\'t add more. Gift of the Naaru fills your Light '
                   'to 5 at once. Your auras and totems reach 50% further.',
                   '', ICON_BANNER_DRAENEI, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    BOOK_GRAVE_DEFIANCE: ('Grave Defiance',
                          'Below 35% health, you deal and heal more, rising evenly to 30% more at 1% health (about 13% '
                          'at 20%, 22% at 10%). It lasts up to 15 sec, then can\'t start again for 1 min. When a hit '
                          'would kill you, you rise as a ghoul for 10 sec instead, dealing and healing 30% less; the '
                          'ghoul can\'t die or be healed. A killing blow on an enemy worth experience or honor brings '
                          'you back with health equal to your Grave Feast stacks, in percent; otherwise you die when '
                          'it ends. Rising needs at least 10 stacks of Grave Feast and uses them all: each tick of '
                          'Cannibalize adds two (10 for a full channel), up to 100. Not from falling, lava or '
                          'drowning, or against your duel opponent.',
                          '', 4153, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    # Grave Defiance's buffs (the server sets every timer)
    GRAVE_DEFIANCE: ('Grave Defiance',
                     'Below 35% health, damage and healing done increased by up to 30% as your health falls. Lasts up '
                     'to 15 sec, then can\'t start again for 1 min.',
                     'Damage and healing done increased. The number is the bonus in percent.',
                     4153, 30, [(MOD_DAMAGE_PERCENT_DONE, 1, ALL_SCHOOLS), (MOD_HEALING_DONE_PERCENT, 1, 0)]),  # achievement_boss_devourerofsouls
    GRAVE_DEFIANCE_COOLDOWN: ('Grave Defiance (cooldown)',
                              'Grave Defiance has ended and can\'t start again until this runs out.',
                              'Grave Defiance can\'t start again until this runs out.',
                              13716, 0, [(DUMMY, 0, 0)],
                              {4: 0x80000000 | DEBUFF | NO_IMMUNITIES, 7: KEPT_THROUGH_DEATH}),  # inv_helmet_168
    GRAVE_GHOUL: ('Risen Ghoul',
                  'Risen as a ghoul: damage and healing done reduced by 30%, and you can\'t die or be healed. A killing '
                  'blow on an enemy worth experience or honor brings you back with health equal to your Grave Feast '
                  'stacks, in percent; otherwise you die when this ends.',
                  'Risen as a ghoul. Land a killing blow to come back with health equal to your Grave Feast stacks in '
                  'percent, or die when this ends. Damage and healing done reduced by 30%.',
                  3254, 0, [(MOD_DAMAGE_PERCENT_DONE, -30, ALL_SCHOOLS), (MOD_HEALING_DONE_PERCENT, -30, 0)],
                  {4: 0x80000000 | NO_IMMUNITIES, 131: VISUAL_DARK_BANISH}),  # achievement_dungeon_coablackdragonflight
    GRAVE_GHOUL_COOLDOWN: ('Grave Hunger', 'No longer used.', '', 3254, 0, [(DUMMY, 0, 0)],
                           {4: 0x80000000 | DEBUFF | NO_IMMUNITIES | HIDDEN, 7: KEPT_THROUGH_DEATH}),
    GRAVE_FEAST: ('Grave Feast',
                  'Stacks to rise as a ghoul when a hit would kill you: rising needs at least 10 and uses them all, '
                  'and a killing blow by the ghoul brings you back with this many percent of your health. Each tick '
                  'of Cannibalize adds two (10 for a full channel), up to 100. Kept through death.',
                  'Rise as a ghoul with 10 or more, and come back with this many percent of your health. Each '
                  'Cannibalize tick adds two.',
                  146, 100, [(DUMMY, 0, 0)], {4: 0x80000000 | NO_IMMUNITIES, 7: KEPT_THROUGH_DEATH}),  # Cannibalize's icon
    GORGED: ('Gorged',
             'Regenerating 2% of maximum health every second for 10 sec, after a full Cannibalize.',
             'Regenerating $s1% of maximum health every second.',
             146, 0, [(OBS_MOD_HEALTH, 2, 0)], {40: 1, 98: 1000}),  # 10 sec, a tick every second
    BOOK_SPELLSWORD: ('Spellsword',
                      'The experimenter\'s race. For power (attack power against spell power), critical strike chance '
                      '(melee and ranged against spell) and hit chance (melee and ranged against spell), your weaker side '
                      'is raised 30% of the way towards your stronger side: with 2,000 attack power and 500 spell power, '
                      'you gain 450 spell power. Each of the three is skipped while your build already converts between '
                      'the two sides for it (Sheath of Light, Mental Quickness, Mental Dexterity and the like).',
                      '', ICON_SPELLSWORD, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    SPELLSWORD: ('Spellsword',
                 'Your weaker side is raised 30% of the way towards your stronger side, for power, critical strike '
                 'chance and hit chance. Skipped for any of the three your build already converts.',
                 'Your weaker side is raised 30% of the way towards your stronger side: power, critical strike and '
                 'hit. Your character sheet shows the result.',
                 ICON_SPELLSWORD, 0, [(DUMMY, 0, 0)]),
    SPELLSWORD_IDLE: ('Spellsword',
                      'Your build already converts between physical and spell power, critical strike and hit, so '
                      'Spellsword has nothing to add.',
                      'Your build already converts between physical and spell power, critical strike and hit, so '
                      'Spellsword has nothing to add.',
                      ICON_SPELLSWORD_IDLE, 0, [(DUMMY, 0, 0)]),
    SPELLSWORD_SPELL_POWER: ('Spellsword', 'Spell power raised.', '', ICON_SPELLSWORD, 0,
                             [(MOD_DAMAGE_DONE, 0, MAGIC_SCHOOLS), (MOD_HEALING_DONE, 0, ALL_SCHOOLS)], {4: HIDDEN}),
    SPELLSWORD_ATTACK_POWER: ('Spellsword', 'Attack power raised.', '', ICON_SPELLSWORD, 0,
                              [(MOD_ATTACK_POWER, 0, 0), (MOD_RANGED_ATTACK_POWER, 0, 0)], {4: HIDDEN}),
    SPELLSWORD_SPELL_RATINGS: ('Spellsword', 'Spell critical strike and hit rating raised.', '', ICON_SPELLSWORD, 0,
                               [(MOD_RATING, 0, 1 << CR_CRIT_SPELL), (MOD_RATING, 0, 1 << CR_HIT_SPELL)], {4: HIDDEN}),
    SPELLSWORD_MELEE_CRIT: ('Spellsword', 'Melee and ranged critical strike rating raised.', '', ICON_SPELLSWORD, 0,
                            [(MOD_RATING, 0, 1 << CR_CRIT_MELEE), (MOD_RATING, 0, 1 << CR_CRIT_RANGED)], {4: HIDDEN}),
    SPELLSWORD_MELEE_HIT: ('Spellsword', 'Melee and ranged hit rating raised.', '', ICON_SPELLSWORD, 0,
                           [(MOD_RATING, 0, 1 << CR_HIT_MELEE), (MOD_RATING, 0, 1 << CR_HIT_RANGED)], {4: HIDDEN}),
    BOOK_OVERCLOCK: ('Overclock',
                     'Gnomes learn their enemy and plan their next move. Maximum mana, rage, energy and runic power '
                     'increased by 5%. In combat Overclock boosts and cools down like an engine: every 5 sec another '
                     'step, up to 10, and after 10 sec at 10 steps it cools down and climbs again (one cycle a minute). '
                     'Each step makes abilities cost 1% less (whatever resource they use) and runes recharge 1% faster, '
                     'and tops up 1% of every resource you have. Out of combat the steps hold where they are, ready for '
                     'the next fight. Escape Artist also gives 60% more movement speed for 3 sec. Replaces Expansive '
                     'Mind.',
                     '', ICON_OVERCLOCK, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    OVERCLOCK: ('Overclock',
                'Maximum mana, rage, energy and runic power increased by 5%.',
                'Maximum mana, rage, energy and runic power increased by 5%.',
                ICON_OVERCLOCK, 0, [(MOD_INCREASE_ENERGY_PERCENT, 5, POWER_MANA),
                                    (MOD_INCREASE_ENERGY_PERCENT, 5, POWER_RAGE),
                                    (MOD_INCREASE_ENERGY_PERCENT, 5, POWER_ENERGY)], {4: HIDDEN, 7: KEPT_THROUGH_DEATH}),
    OVERCLOCK_RUNIC: ('Overclock', 'Maximum runic power increased by 5%.', '', ICON_OVERCLOCK, 0,
                      [(MOD_INCREASE_ENERGY_PERCENT, 5, POWER_RUNIC_POWER)], {4: HIDDEN, 7: KEPT_THROUGH_DEATH}),
    OVERCLOCK_STEPS: ('Overclock',
                      'Every 5 sec in combat, another step, up to 10; after 10 sec at 10 it cools down and climbs '
                      'again. Each step makes abilities cost 1% less and runes recharge 1% faster, and tops up 1% of '
                      'every resource. Out of combat the steps hold.',
                      'Steps of Overclock: the number on this icon. Per step, abilities cost 1% less and runes '
                      'recharge 1% faster, so 5 steps is 5% and 10 steps 10%.',
                      ICON_OVERCLOCK_STEPS, 10, [(MOD_POWER_COST_PCT, -1, ALL_SCHOOLS),
                                                 (MOD_POWER_REGEN_PERCENT, 1, POWER_RUNE),
                                                 (MOD_POWER_REGEN_PERCENT, 1, POWER_RUNE)],
                      {114: RUNE_BLOOD, 115: RUNE_UNHOLY}),  # MiscValueB of effects 2 and 3: the rune
    OVERCLOCK_STEPS_FROST: ('Overclock', 'Frost runes recharge 1% faster for each step.', '', ICON_OVERCLOCK_STEPS, 10,
                            [(MOD_POWER_REGEN_PERCENT, 1, POWER_RUNE)], {4: HIDDEN, 113: RUNE_FROST}),
    OVERCLOCK_ESCAPE: ('Escape Artist',
                       'Movement speed increased by 60% for 3 sec after Escape Artist.',
                       'Movement speed increased by $s1%.',
                       ICON_ROCKET_BOOTS, 0, [(MOD_INCREASE_SPEED, 60, 0)], {131: VISUAL_ROCKET_BOOTS}),
    BOOK_ARCANE_HUNGER: ('Arcane Hunger',
                         'Each ability or spell you use adds a stack of Arcane Hunger, up to 10. Per stack, abilities '
                         'deal and heal 1.5% more and cost 2% more, and you take 0.5% less damage (at 10: 15% more '
                         'damage and healing, 5% less damage taken, 20% more cost). Go 5 sec without using an ability '
                         'and the stacks fall off. Arcane Torrent eats every stack: '
                         'besides its usual effects, it restores 2% of every resource you have (mana, rage, energy, '
                         'runic power) per stack eaten, 20% at 10, and leaves you Satiated: no new stacks for 15 sec. '
                         'Arcane Torrent\'s cooldown is 1 min.',
                         '', 3384, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    ARCANE_HUNGER: ('Arcane Hunger',
                    'Each ability or spell adds a stack: abilities deal and heal 1.5% more and cost 2% more per stack, '
                    'and you take 0.5% less damage. Fades after 5 sec without using an ability. Arcane Torrent eats the '
                    'stacks for 2% of every resource each.',
                    'For each stack: damage and healing done increased by 1.5%, damage taken reduced by 0.5%, ability '
                    'costs increased by 2%. Fades after 5 sec without using an ability.',
                    3384, 10, [(MOD_DAMAGE_PERCENT_DONE, 0, ALL_SCHOOLS), (MOD_HEALING_DONE_PERCENT, 0, 0),
                               (MOD_POWER_COST_PCT, 2, ALL_SCHOOLS)]),  # achievement_bg_wineos
    ARCANE_SATIATED: ('Satiated',
                      'After Arcane Torrent, your hunger for magic is sated: Arcane Hunger can\'t build for 15 sec.',
                      'Your hunger for magic is sated. Arcane Hunger can\'t build.',
                      87, 0, [(DUMMY, 0, 0)], {4: 0x80000000 | DEBUFF | NO_IMMUNITIES}),  # Arcane Torrent's icon
    ARCANE_HUNGER_WARD: ('Arcane Hunger', 'Damage taken reduced by 0.5% for each stack of Arcane Hunger.', '', 3384, 0,
                         [(MOD_DAMAGE_PERCENT_TAKEN, 0, ALL_SCHOOLS)], {4: HIDDEN}),
    BOOK_PROSPECTOR: ('Prospector\'s Spirit',
                      'Natural explorers: each kind of find gives its own buff, stacking up to 3 times and lasting 8 '
                      'hours (finding more adds a stack and starts the 8 hours again). Mining a vein: 2% more Stamina '
                      'per stack. Herbalism: 2% more Intellect and Spirit. Skinning: 2% more Strength and Agility. '
                      'Treasure, from opening a chest that Find Treasure shows or discovering a new area: 2% more damage '
                      'and healing. Fishing a catch: 3% more running and swim speed, and at 3 stacks you can breathe '
                      'underwater. Discovering a new area also gives 50% more experience.',
                      '', 12202, 0, [(DUMMY, 0, 0)], {4: BOOK_PASSIVE}),
    PROSPECT_MINING: ('Prospector\'s Spirit: Mining',
                      'Stamina increased by 2% per stack, up to 3. Mining another vein adds a stack and starts the 8 '
                      'hours again.',
                      'Stamina increased by $s1% per stack.',
                      12199, 3, [(MOD_TOTAL_STAT_PERCENTAGE, 2, STAT_STAMINA)], {7: KEPT_THROUGH_DEATH}),  # inv_elemental_eternal_earth
    PROSPECT_HERBALISM: ('Prospector\'s Spirit: Herbalism',
                         'Intellect and Spirit increased by 2% per stack, up to 3. Gathering another herb adds a stack and '
                         'starts the 8 hours again.',
                         'Intellect and Spirit increased by $s1% per stack.',
                         12201, 3, [(MOD_TOTAL_STAT_PERCENTAGE, 2, STAT_INTELLECT),
                                    (MOD_TOTAL_STAT_PERCENTAGE, 2, STAT_SPIRIT)], {7: KEPT_THROUGH_DEATH}),  # inv_elemental_eternal_life
    PROSPECT_SKINNING: ('Prospector\'s Spirit: Skinning',
                        'Strength and Agility increased by 2% per stack, up to 3. Skinning another creature adds a stack '
                        'and starts the 8 hours again.',
                        'Strength and Agility increased by $s1% per stack.',
                        12200, 3, [(MOD_TOTAL_STAT_PERCENTAGE, 2, STAT_STRENGTH),
                                   (MOD_TOTAL_STAT_PERCENTAGE, 2, STAT_AGILITY)], {7: KEPT_THROUGH_DEATH}),  # inv_elemental_eternal_fire
    PROSPECT_TREASURE: ('Prospector\'s Spirit: Treasure',
                        'Damage and healing done increased by 2% per stack, up to 3. Opening another chest that Find '
                        'Treasure shows, or discovering a new area, adds a stack and starts the 8 hours again.',
                        'Damage and healing done increased by $s1% per stack.',
                        12202, 3, [(MOD_DAMAGE_PERCENT_DONE, 2, ALL_SCHOOLS), (MOD_HEALING_DONE_PERCENT, 2, 0)],
                        {7: KEPT_THROUGH_DEATH}),  # inv_elemental_eternal_shadow
    PROSPECT_FISHING: ('Prospector\'s Spirit: Fishing',
                       'Running speed on foot and swim speed increased by 3% per stack, up to 3; at 3 stacks you can '
                       'also breathe underwater. Another catch adds a stack and starts the 8 hours again.',
                       'Running and swim speed increased by $s1% per stack. At 3 stacks you can breathe underwater.',
                       12203, 3, [(MOD_SPEED_ALWAYS, 3, 0), (MOD_INCREASE_SWIM_SPEED, 3, 0)],
                       {7: KEPT_THROUGH_DEATH}),  # inv_elemental_eternal_water
    PROSPECT_WATER_BREATHING: ('Prospector\'s Spirit: Fishing', 'You can breathe underwater.', '', 12203, 0,
                               [(WATER_BREATHING, 0, 0)], {4: HIDDEN, 7: KEPT_THROUGH_DEATH}),
    TEMPORAL_STORE: ('Stored Time',
                     'Time stored from a cancelled Temporal Blast.',
                     'Your next Temporal Blast casts faster by the time you had already spent on the cancelled one.',
                     4828, 0, [(ADD_FLAT_MODIFIER, 0, SPELLMOD_CASTING_TIME)],
                     {122: 0x20000000, 208: 3, 36: 1}),  # Temporal Blast's class mask; one charge; the server sets the amount
    HOT_HANDS_MARK: ('Hot Hands',
                     'Spell critical strike chance against this target increased by 8% for the Mage whose Living Bomb is '
                     'on it.',
                     'Your Living Bomb\'s Mage has 8% more spell critical strike chance against you.',
                     3000, 0, [(MOD_CRIT_CHANCE_AGAINST_TARGET, 8, ALL_SCHOOLS)], {86: 6}),  # on the enemy; lasts as long as Living Bomb
    ABYSSAL_HUNGER: ('Abyssal Hunger',
                     'A chance equal to 10% plus your spell critical strike chance to fully absorb a physical hit and '
                     'store it for your next Life Tap.',
                     '', 4828, 0, [(SCHOOL_ABSORB, -1, PHYSICAL)], {4: PASSIVE}),  # hidden; the script decides each absorb
    SURGEONS_OATH: ('Dark Surgeon\'s Oath',
                    'Healing taken reduced by 30% while you are a Dark Surgeon.',
                    'Healing taken reduced by 30%.',
                    3836, 0, [(MOD_HEALING_PCT, -30, 0)], {4: PASSIVE}),  # hidden like a passive
}
SPELLS[VIRULENT_HARVEST] = ('Virulent Harvest',
                         'Each tick of your damage over time effects gives you a stack of Virulence, up to 200. Each '
                         'stack makes your damage over time effects deal 0.5% more damage (100% at 200 stacks). '
                         'Virulence lasts 5 sec, and each tick renews it: spread your damage over time effects to '
                         'build it faster.',
                         '', 1766, 0, [(DUMMY, 0, 0)],  # Ebon Plaguebringer's icon
                         {4: PASSIVE})
SPELLS[VIRULENCE] = ('Virulence',
                     'Damage over time effects deal 0.5% more damage per stack.',
                     'Your damage over time effects deal 0.5% more damage per stack. Each tick of them adds a stack.',
                     264, VIRULENCE_MAX_STACKS, [(DUMMY, 0, 0)],  # Crypt Fever's icon; the server reads the stacks
                     {40: LASTS_5_SEC})
SPELLS[FEEDING_FRENZY_CARD] = ('Feeding Frenzy',
                               'Your pet feeds on the rot you spread: it deals 5% more damage and attacks 5% faster for '
                               'each of your damage over time effects on each enemy within 30 yards, up to 100% more '
                               'of each.',
                               '', 221, 0, [(PERIODIC_DUMMY, 0, 0)],  # Raise Dead's icon
                               {4: PASSIVE, 98: ONE_SECOND})
SPELLS[FEEDING_FRENZY] = ('Feeding Frenzy',
                          '5% more damage and attack speed for each of the owner\'s damage over time effects on nearby '
                          'enemies.',
                          'Damage and attack speed increased by $s1%. One stack for each of your owner\'s damage over '
                          'time effects on enemies within 30 yards.',
                          108, 20, [(MOD_DAMAGE_PERCENT_DONE, 5, ALL_SCHOOLS), (MOD_MELEE_HASTE, 5, 0)],  # Ghoul Frenzy's icon
                          {9: HIDE_DURATION, 40: LASTS_3_SEC})
SPELLS[ACCELERATED_DECAY] = ('Accelerated Decay',
                             'Scourge Strike makes each of your damage over time effects on the target deal two ticks '
                             'at once, taking that time off its duration. Once every 10 sec.',
                             '', 3141, 0, [(DUMMY, 0, 0)],  # Blood Plague's icon
                             {4: PASSIVE})
SPELLS[ACCELERATED_DECAY_COOLDOWN] = ('Accelerated Decay', 'Accelerated Decay can\'t be used again yet.', '', 3141, 0,
                                      [(DUMMY, 0, 0)], {4: HIDDEN, 40: LASTS_10_SEC})
SPELLS[BLIGHTED_EARTH] = ('Blighted Earth',
                          'Your Death and Decay gives each enemy it hits your Blood Plague and Frost Fever, if it lacks '
                          'them.',
                          '', 264, 0, [(DUMMY, 0, 0)],  # Crypt Fever's icon
                          {4: PASSIVE})
SPELLS[POLARITY_SHIFT_CARD] = ('Polarity Shift',
                               'Teaches Polarity Shift: for 15 sec in Mana-forged Barrier, ranged attacks and spells '
                               'that hit you fire an Arcane Missile back at the attacker, and melee hits are struck '
                               'back. When it ends, nearby enemies are pulled to you and your Arcane Reactor vents. '
                               '2 min cooldown.',
                               '', ICON_ARCANE_MISSILES, 0, [(DUMMY, 0, 0)], {4: PASSIVE})
SPELLS[POLARITY_SHIFT] = ('Polarity Shift',
                          'Flips your Barrier for 15 sec: each enemy that hits you is answered, an Arcane Missile for '
                          'ranged attacks and spells and Polarity Strike for melee, at most once a second per enemy. '
                          'Each answer charges your Arcane Reactor. When it ends, enemies within 30 yards are pulled '
                          'to you and your reactor vents once.',
                          'Hits on you are answered with Arcane damage.',
                          ICON_ARCANE_MISSILES, 0, [(DUMMY, 0, 0)],
                          {4: 0, 12: STANCE_MANAFORGED_BARRIER, 29: 120000, 34: TAKEN_HITS, 35: 100,
                           40: LASTS_15_SEC, 205: 133, 206: 1500})
SPELLS[POLARITY_MISSILE] = ('Arcane Missile', 'Arcane damage from Polarity Shift.', '', ICON_ARCANE_MISSILES, 0, [],
                            {4: 0, 40: 0, 46: RANGE_100_YARDS, 47: as_float(20.0), 71: SCHOOL_DAMAGE, 74: 1, 80: 209,
                             86: TARGET_ENEMY, 131: VISUAL_ARCANE_MISSILE, 213: 1, 216: ONE, 225: ARCANE,
                             229: as_float(0.286)})
SPELLS[POLARITY_STRIKE] = ('Polarity Strike', 'Arcane damage from Polarity Shift.', '', ICON_ARCANE_MISSILES, 0, [],
                           {4: 0, 40: 0, 46: RANGE_100_YARDS, 71: SCHOOL_DAMAGE, 74: 1, 80: 149, 86: TARGET_ENEMY,
                            131: VISUAL_ARCANE_MISSILE, 213: 1, 216: ONE, 225: ARCANE, 229: as_float(0.2)})
SPELLS[COLLAPSE] = ('Collapse', 'Pulls enemies within 30 yards to you.', '', ICON_ARCANE_EXPLOSION, 0, [],
                    {4: 0, 40: 0, 71: PULL_TOWARDS, 74: 1, 86: TARGET_SOURCE, 89: TARGET_AREA_ENEMY,
                     92: RADIUS_30_YARDS, 213: 1, 216: ONE, 225: ARCANE})
SPELLS[ARCANE_REACTOR] = ('Arcane Reactor',
                          'While in Mana-forged Barrier, damage your shields absorb fills Containment: one stack per 5% '
                          'of your maximum health absorbed. At 10 stacks the reactor vents, dealing Arcane damage to all '
                          'enemies within 10 yards and restoring 2% of your maximum mana for each enemy hit.',
                          '', ICON_MANA_SHIELD, 0, [(DUMMY, 0, 0)], {4: PASSIVE})
SPELLS[CONTAINMENT] = ('Containment', 'Stored energy. At 10 stacks the reactor vents.',
                       'Absorbed damage stored. At 10 stacks your Arcane Reactor vents.',
                       ICON_ARCANE_EXPLOSION, 10, [(DUMMY, 0, 0)], {40: LASTS_30_SEC})
SPELLS[REACTOR_VENT] = ('Reactor Vent', 'Arcane damage to enemies around you, and mana back for each one hit.', '',
                        ICON_ARCANE_EXPLOSION, 0, [],
                        {4: 0, 40: 0, 71: SCHOOL_DAMAGE, 74: 1, 80: 399, 86: TARGET_SOURCE, 89: TARGET_AREA_ENEMY,
                         92: RADIUS_10_YARDS, 131: VISUAL_AEGIS_EXPLOSION, 213: 1, 216: ONE, 225: ARCANE,
                         229: as_float(0.5)})
SPELLS[APOSTATE_HOLY_FIRE_HIT] = ('Flames of the Apostate', 'Holy Fire has 6% more chance to hit.', '', 4828, 0,
                                  [(ADD_FLAT_MODIFIER, 6, SPELLMOD_RESIST_MISS_CHANCE)],
                                  {4: HIDDEN, 122: 0x100000, 208: 6})  # Holy Fire's class mask (Priest)
PROC_TRIGGER_SPELL, ADD_PCT_MODIFIER = 42, 108  # aura types
WEAPON_HITS = 0x4 | 0x10 | 0x40 | 0x100  # melee and ranged auto attacks and abilities
ICON_CORRUPTED_MAELSTROM = 4819
SPELLS[TWILIGHT_MAELSTROM_CARD] = ('Twilight Maelstrom',
                                   'Melee and ranged weapon hits sometimes grant Twilight Maelstrom: your next'
                                   ' Shadow or Holy damage spell casts 20% faster per '
                                   'stack, up to 5 stacks (instant at 5). Lasts 30 sec.',
                                   '', ICON_CORRUPTED_MAELSTROM, 0, [(PROC_TRIGGER_SPELL, 0, 0)],
                                   {4: PASSIVE, 34: WEAPON_HITS, 35: 100, 116: TWILIGHT_MAELSTROM})
SPELLS[TWILIGHT_MAELSTROM] = ('Twilight Maelstrom',
                              'Your next Shadow or Holy damage spell casts 20% faster per stack.',
                              'Your next Shadow or Holy damage spell casts $s1% faster.',
                              ICON_CORRUPTED_MAELSTROM, 5, [(ADD_PCT_MODIFIER, -20, SPELLMOD_CASTING_TIME)],
                              {4: 0, 36: 1, 40: LASTS_30_SEC})
SPELLS[VANGUARD_CARD] = ('Phaseblade Vanguard',
                          'Requires Mana-forged Barrier; works with any weapons. The Barrier\'s mana absorb is half as '
                          'strong. When damage would leave you below 75% '
                          'health, Overcharged Ward takes up to 20% of your maximum mana and turns three quarters of it into a shield that '
                          'stops all damage and fades away over 10 sec. It gets the same bonuses as Mana Shield (Arcane '
                          'Shielding, Empowered Mana Shield, Power Surge). It then needs 20 sec to recharge; if it recharges '
                          'while the ward is still up, it fires again if that makes the ward bigger. With no mana there is no ward. Each auto attack or extra attack (such as Windfury), hit or miss, takes '
                          'off 75% of that weapon\'s speed, or 150% if you hold one weapon. If damage breaks the ward, Phase Lunge is ready again. Your landed auto '
                          'attacks can trigger Power Surge, once every 6 sec. Channeled Mana (1 stack), Phase Swap and Disrupting Pulse (3 '
                          'stacks) put Phase Mark on enemies, not players, (3% less damage dealt per stack, up to 5, 2 on bosses, 15 sec). Each Vanguard has their own marks and only the strongest on an enemy applies; Phase Lunge, Twin Strikes and your direct Arcane damage pop yours. Teaches Phase Lunge, Twin Strikes, Phase '
                          'Swap and Disrupting Pulse.',
                          '', ICON_BLINK, 0, [(DUMMY, 0, 0), (SCHOOL_ABSORB, -1, ALL_SCHOOLS)], {4: PASSIVE})
SPELLS[VANGUARD_ARMED] = ('Overcharged Ward',
                          'The ward is ready.',
                          'Ready. Below 75% health it takes up to 20% of your maximum mana and turns three quarters of it into a shield that stops all damage and fades over 10 sec. No mana, no ward.',
                          ICON_MANA_SHIELD, 0, [(DUMMY, 0, 0)])
SPELLS[VANGUARD_WARD] = ('Overcharged Ward',
                         'Stops all damage until its amount is used up. Fades away over 10 sec. Gets the same bonuses as '
                         'Mana Shield.',
                         'Stopping all damage.',
                         ICON_MANA_SHIELD, 0, [(SCHOOL_ABSORB, 0, ALL_SCHOOLS)], {40: LASTS_10_SEC, 131: VISUAL_MANAFORGED_BARRIER})
SPELLS[VANGUARD_DRAINED] = ('Ward Drained',
                            'Overcharged Ward is recharging. Each auto attack or extra attack, hit or miss, takes off 75% of that weapon\'s '
                            'speed (150% with one weapon).',
                            'Overcharged Ward is recharging. Land hits to recharge it faster.',
                            ICON_MANA_SHIELD, 0, [(DUMMY, 0, 0)], {4: 0x80000000 | DEBUFF, 40: LASTS_20_SEC})
SPELLS[PHASE_LUNGE] = ('Phase Lunge',
                       'Dash up to 15 yards forward, striking up to 5 enemies in your path with your weapons. At the end '
                       'your weapons swing at once, then after a moment you blink back to where you started, striking '
                       'enemies on the way for half damage. Attacks against you miss for the whole lunge. Each strike pops the Phase Mark '
                       'on that enemy: it bursts for Arcane damage equal to 15% of your attack power or spell power, whichever is higher, per stack, with high threat. Below 50% health the cooldown is 6 sec. Not while rooted.',
                       '', ICON_BLINK, 0, [],
                       {4: 0, 12: STANCE_MANAFORGED_BARRIER, 29: 12000, 40: 0, 46: RANGE_SELF, 71: EFFECT_DUMMY,
                        74: 1, 86: TARGET_CASTER, 131: VISUAL_BLINK, 205: GLOBAL_COOLDOWN, 206: 1000})
SPELLS[LUNGE_STRIKE] = ('Phase Lunge', 'Main hand strike from Phase Lunge.', '', ICON_BLINK, 0, [],
                        {4: 0, 40: 0, 46: RANGE_100_YARDS, 71: WEAPON_PERCENT_DAMAGE, 74: 1, 80: 99,
                         86: TARGET_ENEMY, 213: MELEE, 216: ONE, 225: PHYSICAL})
SPELLS[LUNGE_STRIKE_OFF_HAND] = ('Phase Lunge', 'Off hand strike from Phase Lunge.', '', ICON_BLINK, 0, [],
                                 {4: 0, 7: REQUIRES_OFF_HAND, 40: 0, 46: RANGE_100_YARDS, 71: WEAPON_PERCENT_DAMAGE,
                                  74: 1, 80: 99, 86: TARGET_ENEMY, 213: MELEE, 216: ONE, 225: PHYSICAL})
SPELLS[PHASING] = ('Phasing', 'Attacks against you miss while you dash.', 'Attacks against you miss.',
                   ICON_BLINK, 0, [(MOD_ATTACKER_MELEE_HIT_CHANCE, -100, 0), (MOD_ATTACKER_RANGED_HIT_CHANCE, -100, 0),
                                   (MOD_ATTACKER_SPELL_HIT_CHANCE, -100, ALL_SCHOOLS)], {9: HIDE_DURATION})
SPELLS[LUNGING] = ('Phase Lunge', 'Lunging.', '', ICON_BLINK, 0, [(DUMMY, 0, 0)], {4: HIDDEN})
SPELLS[TWIN_STRIKES] = ('Twin Strikes',
                        'Leap at an enemy within 10 yards. Your next melee attack or ability within 15 sec is '
                        'followed at once by another strike for 100% weapon damage, with both weapons when dual '
                        'wielding, and high threat. The follow-up pops the Phase Mark on the target as if it had 2 '
                        'more stacks. Each follow-up hit recharges Overcharged Ward like an auto attack. Ward up: each follow-up also '
                        'deals Arcane damage equal to 10% of what is left on Overcharged Ward. Ward down: each '
                        'follow-up restores 1% of your maximum mana. Each time Overcharged Ward breaks, the cooldown drops by 10 sec. Off the global cooldown. '
                        'Not while lunging.',
                        '', ICON_BLADE_FLURRY, 0, [],
                        {4: 0, 12: STANCE_MANAFORGED_BARRIER, 29: 30000, 40: 0, 46: RANGE_10_YARDS,
                         71: EFFECT_DUMMY, 74: 1, 86: TARGET_ENEMY, 131: VISUAL_BLINK, 213: 0})
SPELLS[TWIN_READY] = ('Twin Strikes', 'Your next melee attack is followed at once by another strike.',
                      'Your next melee attack is followed at once by another strike.', ICON_BLADE_FLURRY, 0,
                      [(DUMMY, 0, 0)], {40: LASTS_15_SEC})
SPELLS[TWIN_FOLLOW_UP] = ('Twin Strikes', 'Main hand follow-up strike from Twin Strikes.', '', ICON_BLADE_FLURRY, 0, [],
                          {4: 0, 40: 0, 46: RANGE_100_YARDS, 71: WEAPON_PERCENT_DAMAGE, 74: 1, 80: 99,
                           86: TARGET_ENEMY, 131: VISUAL_STORMSTRIKE, 213: MELEE, 216: ONE, 225: PHYSICAL})
SPELLS[PHASE_SWAP] = ('Phase Swap',
                      'Fire an Arcane bolt at an enemy. When it lands, swap places with it, interrupting its spellcasting, hitting it for a little Arcane '
                      'damage and taunting it for 3 sec. It and up to 4 more enemies within 8 yards of where you land '
                      'get 3 stacks of Phase Mark. Players, bosses, training dummies and enemies that are rooted, stunned or cannot be moved are '
                      'interrupted and taunted but stay put. Ward ready: it fires when the bolt lands, so you can open a fight with it. '
                      'Ward up: Discharge. Overcharged Ward ends, and what was left on it is split as Arcane damage '
                      'with high threat between the marked enemies; this counts as the ward breaking. If it lands '
                      'during Phase Lunge, you stay where it puts you and do not blink back.',
                      '', ICON_SHADOWSTEP, 0, [],
                      {4: 0, 12: STANCE_MANAFORGED_BARRIER, 29: 20000, 40: 0, 46: RANGE_20_YARDS, 47: as_float(24.0), 71: EFFECT_DUMMY,
                       74: 1, 86: TARGET_ENEMY, 131: VISUAL_ARCANE_MISSILE, 205: GLOBAL_COOLDOWN, 206: 1000, 213: MAGIC,
                       225: ARCANE})
SPELLS[DISRUPTING_PULSE] = ('Disrupting Pulse',
                            'An Arcane pulse at your target: every enemy within 10 yards of it takes a little Arcane damage '
                            'with high threat and gets 3 stacks of Phase Mark. Then every enemy within 40 yards carrying your Phase Mark '
                            'has 5% less chance to hit with attacks and spells per stack for 6 sec. Ward up: Overcharged Ward lasts 2 sec longer.',
                            '', ICON_PSYCHIC_SCREAM, 0, [],
                            {4: 0, 12: STANCE_MANAFORGED_BARRIER, 29: 180000, 40: 0, 46: RANGE_40_YARDS, 71: EFFECT_DUMMY, 74: 1,
                             86: TARGET_ENEMY, 204: 5, 205: GLOBAL_COOLDOWN, 206: 1000, 213: MAGIC,
                             225: ARCANE})  # 204: costs 5% of base mana, which comes out of the next ward
SPELLS[PULSE_BLAST] = ('Disrupting Pulse', 'A small Arcane blast with high threat.', '', ICON_PSYCHIC_SCREAM, 0, [],
                       {4: 0, 40: 0, 46: RANGE_100_YARDS, 71: SCHOOL_DAMAGE, 74: 1, 80: 99, 86: TARGET_ENEMY,
                        131: VISUAL_ARCANE_BLAST, 213: MAGIC, 216: ONE, 225: ARCANE, 229: as_float(0.2)})
SPELLS[SWAP_TAUNT] = ('Phase Swap', 'Taunted.', 'Taunted.', ICON_SHADOWSTEP, 0, [(MOD_TAUNT, 0, 0)],
                      {4: DEBUFF, 40: LASTS_3_SEC_EXACT, 46: RANGE_100_YARDS, 72: ATTACK_ME, 75: 1, 86: TARGET_ENEMY,
                       87: TARGET_ENEMY, 213: 0})
SPELLS[PHASE_MARK] = ('Phase Mark',
                      'Marked by Phaseblade Vanguard: deals 3% less damage per stack, up to 5 stacks (2 on bosses); only the strongest mark applies. The Vanguard who '
                      'placed it pops it with Phase Lunge, Twin Strikes or direct Arcane damage.',
                      'Damage dealt reduced by 3% per stack.', ICON_ARCANE_EXPLOSION, 5,
                      [(MOD_DAMAGE_PERCENT_DONE, -3, ALL_SCHOOLS)], {4: DEBUFF, 7: STACKS_PER_CASTER, 40: LASTS_15_SEC})
SPELLS[MARK_BURST] = ('Phase Mark', 'A popped Phase Mark bursts for Arcane damage with high threat.', '',
                      ICON_ARCANE_EXPLOSION, 0, [],
                      {4: 0, 40: 0, 46: RANGE_100_YARDS, 71: SCHOOL_DAMAGE, 74: 1, 80: 0, 86: TARGET_ENEMY,
                       7: ALWAYS_HIT, 131: VISUAL_ARCANE_BLAST, 213: MAGIC, 216: ONE, 225: ARCANE})  # damage from attack or spell power, set by the server
SPELLS[DISRUPTED] = ('Disrupted', 'Chance to hit with attacks and spells reduced, 5% per Phase Mark stack.',
                     'Chance to hit reduced.', ICON_PSYCHIC_SCREAM, 0,
                     [(MOD_HIT_CHANCE, -5, 0), (MOD_SPELL_HIT_CHANCE, -5, ALL_SCHOOLS)],
                     {4: DEBUFF, 40: LASTS_6_SEC, 46: RANGE_100_YARDS, 86: TARGET_ENEMY,
                      87: TARGET_ENEMY})  # the server sets 5% per stack of your mark
for _card, _slot, _toll in ((SECOND_COMPANION, 'first', SECOND_COMPANION_TOLL), (THIRD_COMPANION, 'second', THIRD_COMPANION_TOLL)):
    SPELLS[_card] = (('Second' if _card == SECOND_COMPANION else 'Third') + ' Companion',
                     f'While your pet is out, the pet in your {_slot} stable slot follows you too and fights at your '
                     f'side. It obeys your pet bar\'s commands and stances, and leaves, dies and comes back with your '
                     f'pet: Call Pet, Dismiss Pet and Revive Pet work on both. It uses the abilities and talents it '
                     f'had when you stabled it. While it is out you deal and heal {COMPANION_TOLL_PCT}% less.',
                     '', ICON_CALL_STABLED_PET, 0, [(DUMMY, 0, 0)], {4: PASSIVE})
    SPELLS[_toll] = ('Divided Focus',
                     f'Damage and healing done reduced by {COMPANION_TOLL_PCT}% while a stable companion fights at '
                     f'your side.',
                     f'Damage and healing done reduced by {COMPANION_TOLL_PCT}%.',
                     ICON_BESTIAL_WRATH, 0,
                     [(MOD_DAMAGE_PERCENT_DONE, -COMPANION_TOLL_PCT, ALL_SCHOOLS),
                      (MOD_HEALING_DONE_PERCENT, -COMPANION_TOLL_PCT, 0)],
                     {4: 0x80000000 | DEBUFF | NO_IMMUNITIES})  # Divine Shield and the like must not strip it
for _spell, _schools in RESONANCE_PENALTY.items():
    SPELLS[_spell] = ('Resonance', 'Damage with the other elements reduced by 30%.', '', 4828, 0,
                      [(MOD_DAMAGE_PERCENT_DONE, -30, _schools)], {4: HIDDEN})

MOD_XP_PCT, XP_FROM_EVERYTHING, MOD_XP_QUEST_PCT = 200, 15, 291  # XP_PCT misc: kills 1, professions 4, BGs 8
ALL_STATS = 0xFFFFFFFF  # quest XP reads only MOD_XP_QUEST_PCT
LASTS_1_HOUR, ICON_FISHING, ICON_BROKEN_REEL = 42, 580, 133
SPELLS[ANGLERS_BOUNTY] = ('Angler\'s Bounty',
                          'A master trophy was handed in to the Anglers in this city: 5% more experience and 3% '
                          'more of all stats for 1 hour. Lost on death.',
                          '5% more experience, 3% more of all stats.',
                          ICON_FISHING, 0, [(MOD_XP_PCT, 5, XP_FROM_EVERYTHING), (MOD_XP_QUEST_PCT, 5, 0),
                                        (MOD_TOTAL_STAT_PERCENTAGE, 3, ALL_STATS)],
                          {4: 0, 40: LASTS_1_HOUR})
SPELLS[SEAFARER] = ('Seafarer\'s Stride', 'Swimming speed increased by 60%, and you can breathe under water.', '',
                    ICON_FISHING, 0, [(MOD_INCREASE_SWIM_SPEED, 60, 0), (WATER_BREATHING, 1, 0)], {4: PASSIVE})
SPELLS[MASTER_ANGLER] = ('Master Angler',
                         'Increases attack power by 120 and spell power by 70 for 20 sec.',
                         'Attack power increased by 120, spell power by 70.',
                         ICON_BROKEN_REEL, 0, [(MOD_ATTACK_POWER, 120, 0), (MOD_RANGED_ATTACK_POWER, 120, 0),
                                               (MOD_DAMAGE_DONE, 70, MAGIC_SCHOOLS)], {4: 0, 40: LASTS_20_SEC})
SPELLS[MASTER_ANGLER_HEALING] = ('Master Angler', 'Healing done increased by 70.', '', ICON_BROKEN_REEL, 0,
                                 [(MOD_HEALING_DONE, 70, 0)], {4: HIDDEN, 40: LASTS_20_SEC})
MOD_SKILL, SKILL_FISHING, LASTS_10_MIN, EFFECT_DUMMY, ICON_BAIT = 30, 356, 6, 3, 287
SPELLS[ZONE_LURE] = ('Zone Lure',
                     'Increases your fishing skill by 50 for 10 min, only in the zone the lure was made for.',
                     'Fishing skill increased by 50 in this zone.',
                     ICON_FISHING, 0, [(MOD_SKILL, 50, SKILL_FISHING)], {4: 0, 40: LASTS_10_MIN})
SPELLS[TOSS_BAIT] = ('Toss Bait',
                     'Toss the bait into open water within 20 yards to raise a fish school for 3 min or 5 catches.',
                     '', ICON_BAIT, 0, [(0, 0, 0)], {4: 0, 40: 0, 71: EFFECT_DUMMY})
SPELLS[STORMCALLER_LURE] = ('Stormcaller\'s Lure', 'Increases your fishing skill by 50 for 10 min.',
                            'Fishing skill increased by 50.', ICON_FISHING, 0, [(MOD_SKILL, 50, SKILL_FISHING)],
                            {4: 0, 40: LASTS_10_MIN})
SPELLS[PREPARE_BAIT] = ('Prepare Bait', "Combine 5 of this zone's common fish into its bait.", '',
                        ICON_BAIT, 0, [(0, 0, 0)], {4: 0, 40: 0, 71: EFFECT_DUMMY})

# The quick bites eat like the cooked fish (the stock Food spells 433, 434, 1127, 1129 and 1131: seated, broken by
# damage, the food cooldown), only the same health comes in 10 sec: amount per 5 sec, then the stock spell's level.
# The server heals 2/5 of the amount, rounded down, every 2 sec: the text says what that adds up to.
FOOD_CATEGORY, FOOD_FLAGS, NOT_SEATED_OR_DAMAGED, MOD_REGEN = 11, 402653440, 262272, 84
ICON_FOOD, VISUAL_EATING = 358, 51
for _spell, (_name, _per_5_sec, _stock_seconds, _level) in zip(QUICK_BITES, [
        ('Mackerel Bites', 17, 18, 5), ('Mud Snapper Bites', 58, 21, 15), ('Rockscale Bites', 162, 27, 35),
        ('Yellowtail Bites', 232, 30, 45), ('Salmon Bites', 358, 30, 55)]):
    _amount = round(_per_5_sec * _stock_seconds / 10)
    SPELLS[_spell] = ('Food', f'Restores {5 * (2 * _amount // 5)} health over 10 sec. Stay seated to keep eating.', '',
                      ICON_FOOD, 0, [(MOD_REGEN, _amount, 0)],
                      {1: FOOD_CATEGORY, 4: FOOD_FLAGS, 30: 60000, 31: 1, 32: NOT_SEATED_OR_DAMAGED, 35: 101,
                       38: _level, 40: LASTS_10_SEC, 101: ONE, 131: VISUAL_EATING, 135: 50, 230: ONE})
# The sashimi's buffs are in the core's Well Fed group (file 489 adds them), so they replace food buffs. Each is 1.5
# times the cooked dish's stock buff (18191 Stamina +10, 18194 mana 10 per 5 sec, 18222 health 6 per 5 sec, 18192
# Agility +10), with that buff's icon. Not in combat, like food.
WELL_FED_FLAGS, NOT_IN_COMBAT, LASTS_15_MIN = 0x28000000, 0x10000000, 347
MOD_STAT, MOD_POWER_REGEN, PERIODIC_HEAL = 29, 85, 8
for _spell, (_text, _aura_text, _icon, _effect, _extra) in zip(SASHIMI, [
        ('Increases Stamina by 15 for 15 min.', 'Stamina increased by 15.', 1612, (MOD_STAT, 15, STAT_STAMINA), {}),
        ('Restores 15 mana every 5 sec for 15 min.', 'Regenerating 15 mana every 5 seconds.', 338,
         (MOD_POWER_REGEN, 15, 0), {5: 1024}),
        ('Restores 9 health every 5 sec for 15 min.', 'Regenerating 9 health every 5 seconds.', 299,
         (PERIODIC_HEAL, 9, 0), {98: 5000}),
        ('Increases Agility by 15 for 15 min.', 'Agility increased by 15.', 1613, (MOD_STAT, 15, STAT_AGILITY), {})]):
    SPELLS[_spell] = ('Well Fed', _text, _aura_text, _icon, 0, [_effect],
                      {4: WELL_FED_FLAGS | NOT_IN_COMBAT, 38: 55, 40: LASTS_15_MIN, **_extra})
# The sashimi recipes: Cooking crafts like the stock ones (Slitherskin Mackerel, 7752) without the cooking fire.
# (name, raw fish, the item it makes; sashimi.py makes the items and recipes)
SASHIMI_RECIPES = [('Mackerel Bites', 6303, 9311011), ('Mud Snapper Bites', 6289, 9311012),
                   ('Rockscale Bites', 6362, 9311013), ('Yellowtail Bites', 4603, 9311014),
                   ('Salmon Bites', 13889, 9311015), ('Mightfish Sashimi', 13754, 9311016),
                   ('Nightfin Sashimi', 13759, 9311017), ('Sunscale Sashimi', 13760, 9311018),
                   ('Squid Sashimi', 13755, 9311019)]
CREATE_ITEM, CRAFT_FLAGS, CRAFT_FLAGS_EX, CASTS_3_SEC, CRAFT_INTERRUPTS, VISUAL_COOKING, ICON_COOKING = \
    24, 65568, 1024, 5, 15, 3881, 140
for _spell, (_name, _fish, _item) in zip(SASHIMI_CRAFTS, SASHIMI_RECIPES):
    SPELLS[_spell] = (_name, '', '', ICON_COOKING, 0, [(0, 1, 0)],
                      {4: CRAFT_FLAGS, 5: CRAFT_FLAGS_EX, 28: CASTS_3_SEC, 31: CRAFT_INTERRUPTS, 35: 101, 40: 0,
                       52: _fish, 60: 1, 71: CREATE_ITEM, 95: 0, 107: _item, 131: VISUAL_COOKING})
SPELLS[TACKLE_BOX] = ('Open Tackle Box', 'Open the box to see what the Anglers packed.', '', ICON_FISHING, 0,
                      [(0, 0, 0)], {4: 0, 40: 0, 71: EFFECT_DUMMY})

# Spell charge categories the client shows for spells whose charges the server changes:
# category -> (maximum, recovery ms), and spell -> category (SpellChargesCategory.dbc / SpellCharges.dbc).
CHARGE_CATEGORIES = {9001: (3, 8000),  # Dark Transfusion (spell_wcme_dark_transfusion)
                     9003: (3, 10000)}  # Build: Firepot Drone (patch 55 sets the same on the server)
CHARGE_LINKS = {**dict.fromkeys((978640, *range(978920, 978927), 978928), 9001),  # every rank of Dark Transfusion
                289190: 9003}
RANKS = {spell: 'Racial Passive' for spell in (BOOK_PLAINSRUNNING, BOOK_BLOODRUSH, BOOK_AMBUSH, BOOK_VOODOO, BOOK_RADIANT,
                                               BOOK_GRAVE_DEFIANCE, BOOK_SPELLSWORD, BOOK_OVERCLOCK,
                                               BOOK_ARCANE_HUNGER, BOOK_PROSPECTOR)}

# Rows we used to add and still delete, so servers that ran an older file lose them
RETIRED_PROCS = [ABYSSAL_HUNGER, AMBUSH]  # Ambush: the server spends its stacks at the cast since 30 Nov
RETIRED_SCRIPTS = ['spell_wcme_abyssal_hunger']
# Comment lines at the end of the SQL file
NOTES = ["-- Abyssal Hunger (9990020) keeps its spell row (the client patch has it) but nothing applies it since review 2026-11-18:",
         "-- Feeding the Abyss is the core's own."]

# spell_script_names rows: id -> script (in the server patch named next to the spell)
SCRIPTS = {
    BARRIER_SHIELD: 'spell_wcme_manaforged_barrier',  # patches/60-manaforged-barrier.ps1
    FEEDING_FRENZY_CARD: 'spell_wcme_feeding_frenzy',  # mystic-enchants-scripts.patch
    ACCELERATED_DECAY: 'spell_wcme_accelerated_decay',  # mystic-enchants-scripts.patch
    907862: 'spell_wcme_rime_lash',  # Rime Lash's Windfury bonus (patches/C3-dk-enchant-fixes.ps1)
    288850: 'spell_wcme_judgement_of_ebon_vengeance',  # its Judgement per Ebon Corruption stack (patch C3)
    288800: 'spell_wcme_death_tap',  # Death Tap: health for a Death Rune (patch C3)
    52212: 'spell_wcme_blighted_earth',  # Blighted Earth: Death and Decay's damage (patches/C2-disease-pull-rework.ps1)
    1152212: 'spell_wcme_blighted_earth',  # and CoA's copy of it
    288811: 'spell_wcme_soul_reaper',  # Soul Reaper: triple ticks below 35% and the haste on expiry (patches/C6-dk-ability-fixes.ps1)
    288860: 'spell_wcme_soul_reaper',  # its ranks 2-7
    288861: 'spell_wcme_soul_reaper',
    288862: 'spell_wcme_soul_reaper',
    288863: 'spell_wcme_soul_reaper',
    288864: 'spell_wcme_soul_reaper',
    288865: 'spell_wcme_soul_reaper',
    288820: 'spell_wcme_breath_of_sindragosa',  # Breath of Sindragosa's pulse: +10% on your Frost Fever (patch C6)
    288876: 'spell_wcme_breath_of_sindragosa',  # its ranks 2-5
    288877: 'spell_wcme_breath_of_sindragosa',
    288878: 'spell_wcme_breath_of_sindragosa',
    288879: 'spell_wcme_breath_of_sindragosa',
    POLARITY_SHIFT: 'spell_wcme_polarity_shift',  # patches/D0-arcane-shield-enchants.ps1
    COLLAPSE: 'spell_wcme_polarity_collapse',  # patches/D0-arcane-shield-enchants.ps1
    ARCANE_REACTOR: 'spell_wcme_arcane_reactor',  # patches/D0-arcane-shield-enchants.ps1
    REACTOR_VENT: 'spell_wcme_reactor_vent',  # patches/D0-arcane-shield-enchants.ps1
    VANGUARD_CARD: 'spell_wcme_phaseblade_vanguard',  # patches/D2-phaseblade-vanguard.ps1
    VANGUARD_WARD: 'spell_wcme_ward_shield',  # shows the ward on the health bar, absorbs nothing itself (patch D2)
    PHASE_LUNGE: 'spell_wcme_phase_lunge',  # patches/D2-phaseblade-vanguard.ps1
    TWIN_STRIKES: 'spell_wcme_twin_strikes',  # patches/D2-phaseblade-vanguard.ps1
    PHASE_SWAP: 'spell_wcme_phase_swap',  # patches/D2-phaseblade-vanguard.ps1
    DISRUPTING_PULSE: 'spell_wcme_disrupting_pulse',  # patches/D2-phaseblade-vanguard.ps1
    ZONE_LURE: 'spell_wcme_zone_lure',  # patches/E7-angler-tackle.ps1
    TOSS_BAIT: 'spell_wcme_toss_bait',  # patches/E7-angler-tackle.ps1
    PREPARE_BAIT: 'spell_wcme_prepare_bait',  # patches/E7-angler-tackle.ps1
    TACKLE_BOX: 'spell_wcme_tackle_box',  # patches/E9-angler-bounty.ps1
    20578: 'spell_wcme_cannibalize',  # Cannibalize's channel: Grave Feast charges and Gorged (patches/72-racial-grave-defiance.ps1)
}

# spell_proc rows (charges used up by the next ability): id -> (ProcFlags, SpellTypeMask, SpellPhaseMask, Charges)
PROCS = {
    # Used by the next ability that lands, whatever it does: damage and heals, and also spells that only apply an aura
    # (Renew, Corruption: they would otherwise keep the +50% on every cast, and buffs can't be told apart from them).
}

STRINGS = {136: 0, 170: 1, 187: 2}  # enUS name, description, aura text (index into the tuple above)
RANK_COL = 153  # enUS rank text (the line under the name in the spellbook)
FLOAT_COLS = {47, 77, 78, 79, 101, 102, 103, 119, 120, 121, 216, 217, 218, 229, 230, 231}
# spell_dbc columns declared unsigned (AzerothCore's schema); the rest are signed.
UNSIGNED = set(range(1, 13)) | {14} | set(range(16, 41)) - {41} | set(range(42, 47)) | set(range(48, 52)) | {71, 72, 73} | \
    set(range(83, 101)) | set(range(104, 110)) | {116, 117, 118} | set(range(122, 136)) | {152, 169, 186, 203} | \
    set(range(204, 216)) | set(range(219, 224)) | {225, 226, 227, 232, 233}


def row(spell, fields=234, string_flags=0xFE0000FE):
    _, _, _, icon, stack, effects, *extra = SPELLS[spell]
    r = [0] * fields
    r[0] = spell
    r[4] = 0x80000000          # can't be cancelled by right-click
    r[28] = 1                  # instant
    r[40] = 21                 # lasts until the server removes it
    r[46] = 1                  # self
    r[49] = stack              # stacks (each stack multiplies the amounts)
    r[68] = 0xFFFFFFFF         # no item requirement
    for i, (aura, amount, misc) in enumerate(effects):
        r[71 + i] = 6          # apply aura
        r[74 + i] = 1          # die sides: amount = base points + 1
        r[80 + i] = (amount - 1) & 0xFFFFFFFF
        r[86 + i] = 1          # on self
        r[95 + i] = aura
        r[110 + i] = misc
        r[216 + i] = ONE
    r[133] = icon
    r[213], r[225] = 1, 1
    for col, v in (extra[0] if extra else {}).items():
        r[col] = v & 0xFFFFFFFF
    for flags in (152, 169, 186, 203):
        r[flags] = string_flags
    return tuple(r)


def string_of(spell, col):
    texts = SPELLS[spell]
    if col == RANK_COL:
        return RANKS.get(spell, '')
    return texts[STRINGS[col]] if col in STRINGS else ''


def sql(fields=234):
    def value(col, v, spell):
        if 136 <= col <= 203 and col not in (152, 169, 186, 203):
            return "'" + string_of(spell, col).replace("\\", "\\\\").replace("'", "''") + "'"
        if col in FLOAT_COLS:
            return repr(struct.unpack('<f', struct.pack('<I', v))[0])
        return str(v) if col in UNSIGNED else str(struct.unpack('<i', struct.pack('<I', v))[0])
    out = ["-- Our own spells: buff icons for server-side features (client-patch/custom_spells.py writes this file; the",
           "-- client patch carries the same rows). Safe to run again; 000-reset removes rows listed in wcme_owned first."]
    ids = sorted(SPELLS)
    out.append("INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES " + ", ".join(f"('spell_dbc', {i})" for i in ids) + ";")
    out.append("DELETE FROM `spell_dbc` WHERE `ID` IN (" + ", ".join(map(str, ids)) + ");")
    out.append("INSERT INTO `spell_dbc` VALUES")
    out.append(",\n".join("(" + ", ".join(value(c, v, i) for c, v in enumerate(row(i, fields))) + ")" for i in ids) + ";")
    procs = sorted(PROCS)
    if procs:
        out.append("INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES " + ", ".join(f"('spell_proc', {i})" for i in procs) + ";")
    out.append("DELETE FROM `spell_proc` WHERE `SpellId` IN (" + ", ".join(map(str, sorted(procs + RETIRED_PROCS))) + ");")
    if procs:
        out.append("INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, "
                   "`SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, "
                   "`DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES")
        out.append(",\n".join(f"({i}, 0, 0, 0, 0, 0, {f}, {s}, {ph}, 0, 0, 0, 0, 100, 0, {c})"
                              for i, (f, s, ph, c) in ((i, PROCS[i]) for i in procs)) + ";")
    scripts = sorted(SCRIPTS)
    out.append("DELETE FROM `spell_script_names` WHERE `ScriptName` IN (" +
               ", ".join(f"'{name}'" for name in [SCRIPTS[i] for i in scripts] + RETIRED_SCRIPTS) + ");")
    out.append("INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES " +
               ", ".join(f"({i}, '{SCRIPTS[i]}')" for i in scripts) + ";")
    out += NOTES
    return "\n".join(out) + "\n"


def icon_dbc(spell_icons):
    """The client's SpellIcon.dbc (a Dbc) with our ICONS rows added, as (rows, string_of) for dbc.write_dbc."""
    rows = [rec for i, rec in sorted(spell_icons.rows.items()) if i not in ICONS] + [(i, 0) for i in sorted(ICONS)]
    return rows, lambda rec, col: ICONS[rec[0]] if rec[0] in ICONS else spell_icons.string(spell_icons.rows[rec[0]][col])


if __name__ == '__main__':
    print(sql(), end='')
