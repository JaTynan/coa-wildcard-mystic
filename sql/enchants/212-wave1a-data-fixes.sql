-- Fix wave 1, group A, data part (3 Dec 2026): abilities and talents of the website's example builds, from the
-- ability ledger (docs/audits/ability-ledger.csv). Everything here works without a new build; the parts that need the
-- build's new scripts are in 213-wave1a-scripts.sql. Sources: our client spell data (Spell.dbc) and each spell's own
-- tooltip, the core's rule tables and scripts. Paraphrased; no tooltip text.
--
-- Swashbuckler: Matched Blows (talent 281597) uses its working twin 81219, whose script gives +5% parry while you hold
-- one one-handed weapon and nothing in the off hand. The old aura link in 007 (on two auras nothing applies) is gone.
-- Spellstorm (271709): Fire Evoked (271713) added 80% to Missile Barrage's chance through its class mask, and our Epic
-- script also rolled 80%: two sources. Our copy of 271713 empties the mask, so only the script acts, and drops the
-- proc flags, which let any magic spell use the buff up.
-- Seal of Fervor (272087): Judgement of Fervor (272096) burns for 10% of attack power plus 15% of spell power each
-- second.
-- Holy Ascension (273252): Surge of Light (33151) at 15% from Holy Fire's damage over time only. It had proc flags and
-- no row, so any direct magic damage set it off. Periodic ticks proc in the hit phase, so the row needs phase 2 (14 Dec 2026: with phase 0
-- it could never fire, and the CoA Medicinal Sting heal below had the same fault). (Ascended from instant Smites is in the build, file 213.)
-- Eldritch Weapon (270033): the weapon's aura (270032) had no proc row, so its explosion (270044, which also restores
-- mana) never went off. Now: melee abilities that hit, at most once every 5 sec.
-- Templar of Flame (272101): the core's rule names only the stock Judgements; rule 200 adds the CoA versions (1120271,
-- 1153407, 1153408), as file 170 does for other talents.
-- Shadow Infusion (285942): Death and Decay is cast on the ground, so the core's cast rule put the debuff on you. Rule
-- 201 puts it on each enemy Death and Decay's damage (52212, 1152212) hits. The core's own rule is left as it ships;
-- the copy it put on you is taken off by the build's hook (file 213), and until then it does nothing harmful.
-- Beam of Hatred (278000 ranks): a passive held while you know it (278002, wcme_spell_companion) takes 3 sec off every
-- rank's cooldown when you cast Soul Fire or Chaos Bolt (action table; the spells are picked by the proc row's class
-- flags). Ranks 2-6 lacked rank 1's grant of Hatred Unleashed (278296) after a full channel; our copies add it.
-- Hatred Unleashed loses its proc flags, so only Soul Fire or Chaos Bolt uses it up (any hit used it up before).
-- Medicinal Sting (276885 ranks): a passive held while you know it (276889) heals one ally within 30 yards of the
-- target each time the sting ticks (276921, made an instant heal: its own data was a periodic heal with no duration;
-- one target, the lowest-health ally once the build's script is in, file 213), and Chimera Shot on a stung target
-- sends the Medicinal Pulse (276881). The heal's base is 5 + 1.23 per level as the tooltip gives it (about 79 at
-- level 60); its level data held it near the bottom. James 2026-12-03: Medicinal Sting works on one target at a time,
-- like the CoA copy, so our copies of every rank carry the core's single-target flag (applying it to a new target
-- takes it off the old one). Spell power and attack power scaling from the
-- tooltip for the sting, the heal and the pulse. The CoA copy (1578163 ranks) gets the same through its own helpers:
-- passive 1578164 heals up to 5 allies within 15 yards of the target each tick (1578176, made an instant heal, base
-- 5 + 1.23 per level), with
-- 0.95% of healing power plus 1.877% of attack power; its sting ticks scale as the other's. (Its tooltip names no
-- Chimera Shot pulse; it is already single-target in the data.)
-- Prayer of Preservation (276250 ranks and its CoA copy 1576669 ranks): the last heal of the channel is 70% stronger,
-- with the Legendary's script (spell_wcme_prayer_of_preservation_hot, already in the build). Each heal tick scales with
-- 4.823% of healing power plus 1% of attack power, as the tooltip gives it (the data had 100% of spell power).
-- Serpent Form (275656): Poisonous Strikes (275705) on every auto attack while in the form (linked 275679 with an auto
-- attack proc row), with its spell power and attack power scaling.
-- (Its attack power from the tooltip, level plus 25% of Agility, is in the build, file 213.)
-- Shadow Waste Bolt (284492 ranks): 44.2% of spell power plus 28.7% of attack power; Waste (284505) ticks for 22.5%
-- and 14.6%, and 4.5 per level (our copy; the other two copies of Waste already have 4.5).
-- Stormhammer (273955 ranks): rank 1 60% of spell power plus 40% of attack power, ranks 2-6 50% and 32.5% (the
-- Mystic Enchant copy's rank 1, 977929, 50% and 32.5% per its own tooltip); high threat, 40% more (rulebook).
-- Dragon Roar (271895 ranks): 60% of spell power plus 60% of attack power; the copy 993053, 95% of each (its own
-- tooltip). (The stun gate is in the build, file 213.)
-- Deconstruct (283344 ranks): the core's script that grants Deconstruction was bound to rank 1 only; now every rank
-- and copy.
-- Devour Mind (285133 ranks): its disease ticks for 10% of spell power plus 6.5% of attack power (the data had 18.5% of
-- spell power). (The channel's extension is in the build, file 213.)
-- Vampire Lord's group heal (276955): 10% of spell power, as the tooltip gives it (the data had 20.1%).
--
-- Data only: no build. Safe to run again: 000-reset removes every owned row (spell_dbc, spell_proc, spell_bonus_data,
-- spell_threat, core_script), every WCME link and rule, every spell_wcme_ binding, the companion and action tables.
-- Not tested in game: unverified until a player report or an automated test.

-- Spell data copies, only where the core has no row of its own.
CREATE TEMPORARY TABLE `wcme_new_spell` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_spell` VALUES (271713), (278296), (278235), (278236), (278237), (278238), (278239), (276921), (284505), (1578176), (276885), (276909), (276910), (276911), (276912), (276913), (276914), (276915), (276916), (276917), (276918), (276919);
DELETE FROM `wcme_new_spell` WHERE `id` IN (SELECT `ID` FROM `spell_dbc`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_dbc', `id` FROM `wcme_new_spell`;
DROP TEMPORARY TABLE `wcme_new_spell`;
INSERT IGNORE INTO `spell_dbc` VALUES
(271713, 0, 1, 0, 16777232, 0, 0, 0, 524416, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 1, 0, 6, 0, 0, 1, 0, 1, 0.0, 0.0, 0.0, 79, 0, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24771, 24771, 0, 'Fire Evoked', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(278296, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 9, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 99, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 131200, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2356, 2356, 0, 'Hatred Unleashed', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(278235, 3823, 1, 0, 65536, 16388, 524288, 0, 0, 8704, 0, 0, 2097152, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 60000, 15, 0, 31788, 0, 101, 0, 46, 38, 38, 28, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 6, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 0, 0, 23, 23, 0, 5000, 500, 0.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 278296, 278165, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 231081, 0, 2356, 0, 0, 'Beam of Hatred', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 20, 133, 1500, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 182, 0),
(278236, 3823, 1, 0, 65536, 16388, 524288, 0, 0, 8704, 0, 0, 2097152, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 60000, 15, 0, 31788, 0, 101, 0, 56, 48, 48, 28, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 6, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 0, 0, 23, 23, 0, 5000, 500, 0.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 278296, 278166, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 231081, 0, 2356, 0, 0, 'Beam of Hatred', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 20, 133, 1500, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 182, 0),
(278237, 3823, 1, 0, 65536, 16388, 524288, 0, 0, 8704, 0, 0, 2097152, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 60000, 15, 0, 31788, 0, 101, 0, 66, 58, 58, 28, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 6, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 0, 0, 23, 23, 0, 5000, 500, 0.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 278296, 278167, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 231081, 0, 2356, 0, 0, 'Beam of Hatred', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 20, 133, 1500, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 182, 0),
(278238, 3823, 1, 0, 65536, 16388, 524288, 0, 0, 8704, 0, 0, 2097152, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 60000, 15, 0, 31788, 0, 101, 0, 76, 68, 68, 28, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 6, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 0, 0, 23, 23, 0, 5000, 500, 0.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 278296, 278168, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 231081, 0, 2356, 0, 0, 'Beam of Hatred', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 20, 133, 1500, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 182, 0),
(278239, 3823, 1, 0, 65536, 16388, 524288, 0, 0, 8704, 0, 0, 2097152, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 60000, 15, 0, 31788, 0, 101, 0, 0, 78, 78, 28, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 6, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 0, 0, 23, 23, 0, 5000, 500, 0.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 278296, 278169, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 231081, 0, 2356, 0, 0, 'Beam of Hatred', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 20, 133, 1500, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 182, 0),
(276921, 0, 0, 0, 327680, 0, 4, 67371136, 0, 512, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 0, 1, 1.23, 0.0, 0.0, 4, 0, -1, 0, 0, 0, 31, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 99524, 0, 64108, 64108, 50, 'Medicinal Sting Heal', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 16384, 0, 0, 1, 3, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1578176, 0, 0, 0, 327680, 0, 4, 67371136, 0, 512, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 0, 1, 1.23, 0.0, 0.0, 4, 0, -1, 0, 0, 0, 31, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 99524, 0, 64108, 64108, 50, 'Medicinal Sting Heal', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 16384, 0, 0, 5, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276885, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 2, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 10, 10, 10, 387, 0, 0, 0, 0, 0, 114, 45.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 4, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276909, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 17, 10, 10, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 11, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276910, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 25, 18, 18, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 22, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276911, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 33, 26, 26, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 39, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276912, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 41, 34, 34, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 58, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276913, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 49, 42, 42, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 79, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276914, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 57, 50, 50, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 101, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276915, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 59, 58, 58, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 118, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276916, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 66, 60, 60, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 133, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276917, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 72, 67, 67, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 158, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276918, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 78, 73, 73, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 239, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276919, 0, 4, 0, 1114130, 0, 1073872896, 0, 134217728, 32, 41943040, 0, 0, 0, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 954690, 0, 0, 0, 18, 0, 0, 10, 0, 0, 0, 101, 0, 83, 79, 79, 387, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 292, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 271, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 162311, -2004745983, 246273, 0, 0, 0, 25283, 0, 64164, 64164, 0, 'Medicinal Sting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 9, 16384, 0, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(284505, 0, 3, 0, 327680, 0, 1074266116, 67109376, 1048576, 0, 0, 33554432, 136314880, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 8, 0, 0, 0, 100, 0, 80, 1, 0, 32, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 4.5, 0.0, 0.0, 1, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20468, 0, 53012, 53012, 0, 'Waste', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 9, 133, 0, 0, 5, 0, 1073741824, 0, 0, 1, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 40, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- Proc rows.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 273252), ('spell_proc', 270032), ('spell_proc', 278002),
('spell_proc', 276889), ('spell_proc', 275679), ('spell_proc', 1578164);
DELETE FROM `spell_proc` WHERE `SpellId` IN (273252, 270032, 278002, 276889, 275679, 1578164);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(273252, 0, 6, 1048576, 0, 0, 262144, 1, 2, 0, 0, 0, 0, 15, 0, 0),
(270032, 0, 0, 0, 0, 0, 16, 1, 2, 0, 0, 0, 0, 100, 5000, 0),
(278002, 0, 5, 0, 131200, 0, 65536, 0, 1, 0, 0, 0, 0, 100, 0, 0),
(276889, 0, 0, 0, 0, 0, 262400, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(275679, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1578164, 0, 0, 0, 0, 0, 262144, 1, 2, 0, 0, 0, 0, 100, 0, 0);

-- Links: Swashbuckler: Matched Blows to its scripted twin; Serpent Form's auto attack passive.
DELETE FROM `spell_linked_spell` WHERE `type` = 2 AND ((`spell_trigger` = 281597 AND `spell_effect` = 81219) OR
    (`spell_trigger` = 275656 AND `spell_effect` = 275679));
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(281597, 81219, 2, 'WCME: Swashbuckler: Matched Blows uses scripted twin 81219 (parry while Swashbuckling)'),
(275656, 275679, 2, 'WCME: Serpent Form: Poisonous Strikes on auto attacks while in the form');

-- Core rule versions (pattern of file 170).
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND ((`enchant_spell` = 272101 AND `rule` = 200) OR
    (`enchant_spell` = 285942 AND `rule` = 201));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`, `comment`) VALUES
(272101, 0, 200, 'cast', 0, '1120271 1153407 1153408', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Templar of Flame: the CoA Judgements (core rule 0/0 lists only the stock ones)'),
(285942, 0, 201, 'damage', 0, '52212 1152212', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Shadow Infusion: the debuff on each enemy Death and Decay damages');

-- Passives held while the ability is known.
DELETE FROM `wcme_spell_companion` WHERE `passive_spell` IN (278002, 276889, 1578164);
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(278000, 278002, 0, 'Beam of Hatred: Soul Fire and Chaos Bolt cut its cooldown'),
(278235, 278002, 0, 'Beam of Hatred: Soul Fire and Chaos Bolt cut its cooldown'),
(278236, 278002, 0, 'Beam of Hatred: Soul Fire and Chaos Bolt cut its cooldown'),
(278237, 278002, 0, 'Beam of Hatred: Soul Fire and Chaos Bolt cut its cooldown'),
(278238, 278002, 0, 'Beam of Hatred: Soul Fire and Chaos Bolt cut its cooldown'),
(278239, 278002, 0, 'Beam of Hatred: Soul Fire and Chaos Bolt cut its cooldown'),
(276885, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276909, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276910, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276911, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276912, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276913, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276914, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276915, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276916, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276917, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276918, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(276919, 276889, 0, 'Medicinal Sting: its ticks heal an ally near the target'),
(1578163, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578165, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578166, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578167, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578168, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578169, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578170, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578171, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578172, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578173, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578174, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target'),
(1578175, 1578164, 0, 'Medicinal Sting (CoA copy): its ticks heal 5 allies near the target');

-- Action rows for those passives (spell_wcme_enchant_action).
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (278002, 276889, 1578164);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(278002, 0, '', 0, '', '', 100, 0, 'reduce_cooldown', '278000 278235 278236 278237 278238 278239', 3000, 'Beam of Hatred: Soul Fire or Chaos Bolt (proc row class flags) takes 3 sec off every rank'),
(276889, 0, '276885 276909 276910 276911 276912 276913 276914 276915 276916 276917 276918 276919', 0, '', '', 100, 0, 'cast_target', '276921', 0, 'Medicinal Sting: each tick heals the lowest-health ally near the target'),
(276889, 1, '53209 1153209 1253209', 0, '276885 276909 276910 276911 276912 276913 276914 276915 276916 276917 276918 276919', '', 100, 0, 'cast_target', '276881', 0, 'Medicinal Sting: Chimera Shot on a stung target sends the Medicinal Pulse'),
(1578164, 0, '1578163 1578165 1578166 1578167 1578168 1578169 1578170 1578171 1578172 1578173 1578174 1578175', 0, '', '', 100, 0, 'cast_target', '1578176', 0, 'Medicinal Sting (CoA copy): each tick heals 5 allies near the target');

-- Bindings to scripts already in the build (spell_wcme_ ones are cleared by 000-reset; the core's Deconstruct script
-- is listed in wcme_owned as core_script, which 000-reset clears too).
DELETE FROM `spell_script_names` WHERE `spell_id` IN (278002, 276889, 1578164, 276250, 276251, 276252, 276253, 276254, 276255, 276256, 1576669, 1576670, 1576671, 1576672, 1576673, 1576674, 1576675)
    AND `ScriptName` LIKE 'spell\_wcme\_%';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(278002, 'spell_wcme_enchant_action'),
(276889, 'spell_wcme_enchant_action'),
(1578164, 'spell_wcme_enchant_action'),
(276250, 'spell_wcme_prayer_of_preservation_hot'),
(276251, 'spell_wcme_prayer_of_preservation_hot'),
(276252, 'spell_wcme_prayer_of_preservation_hot'),
(276253, 'spell_wcme_prayer_of_preservation_hot'),
(276254, 'spell_wcme_prayer_of_preservation_hot'),
(276255, 'spell_wcme_prayer_of_preservation_hot'),
(276256, 'spell_wcme_prayer_of_preservation_hot'),
(1576669, 'spell_wcme_prayer_of_preservation_hot'),
(1576670, 'spell_wcme_prayer_of_preservation_hot'),
(1576671, 'spell_wcme_prayer_of_preservation_hot'),
(1576672, 'spell_wcme_prayer_of_preservation_hot'),
(1576673, 'spell_wcme_prayer_of_preservation_hot'),
(1576674, 'spell_wcme_prayer_of_preservation_hot'),
(1576675, 'spell_wcme_prayer_of_preservation_hot');
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 283864),
('core_script', 283865),
('core_script', 283866),
('core_script', 283867),
('core_script', 283868),
('core_script', 283869),
('core_script', 283870),
('core_script', 283871),
('core_script', 954443),
('core_script', 954444),
('core_script', 954445),
('core_script', 954446),
('core_script', 954447),
('core_script', 954448),
('core_script', 954449),
('core_script', 954450),
('core_script', 1584297);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (283864, 283865, 283866, 283867, 283868, 283869, 283870, 283871, 954443, 954444, 954445, 954446, 954447, 954448, 954449, 954450, 1584297)
    AND `ScriptName` = 'spell_wildcard_deconstruct';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283864, 'spell_wildcard_deconstruct'),
(283865, 'spell_wildcard_deconstruct'),
(283866, 'spell_wildcard_deconstruct'),
(283867, 'spell_wildcard_deconstruct'),
(283868, 'spell_wildcard_deconstruct'),
(283869, 'spell_wildcard_deconstruct'),
(283870, 'spell_wildcard_deconstruct'),
(283871, 'spell_wildcard_deconstruct'),
(954443, 'spell_wildcard_deconstruct'),
(954444, 'spell_wildcard_deconstruct'),
(954445, 'spell_wildcard_deconstruct'),
(954446, 'spell_wildcard_deconstruct'),
(954447, 'spell_wildcard_deconstruct'),
(954448, 'spell_wildcard_deconstruct'),
(954449, 'spell_wildcard_deconstruct'),
(954450, 'spell_wildcard_deconstruct'),
(1584297, 'spell_wildcard_deconstruct');

-- Spell power and attack power scaling from the tooltips, only where the core has no row of its own.
CREATE TEMPORARY TABLE `wcme_new_bonus` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `direct_bonus` FLOAT NOT NULL,
    `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255));
INSERT INTO `wcme_new_bonus` VALUES
(271895, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(271912, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(271913, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(271914, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(271915, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(271916, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(954250, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(954716, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(954717, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(954718, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(954719, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(954720, 0.6, 0, 0.6, 0, 'WCME: Dragon Roar'),
(993053, 0.95, 0, 0.95, 0, 'WCME: Dragon Roar (copy 993053, its own tooltip)'),
(272096, 0, 0.15, 0, 0.1, 'WCME: Judgement of Fervor'),
(287860, 0, 0.1, 0, 0.065, 'WCME: Devour Mind disease'),
(287861, 0, 0.1, 0, 0.065, 'WCME: Devour Mind disease'),
(287862, 0, 0.1, 0, 0.065, 'WCME: Devour Mind disease'),
(287863, 0, 0.1, 0, 0.065, 'WCME: Devour Mind disease'),
(287864, 0, 0.1, 0, 0.065, 'WCME: Devour Mind disease'),
(287865, 0, 0.1, 0, 0.065, 'WCME: Devour Mind disease'),
(287866, 0, 0.1, 0, 0.065, 'WCME: Devour Mind disease'),
(287867, 0, 0.1, 0, 0.065, 'WCME: Devour Mind disease'),
(287868, 0, 0.1, 0, 0.065, 'WCME: Devour Mind disease'),
(276885, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276909, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276910, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276911, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276912, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276913, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276914, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276915, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276916, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276917, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276918, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276919, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting'),
(276921, 0.051, 0, 0.102, 0, 'WCME: Medicinal Sting heal'),
(276881, 0.15, 0, 0.3, 0, 'WCME: Medicinal Pulse'),
(1578163, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578165, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578166, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578167, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578168, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578169, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578170, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578171, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578172, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578173, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578174, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578175, 0, 0.066, 0, 0.066, 'WCME: Medicinal Sting (CoA copy)'),
(1578176, 0.0095, 0, 0.01877, 0, 'WCME: Medicinal Sting heal (CoA copy)'),
(276261, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(276262, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(276263, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(276264, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(276265, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(276266, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(276267, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(1576676, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(1576677, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(1576678, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(1576679, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(1576680, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(1576681, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(1576682, 0.04823, 0, 0.01, 0, 'WCME: Prayer of Preservation heal'),
(275705, 0.039375, 0, 0.039375, 0, 'WCME: Poisonous Strikes (Serpent Form)'),
(284492, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284493, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284494, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284495, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284496, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284497, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284498, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284499, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284500, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284501, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284502, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284503, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284504, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982331, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982332, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982333, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982334, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982335, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982336, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982337, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982338, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982339, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982340, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982341, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982342, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(982343, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587489, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587490, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587491, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587492, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587493, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587494, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587495, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587496, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587497, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587498, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587499, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587500, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(1587501, 0.442, 0, 0.287, 0, 'WCME: Shadow Waste Bolt'),
(284505, 0, 0.225, 0, 0.146, 'WCME: Waste'),
(982344, 0, 0.225, 0, 0.146, 'WCME: Waste'),
(1587502, 0, 0.225, 0, 0.146, 'WCME: Waste'),
(273955, 0.6, 0, 0.4, 0, 'WCME: Stormhammer rank 1'),
(977929, 0.5, 0, 0.325, 0, 'WCME: Stormhammer rank 1 (Mystic Enchant copy, its own tooltip)'),
(273963, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(273964, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(273965, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(273966, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(273967, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(978019, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(978020, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(978021, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(978022, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(978023, 0.5, 0, 0.325, 0, 'WCME: Stormhammer ranks 2-6'),
(276955, 0.1, 0, 0, 0, 'WCME: Vampire Lord Mind Sear heal');
DELETE FROM `wcme_new_bonus` WHERE `entry` IN (SELECT `entry` FROM `spell_bonus_data`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_bonus_data', `entry` FROM `wcme_new_bonus`;
INSERT IGNORE INTO `spell_bonus_data` SELECT * FROM `wcme_new_bonus`;
DROP TEMPORARY TABLE `wcme_new_bonus`;

-- Stormhammer's high threat (no number in the tooltip: the rulebook's 40%), only where the core has no row of its own.
CREATE TEMPORARY TABLE `wcme_new_threat` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `flatMod` INT, `pctMod` FLOAT NOT NULL,
    `apPctMod` FLOAT NOT NULL);
INSERT INTO `wcme_new_threat` VALUES
(273955, 0, 1.4, 0),
(977929, 0, 1.4, 0),
(273963, 0, 1.4, 0),
(273964, 0, 1.4, 0),
(273965, 0, 1.4, 0),
(273966, 0, 1.4, 0),
(273967, 0, 1.4, 0),
(978019, 0, 1.4, 0),
(978020, 0, 1.4, 0),
(978021, 0, 1.4, 0),
(978022, 0, 1.4, 0),
(978023, 0, 1.4, 0);
DELETE FROM `wcme_new_threat` WHERE `entry` IN (SELECT `entry` FROM `spell_threat`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_threat', `entry` FROM `wcme_new_threat`;
INSERT IGNORE INTO `spell_threat` SELECT * FROM `wcme_new_threat`;
DROP TEMPORARY TABLE `wcme_new_threat`;
