# Balance review: Companion talents on every permanent pet (branch `pet-companions-all-kinds`)

Reviewer: `balance-reviewer` (independent; did not write the change). Date: 2 Dec 2026. Advice only.

Change reviewed: commit d5b69d4, then re-checked at 654c303 (section below). `sql/enchants/192-companion-talents.sql` binds `spell_wcme_companion` to the talents
Mystic, Smoldering, Glacial, Voltaic and Adumbral Companion (281958, 281963, 281968, 281973, 281978) and their
twins (1581425, 1581445, 1581465, 1581485, 1581505). `patches/24-pet-companions-all-kinds.ps1` widens the script
from tamed pets to any permanent pet and, on removal, puts back the pet template's own school instead of physical.

**Verdict (re-checked 2 Dec 2026, after commit 654c303): OK to merge once two things are settled. Neither changes
how the talent itself plays.** (a) James answers the enchant-scope question (point 3 below). (b) The enchants'
-10% probably counting twice on tamed beasts is fixed, or tested and found not to happen. The talent, with no
cost, is now in line solo and in groups without Curse of the Elements. It is outside the band (too strong) in groups
with Curse of the Elements and in PvP against plate. Watch those two rather than change a number now.

All figures are paper estimates from reading the code and data. None has been measured in game.

## Re-check after commit 654c303

What 654c303 changes (read from the patch text, not built or tested). In `Unit::CalculateMeleeDamage`, a pet's
non-physical main-hand hit now uses `CalculateDamage(..., addTotalPct = true)`, which returns the stored damage
from `Guardian::UpdateDamagePhysical` (happiness included), divided by the pet's main-hand `TOTAL_PCT`.
`MeleeDamageBonusDone` then multiplies in that school's own percentage bonuses. `Remove` now puts physical back on
hunter pets and the template school on everything else, as `Pet::InitStatsForLevel` does.

**The arithmetic checks out.** `TOTAL_PCT` on `UNIT_MOD_DAMAGE_MAINHAND` is written only by
`Unit::UpdateDamagePctDoneMods` (`Unit.cpp:13581-13617`). It is the product of the pet's damage-done percentage
auras that include the physical school. Outside boss and training-dummy scripts, nothing else in the core writes it.
So dividing it out and letting `MeleeDamageBonusDone` add back the auras that match the new school counts every
bonus once:
- Tamed beasts: Tamed Pet Passive 8875 is one aura covering all seven schools (where Unleashed Fury lands), so the
  same multiplier comes back. Happiness stays.
- Demons: their passives 18727-18730 and 30147 carry two auras of equal amount, one physical-only and one for all
  magic schools. Unholy Power on this server is an all-effects modifier, so it raises both, and the same multiplier
  comes back. A warlock talent that raised only the physical aura would be lost on a converted demon. I did not
  check every one.
- Elite tames: the stored damage contains no template `DamageModifier`, so the 15-26x case is gone. The weapon
  damage is counted once.

**Talent value per pet kind, with the fix.** The base damage is now the same in both schools, so the talent is
worth exactly the mitigation difference for every pet kind:

| Setting | Auto attacks, converted vs physical | Pet damage (auto attacks 65-70% of it) | vs Unleashed Fury +25% |
|---|---|---|---|
| Solo, level 60 mob (armour 3,750 against 12% resistance) | 1.48x | +31% to +34% | 1.24-1.35: in line, Felguard at the edge |
| Raid boss 63, Sunder and Faerie Fire up, no Curse of the Elements | 1.38x | +25% to +27% | about 1.0-1.1: in line |
| Raid boss 63, no armour debuffs | 1.61x | +40% to +43% | 1.6-1.7: outlier (too strong) |
| Raid boss 63, Curse of the Elements rank 3 up | 1.78x | +51% to +55% | about 2.1: outlier (too strong) |
| PvP, plate (6,000 armour), 0 or 60 school resistance | 2.09x or 1.78x | +51% to +76% | outlier (too strong) |
| PvP, cloth (1,500 armour) | 1.27x or 1.08x | +5% to +19% | in line |

