# Bot build: Cryotherapist, frost healer (healer)

Status: draft, 28 Nov 2026; build and order replaced with James's tested build on 4 Dec 2026. Healer 5 of 6 (`raid-coverage.md`). Format and rules as in `plague-caster.md`. Nothing here
is live. Matches the bot module's named build **Cryotherapist**.

Role: healer that turns frost damage into healing for allies. A Wildcard showcase: a frost mage that heals.

**Source note: built from game data.** No guide exists. A Season 10 creator streamed an attempt to make it work ("there
is no guide for this one"); those streams are hours long and were not read. The build comes from the Season 10 Hero
Archetype and our client spell data; the order is mostly **guess**.

## 1. Sources

| # | Source | Weight |
|---|---|---|
| S1 | The Season 10 Hero Archetype "Cryotherapist", as recorded in the bot module's pick table: Frostbolt, Greater Heal, Icy Penance, Prayer of Healing, Cryotherapist, Ice Lance, Frostfire Bolt | The abilities |
| S2 | Our client spell data: Cryotherapist uses "Frozen Light" to turn frost damage into healing for allies; Icy Penance fires frozen light at an enemy every second (holyfrost damage); all abilities exist | Mechanics |
| S3 | Hello Heroes Guild, "The Impossible Healer - Cryomancer Build Goes Live", Season 10 stream, 9 Aug 2026, https://www.youtube.com/watch?v=lRY1ndaHeY0 (description only) | Shows players attempted it in Season 10 |
| S4 | James's own build and rotation, played on our server, 4 Dec 2026 | The build and the order |

## 2. How the build works (James's tested build, 4 Dec 2026, S4)

James played this as "Cryomancer" and shared the build that works for him (S4). It replaces the earlier guesses.

- **Frozen Light** goes on the tank before the pull.
- A direct holy heal (**Circle of Healing** or **Prayer of Healing**) builds **Fingers of Light**, which raises the
  chance of the next **Fingers of Frost**, so one is cast before combat.
- **Frostbolt** is then spammed. Frostbolt crits give **Spirit Frost** (up to 5 stacks); **Prayer of Healing** and
  **Greater Heal** spend stacks to halve their cast time, and **Cryotherapist** turns the Frostbolt damage into
  healing.
- The stacks are spent on fast Prayer of Healing or Greater Heal, with Circle of Healing woven in. Those heals build
  Fingers of Light again, and the cycle repeats.
- **Penance and Icy Penance are never cast**: Icy Penance spends a Spirit Frost stack and heals for almost nothing (S4).

### Where the effects come from (client spell data, 4 Dec 2026)

- **Spirit Frost** (92753, granted through 302504) and **Fingers of Light** (92768, granted through 302501 to 302503)
  belong to an **older Cryotherapist**, spell 997125. It needs Penance, turns Penance into Icy Penance, teaches Frozen
  Light, gives Spirit Frost on Frostbolt and Ice Lance crits and Fingers of Light on direct holy heals. That explains
  why Penance is in James's build.
- Our talent list and Mystic Enchants offer only the **newer Cryotherapist** (talent entry 36463, spell 271313;
  enchants 86576 and 271313), which heals off frost damage and grants neither aura. No Mystic Enchant, item set
  (Vestments of the Oracle, Cenarion Regalia) or core script references Spirit Frost or Fingers of Light.
- **Fingers of Frost** itself (74396) comes only from the mage talent Fingers of Frost (entry 40863) or effects that
  say "if known". Fingers of Light only raises its chance, so without that talent nothing in this build gives it.
- So the cycle cannot happen with what our server offers. **Live untested**: check in game for a Spirit Frost buff.

## 3. The build itself (S4)

| Part | Abilities and talents |
|---|---|
| Starting slots (level 1) | Frostbolt, Greater Heal, Mage Armor, Life Tap |
| Ability cards | Penance (James is not sure it is needed; never cast), Circle of Healing, Prayer of Mending, Flametongue Weapon (Earthliving Weapon is fine too) |
| Lucky rolls | Cone of Cold, Tremor Totem, Halo, Cleanse, Cleansing Totem, Prayer of Healing |
| Talent | Cryotherapist |
| Gear | Oracle's Vestments 5 set and Cenarion 3 set |

The website's Build planner lists it as the player build "Cryomancer healer" (`PLAYER_BUILDS` in
`scripts/bot_builds.py`).

## 4. The decision list

### Out of combat

| # | When | Do | Source |
|---|---|---|---|
| N1 | The tank has no Frozen Light from me | Frozen Light on the tank | S4 |
| N2 | About to pull and no Fingers of Frost on me | Circle of Healing, or Prayer of Healing if it is on cooldown | S4 |

### In combat

| # | When | Do | Source |
|---|---|---|---|
| H1 | Several group members hurt **and** stacks on me | Prayer of Healing | S4 |
| H2 | One member low **and** stacks on me | Greater Heal on them | S4 |
| H3 | Circle of Healing is ready **and** anyone hurt | Circle of Healing | S4 |
| H4 | Prayer of Mending is ready **and** not on anyone | Prayer of Mending on the tank | S4; order **guess** |
| H5 | A member about to die **and** no stacks | Greater Heal | **guess** |
| H6 | Always (with an enemy in range) | Frostbolt | S4 |
| Never | | Penance, Icy Penance | S4 |

## 5. Open points

| Point | How to settle it |
|---|---|
| Bots still roll and cast Icy Penance: the pinned SQUID pick table has it as a core part of build "Cryotherapist", and bots are not steered to Mage Armor, Life Tap, Circle of Healing, Prayer of Mending or Frozen Light | A patch that changes the "Cryotherapist" picks in `CoaWildcardPicks.cpp` (Icy Penance below 0, the S4 parts at 4) and stops the bot casting Penance; needs `patch-reviewer` and a build |
| Bring back the older Cryotherapist (997125) with Spirit Frost and Fingers of Light? | James's call: it is a whole retired version, not a missing link in the current one |
| The Frozen Light Mystic Enchant scroll (852198) is broken: it teaches a broken spell (tracker) | Not needed for this build: Frozen Light comes from the talent list |
