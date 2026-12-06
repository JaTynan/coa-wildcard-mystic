# Player build: Shadow Bolt support caster (caster)

Status: draft, 5 Dec 2026. Adapted from a full-game video guide that James passed on; nothing here is tested on our
server. The website's Build planner lists it as the player build "Shadowseer" (`PLAYER_BUILDS` in
`scripts/bot_builds.py`), in place of the bot build of the same name. No bot build uses it yet.

Role: single-target and pack damage from Shadow Bolt and Shadowburn, with a few party buffs.

## 1. Sources

| # | Source | Weight |
|---|---|---|
| S1 | Video "Spirit stacking Shadow Bolt support caster" build guide (transcript passed on by James, 5 Dec 2026). Made for the full game's Area 52 realm, pre-raid gear, about 60 talent points | The idea, the enchants and the rotation |
| S2 | Our live site data on 5 Dec 2026: `wildcard-tooltips.json` (cards, ranks, budget), `build-rules.json` (slots, enchant limits), enchant tooltips | What each pick does here |
| S3 | Client `Spell.dbc` (stance and form masks, cooldowns, reagents) | Form requirements |
| S4 | `docs/audits/ability-ledger.csv` and `enchants/tracker.csv` | Which picks work on our server |

S1's spoken names are auto-captioned: "mine blast" is Mind Blast, "mind play" Mind Flay, "shadow crash" comes from
Shadowfury, "rays" is Raze, "re" is a random enchant (Mystic Enchant).

## 2. What changes for Wildcard

S1 spends about 60 talent points and takes every buff in the game. Wildcard at level 60 has 4 starting abilities,
6 ability cards, 6 talent cards, 25 talent points, and 17 enchants (1 Legendary, 3 Epic). So:

- **Kept:** the Shadow Bolt engine (Improved Shadow Bolt, Ruin, Shadow and Flame, Bane, Backdraft), Shadowburn,
  Shadowfury, Mind Blast for Backdraft, Corruption, Seed of Corruption and Fel Armor.
- **Added:** Shadowform. Its 15% applies to all Shadow damage, Shadow Bolt included, and nothing in the build is a heal
  or a Holy spell.
- **Darkness at rank 3 is required:** the Mindburn enchant needs it (S2). With it, each Shadowburn hit resets Mind
  Blast and makes the next one free and 30% stronger (client data, spell 965738).
- **Dropped** (no room in 6 cards or 25 points): Spirit Tap, Improved Spirit Tap, Meditation, Student of the Mind,
  Shadow Weaving and Mind Flay, Eradication, Everlasting Affliction, Demonic Aegis, Master Demonologist with the
  Succubus, Raze, Elemental Weapons, and all the buffs (Blessing of Wisdom and Kings, Power Word: Fortitude, Inner
  Fire, Divine Spirit, Arcane Intellect, the totems, Water Shield, Molten Armor, Blink, Feign Death, Call of the
  Elements, Flametongue Weapon and Totem). Mark of the Wild stays as a starting ability.
- **Molten Core** does nothing here: on our list it only boosts Incinerate and Soul Fire.

## 3. The build itself

| Part | Picks |
|---|---|
| Starting abilities | Shadow Bolt, Corruption, Life Tap, Mark of the Wild |
| Ability cards | Shadowburn, Shadowfury, Mind Blast, Fel Armor, Shadowform, Seed of Corruption |
| Talent cards (22 points) | Improved Shadow Bolt 5, Ruin 5, Shadow and Flame 3, Bane 3, Backdraft 3, Darkness 3 |
| Lucky rolls worth keeping | Shadow Mastery 3 (uses the last 3 points), Curse of the Elements, Shadow Weaving with Mind Flay, Summon Succubus with Master Demonologist |
| Stats | Spell power, Spirit, Intellect, crit, haste |

### Enchants

| S1 | Ours | Note |
|---|---|---|
| Pure Shadow (Legendary) | Pure Shadow (977713) | Same idea: Shadow Bolt and Shadowburn stack it to 10, then Shadowfury calls Shadow Crash |
| Dusk till Dawn (Epic) | Dusk Till Dawn (1583583) | Ours: +10% Shadowburn per stack up to 5; at 3 or more, Shadowburn hits 2 extra targets and applies Corruption. S1's "hits one target three times" is not in our tooltip |
| Mind Burn (Epic) | Mindburn (977859) | +25% Shadowburn and the Mind Blast reset; needs Darkness rank 3 |
| Growing Corruption (Epic) | Growing Corruption (283922) | Seed's explosion applies Corruption |
| 3 Dark Embrace | 3 Focused Shadow Bolt (Uncommon) | Dark Embrace is only partly working here (tracker) |
| 3 Fierce Mind | 3 Fierce Mind | Spirit to spell power |
| 3 Elemental Weapons | 3 Improved Shadow Bolt (Rare) | Elemental Weapons needs Flametongue Weapon, which the build drops |
| Precision, Balance of Power, Celestial Focus | Same | Precision and Balance of Power both say they do not stack: check in game whether they stack with each other |
| (none) | Glyph of Shadow | 17th slot: spell crits in Shadowform turn Spirit into spell power |

## 4. Rotation

1. Before the pull: Fel Armor, Shadowform, Mark of the Wild.
2. Corruption, then Shadow Bolts. Each Shadow Bolt stacks Dusk Till Dawn and Pure Shadow.
3. Mind Blast on cooldown: Backdraft speeds up the next 3 Shadow Bolts.
4. Shadowburn on cooldown once Dusk Till Dawn has at least 3 stacks (5 is best). Mindburn resets Mind Blast, so cast
   it straight after.
5. Shadowfury when Pure Shadow is at 10 stacks. Shadowburn hits shorten its cooldown.
6. Packs of 3 or more: Seed of Corruption first, then the same loop.

## 5. Open points

| Point | How to settle it |
|---|---|
| Ruin is partial: crit damage is lower than the tooltip at ranks 1 to 4, and the capstone's x4 above 75% health is missing (ledger) | Already on the wave 2 list (CODE-NEW) |
| Shadow and Flame and Backdraft are partial in the ledger, but only for Hand of Gul'dan (rank 2) and Beam of Hatred, which this build does not use | Nothing needed for this build |
| Does Shadow Crash from Pure Shadow fire? Shadowfury's own hook is turned off in the core, and the enchant is "working" by audit only | Test in game with 10 stacks |
| Do Precision and Balance of Power stack with each other? | Test in game (hit chance on the character sheet) |
| Stat scaling: on build 87 several classes got little from stats (project notes) | Recheck spell power on Shadow Bolt and Shadowburn hits |
| A bot build for it | Needs a pick table entry in SQUID's `CoaWildcardPicks.cpp`: a `patches/` change, `patch-reviewer` and a build |
