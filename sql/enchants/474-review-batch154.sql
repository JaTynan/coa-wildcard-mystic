-- Ability review batch 154 (25 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 154, group A (25 Dec 2026): Elemental Focus to Improved Lightning Bolt (Shaman). Paraphrased;
-- no tooltip text.
-- 1. Elemental Focus (40473): the stock talent is right. The Mystic Enchant 1316164 and Rank 2 (816164) had no proc
--    row, so any hit gave Clearcasting; they need a critical strike of a Fire, Frost or Nature spell now, like the
--    talent. The CoA Clearcasting (1116246) lost a charge for each target hit; now one for each finished spell it made
--    cheaper. Build: that is any class's damage or healing spell, not only shaman ones. Elemental Momentum (1181200):
--    the Lightning Bolt critical strike bonus while Clearcasting was never given.
-- 2. Elemental Mastery (40472): the Rare glyph (55452) cut the CoA version's cooldown only. Build: enchants that take
--    time off it reach both versions, and Mastery of Lightning (1572975) doubles Lightning Overload on critical
--    strikes.
-- 3. Elemental Oath (40936): the CoA talent's damage bonus while Clearcasting did nothing. It works for all magic
--    damage.
-- 4. Fire Elemental Totem (40148): below level 68 the elemental had 1 health and 1 mana. Levels 1 to 67 follow the
--    core's own line from level 68. Avatar of Fire (81157): its 30 percent damage cut was missing.
-- 5. Flame Shock (40202): its damage over time could not critically strike for a Hero (the core gives that with a
--    shaman skill). Knowing any rank of either version, or of Frostflame Shock, gives it. Ascending Flames (1181370)
--    knew the CoA version only; build: its 50 percent and the stock cooldowns. Lava Ignition (1181180): the 30 percent
--    for Lava Lash was missing; build: the refresh. Fel Shock (984100): Flame Shock never set it off, its Fel Core and
--    Fel Burst buffs were never used up and gave nothing, and Corruption kept its full Molten Core chance. Glyph of
--    Lava (55454): Flame Shock and Fire Nova gained next to nothing; build: Flametongue.
-- 6. Frost Shock (40203): Northern Winds (81093) never gave the speed and left the CoA version's slow in place. Hale
--    Hath No Fury (982144) and Frost Shot (982145) had no damage bonus at all. The Ice Shock and Frost Blast that use
--    Frost Shock's modifiers count too; Frost Blast leaves nothing on its target, so it only gives the speed.
-- 7. Elemental Precision (40728): the stock talent is right. The CoA talent (1130672 to 1130674) names Fire, Frost and
--    Nature spells, but raised every hit chance, weapon attacks included.
-- Eye of the Storm (40695), Hex (40281) and Improved Lightning Bolt (41848) were right.
-- Assumed: Fel Shock rolls on Flame Shock's first hit, not on its ticks. Glyph of Lava's 10 percent of spell power for
-- Flame Shock is spread over the first hit and the ticks.
-- Live at the next start: everything above but the parts marked build.
-- Safe to run again: 000-reset removes the owned rows and puts back the core's; this file deletes its own rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 55452), ('spell_dbc', 1116246), ('spell_dbc', 55454), ('spell_dbc', 1195280),
('spell_dbc', 1195281), ('spell_proc', 1316164), ('spell_proc', 816164), ('spell_proc', 1116246),
('spell_proc', 984100), ('spell_proc', 984111), ('spell_proc', 984096), ('spell_proc', 81093),
('aura_link', 1181200), ('aura_link', 984100), ('core_script', 1316164), ('core_script', 816164),
('core_script', 1116246), ('core_script', 81093), ('spell_dbc', 1130672), ('spell_dbc', 1130673),
('spell_dbc', 1130674);

-- Whole client rows with only the named changes (1 to 5 and 7); 1195280 and 1195281 are ours: the fire elemental's 30
-- percent damage cut (its attacks are Fire, so the mask leaves physical out, or it would count twice) and the 66
-- percent cut of Molten Core's chance.
DELETE FROM `spell_dbc` WHERE `ID` IN (55452, 55454, 1116246, 1130672, 1130673, 1130674, 1195280, 1195281);
INSERT INTO `spell_dbc` VALUES
(1130672, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, -11, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 199, 10, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 28, 28, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 3, 0, 0, 576, 0, 0, 0, 0, 0, 0, 0, 2017, 0, 0, 'Elemental Precision', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(1130673, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 1, -21, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 199, 10, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 28, 28, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 3, 0, 0, 576, 0, 0, 0, 0, 0, 0, 0, 2017, 0, 0, 'Elemental Precision', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(1130674, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 2, -31, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 199, 10, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 28, 28, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 3, 0, 0, 576, 0, 0, 0, 0, 0, 0, 0, 2017, 0, 0, 'Elemental Precision', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(55452, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 40, 40, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, -30001, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 32, 0, 0, 16384, 0, 0, 0, 0, 0, 0, 0, 117, 0, 0, 'Glyph of Elemental Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1116246, 0, 1, 0, 327680, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 87376, 100, 3, 0, 10, 10, 8, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -41, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 79, 216, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 126, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2551185859, 13312, 3825205264, 0, 0, 0, 0, 0, 0, 2736, 0, 212, 0, 0, 'Clearcasting', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 16384, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(55454, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 40, 40, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 9, 9, 11, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 107, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 24, 24, 24, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 4096, 0, 0, 2147745792, 0, 268435456, 0, 0, 0, 0, 11, 0, 0, 'Glyph of Lava', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195280, 0, 0, 0, 448, 0, 1073741824, 67109376, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -31, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 79, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 'Avatar of Fire Weaker Elemental', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1195281, 0, 0, 0, 384, 0, 1073741824, 67109376, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -67, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 'Fel Shock Molten Core Chance', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (816164, 1316164, 1116246, 984100, 984111, 984096, 81093);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
-- Elemental Focus: the stock talent's own row, for its other versions.
(816164, 28, 0, 0, 0, 0, 69904, 1, 2, 2, 0, 0, 0, 100, 500, 0),
(1316164, 28, 0, 0, 0, 0, 69904, 1, 2, 2, 0, 0, 0, 100, 500, 0),
-- The CoA Clearcasting: one charge for each finished spell with a mana cost that it made cheaper.
(1116246, 0, 0, 0, 0, 0, 87376, 0, 4, 0, 12, 6, 0, 100, 0, 3),
-- Fel Shock: Flame Shock's first hit. Fel Core: the next Soul Fire or Chaos Bolt. Fel Burst: the next Lava Burst.
(984100, 0, 11, 268435456, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 18, 0, 0),
(984111, 0, 5, 0, 131200, 0, 65536, 0, 4, 0, 0, 0, 0, 100, 0, 1),
(984096, 0, 11, 0, 4096, 0, 65536, 0, 4, 0, 0, 0, 0, 100, 0, 1),
-- Northern Winds: the rule below names the spells.
(81093, 0, 0, 0, 0, 0, 87376, 0, 2, 0, 2, 0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (816164, 1316164) AND `ScriptName` = 'spell_sha_elemental_focus';
DELETE FROM `spell_script_names` WHERE `spell_id` = 1116246 AND `ScriptName` = 'spell_sha_clearcasting';
DELETE FROM `spell_script_names` WHERE `spell_id` = 81093 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(816164, 'spell_sha_elemental_focus'),
(1316164, 'spell_sha_elemental_focus'),
(1116246, 'spell_sha_clearcasting'),
(81093, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 1181200 AND `grant_spell` = 1181201;
DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 984100 AND `grant_spell` = 1195281;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1181200, '16246 1116246', 1181201, 'WCME: Elemental Momentum: Lightning Bolt critical strikes while Clearcasting'),
(984100, '47245 47246 47247 1147245 1147246 1147247 984093 1576330', 1195281,
    'WCME: Fel Shock: Corruption gives Molten Core 66 percent less often');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 1005480 AND 1005495;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(1005480, 81093, 93722), (1005481, 81093, 1108056), (1005482, 81093, 1108058), (1005483, 81093, 1110472),
(1005484, 81093, 1110473), (1005485, 81093, 1125464), (1005486, 81093, 1149235), (1005487, 81093, 1149236),
(1005488, 1195281, 47245), (1005489, 1195281, 47246), (1005490, 1195281, 47247), (1005491, 1195281, 1147245),
(1005492, 1195281, 1147246), (1005493, 1195281, 1147247), (1005494, 1195281, 984093), (1005495, 1195281, 1576330);

DELETE FROM `coa_mystic_enchant_minion_aura` WHERE `enchant_spell` = 81157;
INSERT INTO `coa_mystic_enchant_minion_aura` (`enchant_spell`, `minion_entry`, `aura`, `comment`) VALUES
(81157, 15438, 1195280, 'WCME: Avatar of Fire: the Greater Fire Elemental deals 30 percent less'),
(81157, 1115438, 1195280, 'WCME: Avatar of Fire: the CoA Greater Fire Elemental deals 30 percent less');

-- The core's numbers from level 68 up, carried down to level 1.
UPDATE `pet_levelstats` SET `hp` = 100 * `level`, `mana` = 760 + 19 * `level`, `armor` = 300 + 10 * `level`,
    `str` = GREATEST(1, ROUND(198 * `level` / 68)), `agi` = GREATEST(1, ROUND(136 * `level` / 68)),
    `sta` = GREATEST(1, ROUND(99 * `level` / 68)), `inte` = GREATEST(1, ROUND(320 * `level` / 68)),
    `spi` = GREATEST(1, ROUND(340 * `level` / 68))
    WHERE `creature_entry` IN (15438, 1115438) AND `level` BETWEEN 1 AND 67;

DELETE FROM `wcme_spell_companion` WHERE `passive_spell` = 1175461;
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(8050, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(8052, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(8053, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(10447, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(10448, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(25457, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(29228, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(49232, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(49233, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(1108050, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(1108052, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(1108053, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(1110447, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(1110448, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(1125457, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(1129228, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(1149232, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(1149233, 1175461, 0, 'Flame Shock: its damage over time can critically strike'),
(272429, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(272434, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(272435, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(272436, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(272437, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(272438, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(272439, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(272440, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(272441, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(990171, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(990172, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(990173, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(990174, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(990175, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(990176, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(990177, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(990178, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(990179, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(1570545, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(1570547, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(1570548, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(1570549, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(1570550, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(1570551, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(1570552, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(1570553, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike'),
(1570554, 1175461, 0, 'Frostflame Shock: its damage over time can critically strike');

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (1181370, 81093) AND `rule` = 240;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `spells`, `event`, `school_mask`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1181370, 0, 240, '8050 8052 8053 10447 10448 25457 29228 49232 49233 990171 990172 990173 990174 990175 990176 '
    '990177 990178 990179 1570545 1570547 1570548 1570549 1570550 1570551 1570552 1570553 1570554',
    'cast', 0, 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Ascending Flames: the stock Flame Shock and every Frostflame Shock too'),
(81093, 1, 240, '8056 8058 10472 10473 25464 49235 49236 93722 1108056 1108058 1110472 1110473 1125464 1149235 '
    '1149236 274680 274691 274692 274693 274694 274695 274696 1573940 1573943 1573944 1573945 1573946 1573947 '
    '1573948 276009 276020 276021 276022 276023 276024 276025 1576211 1576212 1576213 1576214 1576215 '
    '1576216 1576217',
    'hit', 0, 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Northern Winds: Frost Shock, Ice Shock and Frost Blast give the speed');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` IN (1181180, 982144, 982145, 984096) AND
    `rule` BETWEEN 240 AND 241;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(1181180, 1, 240, 'damage', '60103 1160103 1260103', 0, 0, '',
    '8050 8052 8053 10447 10448 25457 29228 49232 49233 1108050 1108052 1108053 1110447 1110448 '
    '1125457 1129228 1149232 1149233 272429 272434 272435 272436 272437 272438 272439 272440 272441 '
    '990171 990172 990173 990174 990175 990176 990177 990178 990179 1570545 1570547 1570548 1570549 '
    '1570550 1570551 1570552 1570553 1570554',
    '', 0, '', 0, 1, 'WCME: Lava Ignition: Lava Lash against your own Flame Shock'),
(982144, 0, 240, 'damage', '28 25504 33750 285755 1125504 1133750', 0, 0, '',
    '8056 8058 10472 10473 25464 49235 49236 93722 1108056 1108058 1110472 1110473 1125464 1149235 '
    '1149236 274680 274691 274692 274693 274694 274695 274696 1573940 1573943 1573944 1573945 1573946 1573947 '
    '1573948',
    '', 0, '', 0, 1, 'WCME: Hale Hath No Fury: Windfury against your own Frost Shock'),
(982145, 0, 240, 'damage', '75 1100075 1110075 1350075', 0, 0, '',
    '8056 8058 10472 10473 25464 49235 49236 93722 1108056 1108058 1110472 1110473 1125464 1149235 '
    '1149236 274680 274691 274692 274693 274694 274695 274696 1573940 1573943 1573944 1573945 1573946 1573947 '
    '1573948',
    '', 0, '', 0, 1, 'WCME: Frost Shot: Auto Shot against your own Frost Shock'),
(984096, 0, 240, 'damage', '', 0, 1, '', '', '', 0, '', 20, 1,
    'WCME: Fel Burst: Lava Burst, players and creatures'),
(984096, 0, 241, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 20, 1,
    'WCME: Fel Burst: the rest of the 40 percent against creatures');

-- Part B
-- Ability review batch 154, group 154B (25 Dec 2026): Lightning Bolt to Wind Shear (Shaman). Paraphrased; no tooltip
-- text.
-- 1. Lightning Bolt (40025): the spell is right. Three enchants that name it were not. Ungrounded (1590346) gave no extra
--    critical strikes and no mana and used up no Lightning Shield charge; Bound to the Storm (982141) did nothing; the
--    Shock Tactics buff (1180601) was not used up by the Lightning Bolt it is for.
-- 2. Lightning Mastery (40506): the stock ranks -16578 count critical strikes of Lightning Overload copies too. Build: rank
--    3 counts the same spells as ranks 1 and 2.
-- 3. Searing and Magma Totem (42079, 42092): right. Totem Master: Fire (81445) changes the cost of Magma Totem too; the
--    other Fire Totems for it and for 1581586 come with the build.
-- 4. Rising Flames (40471): the faster attacks reach the CoA Searing Totem too.
-- 5. Shamanism (41031): Nature damage over time and triggered Nature damage count, at most once a second. The capstone
--    raises the haste of the CoA Elemental Mastery (1164701) too.
-- 6. Thunderstorm (40940): the spell is right but for its mana, which is lost while a Hero's bar shows rage or energy
--    (build). Controlled Storm (977722) grants its buff now and stops the knockback with the build. Lightning Cloud took
--    100 percent of spell power for each hit and tick; it has the shares of its text now. Six enchants changed every
--    shaman spell: their rows are corrected in 009-missing-modifiers.sql.
-- 7. Wind Shear (40296): right; Concentrated Wind Shear (99917) made every shaman spell cheaper, corrected there too.
-- 8. Stoneclaw Totem (42085): the totem is right. The Mystic Enchant Stoneclaw (1590422) gave no attack power and no
--    threat, and the ability it teaches (1590425) did nothing. While Earthen Guardian (1182001) is active the enchant
--    gives its helper 1182008 now: 1 attack power for each 301 armour and 15 percent threat, the numbers its own class
--    links work out. The ability makes the next 3 main hand hits deal Nature damage (1590426) around you. Build: Glyph
--    of Stoneclaw Totem and Totemic Bond react to it. Assumed: "extra high threat" is 40 percent more.
-- Purge (40024) was right.
-- Live at the next start: everything above but the parts marked build. Until the build, Ungrounded's Earth Shock part casts
-- rank 1 of Lightning Shield as before.
-- Safe to run again: 000-reset removes the owned rows and puts back the core's; this file deletes its own rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 16086), ('spell_dbc', 16544), ('spell_dbc', 81445), ('spell_dbc', 1590346),
('spell_dbc', 1590349), ('spell_proc', -16578), ('spell_proc', -62097), ('spell_proc', 977722),
('spell_proc', 1180601), ('spell_bonus_data', 285699), ('spell_bonus_data', 285700), ('spell_bonus_data', 285701),
('spell_bonus_data', 285702), ('spell_bonus_data', 997101), ('spell_bonus_data', 997739), ('spell_bonus_data', 997740),
('spell_bonus_data', 997741), ('spell_bonus_data', 1590357), ('spell_bonus_data', 1590358), ('spell_bonus_data', 1590359),
('spell_bonus_data', 1590360), ('core_script', 977722),
('spell_dbc', 1590425), ('spell_proc', 1590425), ('spell_bonus_data', 1590426), ('spell_threat', 1590426),
('aura_link', 1590422);

-- 1, 3, 4 and 8: whole client rows with only the named changes.
DELETE FROM `spell_dbc` WHERE `ID` IN (16086, 16544, 81445, 1590346, 1590349, 1590425);
INSERT INTO `spell_dbc` VALUES
(16086, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 49, -2001, -16, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 107, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 15, 11, 10, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1073741824, 0, 0, 134217728, 0, 0, 1073741824, 0, 33554432, 0, 0, 33, 0, 0, 'Rising Flames', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(16544, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 99, -4001, -31, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 107, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 15, 11, 10, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1073741824, 0, 0, 134217728, 0, 0, 1073741824, 0, 33554432, 0, 0, 33, 0, 0, 'Rising Flames', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(81445, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 14, 199, 9999, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 108, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 14, 11, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 4112, 41943040, 0, 4112, 0, 0, 0, 0, 24752, 0, 0, 'Totem Master: Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(1590346, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 15, 15, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, 6, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 42, 4, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 1100324, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 3, 0, 0, 1024, 0, 0, 0, 0, 4986, 0, 0, 'Ungrounded', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1590349, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 166, 171, 0, 1, 0, 1, 0.0, 0.0, 0.0, 6, -1, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 324, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4986, 0, 0, 'Ungrounded', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1590425, 45, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1182001, 0, 0, 0, 1, 0, 30000, 0, 0, 0, 4194308, 100, 3, 0, 8, 8, 29, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1590426, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 337647, 0, 689, 0, 0, 'Stoneclaw', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 5, 133, 1000, 0, 11, 8, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 1, 2, 5, 6 and 8: what sets each off. The rows -16578 and -62097 replace the core's.
DELETE FROM `spell_proc` WHERE `SpellId` IN (-16578, -62097, 977722, 1180601, 1590425);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-16578, 0, 11, 3, 8192, 0, 65536, 1, 2, 2, 2, 0, 0, 0, 0, 0),
(-62097, 8, 0, 0, 0, 0, 332048, 1, 2, 0, 2, 0, 0, 0, 1000, 0),
(977722, 0, 11, 0, 8192, 0, 87040, 7, 1, 0, 0, 0, 0, 100, 0, 0),
(1180601, 0, 11, 65, 0, 0, 87040, 7, 1, 0, 8, 0, 0, 100, 0, 1),
(1590425, 0, 0, 0, 0, 0, 0x400000, 1, 2, 0, 2, 0, 0, 100, 0, 3);

-- 5: the capstone's haste on the CoA Elemental Mastery.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` = 1005780;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(1005780, 62099, 1164701);

-- 6: Lightning Cloud, every rank: the shares of spell power and attack power its text names.
DELETE FROM `spell_bonus_data` WHERE `entry` IN (
    285699, 285700, 285701, 285702, 997101, 997739, 997740, 997741,
    1590357, 1590358, 1590359, 1590360);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(285699, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(285700, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(285701, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(285702, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(997101, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(997739, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(997740, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(997741, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(1590357, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(1590358, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(1590359, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud'),
(1590360, 0.0855, 0.0855, 0.0641, 0.0556, 'WCME: Lightning Cloud');

-- 8: Stoneclaw's hit, and the enchant's own part while Earthen Guardian is active.
DELETE FROM `spell_bonus_data` WHERE `entry` = 1590426;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1590426, 0.09, 0, 0, 0, 'WCME: Stoneclaw');
DELETE FROM `spell_threat` WHERE `entry` = 1590426;
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES (1590426, 0, 1.4, 0);
DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 1590422 AND `grant_spell` = 1182008;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1590422, '1182001', 1182008, 'WCME: Stoneclaw: attack power from armour and threat while Earthen Guardian is active');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` = 246 AND `enchant_spell` IN (982141, 1590346);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `conditions`, `amount`, `comment`) VALUES
(982141, 0, 246, 'damage', '', 0, 1, '', '3600 1103600', '', '', 0,
    'WCME: Bound to the Storm: Lightning Bolt on a target slowed by your Earthbind Totem'),
(1590346, 1, 246, 'crit', '', 0, 1, '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 1100324 1100325 1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281', '', '', '', 0,
    'WCME: Ungrounded: Lightning Bolt and Chain Lightning crit chance under Lightning Shield');

DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 250 AND `enchant_spell` IN (977722, 1590346);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `comment`) VALUES
(977722, 0, 250, 'cast', 0, '51490 51574 51575 59156 59158 59159 1151490 1159156 1159158 1159159 271626 271636 271637 271638 271639 271640 '
    '832616 1569011', 100, 0, '', '', '', '', '',
    'WCME: Controlled Storm: each Thunderstorm and Astral Storm gives the buff'),
(1590346, 1, 250, 'cast', 0, '403 421 492 493 529 548 915 930 943 2860 6041 10391 10392 10605 15207 15208 25439 25442 25448 25449 49237 49238 49270 49271 57781 60009 71934 142490 254081 274732 274743 274744 274745 274746 274747 274748 274749 274750 274751 274752 274753 274754 274755 274766 274769 274770 274771 274772 274773 274774 274775 274776 274777 274778 274779 274780 274781 276711 276712 276713 276714 276715 276716 276717 276718 276719 276720 276721 276722 276723 276724 278020 278022 278274 278275 278276 278277 278278 278279 278280 278281 278282 285672 285675 285676 285677 285678 285679 285680 285681 285682 285683 285684 285685 285686 285687 369841 760123 760124 760125 760126 760127 760128 760129 760130 760242 908922 908923 908924 908925 908926 908927 908928 908929 908930 908931 908932 908933 908934 908935 909024 909025 909026 909027 909028 909029 909030 909031 978665 983450 983451 983452 983453 983454 983455 983456 983457 983458 983459 983460 983461 983462 983463 992940 997083 997085 997086 997087 997088 997089 997090 997091 997092 997093 997094 997095 997096 997097 1100403 1100421 1100422 1100529 1100548 1100915 1100930 1100943 1102860 1106041 1110391 1110392 1110605 1115207 1115208 1125439 1125442 1125448 1125449 1149237 1149238 1149270 1149271 1157781 1160009 1171934 1400921 1401430 1415708 1574059 1574061 1574062 1574063 1574064 1574065 1574066 1574067 1574068 1574069 1574070 1574071 1574072 1574073 2110123 2110124 2110125 2110126 2110127 2110128 2110129 2110130 2110131 9931085', 100, 0,
    '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 1100324 1100325 1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281', '', '', '', '1590349',
    'WCME: Ungrounded: mana for one Lightning Shield charge on Lightning Bolt and Chain Lightning');

-- 1, 6 and 8: the scripts. The two spell_wcme_b154b_ ones come with the next build.
DELETE FROM `spell_script_names` WHERE `spell_id` = 977722 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `spell_id` = 1590346 AND `ScriptName` = 'spell_wcme_b154b_ungrounded';
DELETE FROM `spell_script_names` WHERE `spell_id` = 1590425 AND `ScriptName` = 'spell_wcme_b154b_stoneclaw';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(977722, 'spell_ascension_mystic_enchant_proc'),
(1590346, 'spell_wcme_b154b_ungrounded'),
(1590425, 'spell_wcme_b154b_stoneclaw');
