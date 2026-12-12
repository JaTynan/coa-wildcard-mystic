-- Broken Death Knight talents made to work (James, 12 Dec 2026: "start with restoring the broken DK abilities to be
-- functional"; ability ledger rows marked broken or partial). Data half; the code half is patches/C6-dk-ability-fixes.ps1.
--  1. Bloodworms (49027, 49542, 49543): the passive carried a Frost Presence form requirement, so it was never applied (a learned
--     passive is cast only with no form requirement or in that form). Rebuilt rows (copies of our client spell data, name only) with
--     no form requirement; the spell crit part is now the "chance to be critically hit by spells" aura (179, magic schools) instead
--     of a spell hit aura, so both halves of its first line work.
--  2. Killing Machine: the talent ranks (51123, 51127-51130) never procced (the core's rows take the melee ability flag from the
--     spell data but set no spell phase, which that flag needs); they now proc on melee abilities that hit, at the core's own 1, 2,
--     4, 6 and 8 procs a minute. The buff (51124) was never used up (the core's proc row needs a class mask our data does not
--     have), so one proc gave 30 seconds of +100% Frost crit. Now your next Frost spell or ability uses it (Frost school; melee,
--     ranged and magic damage done, on finish; one charge). Triggered spells such as Frostbrand Attack do not use it, and its
--     second effect (-100 crit) now names the Frostbrand Attack ranks, so Frostbrand does not benefit either, as its tooltip says.
--     Replaces the core's rows (listed in enchants/core-proc-row-replacements.csv; 000-reset puts the core's rows back).
--  3. Chains of Ice ranks 2 and 3 (45539, 45540): bound to the core's Chains of Ice script (Frost Fever on hit), as rank 1 is.
--  4. Vendetta rank 2 (50154) healed twice per kill: the core binds its script to every rank (-49015, the talent's rank chain) and
--     to rank 2 again. The extra rank 2 binding is removed (000-reset puts it back, so removing this file restores it).
--  5. Coefficients the tooltips give and no row had: Breath of Sindragosa's pulse (288820, 288876-288879) 0.1 spell power and
--     0.1 attack power; Soul Reaper (288811, 288860-288865) 0.035 spell power and 0.035 attack power per tick.
-- Safe to run again: 000-reset removes owned rows, core_script bindings and wcme_spellaffect_dbc first. Not tested in game.

CREATE TEMPORARY TABLE `wcme_new_spell` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_spell` VALUES (49027), (49542), (49543);
DELETE FROM `wcme_new_spell` WHERE `id` IN (SELECT `ID` FROM `spell_dbc`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_dbc', `id` FROM `wcme_new_spell`;
DROP TEMPORARY TABLE `wcme_new_spell`;
INSERT IGNORE INTO `spell_dbc` VALUES
(49027, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 20, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 3, 1, 1, 0.0, 0.0, 0.0, 1, -3, -3, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 231, 187, 179, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7252, 0, 126, 0, 0, 0, 50452, 0, 0, 0.0, 0.0, 0.0, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1987, 0, 0, 'Bloodworms', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(49542, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 20, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 3, 1, 1, 0.0, 0.0, 0.0, 1, -5, -5, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 231, 187, 179, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7252, 0, 126, 0, 0, 0, 50452, 0, 0, 0.0, 0.0, 0.0, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1987, 0, 0, 'Bloodworms', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(49543, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 20, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 3, 1, 1, 0.0, 0.0, 0.0, 1, -7, -7, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 231, 187, 179, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7252, 0, 126, 0, 0, 0, 50452, 0, 0, 0.0, 0.0, 0.0, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1987, 0, 0, 'Bloodworms', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 51124), ('spell_proc', 51123), ('spell_proc', 51127),
    ('spell_proc', 51128), ('spell_proc', 51129), ('spell_proc', 51130);
DELETE FROM `spell_proc` WHERE `SpellId` IN (51124, 51123, 51127, 51128, 51129, 51130);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(51124, 16, 0, 0, 0, 0, 0x10110, 0x1, 0x4, 0x0, 0x0, 0x0, 0, 100, 0, 1),
(51123, 0, 0, 0, 0, 0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 1, 0, 0, 0),
(51127, 0, 0, 0, 0, 0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 2, 0, 0, 0),
(51128, 0, 0, 0, 0, 0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 4, 0, 0, 0),
(51129, 0, 0, 0, 0, 0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 6, 0, 0, 0),
(51130, 0, 0, 0, 0, 0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 8, 0, 0, 0);
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 960510 AND 960521;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(960510, 51124, 8034),
(960511, 51124, 8037),
(960512, 51124, 10458),
(960513, 51124, 16352),
(960514, 51124, 16353),
(960515, 51124, 25501),
(960516, 51124, 38617),
(960517, 51124, 58797),
(960518, 51124, 58798),
(960519, 51124, 58799),
(960520, 51124, 64186),
(960521, 51124, 965999);

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 45539), ('core_script', 45540);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (45539, 45540) AND `ScriptName` = 'spell_dk_chains_of_ice';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (45539, 'spell_dk_chains_of_ice'), (45540, 'spell_dk_chains_of_ice');
DELETE FROM `spell_script_names` WHERE `spell_id` = 50154 AND `ScriptName` = 'spell_dk_vendetta';

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 288820), ('spell_bonus_data', 288876),
    ('spell_bonus_data', 288877), ('spell_bonus_data', 288878), ('spell_bonus_data', 288879), ('spell_bonus_data', 288811),
    ('spell_bonus_data', 288860), ('spell_bonus_data', 288861), ('spell_bonus_data', 288862), ('spell_bonus_data', 288863),
    ('spell_bonus_data', 288864), ('spell_bonus_data', 288865);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (288820, 288876, 288877, 288878, 288879, 288811, 288860, 288861, 288862, 288863,
    288864, 288865);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(288820, 0.1, 0, 0.1, 0, 'WCME: Breath of Sindragosa pulse'),
(288876, 0.1, 0, 0.1, 0, 'WCME: Breath of Sindragosa pulse'),
(288877, 0.1, 0, 0.1, 0, 'WCME: Breath of Sindragosa pulse'),
(288878, 0.1, 0, 0.1, 0, 'WCME: Breath of Sindragosa pulse'),
(288879, 0.1, 0, 0.1, 0, 'WCME: Breath of Sindragosa pulse'),
(288811, 0, 0.035, 0, 0.035, 'WCME: Soul Reaper'),
(288860, 0, 0.035, 0, 0.035, 'WCME: Soul Reaper'),
(288861, 0, 0.035, 0, 0.035, 'WCME: Soul Reaper'),
(288862, 0, 0.035, 0, 0.035, 'WCME: Soul Reaper'),
(288863, 0, 0.035, 0, 0.035, 'WCME: Soul Reaper'),
(288864, 0, 0.035, 0, 0.035, 'WCME: Soul Reaper'),
(288865, 0, 0.035, 0, 0.035, 'WCME: Soul Reaper');
