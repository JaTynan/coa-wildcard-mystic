-- Ability review batch 10 (16 Dec 2026; phase 1 re-read of the wave 2 fixes in #409 and #410). Paraphrased; no
-- tooltip text. Edits in files 231 (Draconic Slam, Fingers of Death) and 234 (Natural Destruction) go with this file.
-- 1. Fingers of Death (274179): its Shadow Lance (274174) had no spell power or attack power share (the tooltip gives
--    about 43% of spell power and 28% of attack power), and its spell level (34, below its max level 70) let the core's
--    low-level penalty cut any spell power bonus. Its Touch of Death (274172) was an empty aura: our copy makes it raise
--    the damage of the next Vampiric Touch (stock and CoA, family flag 0x400) by 60% per stack (up to 2), and the
--    spell_proc row uses it up when that Vampiric Touch lands. The copy of 274174 has spell level 0 (no penalty; its
--    base and per-level damage are unchanged).
-- 2. Celestial Replenishment (275263, and its Epic twin 1574868): the mana it restores (275264, 16%; twin 1574869,
--    24%) is a share of missing mana by the tooltip, not of maximum mana. Both are bound to spell_wcme_missing_mana_pct
--    (patch 55, review batch 4; until a build carries it the binding is ignored and the old share of maximum mana stays).
-- 3. Frost Pulse (271934): the pulse (271937) got its spell power and attack power shares in #410, but its spell level
--    (10, below its max level 18) made the core's low-level penalty cut both to about a sixth at level 60 (an eighth at 80).
--    Our copy has spell level 0; its base damage is unchanged.
-- 4. Holy Shatter (276466): the shatter hit (276473) had no spell power or attack power share (tooltip: about 21% of
--    each) and grew 1.8 a level from level 20 instead of the tooltip's 4 for every level; our copy grows 4 a level from
--    level 0. Its mark (Ice Prism 276460) raised the damage of every Mage spell from the caster, as its effect had no
--    class mask; our copy limits it to the shatter's family flag 0x200. Known gap: that flag is shared by Cone of Cold
--    and about 150 other Mage-family spells (Glacial Spike, Winds of Winter, Winterfall Firebreath, Shard Spray, ...),
--    which still gain the mark's bonus; every family flag bit is taken, so limiting it to the shatter needs code.
-- Data only: no build (except item 2's script, see above). Safe to run again: 000-reset removes every owned spell_dbc and
-- spell_bonus_data row and every spell_wcme_ script binding.
-- Not tested in game: unverified until a player report or an automated test.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 271937), ('spell_dbc', 274172), ('spell_dbc', 274174),
('spell_dbc', 276460), ('spell_dbc', 276473), ('spell_proc', 274172);
DELETE FROM `spell_dbc` WHERE `ID` IN (271937, 274172, 274174, 276460, 276473);
INSERT INTO `spell_dbc` VALUES
(271937, 0, 1, 0, 159645696, 0, 1073741828, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 18, 10, 0, 39, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 64, 6, 1, 1, 1.6504000425338745, 0.0, 0.0, 17, -31, -1, 0, 11, 0, 16, 16, 6, 0, 0, 0, 13, 13, 0, 0, 33, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 271944, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21834, 0, 24984, 0, 0, 'Frost Bomb Pulse', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 536870912, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(274172, 0, 0, 0, 327680, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 69888, 100, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 59, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4678, 4678, 50, 'Touch of Death', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(274174, 0, 0, 0, 2147811328, 0, 4, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 15, 0, 0, 0, 101, 0, 70, 34, 0, 0, 0, 0, 0, 0, 0, 13, 38.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 16, 1, 0, 12.0, 0.0, 0.0, 173, -1, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 14555, 0, 65343, 0, 0, 'Shadow Lance', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276460, 0, 1, 0, 65536, 0, 0, 128, 0, 0, 33554432, 0, 0, 0, 145, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 1, 1, 29, 0, 0, 0, 0, 0, 4, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 19, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 271, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 512, 0, 0, 0, 0, 0, 0, 0, 0, 989793, 0, 5285, 0, 0, 'Ice Prism', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276473, 0, 0, 0, 0, 268435456, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 164, 0, 1, 0, 0, 4.0, 0.0, 0.0, 35, 0, 0, 0, 0, 0, 53, 53, 0, 16, 16, 0, 14, 14, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 276460, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5285, 0, 0, 'Holy Shatter', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 512, 0, 0, 8, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (274172);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(274172, 0, 6, 0x0, 0x400, 0x0, 0x10000, 0x7, 0x2, 0x0, 0x8, 0x0, 0, 100, 0, 1);

CREATE TEMPORARY TABLE `wcme_new_bonus` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `direct_bonus` FLOAT NOT NULL,
    `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255));
INSERT INTO `wcme_new_bonus` VALUES
(274174, 0.4285, 0, 0.278525, 0, 'WCME: Fingers of Death Shadow Lance'),
(276473, 0.21444, 0, 0.21444, 0, 'WCME: Holy Shatter');
DELETE FROM `wcme_new_bonus` WHERE `entry` IN (SELECT `entry` FROM `spell_bonus_data`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_bonus_data', `entry` FROM `wcme_new_bonus`;
INSERT IGNORE INTO `spell_bonus_data` SELECT * FROM `wcme_new_bonus`;
DROP TEMPORARY TABLE `wcme_new_bonus`;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (275264, 1574869) AND `ScriptName` = 'spell_wcme_missing_mana_pct';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(275264, 'spell_wcme_missing_mana_pct'),
(1574869, 'spell_wcme_missing_mana_pct');