These are the same for a happy tamed beast, a Felguard, a Voidwalker, a ghoul and a water elemental, give or take
physical-only bonuses. If the pet does 30% of its owner's damage, the talent adds about +9-10% to the owner's total
output solo. Per pet kind, before the fix and after:

| Pet | Before 654c303, solo | After, solo |
|---|---|---|
| Tamed beast, happy | 1.74x | 1.48x |
| Felguard / Voidwalker | 2.3-2.4x | 1.48x |
| Elite tame (DamageModifier 15-26) | about 27x | 1.48x |

**Pets whose template school is already non-physical.** These now take the new path too, Companion or not. The
change is confined to `IsPet()`. Guardians are not covered: the Fire Elemental (575, fire, modifier 2.4), the Greater
Fire Elemental (15438) and the Shadowfiend (19668, shadow; summon category 2 maps to `UNIT_MASK_GUARDIAN` in
`Object.cpp:2248`) are all unaffected. Among real pets in the AzerothCore base data (templates listed in
`pet_levelstats`), none has a non-physical template school. Water Elemental 510 has school 0 there, so nothing
changes for it. If CoA's own database gives the water elemental frost melee, the result is still neutral: its
`pet_levelstats` weapon damage is 0, so the old creature formula and the new stored damage both come to attack
power / 14 x 2.0, and only the percentage bonuses are counted differently, each once. CoA classes whose minions use
`Creature::UpdateDamagePhysical` (Necromancer and Tinker, and spell 290444) store the creature formula already. For
them, stored damage divided by `TOTAL_PCT` equals the old `addTotalPct = false` result, so they are also neutral.
I could not check CoA's own world database; if a custom real pet there has a non-physical school and a weapon
damage above 0, it loses the old double weapon damage. That would be a correction, not a nerf.

**The -10% double count: still open, now narrowed.** The fix does not touch it. Effect 1 of 81418-81422 is a -10
all-effects modifier for hunter spells with family mask 0x2000000. The only spells matching that mask are Tamed Pet
Passive 8875 and its twin 1108875. So it lowers 8875's all-school damage aura to -10% on tamed beasts only, and
`MeleeDamageBonusDone` applies that to the converted hit. The hook in `wcme_epic_batch2_hooks::ModifyMeleeDamage`
then takes another 10% for any pet:
- tamed beast with a Companion enchant: x0.90 x 0.90 = **0.81 (-19%)**, provided 8875 picked up the owner's modifier
  when it was applied (certain after the pet is resummoned; uncertain if the enchant is slotted with the pet out);
- demon, ghoul or elemental with the enchant: 8875 does not apply, so **0.90 (-10%)**, as intended.

The smallest fix is for the author to choose: either skip the hook's 10% for pets that have 8875, or blank effect 1
of 81418-81422 and keep the hook. In-game test 5 below settles whether the double count happens.

**What still stands from the first pass:** point 3 (the 2819xx enchants entering the Epic rolls at no cost; with
James). The stacking notes stand. The tooltip notes stand, except that the server is no longer stronger than the
tooltip on base damage. Points 1 and 2 are fixed in 654c303 on paper; tests 1-4 below now check the fix, with new
predictions.

Revised predictions for the in-game test (replacing those in tests 1-3 and 4):
- Tests 1 and 2: converted hits before mitigation (damage plus resisted) about 1.0x the physical ones, for a
  beast and for a Felguard alike.
- Test 3: an elite tame about 1.0x.
- Test 4: a Core Hound goes back to physical when the Companion is removed.

Revised grid (after 654c303). Against our example builds every cell is still "cannot assess": no example build
uses pet auto attacks. Against Wrath:

| Level | Solo | Group PvE | PvP |
|---|---|---|---|
| Alone | in line | in line without Curse of the Elements; outlier (too strong) with it | in line against cloth; outlier (too strong) against plate |
| Build | in line (+9-10% to the owner's output) | as alone | as alone |
| Server | in line | in line; no pet builds among bots or example builds | watch plate targets; a PvP rule if it shows up in play |

Confidence: medium. The fix was read, not built or run. Low on CoA's own world-data values.

## First pass (d5b69d4), kept for the record

**First-pass verdict: ADJUST. Do not merge as it stands.** The binding is right and matches James's stance (2 Dec:
all pets benefit from all pet talents where possible). But a school change does far more than the change's author
assumed, because of how the core works out a pet's non-physical auto-attack damage. One problem with that is
already live today through the Mystic Enchant versions.

