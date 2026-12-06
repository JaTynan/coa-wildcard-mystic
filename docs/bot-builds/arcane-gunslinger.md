# Bot build: Arcane Gunslinger (ranged)

Status: draft, 28 Nov 2026; player build from a Season 9 guide added 5 Dec 2026 (section 6). Ranged slot 1 of 2
(`raid-coverage.md`). Format and rules as in `plague-caster.md`. Nothing
here is live. The bot module also has a named build **Arcane Gunslinger**.

Role: ranged damage, single target, from a gun. A hunter and arcane mage hybrid (duality path). Carries Arcane
Empowerment and Trueshot Aura for the raid.

## 1. Sources

| # | Source | Weight |
|---|---|---|
| S1 | Video "FINALLY a Build I Like! Arcane Gunslinger Project Ascension Season 10's Darkmoon Wildcard Server", HVLN Plays, Season 10, https://www.youtube.com/watch?v=dH2nhP9LoSw (transcript read 28 Nov) | Primary: a full Season 10 guide |
| S2 | Our client spell data: every ability below exists ("Rune-Edged Bullets" is "Runed Bullets") | Mechanics |
| S3 | Video "Arcane Gunslinger", Season 9, Halen, Project Ascension Hub (transcript passed on by James, 5 Dec 2026) | The Arcane Bullet version in section 6 |
| S4 | Our live site data, `docs/audits/ability-ledger.csv` and `enchants/tracker.csv`, 5 Dec 2026 | What each pick does and whether it works here |

## 2. How the build works

- **Missile Barrage** (talent): arcane damage often makes the next **Arcane Missiles** free and about a second long.
- Spending Missile Barrage gives **Barrage Overload**: the next **Arcane Barrage** fires one extra bolt per stack (up to
  six), and those bolts hit hard.
- **Arcane Gunslinger** (talent): Arcane Barrage hits one more enemy, does 25% more, and can give Missile Barrage back.
- **Lunar Marksmanship** and **Lunar Synergy**: during Lunar Eclipse, Arcane Shot's cooldown is halved; Arcane Missiles
  can start or extend Lunar Eclipse. So Arcane Shot is back by the time the loop comes round.
- **Arcane Shelling**: Arcane Shot stacks a buff raising Arcane Barrage damage (up to three).
- **Runed Bullets**: hunter shots can make **Arcane Blast** instant; cast it just before Arcane Barrage for 15% more
  arcane damage.
- **Shot Weaving**: Arcane Missiles also fires gun shots, which carry **Instant Poison** from the ranged weapon.
- The loop (S1): **Arcane Shot, Arcane Barrage, Arcane Missiles**, repeat; always spend Missile Barrage to keep the
  cycle going.

## 3. The build itself

| Part | Abilities and talents | Source |
|---|---|---|
| Core abilities | Arcane Shot, Arcane Barrage, Arcane Missiles, Arcane Blast (or Temporal Blast), Auto Shot, Life Tap, Time Bomb | S1 |
| Core talents | Arcane Gunslinger, Barrage Overload, Missile Barrage, Arcane Shelling, Lunar Marksmanship, Lunar Synergy, Total Lunar Eclipse, Shot Weaving, Runed Bullets | S1 |
| Damage talents | Arcane Arrows, Spellslinger (with arcane clearcasting), Glyph of Arcane Missiles, Demonic Pact and Demonic Tactics (with a demon), Careful Aim, Master Tactician, Arcane Empowerment, Mental Dexterity, Answered Prayers or another 10% talent | S1 |
| Rolled extras | Titan's Grip with Rockbiter Weapon on two two-handers, Fel Armor, Twisted Mind, Trueshot Aura, Rapid Fire, Instant Poison, Arcane Orb, Shamanistic Rage (mana), a Felguard | S1 |

S1 calls Arcane Infusion a trap (redundant). Stats: agility, intellect, spell power, crit, attack power (duality path:
all of them count).

## 4. The decision list

| # | When | Do | Source |
|---|---|---|---|
| N1 | Fel Armor or Twisted Mind missing, if rolled | Cast it | S1 |
| N2 | My demon is not out | Summon it | S1 |
| C1 | Time Bomb is not on the target **and** it is ready | Time Bomb | S1 |
| C2 | Missile Barrage is on me | Arcane Missiles | S1 ("always consume it") |
| C3 | Runed Bullets' instant Arcane Blast is on me | Arcane Blast | S1 (right before Barrage) |
| C4 | Barrage Overload is on me | Arcane Barrage | S1 |
| C5 | Arcane Shot is ready | Arcane Shot | S1 |
| C6 | Low mana **and** health is fine | Life Tap | S1 |
| C7 | Always | Arcane Barrage | S1 |

## 5. Open points

| Point | How to settle it |
|---|---|
| A demon pet on a bot (needed for Demonic Pact) | The bot module's pet handling for Heroes |
| Bots do not know the Arcane Bullet version (section 6) | A pick table change in SQUID's `CoaWildcardPicks.cpp` (`patches/`, `patch-reviewer`, a build), after the broken parts below are fixed |

