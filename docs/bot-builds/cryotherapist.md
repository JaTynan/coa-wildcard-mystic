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
- A direct holy heal (**Circle of Healing** or **Prayer of Healing**) builds **Fingers of Light** (talent 36465): each
  stack raises the chance of the next **Fingers of Frost** by 10%, up to 5 stacks. Cast one before combat.
- **Frostbolt** is then spammed. With the **Spirit Frost** talent (36467), every other Frostbolt, Frostfire Bolt or
  Ice Lance cast gives a charge (up to 5, 20 sec). A charge makes **Greater Heal** instant and halves the cast time of
  **Prayer of Healing**. **Cryotherapist** heals a nearby ally on each Frostbolt hit.
- The charges are spent on Prayer of Healing or Greater Heal, with Circle of Healing woven in. Those heals build
  Fingers of Light again, and the cycle repeats.
- **Penance is never cast** (S4): it spends the charges and heals for almost nothing.

### Where the effects come from (talent list and client spell data, 4 Dec 2026)

- **Spirit Frost** and **Fingers of Light** are Cryotherapist talents on our list (entries 36467 and 36465, spells
  271323 and 271317). An earlier draft of this page said they were missing; that was wrong.
- **Fingers of Frost** itself (74396) comes only from the mage talent Fingers of Frost (entry 40863) or effects that
  say "if known". Fingers of Light only raises its chance, so without that talent this build never gets Fingers of
  Frost. Spirit Frost does not need it.
- **Cryotherapy**, the heal over time, is applied only by Deep Freeze, so Frozen Light (which boosts Cryotherapy) does
  little in a build without Deep Freeze.

## 3. The build itself (S4)

| Part | Abilities and talents |
|---|---|
| Starting slots (level 1) | Frostbolt, Greater Heal, Mage Armor, Life Tap |
| Ability cards | Penance (James is not sure it is needed; never cast), Circle of Healing, Prayer of Mending, Flametongue Weapon (Earthliving Weapon is fine too) |
| Lucky rolls | Cone of Cold, Tremor Totem, Halo, Cleanse, Cleansing Totem, Prayer of Healing |
| Talents | Cryotherapist, Spirit Frost, Fingers of Light |
| Gear | Oracle's Vestments 5 set and Cenarion 3 set |

The website's Build planner lists it as the player build "Cryotherapist" (`PLAYER_BUILDS` in
`scripts/bot_builds.py`), in place of the bot build of the same name (`SUPERSEDED_BOT_BUILDS`).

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
| H5b | Icy Penance is ready **and** several members hurt, if it does not spend Spirit Frost | Icy Penance | **guess**, see open points |
| Never | | Penance | S4 |

## 5. Open points

| Point | How to settle it |
|---|---|
| The pinned SQUID pick table for build "Cryotherapist" (Icy Penance as a core part) does not include Spirit Frost or Fingers of Light, and bots are not steered to Mage Armor, Life Tap, Circle of Healing, Prayer of Mending or Frozen Light | A patch that changes the "Cryotherapist" picks in `CoaWildcardPicks.cpp` (the S4 parts at 4; Icy Penance depends on the open point below) and stops the bot casting Penance; needs `patch-reviewer` and a build |
| Add the mage talent Fingers of Frost, so Fingers of Light has something to raise? | James's call; Deep Freeze is the payoff (heals 5 and applies Cryotherapy) |
| Does Icy Penance spend Spirit Frost charges on our version? | The current Spirit Frost tooltip does not say so (the older one did); check in game. If not, Icy Penance on cooldown is cheap group healing |
| The Frozen Light Mystic Enchant scroll (852198) is broken: it teaches a broken spell (tracker) | Not needed for this build: Frozen Light comes from the talent list |
