-- Fix wave 1, group D (3 Dec 2026): data halves of abilities and talents used by the website's example builds
-- (docs/audits/ability-ledger.csv). James: fix every clause the tooltip promises; the client tooltip comes first.
-- Data only: goes live at the next start, no build. Scripts that need the build are bound in file 222. Not tested in
-- game: unverified until a player report or an automated test.
--
-- 1. Flash Heal (2061, all 11 ranks through the first rank's row): its text adds 7.2% of attack power to the heal. The
--    core row gave none; now it does. The text's spell power share (about 0.159) is a fifth of the core's 0.8057, so the
--    core's share is left as the core ships it (not written here, so a later core retune still lands) and the
--    difference is listed for James (outlier). Changes the core row (see below).
-- 2. Serpent Sting (1978, all ranks): the text scales the whole damage over time with 30% of ranged attack power; the
--    core gave 20% (0.04 a tick over 5 ticks). Now 0.06 a tick. Changes the core row (see below).
-- 3. Invocation (986067): its pulses (986069) are meant to draw a lot of threat; no row did. Twice the usual threat, an
--    educated guess listed for James. The damage-taken record 886067 gets a proc rule: any damage taken, triggered
--    damage included; the script in patch 55 adds it up (bound in file 222).
-- 4. (Mind Flay's slow is a script now: patch 55, bound in file 222. A link here would also have slowed the priest.)
-- 5. Nightfall (18094, 18095): Shadow Trance (17941) promises an instant Seed of Corruption too, but its charge rule named
--    Shadow Bolt only, so a Seed never used it up: Seed's class flag added. Nightfall rank 2 also fired from direct
--    shadow hits (its data adds that event; rank 1 has only periodic damage): both ranks now fire from periodic damage
--    only, as the text says. Both are core rows changed in place (see below).
-- 6. Sundering (760121, 760396-760399, and the talent copy 271588): the Lava Burst reset was a value of 1 (one
--    millisecond off the cooldown), because the core reads only 0 as "reset". Our copies of the six spells carry 0;
--    everything else in them is the server's own data.
--
-- Core rows changed in place (1, 2, 5): this file saves the core's row, changes it, then saves what it wrote. At the
-- next start 000-reset puts each column back to the saved core value only while the live column still holds exactly
-- what we wrote, so a later core change to any column survives and a stale core value is never written back. Patch
-- night applies our SQL before the world server starts (PatchNight.ps1, ApplyEnchantFixes). On the live server the
-- core's own database updater is off: the Manager applies core migrations once, at install, so a migration lands on top
-- of our change; the next reset keeps the migration's columns, and this file then saves that row as the core's and
-- applies its change again (a migration to the very column we set still yields to this file while it exists).
--
-- Safe to run again: 000-reset restores or drops the saved core rows and removes the owned rows and WCME: links first.

-- 1, 2. Coefficients: save the core rows, change them, then save what we wrote.
INSERT IGNORE INTO `wcme_core_spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`)
SELECT `entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments` FROM `spell_bonus_data` WHERE `entry` IN (2061, 1978);
UPDATE `spell_bonus_data` SET `ap_bonus` = 0.072 WHERE `entry` = 2061;
UPDATE `spell_bonus_data` SET `ap_dot_bonus` = 0.06 WHERE `entry` = 1978;
REPLACE INTO `wcme_wrote_spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`)
SELECT `entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments` FROM `spell_bonus_data` WHERE `entry` IN (2061, 1978);

-- 3. Invocation: threat of the pulses, and the record's proc rule.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_threat', 986069), ('spell_proc', 886067);
DELETE FROM `spell_threat` WHERE `entry` = 986069;
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES (986069, 0, 2, 0);
DELETE FROM `spell_proc` WHERE `SpellId` = 886067;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(886067, 0, 0, 0, 0, 0, 0x001A22A8, 1, 2, 0, 2, 1, 0, 100, 0, 0);