## Bad news first

1. **Non-physical pet auto attacks use a different damage formula.** In `Unit::CalculateMeleeDamage` (core
   `Unit.cpp:1959-1964`), a hit that is not physical calls `CalculateDamage` with `addTotalPct = false`. That sends
   pets down `Creature::CalculateMinMaxDamage` (`StatSystem.cpp:1278-1333`) instead of the stored pet damage that
   `Guardian::UpdateDamagePhysical` (`StatSystem.cpp:1540-1590`) works out. The creature formula:
   - multiplies the pet's weapon damage by its attack time in seconds (x2.0 for a 2.0 s pet). Pet weapon damage is
     per swing (`Pet.cpp:1240-1257`), so it is counted twice;
   - multiplies everything by the **creature template's `DamageModifier`**. A tamed beast keeps the template of the
     creature it was tamed from;
   - drops the hunter pet's happiness bonus (+25% when happy) and physical-only percentage modifiers. Pet
     percentage bonuses that cover every school still apply through `MeleeDamageBonusDone`; Tamed Pet Passive
     8875, which carries Unleashed Fury, is one of them.

   In the AzerothCore base world data, 99 tameable creatures at level 63 or below have `DamageModifier` above 1. Some
   examples: Zulian Panther 11365 (15.7), Ancient Core Hound 11673 (16.0), Core Rager 11672 (14.0) and Spawn of
   Fankriss 15630 (26.05). A pet tamed from one of these and given any Companion would hit about **18 times** harder
   before mitigation (table below). **This is live now** for hunter pets through enchants 81418-81422 (live realm
   flag). Patch 24 widens who can reach it. I have not checked CoA's own world database values; they may differ.
2. **Patch 24's removal step creates an exploit with no Companion held.** `Pet::InitStatsForLevel`
   (`Pet.cpp:1153-1160`) always gives a hunter pet physical melee, whatever school its template has. Patch 24's
   `Remove` restores `dmgschool` from the template instead. Ancient Core Hound has template school fire (2). So after
   you drop the talent or enchant, that pet keeps swinging as fire, still on the formula from point 1, until it is
   summoned again. Only 2 tameable templates in the base data have a non-physical school (Lupos 521 and Ancient Core
   Hound 11673), but one of them is among the worst for `DamageModifier`.
3. **SQL 192 also turns on five Epic Mystic Enchants that have no 10% cost.** 281958-281978 are rows 1693118-1693122
   in `MysticEnchant.dbc` (Epic, required level 35, realm flag seasonal). Our realm runs `CoA.RealmType = "live
   seasonal"` (`server-settings.txt:22`), so they pass the realm gate. Today they are kept out of scroll rolls as
   placeholders (`SkipDudSpells`: a periodic dummy with no script). Binding the script gives them behaviour, so they
   come back into the rolls at the next restart. They would make 81418-81422, which carry the -10%, strictly worse.
   The commit text does not mention this.

## Verdict grid (Companion talents, all five; the school matters only for resistances and immunities)

As shipped (with the formula in point 1):

| Level | Setting | vs our example builds | vs Wrath |
|---|---|---|---|
| Alone | Solo | cannot assess: no example build uses pet auto attacks | outlier (too strong): demons 2.3-2.4x auto-attack damage; elite tames about 27x |
| Alone | Group PvE | cannot assess | outlier (too strong): 2.1-2.9x with Curse of the Elements |
| Alone | PvP | cannot assess | outlier (too strong): demons hitting plate about 5x |
| Build | Solo | cannot assess: no example build holds it | outlier (too strong): strongest build made from the card limits (Felguard or elite tame) |
| Build | Group PvE | cannot assess | outlier (too strong) |
| Build | PvP | cannot assess | outlier (too strong) |
| Server | Solo | outlier (too strong): an elite tame kills mobs and elites at a pace far from normal play | outlier (too strong) |
| Server | Group PvE | outlier (too strong) | outlier (too strong) |
| Server | PvP | outlier (too strong): about 2,600 per pet swing every 2 s on an elite tame | outlier (too strong) |

