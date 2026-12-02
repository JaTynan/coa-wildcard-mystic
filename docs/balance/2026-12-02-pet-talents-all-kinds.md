# Balance review: pet talents reach every pet kind (patch 22)

Date: 2 Dec 2026. Branch `pet-talents-all-kinds`, commit c7b7400, `patches/22-pet-talents-all-kinds.ps1`.
Reviewer: `balance-reviewer` (independent; did not write the patch). All figures are **paper estimates until an
in-game test**.

## Summary

**Verdict: ok (merge as is), with two notes for the PR description.**

- **Yes, a Hero can now stack more pet crit than any single Wrath class.** With Ferocity, Demonic Tactics and
  Improved Demonic Tactics on one warlock demon, the talents add about 29.5% crit (pet total about 34.5%). The best
  Wrath warlock adds about 14.5%; the best Wrath hunter adds 10% (19% with a Cunning pet's Spider's Bite). On a
  beast, a Hero adds 25% (Improved Demonic Tactics never reaches beasts).
- **The crit part alone is inside the band.** The extra crit makes a warlock demon hit about 13% harder (Felguard
  about 19%, because the Felguard already had Frenzy). A beast gains about 12%.
- **The biggest change is not crit. The PR description and changelog do not mention it.** Unleashed Fury now gives
  warlock demons +25% damage, on top of Unholy Power's +35% on the same passive. Together with Ferocity, a fully
  stacked Felguard does about 40% more damage than before the patch. Other warlock demons gain about 33%. Measured on
  the pet alone, the Felguard is just over the 35% band.
- **Measured on the whole character, it is well inside the band.** On James's own figures (pet 100 DPS, player 500),
  +40% on the pet is about +7% on the character. It costs two of the six talent cards (Ferocity and Unleashed Fury),
  which is about what two good damage talents for the player himself would give. That is the trade James asked for:
  "my pet being my main focus, trading my power for the pet's".
- No example build holds any of these talents, so no example build changes rank. Bots can roll them.

## Tooltip against server