-- 5. Nightfall and Shadow Trance: save the core rows, change them, then save what we wrote.
INSERT IGNORE INTO `wcme_core_spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`)
SELECT `SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges` FROM `spell_proc` WHERE `SpellId` IN (17941, -18094);
UPDATE `spell_proc` SET `SpellFamilyMask1` = `SpellFamilyMask1` | 0x10 WHERE `SpellId` = 17941;
UPDATE `spell_proc` SET `ProcFlags` = 0x40000 WHERE `SpellId` = -18094;
REPLACE INTO `wcme_wrote_spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`)
SELECT `SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges` FROM `spell_proc` WHERE `SpellId` IN (17941, -18094);

-- 6. Sundering: the server's rows with the reset value (third effect: base points -1, one die side, so 0).
CREATE TEMPORARY TABLE `wcme_new_spell` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_spell` VALUES (271588), (760121), (760396), (760397), (760398), (760399);
DELETE FROM `wcme_new_spell` WHERE `id` IN (SELECT `ID` FROM `spell_dbc`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_dbc', `id` FROM `wcme_new_spell`;
DROP TEMPORARY TABLE `wcme_new_spell`;
INSERT IGNORE INTO `spell_dbc` VALUES
(271588, 2501, 0, 0, 1048576, 0, 0, 262144, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 30000, 0, 2, 0, 0, 101, 0, 0, 34, 34, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 165, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 14, 0, 104, 104, 1, 0, 0, 0, 42, 42, 0, 0, 12, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 51505, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 22094, 0, 5786, 0, 0, 'Sundering', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 11, 0, 0, 1073741824, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(760121, 2501, 0, 0, 0, 0, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 25000, 0, 2, 0, 0, 101, 0, 42, 34, 34, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 165, 26, 1, 1, 0.0, 0.0, 0.0, 104, -1, -1, 0, 14, 0, 104, 104, 1, 0, 0, 0, 32, 42, 0, 0, 12, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 51505, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 22094, 0, 5786, 0, 0, 'Sundering', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 11, 0, 0, 1073741824, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(760396, 2501, 0, 0, 0, 0, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 25000, 0, 2, 0, 0, 101, 0, 52, 44, 44, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 165, 36, 1, 1, 0.0, 0.0, 0.0, 135, -1, -1, 0, 14, 0, 104, 104, 1, 0, 0, 0, 32, 42, 0, 0, 12, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 51505, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 22094, 0, 5786, 0, 0, 'Sundering', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 11, 0, 0, 1073741824, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(760397, 2501, 0, 0, 0, 0, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 25000, 0, 2, 0, 0, 101, 0, 62, 54, 54, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 165, 52, 1, 1, 0.0, 0.0, 0.0, 208, -1, -1, 0, 14, 0, 104, 104, 1, 0, 0, 0, 32, 42, 0, 0, 12, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 51505, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 22094, 0, 5786, 0, 0, 'Sundering', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 11, 0, 0, 1073741824, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(760398, 2501, 0, 0, 0, 0, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 25000, 0, 2, 0, 0, 101, 0, 72, 64, 64, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 165, 62, 1, 1, 0.0, 0.0, 0.0, 291, -1, -1, 0, 14, 0, 104, 104, 1, 0, 0, 0, 32, 42, 0, 0, 12, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 51505, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 22094, 0, 5786, 0, 0, 'Sundering', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 11, 0, 0, 1073741824, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(760399, 2501, 0, 0, 0, 0, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 25000, 0, 2, 0, 0, 101, 0, 80, 74, 74, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 165, 182, 1, 1, 0.0, 0.0, 0.0, 364, -1, -1, 0, 14, 0, 104, 104, 1, 0, 0, 0, 32, 42, 0, 0, 12, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 51505, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 22094, 0, 5786, 0, 0, 'Sundering', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 11, 0, 0, 1073741824, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