After the formula is fixed (the pet starts from the same base damage whatever its school):

| Level | Setting | vs our example builds | vs Wrath |
|---|---|---|---|
| Alone | Solo | cannot assess | in line: pet damage +31% against Unleashed Fury's +25% (ratio 1.24) |
| Alone | Group PvE | cannot assess | in line without Curse of the Elements (1.38x auto attacks, about +25% pet damage); outlier (too strong) with it (1.78x, about +51%) |
| Alone | PvP | cannot assess | against cloth in line (1.08-1.27x); against plate outlier (too strong) (1.78-2.09x auto attacks) |
| Build / Server | all | cannot assess against example builds (none hold a pet); Wrath build totals cannot be assessed because `wrath-baselines.md` has no pet specs yet | |

"Popular" here comes from the example builds (`launcher/site/builds.json`), not from measured usage; the server
has no usage data. None of the 58 example builds uses pet auto attacks. Cryomancer has Summon Water Elemental, which
is temporary unless the stock glyph makes it permanent, and casts more than it melees. The Demoniac build is Dark
Apotheosis, with no demon. The bot builds leave out pet builds on purpose (comment above `struct Build` in
`CoaWildcardPicks.cpp`).

## The numbers (paper, level 60)

| Case | Physical hit before mitigation | Same pet converted | Base ratio | x mitigation, solo (1.48) | x mitigation, raid with CoE (1.78) |
|---|---|---|---|---|---|
| Tamed beast, happy, attack power 470 | 159 | 187 | 1.18 | 1.74 | 2.10 |
| Tamed beast, content (no happiness bonus) | 127 | 187 | 1.47 | 2.18 | 2.62 |
| Tamed beast, happy, attack power 800 | 218 | 234 | 1.08 | 1.59 | 1.92 |
| Felguard, attack power 580 | 216 | 350 | 1.62 | 2.39 | 2.88 |
| Felguard, attack power 1,000 | 276 | 410 | 1.48 | 2.19 | 2.64 |
| Voidwalker, attack power 580 | 193 | 304 | 1.57 | 2.33 | 2.80 |
| Zulian Panther tame (DamageModifier 15.7) | 159 | 2,938 | 18.5 | 27.4 | 33.0 |
| Ancient Core Hound tame (16.0) | 159 | 2,994 | 18.8 | 27.9 | 33.6 |
| **Formula fixed** (school change only) | | | 1.00 | 1.48 | 1.78 |

Mitigation alone, for the same base damage:

| Target | Physical takes | Non-physical takes | Ratio |
|---|---|---|---|
| Level 60 normal mob, armour 3,750, no debuffs | 59.5% | 88.0% (linear monster resistance: 60 / 5 = 12%) | 1.48 |
| Level 63 boss, armour 4,641 with Sunder x5 and Faerie Fire (3,527); Blood Frenzy +4% on physical | 63.4% | 87.4% | 1.38 |
| Same boss, no armour debuffs | 54.2% | 87.4% | 1.61 |
| Same boss with Curse of the Elements rank 3 (11722: -75 resistance to all magic schools, +13% damage taken) | 63.4% | 113% (resistance falls to 0) | 1.78 |
| Player in plate, 6,000 armour; 0 or 60 school resistance | 47.8% | 100% or 85% | 2.09 or 1.78 |
| Player in cloth, 1,500 armour | 78.6% | 100% or 85% | 1.27 or 1.08 |

Assumptions:
- Pet level 60. The level-60 Classic+ armour constant is 85 x 60 + 400 = 5,500 (`ClassicPlusCombat.h:137`). Creature
  armour comes from `creature_classlevelstats`: level 60 is 3,750, level 63 is 4,641. Monster resistance uses
  `CoA.MonsterResistance.*` defaults: 1 point per level and 5 points per 1% (`coa.conf.dist:155-158`). PvP
  resistance follows `ClassicPlusCombat::SpellResistChance`: resistance x 0.15 / 60.
