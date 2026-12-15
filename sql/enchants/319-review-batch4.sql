-- Ability review, batch 4 (15 Dec 2026; phase 1 re-read of the wave 1 fixes, James asked for the next 10).
-- 1. Eldritch Weapon (270032): its wave of Arcane damage (270044; CoA copy 1566939) is "high-threat" with no number:
--    40% more threat (rulebook, 7 Dec). Its mana restore (270043) takes a percent of missing mana: the script binding below, also
--    on the CoA enchant copy's restore (1566938) and the learnable Eldritch Effusion's (983708, 20%), which promise
--    the same. The script is patch 55 "Ability review, batch 4" and needs the build (until then the core gives the
--    percent of maximum mana).
-- 2. Hammer the Gap (277019, 8 ranks): "causes high threat" with no number: 40% more threat on every rank.
-- Grove Ranger's Wild Growth targets are code only (patch 55, same section). The other seven entries of the batch hold.
-- Safe to run again: 000-reset removes every owned spell_threat row and every spell_wcme_ binding. Not tested in game:
-- unverified.

CREATE TEMPORARY TABLE `wcme_new_threat` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `flatMod` INT, `pctMod` FLOAT NOT NULL,
    `apPctMod` FLOAT NOT NULL);
INSERT INTO `wcme_new_threat` VALUES
(270044, 0, 1.4, 0),
(1566939, 0, 1.4, 0),
(277019, 0, 1.4, 0),
(277053, 0, 1.4, 0),
(277054, 0, 1.4, 0),
(277055, 0, 1.4, 0),
(277056, 0, 1.4, 0),
(277057, 0, 1.4, 0),
(277058, 0, 1.4, 0),
(277059, 0, 1.4, 0);
DELETE FROM `wcme_new_threat` WHERE `entry` IN (SELECT `entry` FROM `spell_threat`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_threat', `entry` FROM `wcme_new_threat`;
INSERT IGNORE INTO `spell_threat` SELECT * FROM `wcme_new_threat`;
DROP TEMPORARY TABLE `wcme_new_threat`;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (270043, 1566938, 983708)
    AND `ScriptName` = 'spell_wcme_missing_mana_pct';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(270043, 'spell_wcme_missing_mana_pct'),
(1566938, 'spell_wcme_missing_mana_pct'),
(983708, 'spell_wcme_missing_mana_pct');
