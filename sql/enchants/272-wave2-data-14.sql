-- Fix wave 2, data batch 14 (9 Dec 2026): data fixes for 25 talents and abilities the audit found broken or half working (the next
-- DATA-MODIFIER entries). Data only: every table here is read at server start (no build). New and rebuilt spell rows are in file 273.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's code and migrations; the triage notes
-- were only a start. Entry 36530 is skipped (already fixed by file 267). Parts that need C++ are named below and left for the code PR.
--  1. Renewed Hope (41018, 57470/57472): file 273 sets the script number the core reads, so the crit bonus on a Weakened Soul target works.
--  2. Tundra Stalker (41078): file 273 sets the script number the core reads for the Frost Fever bonus (ranks 1-5; the CoA copies had it).
--  3. Rage of Rivendare (41098): file 273 sets the script number the core reads for the Blood Plague bonus (ranks 1-5; CoA copies had it).
--  4. Mark of Blood (41971): file 273 drops the Frost Presence requirement (rulebook 7 Dec: the tooltip wins). The CoA copy had none.
--  5. Divine Missiles (42121): the tick spells (13 ranks) take the spellbook tooltip's 0.12 SP and 0.078 AP; file 273 uncrosses ranks 4 and 5.
--  6. Neltharion's Legacy (11539): ranks 1-5 take the tooltip's four coefficients; the Reborn copy (990280-990286) takes its own text's.
--  7. Conductive Affliction (16595): Vampiric Touch now gets the bonus through a second helper (1190040, file 273) applied with the first
--     (link); both helpers use up a charge on each tick of their own spell. NOT done: one shared pool of 10 charges (each helper has 10).
--  8. Holy Supernova (36394): file 273 makes the heal helpers cleanse poison, not curse. The other Holy Supernova (81191-81199) is untouched.
--  9. Prophetic Focus (36424): file 273 sets the Inner Focus base cooldown to 3 minutes and cuts both CoA Inner Focus copies too (1114751, 1464751).
-- 10. Rooted in Storm (36456): file 273 removes the two undescribed modifier effects (+500 on every shaman spell, +3% healing).
-- 11. Maledictive Assault (36470): file 273 lets the 13 CoA Shadow Bolt ranks be cast in Bear Form like the stock spell.
-- 12. Doomhammer's Fury (36484): the damage clauses are real modifiers (file 273, 13%, Pyroblast and Lava Burst) and each buff is spent
--     by its own spells only (proc rows), so a stack of Maelstrom Weapon is no longer made by every harmful spell. NOT done: the mana
--     amount of Molten Mana (code).
-- 13. Sunburst (36491): all 8 ranks take 0.588 SP and 0.3822 AP. The Reborn copy 1569053 has its own text and is not touched.
-- 14. Tidecaller's Blessing (36506, Reborn copy 1569326): the grant fires on direct Nature heals (Reborn: Healing Wave only, as its text says) and needs Path of Healing; the
--     buff is spent by Wild Growth and passes its value to the Wild Growth bonus (proc rows). NOT done: a stack count (the data gives none).
-- 15. Explosive Retribution (36530): skipped. The Firestarter buff it grants already holds its 30% damage bonus (file 267).
-- 16. Engaging Shots (36536): file 273 makes the talent cast the 1 s cut; a rule adds the 48 CoA shot ids the core rule missed. NOT done:
--     the 0.5 s cut against players (code PR), and CoA Disengage 1100781 (the client helper names stock Disengage only).
-- 17. Blooming Power (36543): the buff 272217 has one charge, spent by the Regrowth it strengthens (proc row).
-- 18. Flame On! (36560): Pyroblast joins the trigger mask (file 273); the Fire Blast / Meteor buff 272397 has one charge (proc row).
-- 19. Natural Energy (36570): a proc row limits it to Mutilate critical hits; file 273 adds the instant energy to the helper.
-- 20. Molten Earth (36575): the ground damage takes the tooltip's 0.0935 of spell power and attack power each second.
-- 21. Deathbringer (36607): the hit takes 0.1 SP and 0.1 AP, and the per-level part (file 273: 1.5, no cap at 60). NOT done: the
--     single-target filter (code).
-- 22. Righteous Zealot (36609): file 273 lifts the level 60 cap on the smite.
-- 23. Overflowing Grace (36629): the extra jump is a helper held while Overflowing is up (file 273, aura link); a rule adds the 7 CoA
--     Chain Heal ranks to the Nature's Grace grant.
-- 24. Blood and Guts (36661): the explosion deals 30% more to monsters (bonus rule) and no longer casts the unrequested buff (file 273).
-- 25. Cold Dark Thoughts (36684): file 273 turns the dropped modifier operation into the damage operation.
-- Safe to run again: 000-reset removes every owned spell_proc row, spell_bonus_data row and aura link, every WCME: link, rule, bonus
-- and condition. No core row is replaced. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 998821),
('spell_proc', 1190040),
('spell_proc', 271580),
('spell_proc', 271586),
('spell_proc', 272217),
('spell_proc', 272397),
('spell_proc', 272551),
('spell_proc', 271819),
('spell_proc', 271815),
('spell_proc', 1569326),
('spell_proc', 1569305),
('aura_link', 273424),
('spell_bonus_data', 275448),
('spell_bonus_data', 275449),
('spell_bonus_data', 275450),
('spell_bonus_data', 275451),
('spell_bonus_data', 275452),
('spell_bonus_data', 275453),
('spell_bonus_data', 275454),
('spell_bonus_data', 275455),
('spell_bonus_data', 275456),
('spell_bonus_data', 275457),
('spell_bonus_data', 275458),
('spell_bonus_data', 275459),
('spell_bonus_data', 275460),
('spell_bonus_data', 278005),
('spell_bonus_data', 278006),
('spell_bonus_data', 278007),
('spell_bonus_data', 278008),
('spell_bonus_data', 278009),
('spell_bonus_data', 990280),
('spell_bonus_data', 990281),
('spell_bonus_data', 990282),
('spell_bonus_data', 990283),
('spell_bonus_data', 990284),
('spell_bonus_data', 990285),
('spell_bonus_data', 990286),
('spell_bonus_data', 271676),
('spell_bonus_data', 271683),
('spell_bonus_data', 271684),
('spell_bonus_data', 271685),
('spell_bonus_data', 271686),
('spell_bonus_data', 271687),
('spell_bonus_data', 271688),
('spell_bonus_data', 271689),
('spell_bonus_data', 272624),
('spell_bonus_data', 273089);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (998821);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(998821, 1190040, 1, 'WCME: Conductive Affliction: the Unstable Affliction helper also applies its Vampiric Touch helper');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` IN (273424);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(273424, '273420', 1190041, 'WCME: Overflowing Grace: Chain Heal jumps to one more ally while Overflowing is up');

DELETE FROM `spell_proc` WHERE `SpellId` IN (998821, 1190040, 271580, 271586, 272217, 272397, 272551, 271819, 271815, 1569326, 1569305);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(998821, 0, 5, 0x0, 0x100, 0x0, 0xA0000, 0x1, 0x0, 0x0, 0x0, 0, 0, 100, 0, 10),
(1190040, 0, 6, 0x0, 0x400, 0x0, 0xA0000, 0x1, 0x0, 0x0, 0x0, 0, 0, 100, 0, 10),
(271580, 0, 3, 0x400000, 0x0, 0x0, 0x11000, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(271586, 0, 11, 0x0, 0x1000, 0x0, 0x11000, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(272217, 0, 7, 0x40, 0x0, 0x0, 0x4000, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(272397, 0, 3, 0x2, 0x0, 0x40000, 0x10000, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(272551, 0, 8, 0x0, 0x6, 0x0, 0x10, 0x1, 0x2, 0x2, 0x2, 0, 0, 100, 0, 0),
(271819, 8, 0, 0x0, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(271815, 0, 7, 0x0, 0x4000000, 0x0, 0x4400, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 1),
(1569326, 0, 11, 0x40, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(1569305, 0, 7, 0x0, 0x4000000, 0x0, 0x4400, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 1);

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (272141, 273424);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`, `comment`) VALUES
(272141, 0, 200, 'cast', 0, '1102643 1103044 1103674 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1114288 1114289 1114290 1119434 1120900 1120901 1120902 1120903 1120904 1125294 1127019 1127021 1127065 1134490 1149044 1149045 1149047 1149048 1149049 1149050 1153209 1153301 1153351 1156641 1160051 1160052 1160053 1161005 1161006 1163668 1163669 1163670 1163671 1163672 1156644 1156645 1156646 1156647', 100, 1000, '', '', '', '', '', 0, 0, 'WCME: Engaging Shots: the CoA copies of its trigger shots (core rule 0/0 lists only the stock ids)'),
(273424, 0, 200, 'cast', 0, '1101064 1110622 1110623 1125422 1125423 1155458 1155459', 100, 0, '273420', '', '', '', '', 0, 0, 'WCME: Overflowing Grace: the CoA copies of Chain Heal (core rule 0/0 lists only the stock ids)');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` IN (273885) AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(273885, 0, 0, 'damage', '273886', 0, 0, '', '', '', 0, 'target_monster', 30, 1, 'WCME: Blood and Guts: the explosion deals 30% more damage to monsters');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` IN (271815, 1569305) AND `Comment` LIKE 'WCME:%';
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
  `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
  `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 271815, 0, 0, 25, 0, 84867, 0, 0, 0, 0, 0, '', 'WCME: Tidecaller''s Blessing needs Path of Healing'),