- Pet stats come from `pet_levelstats` in the AzerothCore base data. A level-60 hunter-type pet has Strength 136, so
  2 x 136 - 20 = 252 attack power from its own stats; I added about 220 from the owner, an assumed figure. Its weapon
  is 45-75. Felguard 17252 hits 106-161 and Voidwalker 1860 hits 87-134; both have 238 attack power from Strength,
  and I added about 342 from the owner (assumed: 57% of 600 spell power). All templates attack every 2.0 s with
  `DamageModifier` 1, except the elite tames.
- Armour debuffs follow stock Wrath at 60: Sunder -20% and Faerie Fire -5%, multiplied together.
- For build-level effects: auto attacks are assumed to be about 65-70% of a pet's damage, and the pet about 30% of
  its owner's. Under those assumptions the shipped talent adds about +29% to a Felguard owner's total output and
  about +14% to a tamed-beast owner's. After the fix, both owners gain about +9%.
- Comparables on this server (talent data): Unleashed Fury 19616-19620, +5% per rank to +25% through Tamed Pet
  Passive 8875; Unholy Power 18769-18773, up to +35% on demons through their passive; the enchant versions
  81418-81422, the same school change at -10%. Wrath baselines: Unleashed Fury +15% and Unholy Power +20%, each for
  5 talent points. I have assumed a talent card grants every rank; this repository does not say.
- Owner talents tied to a school (Shadow Mastery, Fire Power, Ice Shards and similar) do **not** apply. They modify
  the owner's own spells, and a pet's auto attack is not a spell. Debuffs on the target that raise damage taken by a
  school **do** apply (Curse of the Elements, Earth and Moon, Ebon Plague), through `MeleeDamageBonusTaken`. I found
  no Mystic Enchant hook in our patches that reads the school of a pet's auto attack for its owner. I searched
  `GetOwner`, `IsPet` and `GetCharmerOrOwnerPlayerOrPlayerItself` in `patches/`; the CoA core was not searched
  fully. Pet procs belong to the pet, not to the owner.
- Counters change sides. Armour buffs stop helping against these pets; magic absorbs (Anti-Magic Shell, the
  school wards) start helping. Mobs immune to a school take nothing from that Companion (fire in Molten Core is the
  obvious case). The player picks the school, so Mystic (arcane) or Adumbral (shadow) will be the usual choice.

## Tooltip against server

- The talents tell the player that their tamed pet's auto attacks change to one school, that only one such change
  holds at a time, and that "tamed pet" covers summoned and enslaved demons, dominated undead, tamed dragonkin,
  tethered elementals, the summoned ghoul (the twins leave the ghoul out) and tamed beasts. No cost is mentioned,
  and the talent data has none. The server matches on that point.
- **The server is much stronger than the tooltip.** The tooltip describes a change of school only. The server also
  changes the base damage formula: +8% to +62% for ordinary pets, and about 18 times for elite tames (point 1).
- "Only one at a time" is only partly true on the server. With two Companions, both auras tick every second and
  each sets its own school, so the pet swaps between the two schools with every tick. No damage is gained, but both
  visuals show at once.
- Enslave Demon is normally a charm, and `Player::GetPet()` does not return a charmed creature, so it is probably
  not covered. I cannot settle that without CoA's Enslave Demon code.
- Patch 24 also extends the enchants 81418-81422 to demons and the permanent ghoul, because they run the same
  script. That fits James's stance, but it changes what the enchants do and should be listed in `CHANGES.md`.
- Side finding (enchants, not the talents): effect 1 of 81418-81422 is a -10 all-effects modifier aimed at Tamed Pet
  Passive 8875, the same mechanism Unleashed Fury uses. The hook in `wcme_epic_batch2_hooks::ModifyMeleeDamage`
  applies another 10% on top. The enchants may therefore cost 19%, not 10%. This needs an in-game check.

## Stacking two Companions

- Two talents, or a talent plus an enchant of another school: no damage exploit. The pet alternates between the
  two schools. The enchant's -10% applies whenever any of 81418-81422 is held. Removing one Companion resets the
  school for up to 1 second, until the other's next tick.
