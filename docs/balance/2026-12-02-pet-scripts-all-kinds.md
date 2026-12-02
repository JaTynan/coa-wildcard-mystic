# Balance review: pet scripts reach every permanent pet (patch 23, SQL 191)

Date: 2 Dec 2026. Branch `pet-scripts-all-kinds`, commits da09a57 and e32d9ba (`patches/23-pet-scripts-all-kinds.ps1`,
`sql/enchants/191-soul-harvest-pet.sql`). Read together with patch 22
(`docs/balance/2026-12-02-pet-talents-all-kinds.md` on branch `pet-talents-all-kinds`), because both stack crit on the
same pet. Reviewer: `balance-reviewer` (independent; did not write the patch). Every figure is a **paper estimate
until an in-game test**.

## Summary

**Verdict: ok (merge), with three notes for the PR description and two follow-ups.** No number changes. The patch
lets existing talents reach more pets, as James asked ("all pets benefit from all pet talents and abilities where
possible"; trading player power for pet power is intended).

- **Tenacious Companion does not put -5 on every hunter spell.** Ranks 970088-970091 do not have a zero class mask.
  Their mask is in the third word (word 2, bit 0x2000000), not the first. Read correctly, the -5 lands only on
  Mongoose Bite and its school copies (Wyrm, Ghoul, Dragonhawk, Salamander, Wendigo and Thunderlizard Bite): about
  -4% of the base damage. No card, roll or enchant gives those ranks (Character Advancement entry 42424 offers only
  970087), so this fault does nothing today. It is a dormant data fault: no action needed.
  - **What that question did expose is a real hazard.** On this core, a modifier with a zero mask and no SpellAffect
    row changes *every* spell of its family (`SpellInfo::IsAffected` treats a zero mask as "match all"). The ledger
    already shows one case (Biting Drain's periodic crit). This is worth one scan by `ability-auditor`.
- **Stacked crit on one pet, patches 22 and 23 together:** a beast or tamed demon, undead, elemental or dragonkin now
  reaches about 34.5% melee crit (5 base + Ferocity 15 + Demonic Tactics 10 + Improved Demonic Tactics 4.5). That is
  the same ceiling warlock demons already had after patch 22. Patch 23's part is +4.5 crit, about **+4.6% pet damage,
  +0.8% for the whole character**. Both patches together make a fully talented beast about 18% stronger (pet) and
  about 3% stronger (character). It ends up 31% above the Wrath beast mastery pet, inside the band but close to the
  edge.
- **No other part comes near the band.** Tenacious Companion on tamed kinds is a trade (+5% health, -5% damage).
  Soul Harvest's pet share adds 1-3% average pet damage. Pack Tactics and Necromancer's Touch keep their numbers and
  only count more pets.
- **No example build changes rank.** Of the 58 example builds, only Dark Ranger holds any of these (Necromancer's
  Touch, as support), and it has no permanent pet in its core, so nothing changes for it.

## Tooltip against server

| Ability | What the tooltip promises (in my own words) | Server before | Server after | Which is stronger |
|---|---|---|---|---|
| Improved Demonic Tactics (54347-54349) | Your Wild Imps and tamed pet (it names summoned and enslaved demons, dominated undead, tamed dragonkin, tethered elementals, ghouls and beasts) gain crit equal to 10/20/30% of your spell crit | Warlock demons only (script mask hits 35695) | Also beasts and tamed demon/undead/elemental/dragonkin (crit passive 06). Ghouls probably too: creature family 40 uses the undead passive line 37 (not checked against creature_template) | Tooltip still covers Wild Imps and water elementals; the server never does. My reading: the server also gives the pet's *spell* crit 30% of your *melee* crit, which the tooltip does not mention. Server slightly stronger there; the effect is tiny for melee pets |
| Tenacious Companion (970087, the only rank offered) | Tamed **beast**: +5% health, -5% damage | Beasts only | Also tamed demon/undead/elemental/dragonkin (passives 03 and 01) | Server goes past the tooltip's "beast", by James's ruling. The pet takes the damage cost as well as the health gain, so there is nothing extra to exploit |
| Tenacious Companion ranks 2-5 (970088-970091, not obtainable) | Tamed pet: +6..9% health, -5% damage | Health part works on beasts. The damage part hits Mongoose Bite and its copies, not the pet | Unchanged (the hook deliberately skips them) | Server stronger for the pet (no damage cost). Dormant |
| Pack Tactics (275089, buff 275097) | Combo-point builders give your tamed pet (tooltip names demons, enslaved, dominated, dragonkin, elementals, beasts) a stacking buff: more damage (more against players) and less damage taken | Hunter pets, any demon pet, charmed beasts, demons, undead, dragonkin and elementals | Plus any permanent pet (Master of Ghouls ghoul, glyphed water elemental, other permanent summons) | Server slightly past the tooltip, by James's ruling. Numbers unchanged |
| Necromancer's Touch (275963) | Hits from your Dominate Undead, Enslave Demon or ghoul pet stack a debuff that makes your next Drain Life, Drain Soul and Grave Coil (Death Coil) hit harder | Those pets, ghouls, charmed demons and undead | Plus any permanent pet | Server past the tooltip, by James's ruling. Numbers unchanged |
| Soul Harvest (86395) | +15% magic damage for you and +15% damage for your pets. Lasts 6 s, plus 3 s per enemy afflicted by Corruption, Curse of Agony, Immolate, Shadow Word: Pain or Devouring Plague, up to 24 s | Talent unscripted: fixed 6 s, magic only, no pet share | 6 s plus 3 s per afflicted enemy, up to 24 s. The pet gets the all-schools copy 1436395 for the same time; an enslaved creature counts as the pet | Tooltip stronger on duration: the script counts only Corruption, Curse of Agony and Immolate, not Shadow Word: Pain or Devouring Plague (pre-existing; ledger row 41960 already says so) |

## What the server does (evidence 1)

Read from `Spell.dbc`, `SpellAffect.dbc`, `SkillLineAbility.dbc`, `CreatureFamily.dbc`, `CharacterAdvancement.dbc`
and `SpellRank.dbc` in `/mnt/user-data/uploads/CoA Server/Data/dbc/`, and from the patched core tree at
`/tmp/wc114/core` (c3f2fd4b).

**Class mask layout.** `Spell.dbc` stores each effect's mask as three words in a row: fields 122-124 for effect 0,
125-127 for effect 1, 128-130 for effect 2. This was confirmed on Demonic Tactics rank 5 (effect 0 = 0, 0x2000, 0,
the known pet-passive mask) and Ferocity (effect 0 = 0x40000000, 0, 0). If you read field 122+effect instead, the
second and third effects look like they have a zero mask. That is how the "zero mask" claim came about.

**Improved Demonic Tactics.** The data has a dummy aura with value 10/20/30 and misc 15. The core changes 54347-54349
in `SpellInfoCorrections.cpp:1206`: effect 1 copies effect 0, and the ops become EFFECT1 and EFFECT2. Script
`spell_warl_improved_demonic_tactics` (`spell_warlock.cpp:188`) builds a flat modifier with mask (0, 0x2000, 0)
every 10 s:
- effect 0 = value% of your frost spell crit, which changes effect index 0 of the target passive;
- effect 1 = value% of your melee crit, which changes effect index 1. It counts only when the spell is its own twin
  source, which is true for 54347.

On a beast's passive 19591 (and the tamed copies 80242, 80260, 106927, 109375), effect 0 is melee crit (aura 52) and
effect 1 is spell crit (aura 57). So the pet gets melee crit = 30% of your spell crit and spell crit = 30% of your
melee crit. The patch header says the share "lands on melee crit only". By my reading that is true for the CoA copies
1154347 and 1254347, but not for the stock rank Heroes get. The in-game test below settles it.

The Wildcard pool holds only 54347 (ledger entry 40887). Entry 980 (also 54347) and entry 13557 (1154347) are not in
the pool, so a Hero cannot hold two copies. **No double application.** SpellAffect has no rows for Improved Demonic
Tactics or Tenacious Companion. These targets are a design extension, not a restored Ascension list.

**Pet kinds do not overlap.** Warlock demons (families 15, 16, 17, 23, 29) use skill lines 188/189/204/205/761 and
carry 35695. Tamed demons, undead, elementals and dragonkin use lines 36/37/862/1006 and carry the 8xxxx/10xxxx
copies. Beasts use line 270 and carry 19591. No pet family carries two crit passives, so no pet can count one talent
twice. Family 40 (Ghoul) uses line 37, so the Death Knight ghoul should carry the undead passives.

**Tenacious Companion.**
- 970087 (the only rank Character Advancement offers): +5 on effect 0 of passive 03 (op EFFECT1, mask 0x8000000)
  and -5 on passive 01 (op EFFECT1, mask 0x2000000).
- Tamed passive 03: aura 282 base health +30 on demons (so 30 becomes 35), aura 133 at 0 on the other kinds.
- Tamed passive 01: aura 79 damage done, all schools.
- Ranks 970088-970091: effect 1 is op ALL_EFFECTS -5 with mask (0, 0, 0x2000000), family 9. There are 61 family-9
  spells with that bit: Mongoose Bite ranks and copies, and the six "X Bite" school copies 904480-904586. On Mongoose
  Bite rank 5 (base 115) that is -4.3% of base damage.
- The twins 1210390-1210394 put their damage cost on the pet passive correctly (up to +27% health, -25% damage at
  rank 5). They are not offered either.

**Pack Tactics.**
- 275097: 10 s, stacks to 5.
- Per stack: +5% damage against creatures (aura 341), +15% against players (aura 322) and -8% damage taken (aura 87,
  all sources). Both auras are on the core's allowlists in `Unit.cpp` (10031 and 10049).
- At 5 stacks: +25% against creatures, +75% against players, -40% damage taken.
- The patch adds "not temporary" (`m_duration == 0`) to the pet check. A 45 s water elemental and a 60 s ghoul stay
  excluded.

**Necromancer's Touch.** 275966 and 288824 each give +5% per stack, up to 10 stacks, for 8 s. One stack of each
comes from every hit. Any pet that hits at least every 2 s reaches and holds 10 stacks: +50% to Drain Life and Drain
Soul, and +50% to the next Death Coil (which uses the Grave Coil stacks up).

**Soul Harvest.** 86395: 6 s, 120 s cooldown, effect 1 +15% damage, magic schools (126). 1436395 is the same with all
schools (127). SQL 191 binds `spell_wcme_soul_harvest` to 86395. The pet's copy is applied by the owner. Its own
script returns at once on a pet or charmed creature, so it does not run a second time.

## The numbers (paper, level 60)

Pet factor = (1 + damage %) x (1 + crit) x Frenzy haste, the same method as the patch 22 review. "Character" assumes
the pet is 1/6 of output.

| Case | Before | After | Pet change | Character change | Comparable and ratio | Band |
|---|---|---|---|---|---|---|
| IDT on a beast or tamed kind, patch 22 in place | crit 30%, factor 2.04 | crit 34.5%, factor 2.13 | +4.6% | +0.8% | Stock Wrath IDT on a Felguard gives the same +4.5 crit: ratio 1.0 | in line |
| IDT on a beast, without patch 22 | crit 20%, factor 1.81 | crit 24.5%, factor 1.91 | +5.8% | +1.0% | as above | in line |
| Patches 22 + 23 together, fully talented beast or tamed kind | 1.81 | 2.13 | +17.6% | +2.9% | Wrath beast mastery pet 1.62: **+31%**. Cunning pet with Spider's Bite 1.83: +16% | in line (near the edge on the pet) |
| Same pet plus Pack Tactics (already possible before the patch, 6 of 6 talent cards) | 2.26 | 2.66 against creatures, 3.73 against players | | about +11% against Wrath | Wrath beast mastery 1.62: +64% on the pet | pet: outlier (too strong); character: in line |
| Tenacious Companion on a tamed kind | | +5% health, damage x0.95 | -5% damage | -0.8% | Endurance Training 5/5 (19587): +15% pet health, +5% player health, no cost. TC's health part is 0.33 of it | too weak (already true before the patch, and it is a trade by design) |
| Pack Tactics on a newly counted pet (Master of Ghouls ghoul, glyphed water elemental) | none | +25% creatures, +75% players, -40% taken | +25% PvE | +4.2% PvE, +12.5% PvP burst | Unleashed Fury +25% (ratio 1.0 PvE, 3.0 PvP). Unholy Power +35% | PvE in line. PvP: outlier on the pet, already true for beasts and demons |
| Necromancer's Touch with a newly counted pet | none | Drain Life/Drain Soul +50%, next Death Coil up to +50% | | build-dependent | Wrath Soul Siphon, at most +18% drain: 2.8x. A boosted Drain Life (about 236/s) is still only 0.58-0.69 of Shadow Bolt (341-410/s) | alone: outlier (too strong) on drains, the number is not new. Character: in line |
| Soul Harvest pet share (86395) | none | +15% for 9 s (one target) to 24 s (six), every 120 s | +1.1% to +3.0% average, +15% in a 6 s burst | +0.2% to +0.5%, +2.5% burst | Bestial Wrath (19574, +50% for 10 s every 120 s, +4.2% average): 0.27-0.72 | in line or weak |
| Soul Harvest player part (not changed by the patch, scripted from SQL 191) | 6 s fixed: +0.75% average magic damage | 9-24 s: +1.1% to +3.0% | | | Arcane Power (12042, +20% for 15 s every 120 s, +2.5% average): 0.45-1.2 | single target: too weak; packs: in line |

Assumptions:
- Level 60, about Tier 1 / dungeon-set gear.
- Owner spell crit 15%, melee crit 20%. Improved Demonic Tactics rank 3 therefore gives +4.5 melee crit and +6 spell
  crit. At 30% owner spell crit it gives +9 melee crit and the pet becomes about 9% stronger than before the patch,
  not 4.6%.
- Pet base crit 5%, swing 2.0 s. Melee crits do double damage. Frenzy (where held) lasts 8 s, about 5.1 swings per
  window. Uptime = 1 - (1 - crit)^5.1.
- Talents taken from cards are at full rank. Unleashed Fury +25% is in every "fully talented" row.
- No boss crit suppression, misses, glancing blows or resilience.
- Pet is 1/6 of character output (James: pet 100 DPS, player 500). If the pet is a third, double the character
  figures. Every row stays in line.
- Drain Life and Shadow Bolt use stock Wrath spell power coefficients (0.143 per tick, 0.857), not the server's
  `spell_bonus_data`, at 600 spell power. Drain Life rank 6 is 71 per tick. Shadow Bolt rank 10 is 482-538, with a
  3.0 s cast or 2.5 s with Bane.
- Soul Harvest: one boss with all three DoTs counts as one afflicted enemy (9 s).
- No usage data. "Popular" means the 58 example builds in `launcher/site/builds.json`.

## Level 2: inside a build

- **Example builds:** only Dark Ranger (Ranged) holds one of these: Necromancer's Touch, support weight. Its core
  (Blood Arrow, Shadow Bolt, Shadow Artillery, Shadow Shot, Dark Arrows) has no permanent pet and no drain. Rank in
  the Ranged role is unchanged (no change before or after).
- Cryomancer (Caster) summons a water elemental, but it lasts 45 s plus Eternal Water's 30 s, so it is temporary. It
  is also outside the tamed families, and the build holds none of these talents. Unchanged.
- **Strongest combination I could build:** a beast or tamed pet with Ferocity, Demonic Tactics, Improved Demonic
  Tactics, Unleashed Fury, Frenzy and Pack Tactics (all six talent cards). Pet factor 2.66 against creatures and 3.73
  against players, against 1.62 for the Wrath beast mastery pet. Patch 23 adds only Improved Demonic Tactics' +4.5
  crit to this stack. The size comes from patch 22 and from Pack Tactics, which already existed. On the character
  it is about +11% (PvE) against a Wrath hunter with the same player output. That is the trade James accepted.
- **Things that multiply:** crit with Frenzy uptime (counted above). Soul Harvest's +15% all-schools with Pack
  Tactics and Unleashed Fury (all multiply, but Soul Harvest's uptime is small). No proc feeds another proc and no
  cooldown resets. Nothing arrives twice: one IDT copy per Hero, and no family carries two crit passives.

## Verdict grid

Wildcard ex. = our example builds; Wrath = Wrath builds. "n/a" = no example build holds it.

| Ability (patched part) | Level | Solo (Wildcard ex. / Wrath) | Group PvE (Wildcard ex. / Wrath) | PvP (Wildcard ex. / Wrath) |
|---|---|---|---|---|
| Improved Demonic Tactics on beasts and tamed kinds | alone | in line / in line | in line / in line | in line / in line |
| | build | cannot assess (n/a) / in line (stacked with patch 22: +31% pet, +3% character) | cannot assess / in line | cannot assess / in line |
| | server | in line / in line | in line / in line | in line / in line |
| Tenacious Companion on tamed kinds | alone | in line / outlier (too weak), already true before the patch | in line / outlier (too weak) | in line / outlier (too weak) |
| | build | cannot assess / in line | cannot assess / in line | cannot assess / in line |
| | server | in line / in line | in line / in line | in line / in line |
| Pack Tactics on any permanent pet | alone | in line / in line | in line / in line | outlier (too strong) on the pet (+75% against players, -40% taken), already true before the patch / in line on the character |
| | build | cannot assess / pet outlier (too strong), character in line | cannot assess / same | cannot assess / same |
| | server | in line / in line | in line / in line | in line / in line |
| Necromancer's Touch on any permanent pet | alone | in line / outlier (too strong) on drains, number not new | in line / same | in line / same |
| | build | in line (Dark Ranger unchanged) / in line on the character | in line / in line | in line / in line |
| | server | in line / in line | in line / in line | in line / in line |
| Soul Harvest pet share (86395) | alone | in line / in line (single-target player part too weak, not changed by the patch) | in line / in line | in line / in line |
| | build | cannot assess / in line | cannot assess / in line | cannot assess / in line |
| | server | in line / in line | in line / in line | in line / in line |
| Tenacious Companion ranks 2-5 data fault | all | not reachable, cannot assess in play | | |

## Level 3: the whole server

- **Players against the world:** a pet build gets a few percent stronger. Nothing trivialises levelling, dungeons or
  raids. Tenacious Companion makes a tamed tank pet slightly sturdier and weaker.
- **Players against players:** the only meaningful PvP number is Pack Tactics' +75% pet damage against players with
  -40% damage taken. It already applied to beasts and demons before the patch. The patch adds the Master of Ghouls
  ghoul and the glyphed water elemental. Soul Harvest adds +15% pet damage inside its window, about +2.5% to a 6 s
  burst from full health. No new control, immunity or effect that ignores diminishing returns.
- **Bots:** the passives (Improved Demonic Tactics, Tenacious Companion) work with no bot logic. Pack Tactics and
  Necromancer's Touch fire from ordinary hits. Whether bots ever cast Soul Harvest 86395 depends on their action
  lists, which I did not check: cannot assess. Dungeon groups and battlegrounds will not change in any way you could
  see.
- **Economy:** none.
- **Load:**
  - The spell-modifier hook is one hash lookup per modifier check. Patch 22 and patch 23 each register their own
    GlobalScript on the same hook, so every check runs two lookups. Negligible next to the profession hook already
    there, but a later tidy-up could merge the two tables.
  - Necromancer's Touch queues one event and adds two stacks per pet hit. This happens only when the owner has
    275963, and it now covers more pets. Across 750 bots, only those who rolled the talent and keep a pet out pay
    it: low risk.
  - Pack Tactics casts one buff per combo-point hit, as before.
- **Spread:** these talents help only builds that keep a permanent pet out. None becomes a pick for every build.

## Recommendation

**ok: leave the numbers and merge.** Notes for the PR description:

1. **The changelog says Tenacious Companion "boosts" every pet kind.** It is a trade: +5% health and -5% damage.
   It also reaches tamed kinds only, not warlock demons or the water elemental. Suggested wording: "Tenacious
   Companion's health-for-damage trade also applies to tamed demons, undead, elementals and dragonkin".
2. **Improved Demonic Tactics:** the header says melee crit only. By my reading the stock rank also gives the pet's
   spell crit 30% of your melee crit. Either soften the header or confirm it in game (test step 2). The effect is
   too small to matter for balance.
3. **Say plainly that the Tenacious Companion -5 question was checked and is dormant.** Ranks 2-5 put the -5 on
   Mongoose Bite and its copies (mask word 2), not on every hunter spell, and no player can hold those ranks.

Follow-ups (not blockers):

- **Endurance Training (19583-19587) has the same health mask as Tenacious Companion** and its tooltip names the
  tamed kinds, but no patch extends it. Today the trade talent reaches tamed kinds and the pure-gain one does not.
  The smallest fix is to add `{19583..19587} -> {80245, 80263, 106930, 109378}` (mask 0x8000000, op ALL_EFFECTS) to
  the same rule list. Leave Endurance Training's numbers as they are (+15% health, the stock Wrath value).
- **The zero-mask hazard:** ask `ability-auditor` to list every aura 107/108 effect that has a zero mask and no
  SpellAffect row in Wildcard-reachable spells. Each one changes its whole spell family on this core.
- Pack Tactics' PvP part: re-reviewed at James's request; see "Revised: Pack Tactics in PvP" below. Verdict now **watch**, not a
  follow-up review: no change to its damage.

The ruling proposed in the patch 22 review is still unconfirmed and still decides several cells here: *pet-boosting
talents are judged by the character's total output, not the pet's alone*.

## Confidence

**Medium.** The data, masks, scripts and pet families were read directly. Owner crit, pet swing and the 1/6 pet
share are assumptions. The ghoul's creature family was not checked against `creature_template`.

In-game test to confirm:

1. Level 60 Hero, tamed beast, with Ferocity 3, Demonic Tactics 5 and Improved Demonic Tactics 3; note your own spell
   and melee crit. Summon the pet again after learning the talents. Read the pet's aura 19591. Expected:
   - effect 0 (melee crit) = 15 + 10 + 30% of your spell crit (about 29.5 at 15% spell crit);
   - effect 1 (spell crit) = 15 + 10 + 30% of your melee crit.
   If effect 1 lacks the IDT share, the header is right and note 2 falls away.
2. Set `Wildcard.PetTalentsAllKinds` = 0, restart, and repeat. The IDT share disappears from 19591.
3. Tamed demon with Tenacious Companion: aura 80245 reads 35 (was 30), 80247 effect 0 reads -5.
4. Soul Harvest 86395 with Corruption on 2 dummies, a Felguard out:
   - the player's buff lasts 12 s;
   - the Felguard carries 1436395 for 12 s;
   - the Felguard's melee hits are about 15% higher for that time (3-minute dummy log, compare its damage inside and
     outside the windows).
5. Master of Ghouls ghoul with Pack Tactics: hit with a combo-point builder 5 times. The ghoul shows 5 stacks of
   275097. With Necromancer's Touch, the target shows 10 stacks of 275966 within about 20 s of ghoul melee.

## Revised: Pack Tactics in PvP (re-review, 2 Dec, at James's request)

James asked for Pack Tactics to be judged against other talents of the **same rarity in the Wildcard pool**, counting
uptime, stack loss and the pet's counters, rather than against Wrath. This section replaces the PvP "outlier (too strong)
on the pet" cells above.

**Card and mechanics (from `SkillCard.dbc`, `Spell.dbc`, core):**
- **Rarity and cost.** Pack Tactics (275089) is an **Epic** talent card (normal and golden). It takes one of the six
  talent card slots.
- **How stacks build.** Each hit from a listed combo-point builder (CoA enchant-proc row for 275089; 100%, no cooldown)
  casts 275097 on the pet. The pet check is `PackTacticsPet`, `AscensionWildcardReconstruction.cpp:483`.
- **What a stack does.** It lasts 10 s, stacks to 5 and refreshes on each builder hit. It cannot be dispelled
  (dispel type 0).
- **At 5 stacks:** the pet does +25% damage to creatures and +75% to players, and takes 40% less damage from all
  sources.
- **How stacks are lost.**
  - After 10 s with no builder hit (you are crowd-controlled, kited or out of melee range).
  - When the pet dies or is dismissed.
  - The bonus does nothing while the pet is crowd-controlled or kited.
- **What it needs.** The build must spend its global cooldowns on combo-point builders, so it only suits a melee
  build that keeps a pet out.

**Realistic PvP uptime (paper):**
- From a standing start it takes 5 global cooldowns to reach 5 stacks. Across a 6 s opener the pet averages about 3
  stacks, so +45% against players, not +75%.
- In a longer fight, assume 5 stacks for about 70% of the time. Being crowd-controlled, kited or switching targets
  resets or pauses it. That averages about +52% pet damage against players.

| Talent (all Epic cards) | What it does | Character gain, PvP (paper) |
|---|---|---|
| **Pack Tactics** (275089) | Pet +75% vs players at 5 stacks, -40% damage taken | Pet 1/6 of output: about +7.5% in a 6 s burst, +9% sustained. Heavy pet build (pet 1/3): about +15% burst, +17% sustained. Zero if the pet is dead, crowd-controlled or kited |
| Double-clawed (273703) | Rip and Rake periodic damage +60%, 3 s longer | Bleeds are about 35-40% of a feral build's damage: about +20% sustained, +8-10% in a 6 s burst (bleeds ramp slowly) |
| Accelerated Ascension (273255) | Holy Fire damage over time +100%, cooldown 5 s shorter | Holy Fire is about 20-25% of an Ascendant's damage: about +12-20% |
| Raging Onslaught (275920) | Raging Blow +40%, chance to refund a charge | Raging Blow is about 25-30% of the build's damage: about +10-12% |
| Cloudburst (281437) | Thunderstorm damage +100%, more mana back | Thunderstorm is a small share (5-10%): about +5-10% |

Notes:
- The strongest Epic damage talents I found are single-ability multipliers of +40% to +100%. They are worth roughly
  +10-20% to a build that leans on that ability.
- I did not find a plain "+300% damage" modifier in the talent data at any rarity. The largest straight percentage is
  Righteous Fire (965412, Rare): +150% to Holy Fire's damage over time. If James has a specific +300% talent in mind,
  its id would add it to this set; such talents may come from a script, not from the spell data.
- The ability shares in the table are estimates, not measured. No usage data exists.

**James's counter point holds.** A pet build loses the whole bonus when the pet dies, is crowd-controlled or is
kited, and it needs the owner in melee range using builders. None of the four peers has a counter like that.

**Revised verdict: fine on damage; watch the pet's damage reduction.**
- At realistic uptime the PvP damage gain (+8-17% for the character) sits inside the range of the best Epic peers
  (+10-20%). By James's yardstick it is in line.
- One thing to watch: at 5 stacks the pet takes 40% less damage, which makes it about 1.67 times as hard to kill.
  That weakens the "kill the pet" counter James relies on.
- No change recommended now. If battleground logs show pets that cannot be killed, the smallest fix is a rule
  against players for the damage-taken part only (for example -4% per stack from players), not a cut to its damage.

Confidence: low to medium. The mechanics come from data and code; uptime and ability shares are assumptions.

Test: in a duel, run a combo-point build with a pet against a player. Record from the combat log:
- the stack count over time;
- the pet's damage to the player at 0 and at 5 stacks;
- how long the pet survives focused fire with and without the buff.

## Wrath baseline rows (pet part)

To add to docs/balance/wrath-baselines.md once #361 is merged (kept here to avoid a merge conflict with #361's rows):

| Role | Class and spec | Talents (51 points) | Sustained output, 3 min | Burst, 6 s | Added on | Worked out in |
|---|---|---|---|---|---|---|
| Ranged damage (pet part) | Hunter, Beast Mastery | Ferocity 5/5, Unleashed Fury 5/5, Frenzy 5/5 (pet factor only; player output not yet estimated) | Pet factor 1.62 (Cunning pet with Spider's Bite 1.83), paper | not estimated | 2 Dec 2026 | 2026-12-02-pet-talents-all-kinds.md, 2026-12-02-pet-scripts-all-kinds.md |
| Caster (pet part) | Warlock, Demonology (Felguard) | Unholy Power 5/5, Demonic Tactics 5/5, Improved Demonic Tactics 3/3 (pet factor only) | Pet factor 1.43, paper | not estimated | 2 Dec 2026 | 2026-12-02-pet-talents-all-kinds.md |
