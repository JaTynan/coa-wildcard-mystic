"""Writes launcher/site/builds.json, the example builds on the website's Build planner: the Wildcard builds our bots
aim for. Each Wildcard bot is given one build of its fighting style (tank, healer, melee, ranged or caster) and rolls
towards it (WildcardBuildFor in SQUID's mod-playerbots, src/Ai/Class/Coa/CoaWildcardPicks.cpp).

The builds live in that C++ file, which is not in this repository and not on the VM, so this is run by hand from the
repository root after the pinned SQUID release changes, with a checked-out copy, for example a pre-flight workspace:

  python3 -I scripts/bot_builds.py /tmp/wcN/core/modules/mod-playerbots/src/Ai/Class/Coa/CoaWildcardPicks.cpp

Only names and Character Advancement entry ids are copied: "core" are the entries a build is made of (weight 4),
"support" the ones that feed it (2 or 3). Entries a build avoids (below 0) are left out.

PLAYER_BUILDS are builds players have worked out and shared. They are kept here, added after the bot builds, and
carry "by" and "how" (the rotation, shown under the build on the planner). SUPERSEDED_BOT_BUILDS are bot builds left
off the website because a player build replaces them there; the bots still aim for them.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'launcher' / 'site' / 'builds.json'
PLAYER_BUILDS = [
    {'name': 'Cryotherapist', 'role': 'Healer', 'by': 'James',
     'core': [40008, 40127, 42044, 40093, 40901, 40840, 40264, 42048, 40010, 40207, 42019, 40161, 40208, 40043,
              36463, 36467, 36465],
     'support': [],
     'how': ['Talents: Cryotherapist, Spirit Frost and Fingers of Light. Gear: Oracle\'s Vestments 5 set and '
             'Cenarion 3 set. Earthliving Weapon works in place of Flametongue.',
             'Put Frozen Light on the tank.',
             'Before the pull, cast Circle of Healing or Prayer of Healing to build Fingers of Light (a better chance '
             'of Fingers of Frost, if you know it).',
             'Then spam Frostbolt. Every other Frostbolt gives a Spirit Frost charge, up to 5: Greater Heal becomes '
             'instant and Prayer of Healing casts in half the time.',
             'Spend the charges on Prayer of Healing or Greater Heal as needed, and weave in Circle of Healing. The '
             'heals build Fingers of Light again, so repeat.',
             'Never cast Penance: it eats the charges and heals for almost nothing.']},
    {'name': 'Bulwark (Defensive Stance)', 'role': 'Tank', 'by': 'James',
     'core': [42069, 40137, 40187, 42038, 40245, 40192, 40999, 40247, 40070, 40031,
              40675, 40703, 40897, 40705, 41027, 40880],
     'support': [],
     'how': ['Bulwark comes from the Bulwark Legendary enchant, so it needs no card. Other enchants: Crackling Thunder, '
             'Blunt Force Trauma, Precision, Shield Mastery, Taunting Shield Slam, Natural Disaster.',
             'Shield Slam, Revenge, Bulwark and most talents here only work in Defensive Stance. Holy Shield, '
             'Redoubt and Crimson Champion need Righteous Fury, so they are in the other tank build.',
             'Stats: Stamina, Strength, block value, dodge, parry. Reach 8% hit and get close to 26 expertise.',
             'Dungeons: Consecration for area threat. Raids: swap it for Barkskin.',
             'Pull with Charge, then Bulwark. Shield Slam, then Revenge, then Hammer of the Righteous; Bulwark again '
             'on cooldown or for big hits. Thunder Clap and Consecration on packs.']},
    {'name': 'Righteous Fury shield tank', 'role': 'Tank', 'by': 'James',
     'core': [40246, 40247, 40187, 40137, 40653, 40999, 40288, 40785, 40031, 40070,
              40647, 40783, 40668, 40683, 40675, 40998],
     'support': [],
     'how': ['Enchants: Crimson Champion; Baleful Hammer, Crackling Thunder; Precision, Redoubt; Natural Disaster.',
             'Holy Shield, Shield of Righteousness, Redoubt, Ardent Defender and Touched by the Light only work in '
             'Righteous Fury, and Crimson Champion and Baleful Hammer need Holy Shield. Shield Slam and Revenge do '
             'not work here.',
             'Stats: Stamina, Strength, block value, dodge, parry. Reach 8% hit and get close to 26 expertise.',
             'Keep Holy Shield up: Hammer of the Righteous adds 4 charges with Baleful Hammer. Then Shield of '
             'Righteousness, Avenger\'s Shield to pull, Consecration and Thunder Clap on packs.',
             'Divine Protection and Shield Wall are the cooldowns.']},
    {'name': 'Shadowseer', 'role': 'Caster', 'by': 'a community video guide, adapted for Wildcard',
     'core': [40050, 40019, 40093, 40087, 40554, 40722, 40204, 42061, 40463, 40249,
              40552, 40558, 40723, 40551, 40893, 40454, 40097, 40575],
     'support': [],
     'how': ['Talents (22 of 25 points): Improved Shadow Bolt 5, Ruin 5, Shadow and Flame 3, Bane 3, Backdraft 3, '
             'Darkness 3. Spend the last 3 on a lucky Shadow Mastery; Curse of the Elements is the best lucky ability.',
             'Enchants: Pure Shadow (Legendary); Dusk Till Dawn, Mindburn, Growing Corruption (Epic); 3 Fierce Mind, '
             '3 Improved Shadow Bolt, 3 Focused Shadow Bolt, Precision, Balance of Power, Celestial Focus, Glyph of '
             'Shadow. Mindburn needs Darkness at rank 3.',
             'Stats: spell power, then Spirit (Fel Armor, Fierce Mind and Glyph of Shadow turn it into spell power), '
             'Intellect, crit, haste.',
             'Before the pull: Fel Armor, Shadowform, Mark of the Wild. Open with Corruption and three Shadow Bolts.',
             'Mind Blast whenever it is ready: Backdraft makes the next 3 Shadow Bolts cast 30% faster.',
             'Shadowburn on cooldown once Dusk Till Dawn has 3 to 5 stacks: it hits 3 targets and spreads Corruption. '
             'Mindburn then resets Mind Blast, so Mind Blast straight after.',
             'Shadowfury when Pure Shadow has 10 stacks, for Shadow Crash. Packs: Seed of Corruption (Growing '
             'Corruption spreads Corruption), then Shadowburn and Shadowfury.']},
    {'name': 'Arcane Gunslinger (Arcane Bullet)', 'role': 'Ranged', 'by': 'Project Ascension Hub, adapted for Wildcard',
     'core': [40158, 40164, 40309, 42054, 50036, 40857, 40255, 37517, 40613, 40139,
              41006, 36725, 36973, 36723, 40970, 37473],
     'support': [],
     'how': ['Talents (10 of 25 points): Missile Barrage 3, Arcane Shelling, Barrage Overload, Arcane Reloading, '
             'Piercing Shots 3, Trick Shots.',
             'Enchants: Arcane Gunslinger (Legendary; on our server it works like the Epic, so Arcane Shot gives '
             'Arcane Gunslinger and you need no talent card for it); Shot Weaving, Rune-etched Bullets, Deadly Aim '
             '(Epic); 3 Missile Barrage, 3 Arcane Empowerment, 3 Ferocious Inspiration, Precision, Balance of Power, '
             'Celestial Focus, Glyph of Arcane Barrage.',
             'Stats: Agility first (with a gun), then Intellect, attack power and spell power.',
             'Opener: Hunter\'s Mark if you rolled it, Black Arrow, Arcane Shot, then Arcane Bullet.',
             'Loop: Arcane Bullet, then Arcane Missiles with Missile Barrage. If Arcane Bullet is still cooling down, '
             'Arcane Barrage at full Arcane Gunslinger stacks, otherwise Arcane Shot.',
             'Rune-etched Bullets up: instant Arcane Blast first, then Arcane Bullet. Time Bomb just before that '
             'combo.',
             'Three or more targets: Multi-Shot before Arcane Bullet or Arcane Shot. Recast Black Arrow when it '
             'drops.']},
    {'name': 'Emberblade (Maelstrom fire hybrid)', 'role': 'Melee', 'by': 'our Maelstrom Weapon set (16 Dec 2026)',
     'core': [40016, 40134, 41029, 40848, 40152, 42048, 37647, 40202, 41915, 42062,
              40944, 40316, 40860, 40320, 40321, 40489],
     'support': [],
     'how': ['Maelstrom Weapon gives three stacks at once: Lightning Bolt and Lava Burst, Fire and Frost spells '
             '(Fireball, Scorch, Flamestrike) and Pyroblast. Each is spent by its own spells.',
             'Enchants: Doomhammer\'s Fury (Epic; Lava Lash gives more stacks), Lava Sweep (Legendary) if you roll it.',
             'Stats: Strength and attack power with spell power; crit feeds Hot Streak, Ignite and Flurry. Two '
             'one-handers for Lava Lash, Flametongue Weapon on the main hand.',
             'Keep Flame Shock and Molten Armor up. Melee with Lava Lash, Crusader Strike and Mechanical Arm.',
             'At 5 stacks: instant Fireball, then Lava Burst into Flame Shock. Hot Streak makes Pyroblast instant; '
             'with 5 Pyroblast stacks it casts in about half the time anyway.',
             'Fire Blast and Scorch while moving or to fish for Hot Streak crits.']},
    {'name': 'Storm Archer', 'role': 'Ranged', 'by': 'our Maelstrom Weapon set (16 Dec 2026)',
     'core': [40309, 40293, 40158, 40025, 40202, 41915, 40027, 40159, 40139, 42054,
              37231, 36676, 40472, 40729, 40467, 40618],
     'support': [],
     'how': ['Enhanced Marksmanship gives Maelstrom Weapon from ranged attacks, no Maelstrom Weapon talent needed. '
             'Take the Epic enchant if the talent does not roll.',
             'Stats: Agility and ranged attack power with spell power and crit. A bow or gun.',
             'Flame Shock first. Steady Shot and Arcane Shot build stacks.',
             'At 5 stacks: Lava Burst into your Flame Shock (always a crit), or Chain Lightning on 3 or more enemies.',
             'Elemental Mastery with Rapid Fire. Encroaching Storm brings Elemental Mastery back sooner at each '
             '5-stack cast. Multi-Shot on packs.']},
    {'name': 'Stormblade', 'role': 'Melee', 'by': 'our Maelstrom Weapon set (16 Dec 2026)',
     'core': [40109, 40132, 42081, 40025, 37647, 41029, 40027, 42048, 42050, 40120,
              40944, 37624, 40549, 40415, 40489, 40730],
     'support': [],
     'how': ['A rogue loop: weapon hits build Maelstrom Weapon, the instant Lightning Bolt gives 2 combo points '
             '(Maelstrom Combo, once every 3 sec), finishers spend them.',
             'Enchants: Power Loop (Epic; its finisher-to-stacks half is not working yet), Mechanical Arm if you want '
             'the ability without a card.',
             'Stats: Agility and attack power, then spell power, crit and haste. Two one-handers: Windfury Weapon on '
             'the main hand, Flametongue Weapon on the off-hand.',
             'Keep Slice and Dice up. Stormstrike, Mechanical Arm and Lava Lash on cooldown; Sinister Strike as filler.',
             'At 5 stacks: Lightning Bolt (Chain Lightning on packs), then Eviscerate or Rupture at 5 combo points.']},
    {'name': 'Stormforged Knight', 'role': 'Melee', 'by': 'our Maelstrom Weapon set (16 Dec 2026)',
     'core': [41921, 41920, 41924, 40025, 41937, 37647, 40027, 41941, 41930, 41940,
              40944, 43107, 41975, 41980, 41074, 40730],
     'support': [],
     'how': ['A frost death knight fed by Maelstrom Weapon: the instant Lightning Bolt at 5 stacks arms Runic '
             'Maelstrom, and your next Obliterate or Frost Strike deals 75% more.',
             'Enchants: Runic Maelstrom (Uncommon) if the talent does not roll; Mechanical Arm frees an ability card.',
             'Stats: Strength and attack power, then spell power for Lightning Bolt, crit and haste. Frost Presence.',
             'Icy Touch and Plague Strike, then Pestilence on packs. Obliterate; Howling Blast on Rime.',
             'At 5 stacks: Lightning Bolt, then Obliterate or Frost Strike while the buff is up. Death Strike when '
             'you need healing.']},
]
SUPERSEDED_BOT_BUILDS = {'Cryotherapist', 'Bulwark', 'Arcane Gunslinger', 'Shadowseer'}
ROLES = {'Tank': 'Tank', 'Heal': 'Healer', 'Melee': 'Melee', 'Ranged': 'Ranged', 'Caster': 'Caster'}


def parse(text):
    enum = re.search(r'enum BuildId : uint8\s*\{(.*?)\};', text, re.S).group(1)
    ids = [name for name in re.findall(r'\b(BUILD_[A-Z0-9_]+)\b', enum) if name != 'BUILD_COUNT']
    table = re.search(r'constexpr Build BUILDS\[BUILD_COUNT\] = \{(.*?)\n\};', text, re.S).group(1)
    builds = [{'name': name, 'role': ROLES[role], 'core': [], 'support': []}
              for name, role in re.findall(r'\{\s*"([^"]+)",\s*WildcardArchetype::(\w+)\s*\}', table)]
    if len(builds) != len(ids):
        raise SystemExit(f'{len(ids)} build ids but {len(builds)} builds: the file changed shape')
    by_id = dict(zip(ids, builds))
    picks = re.search(r'constexpr BuildPick BUILD_PICKS\[\] = \{(.*?)\n\};', text, re.S).group(1)
    for build_id, entry, weight in re.findall(r'\{\s*(BUILD_[A-Z0-9_]+),\s*(\d+),\s*(-?\d+)\s*\}', picks):
        weight = int(weight)
        if weight >= 4:
            by_id[build_id]['core'].append(int(entry))
        elif weight > 0:
            by_id[build_id]['support'].append(int(entry))
    return builds


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    source = Path(sys.argv[1])
    bot_builds = parse(source.read_text(encoding='utf-8'))
    missing = SUPERSEDED_BOT_BUILDS - {build['name'] for build in bot_builds}
    if missing:
        raise SystemExit(f'Superseded bot builds not found: {", ".join(sorted(missing))}')
    builds = [build for build in bot_builds if build['name'] not in SUPERSEDED_BOT_BUILDS] + PLAYER_BUILDS
    OUT.write_text(json.dumps({'source': 'SQUID mod-playerbots, CoaWildcardPicks.cpp', 'builds': builds},
                              indent=1, ensure_ascii=False) + '\n', encoding='utf-8')
    print(f'{len(builds)} builds written to {OUT.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
