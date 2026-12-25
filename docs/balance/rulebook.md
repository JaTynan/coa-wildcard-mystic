# Balance rulebook

Rulings James has made on balance, each dated, so the same question is not asked twice. The `balance-reviewer`
agent reads this before every review and applies it. This is the only home for these rulings: the handoff issue
and other documents link here and do not repeat them. Rows marked "by 6 Dec 2026" were moved from the handoff
issue, which did not record their dates. Decisions that are not about balance: `docs/agents/decisions.md`.

| Date | Ruling | Applies to |
|---|---|---|
| 28 Nov 2026 | Example builds are a guide: a core set that is required, with room left for players to explore. | The example builds on the website |
| 29 Nov 2026 | Aim of the ability and talent review: bring the popular builds into line with each other in power. | All abilities and talents |
| 29 Nov 2026 | Band: within 35% of the comparison is in line; beyond 35% is an outlier. For a whole build, replaced on 25 Dec 2026 by the 30% on average rule below. | Every review |
| 29 Nov 2026 | Balance is judged separately for solo play, group PvE and PvP, against both our example builds and the Wrath builds. | Every review |
| by 6 Dec 2026, confirmed 22 Dec 2026 | All-damage talents stack with each other; no highest-only group for them, whatever the random-mode sentence in their text says. | Talents |
| by 6 Dec 2026 | The tooltip wins. Losing a free bonus the tooltip does not promise is fine. | Every fix |
| by 6 Dec 2026 | Beacon copies 25%. Medicinal Sting is single-target. Savage Blade throws the melee weapon. Power Word: Shield keeps 0.8068. | Those abilities |
| by 6 Dec 2026 | Hero path bonus is 5% (placeholder). | Hero paths |
| by 6 Dec 2026 | Virulent Harvest stays at 0.5% a stack; Feeding Frenzy keeps both halves. | Death knight disease builds |
| 6 Dec 2026 | When James keeps a behaviour a tooltip leaves out, the tooltip is corrected (client patch `spell_texts.py`, our own words). Mystic Enchant copies follow their tooltip's numbers over their own data. | Every fix |
| 7 Dec 2026 | Hero is the only class, so there are no class restrictions: a talent or enchant may use any class's spells, and energy, rage and mana gains apply to every Hero. | Every fix |
| 7 Dec 2026 | Follow the tooltip even against stock behaviour; a cap or change the tooltip does not have waits for the balance pass, unless egregious. Where a tooltip promises extra threat with no number, use 40%. | Every fix |
| 9 Dec 2026 | Molten Mind's threat clause is 25% less threat (75% of normal). Heavy Arms may also hit the abilities that share Slam's flag. | Those abilities (#478) |
| 9 Dec 2026 | Starburst keeps its tooltip's ramp of +100% damage per tick (about 1.8 times Blizzard per second at full length); the stored extension is used up by each channel. | Starburst (#481) |
| 10 Dec 2026 | A stock talent and its CoA twin may both count when a player holds both (for example Tundra Stalker 30%, Rage of Rivendare 20%); no fix stops one doubling the other. | Stock and CoA twin pairs (#486) |
| 9 Dec 2026 | Seal of Light stays the Wrath version (heal 15% of attack power plus 15% of spell power, no 2 sec lockout); its tooltip is corrected to match. | Seal of Light (#476) |
| 9 Dec 2026 | Lifeblood heals on hits taken with a 1 sec cooldown. Freezing Blood counts rogue-family abilities only. Hammer of Storms is only its damage-grants-a-buff part (Lightning Bolt, Chain Lightning, Stormstrike); ignore the helper's other text. Arcane Blast's stack buff stays as it is. | Those abilities (#475) |
| 10 Dec 2026 | Flare Strike takes 0.7 of spell power and 0.7 of ranged attack power (Volley level), not its tooltip's 1.4; the tooltip is corrected. Agonizing Coil keeps +25% damage against players for now. | Flare Strike (#492), Agonizing Coil (#488) |
| 5 Dec 2026 | For weak builds, uplift existing abilities, talents and enchants or add a few targeted enablers, not generic damage boosts. | Every balance proposal |
| 6 Dec 2026 | Undead Grave Defiance: its cooldown is a 1 min debuff that can't be cancelled. Cannibalize gives 10 Grave Feast stacks per corpse, up to 100; the ghoul's revive brings you back with health equal to the stacks in percent; rising needs 10. Joining an arena still clears Grave Feast. | Undead racial |
| 10 Dec 2026 | Counterattack takes 0.3 of attack power and 0.3 of spell power (Revenge level), not its tooltip's 0.6; the tooltip is corrected. | Counterattack (#502) |
| 10 Dec 2026 | Fable (James delegated this review round's calls): crit-damage talents whose tooltip says they do not stack with similar effects count highest only, through the core's no-stack group 2106089 (Shadow Power, Ice Shards, Holy Focus, Elemental Fury, Vengeance, Ruin, Runic Focus, Spell Power, Burnout and their first ranks). Each is raised to its own tooltip's numbers (20/23/27/30 for the 180-195% family) in a later batch; CoA twins and enchant copies with the same sentence join the group. | Crit-damage talents (#504) |
| 10 Dec 2026 | Fable (batch 25): Frozen Power roots from any Frost damage spell, any class, keeping the 10 s cooldown (tooltip wording). Medivh's Reach gets no no-stack group (the tooltip names no partner). The merged normal and Greater Blessing rank chain stays; Greater Blessing of Wisdom targets the class, Might waits for its own issue. Subversion's Unholy Presence rework is accepted with haste unchanged; Fortified Frost Presence's few percent extra threat is a known side effect. The crit-damage raise's rank 1 front-loading and Frost Strike crits near 246% are accepted. All side effects go to the balance pass. | Batch 25 |
| 10 Dec 2026 | Fable (batch 26): Caltrops keeps all 13 caltrops its data summons (as the Witch Hunter twin); Bear Attack's bears are allied guardians and they and the Gravebound Champion follow the caster's level for damage (Falcon's Call falcons do not, as the Ranger twin); Air Ascendance uses the Greater Air Elemental model and its Stormstrike damage waits for a number; Incessant Screams always repeats rank 4. Balance pass: Caltrops overlap damage, the rank 4 scream at low ranks, the missing Stormstrike number. | Batch 26 |
| 10 Dec 2026 | Bear Attack procs at most once every 30 seconds (its 3% chance rolled on every hit, area hits and bots included). | Bear Attack |
| 11 Dec 2026 | Sudden Doom procs at 7/14/20% per rank (was 3/6/9%); white swings still do not count. Unholy Blight deals 120% of the Grave Coil's damage over 10 sec (was 50%), so it out-damages the Coil and is worth picking; the tooltips carry the new numbers. The stock glyph (+40%) and the Glyph of Unholy Blight enchant (+75%) both apply and stack, up to about 2.9 times the Coil: they are meant to work together. | Sudden Doom, Unholy Blight (melee disease death knight) |
| 14 Dec 2026 | Dragon Roar ignores armor on every rank, as its tooltip says. Carnage Incarnate splits its damage among the enemies hit. Shadow Crash follows its talent's tooltip (0.2 SP, 0.13 AP), not the hidden damage spell's 3.5 / 2.275. Recasting Time-bind on the bonded ally restarts the bond and its count (intended). | Dragon Roar, Carnage Incarnate (#574); Shadow Crash, Time-bind (#575) |
| 14 Dec 2026 | The Legendary Booming Thunder's Earth Shock buff (965306) stacks to 5, like the talent's (272586). | Booming Thunder (#576, #577) |
| 14 Dec 2026 | The Legendary Arcane Gunslinger's Agility clause: its Missile Barrage missiles add 25% of each hit as Physical damage (the tooltip gives no number). | Arcane Gunslinger (#576, #577) |
| 15 Dec 2026 | Devour Mind keeps 1x base, 0.1 SP and 0.065 AP per tick, though its tooltip formula reads 3x; the balance pass sets it. | Devour Mind (#578) |
| 16 Dec 2026 | One With The Light's Holy strike (275359) takes 25% of spell power per hit (the tooltip promises Holy power scaling with no number; James asked for a sensible call, balance-reviewer range 0.25-0.30). | One With The Light (#580) |
| 22 Dec 2026 | Rapture returns its tooltip's 1.5, 2 and 2.5% of maximum mana per broken shield, not 14.5, 20 and 25.5%. | Rapture (file 411) |
| 23 Dec 2026 | The Wild Imps of Hand of Gul'dan take a normal pet's share: each Firebolt adds 10.7% of your spell power (71.4% of a pet's 15%), not 71.4%. | Hand of Gul'dan, ability and Mystic Enchant (file 432) |
| 22 Dec 2026 | Tranquility keeps 0.538 of bonus healing per pulse (its tooltip read 0.2); the tooltip is corrected in `spell_texts.py`. | Tranquility (batch 92) |
| 21 Dec 2026 | Flash Heal keeps 0.8057 of bonus healing (its tooltip read about 0.159); the tooltip is corrected in `spell_texts.py`. | Flash Heal (#681) |
| 25 Dec 2026 | Band: a build should be within 30% of its role on average across its fights. Being much stronger in one situation is fine. Area damage may grow with the number of enemies, about 100% for each: 3 enemies 300%, 100 enemies 10,000%. | A build's power, every review |
| 25 Dec 2026 | Specialists: a healer or damage build that specialises in one kind of fight (one target, or two or three) may be an outlier there, as long as its median across its other fights is inside the band. | A build's power, every review |
| 25 Dec 2026 | Mending Tide heals for 60% less than its original numbers, which put Restoration Shaman at about 140% of the healer average in the combat sim (about 130% with the cut). | Mending Tide, talent and the enchant that teaches it (patch F5) |
