-- Ability review batch 5 (16 Dec 2026; phase 1 re-read of the wave 1 fixes). Paraphrased; no tooltip text.
-- One With The Light (275358): with the toggle on, Crusader Strike and Divine Storm fire its Holy strike (275359),
-- which the tooltip says gains extra Holy power scaling but gives no number. The talent's only scaling effect is a
-- Holy spell power aura at 0% in the data, so the strike's Holy part (a school damage effect with base 0) did nothing.
-- James, 16 Dec 2026: make a sensible call. No version has a coefficient to copy (the Mystic Enchant 979748 gives 1%
-- of Strength, the Paladin enchant 1575034's strike none), so 25% of spell power per hit, the low end of the
-- balance-reviewer's range (0.25-0.30, between Exorcism and Judgement of Righteousness), because the strike hits every
-- enemy around the target up to once a second. Packs of 5 or more are the place to watch in the balance pass.
-- Data only: no build. Safe to run again: 000-reset removes every owned spell_bonus_data row.
-- Not tested in game: unverified until a player report or an automated test.

CREATE TEMPORARY TABLE `wcme_new_bonus` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `direct_bonus` FLOAT NOT NULL,
    `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255));
INSERT INTO `wcme_new_bonus` VALUES
(275359, 0.25, 0, 0, 0, 'WCME: One With The Light Holy strike');
DELETE FROM `wcme_new_bonus` WHERE `entry` IN (SELECT `entry` FROM `spell_bonus_data`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_bonus_data', `entry` FROM `wcme_new_bonus`;
INSERT IGNORE INTO `spell_bonus_data` SELECT * FROM `wcme_new_bonus`;
DROP TEMPORARY TABLE `wcme_new_bonus`;