## 6. Player build: Arcane Bullet (S3, adapted for Wildcard)

The website's Build planner lists it as "Arcane Gunslinger (Arcane Bullet)" (`PLAYER_BUILDS` in
`scripts/bot_builds.py`), in place of the bot build "Arcane Gunslinger". The goal is to fire **Arcane Bullet** (an
Aimed Shot copy that scales with ranged attack power) as often and as hard as possible: missiles, auto shots and
Deadly Aim cut its cooldown, and Arcane Shelling, Arcane Blast stacks and Time Bomb make it hit harder.

### What changes for Wildcard

- **The Arcane Gunslinger Legendary enchant (978227) stands in for the talent.** Its full text (Auto Shot also
  gives stacks, Arcane Shelling, missiles cut Arcane Bullet's cooldown by 3 seconds while Agility is allocated) is not
  live: `sql/enchants/004-twin-links-dedup.sql` links it to the Epic version (274586) and removes its own effect, so
  on our server only Arcane Shot gives Arcane Gunslinger. That still saves the Arcane Gunslinger talent card;
  Arcane Shelling stays a talent.
- **Shot Weaving, Rune-etched Bullets and Deadly Aim as Epic enchants:** same names as the talents, so the planner
  treats them as one pick. Our Deadly Aim enchant also resets Multi-Shot.
- **Plain Arcane Missiles, not Shadow Missiles:** S3 used Shadow Missiles for the Dark Magician talent, which we do
  not have. Arcane damage also feeds Time Bomb.
- **No equivalent:** Dark Magician, Dark Hunting, Infused Arcane Shot (our Infused Shot is a different effect).
  S3's Point of No Escape is left out: the talent is broken (ledger, CODE-IDS) and the ledger says the Rare enchant
  (953298) has the same gap, though the tracker lists it as working.
- **25 points, 6 talent cards:** the build uses 10 points. The rest can go to lucky talent rolls.

### The build

| Part | Picks |
|---|---|
| Starting abilities | Arcane Shot, Arcane Missiles, Auto Shot, Aspect of the Hawk |
| Ability cards | Arcane Bullet, Arcane Barrage, Arcane Blast, Time Bomb, Black Arrow, Multi-Shot |
| Talent cards (10 points) | Missile Barrage 3, Arcane Shelling, Barrage Overload, Arcane Reloading, Piercing Shots 3, Trick Shots |
| Enchants | Arcane Gunslinger (Legendary); Shot Weaving, Rune-etched Bullets, Deadly Aim (Epic); 3 Missile Barrage, 3 Arcane Empowerment, 3 Ferocious Inspiration, Precision, Balance of Power, Celestial Focus, Glyph of Arcane Barrage |
| Lucky rolls worth keeping | Hunter's Mark, Arcane Orb, Life Tap |
| Stats | Agility (with a gun), Intellect, attack power, spell power |

### Rotation (S3)

1. Hunter's Mark if rolled, Black Arrow, Arcane Shot (starts Arcane Shelling and may give Rune-etched Bullets).
2. Arcane Bullet, then Arcane Missiles while Missile Barrage is up. Cast Arcane Bullet straight after the missiles:
   the missiles in flight still cut its new cooldown.
3. Arcane Bullet still cooling down: Arcane Barrage at full Arcane Gunslinger stacks, otherwise Arcane Shot.
4. Rune-etched Bullets up: instant Arcane Blast, then Arcane Bullet. Put Time Bomb on just before that combo.
5. Three or more targets: Multi-Shot before Arcane Bullet or Arcane Shot (Trick Shots makes it ricochet). Arcane
   Barrage hitting several targets also cuts Time Bomb's cooldown.

### What does not work yet (S4)

The engine is only partly there; expect lower damage than S3 until wave 2 reaches these.

| Pick | State on our server |
|---|---|
| Arcane Reloading (talent) | Talent audit: broken, no proc row (DATA-ACTION). The enchant tracker lists the same spell as working: test in game |
| Deadly Aim (talent) | Partial: the damage bonus works, the cooldown reset does not. The Epic enchant is a different spell, working by audit |
| Barrage Overload | Partial: scripts bound to the stock spells only (CODE-IDS) |
| Rune-etched Bullets | Partial: the buff has no charges (DATA-PROC) |
| Shot Weaving | Partial: the shots do not scale with power, and the Agility path haste does nothing (CODE-NEW). The site's enchant page still says broken |
| Trick Shots (talent) | Partial: every Multi-Shot grants it, even on one target |
| Piercing Shots | Partial: Arcane Shot does not trigger it; Arcane Bullet should (same class mask as Aimed Shot) |
| Arcane Gunslinger (Legendary) | Works as the Epic only (see above); tracker audit `needs-code`, awaiting an in-game test |
| Arcane Shelling (talent) | Partial: the buff misses Aimed Shot, so Arcane Bullet gets no bonus yet (DATA-LINK) |
| Arcane Blast | Partial: the stacks are never removed by other Arcane casts (DATA-PROC) |
| Arcane Aiming, Mental Quickness | Broken: left out |
| Arcane Orb | Partial (damage scaling rows missing) |
