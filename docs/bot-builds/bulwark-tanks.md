# Player builds: Bulwark tank and Righteous Fury shield tank

Status: James's builds, 4 Dec 2026, worked out from a Season-era Bulwark video (links dead, transcript only) and
checked against our data. Both are on the Build planner (`PLAYER_BUILDS` in `scripts/bot_builds.py`). Not tested in
game. The bot module's own build "Bulwark" (Bulwark, Thunder Clap, Shield Slam, Shockwave) is separate and unchanged;
the planner shows "Bulwark (Defensive Stance)" in its place.

## What changed since the video

- **Bulwark** used to run on energy and be recast every few seconds. Here it is an Epic ability (also taught by the
  Bulwark Legendary enchant) with a 45 sec cooldown and no cost, so it is a cooldown. Energy talents (Vitality) do
  nothing for it.
- **Emanate** is now the Emanating Light Epic enchant: broken in the tracker. The Critical Block enchant is missing.
  Warrior Taunt is not on our list.
- **Stances are exclusive forms** (Spell.dbc stance mask): Defensive Stance is form 18 and Righteous Fury form 24. A
  stance mask only restricts a spell when its "not need shapeshift" attribute (AttributesEx2 0x80000) is off: Summon
  Voidwalker, Molten Armor and Inner Fire have it on, so they work in either stance.

| Needs | Abilities, talents and enchants |
|---|---|
| Defensive Stance | Bulwark, Shield Slam, Revenge, Improved Defensive Stance, Critical Block, Damage Shield, Shield Mastery |
| Righteous Fury | Holy Shield, Shield of Righteousness, Redoubt, Ardent Defender, Touched by the Light |
| Holy Shield | Crimson Champion and Baleful Hammer enchants |
| Either | Hammer of the Righteous, Consecration, Thunder Clap, Shield Block, Shield Wall, Divine Protection, Barkskin, Avenger's Shield, Shield Specialization, Sword and Board, Anticipation, Firm Grip, Weapon Expertise |

## Bulwark (Defensive Stance)

| Part | Picks, best first |
|---|---|
| Starting | Defensive Stance, Shield Block, Thunder Clap, Charge |
| Ability cards | Shield Slam, Revenge, Hammer of the Righteous, Consecration (dungeons) or Barkskin (raids), Shield Wall, Divine Protection |
| Talent cards | Shield Specialization, Improved Defensive Stance, Critical Block, Shield Mastery, Damage Shield, Sword and Board |
| Lucky | Anticipation, Improved Revenge, Firm Grip, Gag Order, Weapon Expertise, Soul Link (with a Voidwalker) |
| Enchants | Bulwark; Crackling Thunder, Blunt Force Trauma; Precision, Shield Mastery; Taunting Shield Slam, Natural Disaster |

Rotation: Charge, Bulwark, then Shield Slam > Revenge > Hammer of the Righteous; Bulwark on cooldown or for big hits;
Thunder Clap and Consecration on packs.

## Righteous Fury shield tank

| Part | Picks, best first |
|---|---|
| Starting | Righteous Fury, Consecration, Thunder Clap, Shield Block |
| Ability cards | Holy Shield, Hammer of the Righteous, Shield of Righteousness, Avenger's Shield, Divine Protection, Shield Wall |
| Talent cards | Redoubt, Ardent Defender, Improved Righteous Fury, Anticipation (paladin), Shield Specialization, Touched by the Light |
| Lucky | Holy Wrath, Righteous Defense, Spiritual Attunement, Combat Expertise, Guarded by the Light, Barkskin |
| Enchants | Crimson Champion (verified); Baleful Hammer, Crackling Thunder; Precision, Redoubt; Natural Disaster |

Rotation: Avenger's Shield to pull, keep Holy Shield up (Hammer of the Righteous adds 4 charges with Baleful Hammer),
Shield of Righteousness, Consecration and Thunder Clap on packs. Divine Protection and Shield Wall are the cooldowns.

Both: Stamina, Strength, block value, dodge, parry; 8% hit and close to 26 expertise.