(17, 0, 1569305, 0, 0, 25, 0, 84867, 0, 0, 0, 0, 0, '', 'WCME: Tidecaller''s Blessing (Reborn copy) needs Path of Healing');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (275448, 275449, 275450, 275451, 275452, 275453, 275454, 275455, 275456, 275457, 275458, 275459, 275460, 278005, 278006, 278007, 278008, 278009, 990280, 990281, 990282, 990283, 990284, 990285, 990286, 271676, 271683, 271684, 271685, 271686, 271687, 271688, 271689, 272624, 273089);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(275448, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275449, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275450, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275451, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275452, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275453, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275454, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275455, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275456, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275457, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275458, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275459, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(275460, 0.18, 0, 0.117, 0, 'WCME: Divine Missiles tick (50% more, 27 Dec 2026: 0.18 SP, 0.117 AP)'),
(278005, 0.107, 0.0667, 0.06955, 0.043355, 'WCME: Neltharion''s Legacy (tooltip: 0.107 SP and 0.06955 AP direct, 0.0667 SP and 0.043355 AP over time)'),
(278006, 0.107, 0.0667, 0.06955, 0.043355, 'WCME: Neltharion''s Legacy (tooltip: 0.107 SP and 0.06955 AP direct, 0.0667 SP and 0.043355 AP over time)'),
(278007, 0.107, 0.0667, 0.06955, 0.043355, 'WCME: Neltharion''s Legacy (tooltip: 0.107 SP and 0.06955 AP direct, 0.0667 SP and 0.043355 AP over time)'),
(278008, 0.107, 0.0667, 0.06955, 0.043355, 'WCME: Neltharion''s Legacy (tooltip: 0.107 SP and 0.06955 AP direct, 0.0667 SP and 0.043355 AP over time)'),
(278009, 0.107, 0.0667, 0.06955, 0.043355, 'WCME: Neltharion''s Legacy (tooltip: 0.107 SP and 0.06955 AP direct, 0.0667 SP and 0.043355 AP over time)'),
(990280, 0.34, 0.0825, 0.2215, 0.053625, 'WCME: Neltharion''s Legacy, Reborn copy (tooltip: 0.34 SP and 0.2215 AP direct, 0.0825 SP and 0.053625 AP over time)'),
(990281, 0.34, 0.0825, 0.2215, 0.053625, 'WCME: Neltharion''s Legacy, Reborn copy (tooltip: 0.34 SP and 0.2215 AP direct, 0.0825 SP and 0.053625 AP over time)'),
(990282, 0.34, 0.0825, 0.2215, 0.053625, 'WCME: Neltharion''s Legacy, Reborn copy (tooltip: 0.34 SP and 0.2215 AP direct, 0.0825 SP and 0.053625 AP over time)'),
(990283, 0.34, 0.0825, 0.2215, 0.053625, 'WCME: Neltharion''s Legacy, Reborn copy (tooltip: 0.34 SP and 0.2215 AP direct, 0.0825 SP and 0.053625 AP over time)'),
(990284, 0.34, 0.0825, 0.2215, 0.053625, 'WCME: Neltharion''s Legacy, Reborn copy (tooltip: 0.34 SP and 0.2215 AP direct, 0.0825 SP and 0.053625 AP over time)'),
(990285, 0.34, 0.0825, 0.2215, 0.053625, 'WCME: Neltharion''s Legacy, Reborn copy (tooltip: 0.34 SP and 0.2215 AP direct, 0.0825 SP and 0.053625 AP over time)'),
(990286, 0.34, 0.0825, 0.2215, 0.053625, 'WCME: Neltharion''s Legacy, Reborn copy (tooltip: 0.34 SP and 0.2215 AP direct, 0.0825 SP and 0.053625 AP over time)'),
(271676, 0.588, 0, 0.3822, 0, 'WCME: Sunburst (tooltip: 0.588 SP, 0.3822 AP)'),
(271683, 0.588, 0, 0.3822, 0, 'WCME: Sunburst (tooltip: 0.588 SP, 0.3822 AP)'),
(271684, 0.588, 0, 0.3822, 0, 'WCME: Sunburst (tooltip: 0.588 SP, 0.3822 AP)'),
(271685, 0.588, 0, 0.3822, 0, 'WCME: Sunburst (tooltip: 0.588 SP, 0.3822 AP)'),
(271686, 0.588, 0, 0.3822, 0, 'WCME: Sunburst (tooltip: 0.588 SP, 0.3822 AP)'),
(271687, 0.588, 0, 0.3822, 0, 'WCME: Sunburst (tooltip: 0.588 SP, 0.3822 AP)'),
(271688, 0.588, 0, 0.3822, 0, 'WCME: Sunburst (tooltip: 0.588 SP, 0.3822 AP)'),
(271689, 0.588, 0, 0.3822, 0, 'WCME: Sunburst (tooltip: 0.588 SP, 0.3822 AP)'),
(272624, 0, 0.0935, 0, 0.0935, 'WCME: Molten Earth ground damage (tooltip: 0.0935 of spell power plus attack power each second)'),
(273089, 0.1, 0, 0.1, 0, 'WCME: Deathbringer hit (Take Life 273089; Deathbringer''s tooltip: 0.1 SP, 0.1 AP)');