| Talent | What the tooltip promises (paraphrased) | Server before the patch | Server after | Stronger |
|---|---|---|---|---|
| Ferocity | Pet crit +5/10/15%. Tooltip says "tamed pet" includes summoned demons, enslaved demons, undead, dragonkin, elementals, ghouls and beasts | Beasts only (class mask hits 19591) | Beasts, tamed demon/undead/elemental/dragonkin copies, warlock demons (35695) | Tooltip, before. After: matches, except ghouls |
| Demonic Tactics | Crit +2..10% for you, your pet and Wild Imps | Ranks 1-3 reached beasts and tamed kinds, not warlock demons. Ranks 4-5 reached warlock demons only, so beasts *lost* the bonus at the top two ranks | Every rank reaches all three | Tooltip, before. After: matches, except Wild Imps |
| Unleashed Fury | Pet damage +5..25% (plus more for beast specials) | Beasts only (8875) | Also tamed kinds and warlock demons (18727-18730 Voidwalker, Imp, Succubus, Felhunter; 30147 Felguard) | Matches after |
| Frenzy | Pet gets +30% attack speed for 8 s after a crit, chance 33/66/100% | Beasts and Felguard (Felguard's skill line already carries the beast proc passive 20784) | Adds the tamed kinds. Imp, Voidwalker, Succubus and Felhunter still get nothing | Tooltip (four warlock demons still left out) |
| Bestial Discipline | Pet focus regeneration +50/100% | Beasts only | Tamed kinds that use focus | Matches after (warlock demons do not use focus) |
| Improved Demonic Tactics (not in the patch) | Pet and Wild Imp crit +10/20/30% of your spell crit | Warlock demons only (script `spell_warl_improved_demonic_tactics`, mask 35695) | Unchanged | Tooltip (beasts and tamed kinds get nothing) |

The patch closes most of the gap between tooltip and server. The gaps it leaves (ghouls, Wild Imps, Frenzy on four
demons, Improved Demonic Tactics on non-warlock pets) all favour the tooltip. They are not regressions.

## What the server does (evidence 1)

Read from `Spell.dbc` and `SpellAffect.dbc` in the client data, and from the core at release server-0.261119.114
(`/tmp/wc114/core`).

- The first effect of every patched talent is aura 107 (add flat modifier). Ferocity, Unleashed Fury, Bestial
  Discipline and Demonic Tactics use op 8, which modifies all effects. Frenzy uses op 18 (proc chance).
- Ferocity: 5/10/15 (3 ranks; stock Wrath has 5 ranks of 2%, 10% total). Class mask: family 9, bit 0x40000000,
  which hits only 19591 (beast passive: melee crit + spell crit). SpellAffect also lists 35695 and the tamed copies
  80242/80260/106927/109375. The core reads that list only for a zero mask (`SpellInfo.cpp:1655`), so before the
  patch the list was ignored.
- 35695 "Pet Passive" is aura 290 (all crit, amount 0). It sits on the Imp, Felhunter, Voidwalker, Succubus and
  Felguard skill lines (SkillLineAbility.dbc).
- Demonic Tactics: 2/4/6/8/10. Ranks 1-3 have a zero mask, so they reach the SpellAffect list (19591 + tamed copies).
  Ranks 4-5 have the mask family 5, word 1 bit 0x2000, which hits 35695 only.
- Unleashed Fury: 5..25, mask family 9 bit 0x2000000, which hits 8875 only. Its SpellAffect list names
  18727-18730 and 30147. Those are the warlock demons' damage passives (aura 79): the same spells Unholy Power
  modifies (Unholy Power rank 5 = +35%, op 8).
- Improved Demonic Tactics 54347-54349: dummy aura. A stock script turns it into a flat modifier on 35695 equal to
  10/20/30% of the owner's spell crit, recalculated every 10 s.
- The hook returns "affected" only when the modifier is the talent's own first effect (same op, flat, same mask) and
  the pair is listed. It adds targets and never applies a modifier twice: a pet passive matched by both the mask and
  the list is still one `true` in `IsAffectedBySpellMod`. **No double application found.**

## The numbers (paper, level 60)

Pet damage factor = (1 + damage %) x (1 + crit) x Frenzy haste. Crit counts double for melee.

| Case | Crit added by talents | Pet crit | Damage mod | Frenzy uptime | Pet factor |
|---|---|---|---|---|---|
| Wrath demonology warlock, Felguard | 14.5 (DT 10 + IDT 4.5) | 19.5% | x1.20 | none | 1.43 |
| Wrath beast mastery hunter, beast | 10 | 15% | x1.20 | 57% | 1.62 |
| Wrath beast mastery hunter, Cunning pet with Spider's Bite | 19 | 24% | x1.20 | 76% | 1.83 |
| CoA hunter only, beast (Ferocity, Unleashed Fury, Frenzy) | 15 | 20% | x1.25 | 69% | 1.81 |
| Hero, Felguard, **before** | 14.5 | 19.5% | x1.35 | 68% | 1.94 |
| Hero, Felguard, **after** | 29.5 | 34.5% | x1.60 | 89% | 2.73 |
| Hero, Imp/Voidwalker/Succubus/Felhunter, before | 14.5 | 19.5% | x1.35 | none | 1.61 |
| Hero, same demons, after | 29.5 | 34.5% | x1.60 | none | 2.15 |
| Hero, beast, before (DT rank 5 missed beasts) | 15 | 20% | x1.25 | 69% | 1.81 |
| Hero, beast, after | 25 | 30% | x1.25 | 84% | 2.04 |

Ratios:

| Comparison | Pet alone | Whole character (pet 1/6 of output) | Band |
|---|---|---|---|
| Hero Felguard, after vs before | +40% (crit part +19%, Unleashed Fury part +19%) | +6.7% | pet: outlier (just over); character: in line |
| Hero other demons, after vs before | +33% (crit part +13%) | +5.6% | in line |
| Hero beast, after vs before | +12.5% | +2.1% | in line |
| Hero beast after vs CoA hunter only | +12.5% | +2.1% | in line |
| Hero beast after vs Wrath BM hunter | +26% (+11% against a Cunning pet) | +4% | in line |
| Hero Felguard after vs Wrath demonology Felguard | +90% (it was already +35% before the patch) | about +15% | pet: outlier; character: in line |

Assumptions:

- Level 60, about Tier 1 / dungeon-set gear. Pet base crit 5%. Owner spell crit 15%, so Improved Demonic Tactics at
  rank 3 gives 4.5.
- Talents taken from cards are at full rank.
- Melee crits do double damage. Imp Firebolt crits do 1.5x, so the Imp's gain is about half the table's figure for
  its crit part.
- Frenzy: an 8 s buff refreshed by any crit, about 2.0 s base swing, 100% chance. Uptime = 1 - (1 - crit)^(swings in
  8 s).
- No boss crit suppression, misses or glancing blows. They lower every row alike.
- "Whole character" uses James's own example: pet 100 DPS, player 500. If the pet is a third of output, double those
  figures (Felguard about +13%). That is still in line.
- No usage data. "Popular" here means the example builds in `launcher/site/builds.json`. None of the 58 holds any of
  these talents.
- Wrath figures: stock 3.3.5 talents at 51 points. Demonology: Unholy Power 5/5, Demonic Tactics 5/5, Improved
  Demonic Tactics 3/3. Beast mastery: Ferocity 5/5, Unleashed Fury 5/5, Frenzy 5/5. Pet talent points at 60 limit
  the Cunning tree to Spider's Bite at most.

## Verdict grid

Wildcard ex. = our example builds; Wrath = Wrath builds.

| Talent (patched effect) | Level | Solo (Wildcard ex. / Wrath) | Group PvE (Wildcard ex. / Wrath) | PvP (Wildcard ex. / Wrath) |
|---|---|---|---|---|
| Ferocity on warlock demons and tamed kinds | alone | in line / in line | in line / in line | in line / in line |
| | build | cannot assess (no example build holds it) / in line | cannot assess / in line | cannot assess / in line |
| | server | in line / in line | in line / in line | in line / in line |
| Demonic Tactics on all ranks and kinds | alone | in line / in line | in line / in line | in line / in line |
| | build | cannot assess / in line | cannot assess / in line | cannot assess / in line |
| | server | in line / in line | in line / in line | in line / in line |
| Unleashed Fury on warlock demons and tamed kinds | alone | in line / outlier (too strong) on the pet, in line on the character | same | in line / in line (pet burst is small next to player burst) |
| | build (full Felguard stack) | cannot assess / outlier (too strong) on the pet, in line on the character | same | in line / in line |
| | server | in line / in line | in line / in line | in line / in line |
| Frenzy, Bestial Discipline on tamed kinds | all | in line (brings tamed kinds level with beasts) | in line | in line |

## Level 3: the whole server

- **Players against the world:** a stacked pet gets stronger, but the player gives up two to four talent cards for
  it. Levelling, dungeons and raids are not trivialised.
- **Players against players:** a Felguard's 6-second burst goes up about 40% (roughly 1,000-1,500 damage to
  1,400-2,100 at 60, estimated). There is no new control, immunity or effect that ignores diminishing returns.
