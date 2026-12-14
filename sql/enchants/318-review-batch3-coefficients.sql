-- Ability review batch 3 (14 Dec 2026; phase 1 re-read of the wave 1 fixes): spell power and attack power
-- coefficients the tooltips give and the data lacked (no spell_bonus_data row and a zero bonus in the spell data, so
-- these healed or hit for their base amount only). Paraphrased; no tooltip text.
-- - Align (276343): its heal takes 15.432% of healing power. The CoA copy (1576837) follows its own tooltip:
--   10.72% of healing power plus 4.8% of attack power.
-- - Beam of Hatred: each tick of rank 1 (278001) deals 18.2% of spell power plus 11.83% of attack power; ranks 2-6
--   (278165-278169) 13% and 8.45%, as their own tooltips give it. Each rank needs its own row, or it would take rank 1's.
-- The code half of this batch (Dark Intent's crit hit, Booming Thunder's enchant copy) is in patches/55-talent-fixes.ps1,
-- section "Ability review, batch 3", and needs the build; it has no rows.
-- Data only: no build. Safe to run again: 000-reset removes every owned spell_bonus_data row.
-- Not tested in game: unverified until a player report or an automated test.

CREATE TEMPORARY TABLE `wcme_new_bonus` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `direct_bonus` FLOAT NOT NULL,
    `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255));
INSERT INTO `wcme_new_bonus` VALUES
(276343, 0.15432, 0, 0, 0, 'WCME: Align'),
(1576837, 0.1072, 0, 0.048, 0, 'WCME: Align (CoA copy)'),
(278001, 0.182, 0, 0.1183, 0, 'WCME: Beam of Hatred rank 1 tick'),
(278165, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 2 tick'),
(278166, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 3 tick'),
(278167, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 4 tick'),
(278168, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 5 tick'),
(278169, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 6 tick');
DELETE FROM `wcme_new_bonus` WHERE `entry` IN (SELECT `entry` FROM `spell_bonus_data`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_bonus_data', `entry` FROM `wcme_new_bonus`;
INSERT IGNORE INTO `spell_bonus_data` SELECT * FROM `wcme_new_bonus`;
DROP TEMPORARY TABLE `wcme_new_bonus`;
