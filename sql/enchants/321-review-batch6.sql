-- Ability review batch 6 (16 Dec 2026; phase 1 re-read of the wave 1 fixes). Paraphrased; no tooltip text.
-- Lightning Blade (275047) hits with 275051, which the tooltip says deals a share of main-hand weapon damage that grows
-- by 3 points per level from level 20 to 60 (130% at 20 and below, 250% at 60), plus 10% of attack power and 10% of
-- spell power as Nature. The data had neither part:
-- - no spell_bonus_data row, so attack power and spell power added nothing;
-- - the weapon share was a flat 100% at every level (no per-level growth, level range 10-18);
-- - its spell level (10, below 20 and below its max level) made the core's low-level spell penalty cut any spell
--   power bonus to about a sixth at level 60.
-- Our copy of 275051 changes only its level range and the weapon effect: spell level 0 (no low-level penalty, as
-- the CoA copy 1574534 has), base level 20, max level 60, 3.0 per level on a base of 130%. The rest is the client row.
-- Data only: no build. Safe to run again: 000-reset removes every owned spell_dbc and spell_bonus_data row.
-- Not tested in game: unverified until a player report or an automated test.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 275051);
DELETE FROM `spell_dbc` WHERE `ID` = 275051;
INSERT INTO `spell_dbc` VALUES
(275051, 0, 0, 0, 327680, 512, 0, 1536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 139944, 100, 2, 60, 20, 0, 0, 0, 0, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 2, 31, 0, 1, 1, 0, 0.0, 3.0, 0.0, -1, 129, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7660, 0, 25446, 0, 0, 'Lightning Blade', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 16, 1024, 0, 2, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0);

CREATE TEMPORARY TABLE `wcme_new_bonus` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `direct_bonus` FLOAT NOT NULL,
    `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255));
INSERT INTO `wcme_new_bonus` VALUES
(275051, 0.1, 0, 0.1, 0, 'WCME: Lightning Blade hit');
DELETE FROM `wcme_new_bonus` WHERE `entry` IN (SELECT `entry` FROM `spell_bonus_data`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_bonus_data', `entry` FROM `wcme_new_bonus`;
INSERT IGNORE INTO `spell_bonus_data` SELECT * FROM `wcme_new_bonus`;
DROP TEMPORARY TABLE `wcme_new_bonus`;