- **Bots:** bots can roll these talents and use them without doing anything, because they are passive. Warlock-demon
  bots get a small rise in pet damage. Dungeon groups and battlegrounds do not change in any way you could see.
- **Economy:** none.
- **Load:** Frenzy adds a proc check per melee hit for tamed demons, undead, elementals and dragonkin. These pets
  already swing, so the cost is one more aura per pet. The global hook adds one hash lookup per spell-modifier check
  and returns early for every other spell. That is negligible next to the existing profession hook on the same entry
  point.
- **Spread:** this is the best choice only for builds that keep a pet out. Non-pet builds gain nothing. No sign of
  one talent in every build.

## Recommendation

**ok: leave the numbers and merge.** It is the smallest change that makes the server match the tooltips. It also
fixes a real quirk: before the patch, raising Demonic Tactics from rank 3 to rank 5 took 6% crit away from beasts.

Notes for the PR description (not blockers):

1. Say plainly that Unleashed Fury now gives warlock demons +25% damage, stacking with Unholy Power. That is the
   largest effect, and the changelog line only talks about pet kinds.
2. The tooltip gaps that remain (ghouls, Wild Imps, Frenzy on four warlock demons, Improved Demonic Tactics on
   tamed pets) are left for a later fix group. They are not part of this review.

Proposed rulebook line for James to confirm (from his 2 Dec statement; not yet recorded): *pet-boosting talents are
judged by the character's total output, not the pet's alone; trading player power for pet power is intended.* With
that ruling the full Felguard stack is in line. Without it, it is a narrow outlier on the pet alone. Even then the
fix would be to cut Unleashed Fury on warlock demons (for example to 15%), not to touch crit.

## Confidence

**Medium.** The data and core paths were read directly. The pet base crit, owner crit and full-rank cards are
assumptions.

In-game test to confirm:

1. Level 60 Hero with Felguard. Talents Demonic Tactics 5, Improved Demonic Tactics 3, Unholy Power 5, Ferocity 3,
   Unleashed Fury 5.
2. Target dummy, 3 minutes, pet on attack only. Run twice: `Wildcard.PetTalentsAllKinds` = 0, then 1 (restart
   between).
3. Record the pet's crit rate and total damage from the combat log, and the pet's aura amounts (35695 effect 0;
   30147 effect 0).
4. Expected: 35695 amount goes from about 14 to about 29. 30147 goes from 35 to 60. Felguard damage rises about 40%
   (between +30% and +50% passes).
5. Repeat with a tamed beast: 19591 amount goes from 15 to 25.