- The same spell id held as both talent and enchant (281958 card plus 281958 enchant, possible once point 3
  happens): one aura is shared between the two sources. Removing one source may remove the effect from the other.
  Untested.
- With one Companion plus a tamed template that has its own school (Ancient Core Hound), patch 24's removal leaves
  the template school and the creature formula in place. That is point 2, and it is the real exploit.

## Server-wide

- Players against the world: fine once the formula is fixed. As shipped, an elite tame trivialises levelling and
  dungeons. That is already possible on live with the enchants.
- Players against players: as shipped, a converted elite tame lands about 2,600 per swing on a cloth player. After
  the fix, the concern is plate targets only (about 2x on auto attacks). If that matters, the answer is a PvP rule,
  not a number change everywhere.
- Bots: about 750 bots, but none run pet builds. Bots that roll the card at random gain nothing without a pet. The
  change makes no difference to dungeon groups or battlegrounds.
- Economy and progression: elite-tame farming would be faster than normal play until the formula is fixed.
- Load: low. One periodic aura per holder ticks once a second (a `HasAura` check plus a school set). No per-hit or
  area cost.
- Spread: low across the example builds (none use pets). But any player who relies on a pet would want a Companion,
  and once fixed it is a sound choice, not a must-have.

## Recommendation

**Adjust:**
1. **Blocker.** Before this merges (the live enchants are already exposed), make a converted pet's auto attack start
   from the same base damage as its physical one: the pet's own damage fields, counting every percentage once,
   with no attack-time doubling and no template `DamageModifier`. Do it in the core path or in the Companion
   script. Then re-run this review; the figures above say the talent will be in line solo.
2. **Patch 24's `Remove`** should copy `Pet::InitStatsForLevel`: a hunter pet goes back to physical; any other pet
   goes back to its template school.
3. **The talent's missing -10%: leave it out.** After the fix it is in the band solo and in groups without Curse of
   the Elements. It goes outside the band in groups with Curse of the Elements and in PvP against plate; watch
   those rather than add a cost now. A card costs more than one of three Epic enchant slots, so a free talent beside
   an enchant that costs 10% is fair.
4. **Optional:** let the script skip its tick while another Companion is on the owner. That removes the school
   swapping and the doubled visual.
5. Add the enchant scope change to `CHANGES.md`, and give patch 24 a setting to turn it off if practical (doctrine).
   Both are for the author and `patch-reviewer`.

**The one question for James:** SQL 192 also lets the five 281958-281978 Mystic Enchants (Epic, seasonal) into
scroll rolls with no 10% cost. Should they be kept out of the rolls, or be let in so the -10% versions are no longer
worth taking? My recommendation: keep them out, with a `wcme_enchant_override` row.

## Confidence and the in-game test

Confidence: **medium.** The formula path was read in the core copy at `/tmp/wc114/core`, which I took to be the
pinned release `server-0.261119.114`. It is **low** on the world-data values: `DamageModifier`, demon templates
and pet stats came from AzerothCore base SQL, not CoA's database.

Test on the test realm, on a level 60 mob or target dummy with known armour. Record 100 auto-attack swings from the
combat log for each case, noting average hit, resisted amount and school:
1. Happy tamed beast, with and without Adumbral Companion. Prediction: the converted hits are about 1.18x the
   physical hits before armour (damage plus resisted). If they come out at 1.0x, my reading of the formula is wrong.
2. Felguard, the same comparison. Prediction: about 1.6x before mitigation.
3. GM `.npc info` on a tameable elite with `DamageModifier` above 1. Tame it, add a Companion. Prediction: about
   15-19x per swing. This is the test that decides the blocker.
4. Ancient Core Hound (or any tame whose template school is not physical): remove the Companion and swing again.
   Prediction with patch 24: hits stay fire until you dismiss and resummon the pet.
5. Enchant 81418 against talent 281958 on the same pet. Prediction: the ratio is 0.90 if the cost applies once,
   0.81 if it applies twice.
6. After the restart with SQL 192, check the startup dud count and roll scrolls. Prediction: 281958-281978 can
   now roll.
