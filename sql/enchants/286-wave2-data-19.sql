-- Fix wave 2, data batch 19 (9 Dec 2026): data fixes for 25 General abilities the audit found half working (the next DATA-MODIFIER
-- entries). Data only: every table here is read at server start (no build). Rebuilt spell rows are in file 287. Sources: each spell's own
-- tooltip and data in our client spell data (Spell.dbc), the core's code and migrations, and the rulebook; the triage notes were a start.
--  1. Flame Maul (50021, 904420-429), 2. Frost Maul (50022, 904440-449), 3. Storm Maul (50023, 904460-469): extra threat, every rank.
--  4. Wyrm Bite (50024, 904480-486), 5. Dragonhawk Bite (50026, 904520-526), 6. Salamander Bite (50027, 904540-546), 7. Wendigo Bite
--     (50028, 904560-566), 8. Thunderlizard Bite (50029, 904580-586): spell power 0.2925 and attack power 0.2925, every rank (the client's
--     own factor of 1.0 spell power is no longer used once a row exists).
--  9. Stormbound Shot (50041): ranks join spell group 1061, so its healing reduction does not stack with Mortal Strike, Aimed Shot or
--     Wound Poison (the group row has a reset line in 000-reset). Not covered: Storm Sever and the sibling Shots and Severs (other entries).
-- 10-15. Arcane, Shadow, Holy, Fire, Frost and Lightning Slash (50057-50062, 907140 to 907252 in steps of 20, 13 ranks each): extra threat.
-- 16-21. Aether, Umbral, Dawn, Lava, Glacial and Tempest Smash (50069-50074, 907380 to 907488 in steps of 20, 9 ranks each): extra threat.
--     Threat in 1-3 and 10-21: the tooltips promise threat with no number, so every rank takes 40% more threat (James, 7 Dec), a
--     spell_threat multiplier of 1.4 as in the earlier batches. The triage notes said to copy stock Maul, Heroic Strike or Thunder Clap
--     (flat 5 or 1.85); the rulebook wins. The 65% weapon part nobody promised is left as is.
-- 22. Envenomed Weapons (137849): skipped, already works. The core migration rev_20261027_05 holds the helper's row (0.1 SP, 0.1 AP).
-- 23. Time Out! (137857): file 287 turns the regeneration into a percent of maximum mana per tick (aura 21) in ranks 1-3, and the stasis
--     buff 280088 ends on direct damage (always; the tooltip's "may" would need code). Not covered: CoA Time Out! 802229,
--     803896, 803897 (its stasis 802228 has no damage break).
-- 24. Amphibimorph (137866): file 287 adds the end-on-damage flag to 280140 (the core only did it for the CoA copy 500952).
-- 25. Sever (137880, 280230-234): spell power 0.3 and attack power 0.3 on the health leech.
-- Safe to run again: 000-reset removes every owned spell_bonus_data, spell_threat and spell_dbc row, and the owned spell_group row.
-- No core row is replaced. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 904480),
('spell_bonus_data', 904481),
('spell_bonus_data', 904482),
('spell_bonus_data', 904483),
('spell_bonus_data', 904484),
('spell_bonus_data', 904485),
('spell_bonus_data', 904486),
('spell_bonus_data', 904520),
('spell_bonus_data', 904521),
('spell_bonus_data', 904522),
('spell_bonus_data', 904523),
('spell_bonus_data', 904524),
('spell_bonus_data', 904525),
('spell_bonus_data', 904526),
('spell_bonus_data', 904540),
('spell_bonus_data', 904541),
('spell_bonus_data', 904542),
('spell_bonus_data', 904543),
('spell_bonus_data', 904544),
('spell_bonus_data', 904545),
('spell_bonus_data', 904546),
('spell_bonus_data', 904560),
('spell_bonus_data', 904561),
('spell_bonus_data', 904562),
('spell_bonus_data', 904563),
('spell_bonus_data', 904564),
('spell_bonus_data', 904565),
('spell_bonus_data', 904566),
('spell_bonus_data', 904580),
('spell_bonus_data', 904581),
('spell_bonus_data', 904582),
('spell_bonus_data', 904583),
('spell_bonus_data', 904584),
('spell_bonus_data', 904585),
('spell_bonus_data', 904586),
('spell_bonus_data', 280230),
('spell_bonus_data', 280231),
('spell_bonus_data', 280232),
('spell_bonus_data', 280233),
('spell_bonus_data', 280234),
('spell_group', 904820);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (904480, 904481, 904482, 904483, 904484, 904485, 904486, 904520, 904521, 904522, 904523, 904524, 904525, 904526, 904540, 904541, 904542, 904543, 904544, 904545, 904546, 904560, 904561, 904562, 904563, 904564, 904565, 904566, 904580, 904581, 904582, 904583, 904584, 904585, 904586, 280230, 280231, 280232, 280233, 280234);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(904480, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904481, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904482, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904483, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904484, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904485, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904486, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904520, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904521, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904522, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904523, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904524, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904525, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904526, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904540, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904541, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904542, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904543, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904544, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904545, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904546, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904560, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904561, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904562, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904563, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904564, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904565, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904566, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904580, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904581, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904582, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904583, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904584, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904585, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(904586, 0.2925, 0, 0.2925, 0, 'WCME: Bite ability (tooltip: 0.2925 SP and 0.2925 AP)'),
(280230, 0.3, 0, 0.3, 0, 'WCME: Sever (tooltip: 0.3 SP and 0.3 AP)'),
(280231, 0.3, 0, 0.3, 0, 'WCME: Sever (tooltip: 0.3 SP and 0.3 AP)'),
(280232, 0.3, 0, 0.3, 0, 'WCME: Sever (tooltip: 0.3 SP and 0.3 AP)'),
(280233, 0.3, 0, 0.3, 0, 'WCME: Sever (tooltip: 0.3 SP and 0.3 AP)'),
(280234, 0.3, 0, 0.3, 0, 'WCME: Sever (tooltip: 0.3 SP and 0.3 AP)');
-- Extra threat of 40% (rulebook 7 Dec: a tooltip that promises threat without a number) for the Maul, Slash and Smash families, every rank.
CREATE TEMPORARY TABLE `wcme_new_threat` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `flatMod` INT, `pctMod` FLOAT NOT NULL,
    `apPctMod` FLOAT NOT NULL);
INSERT INTO `wcme_new_threat` VALUES
(904420, 0, 1.4, 0), (904421, 0, 1.4, 0), (904422, 0, 1.4, 0), (904423, 0, 1.4, 0), (904424, 0, 1.4, 0),
(904425, 0, 1.4, 0), (904426, 0, 1.4, 0), (904427, 0, 1.4, 0), (904428, 0, 1.4, 0), (904429, 0, 1.4, 0),
(904440, 0, 1.4, 0), (904441, 0, 1.4, 0), (904442, 0, 1.4, 0), (904443, 0, 1.4, 0), (904444, 0, 1.4, 0),
(904445, 0, 1.4, 0), (904446, 0, 1.4, 0), (904447, 0, 1.4, 0), (904448, 0, 1.4, 0), (904449, 0, 1.4, 0),
(904460, 0, 1.4, 0), (904461, 0, 1.4, 0), (904462, 0, 1.4, 0), (904463, 0, 1.4, 0), (904464, 0, 1.4, 0),
(904465, 0, 1.4, 0), (904466, 0, 1.4, 0), (904467, 0, 1.4, 0), (904468, 0, 1.4, 0), (904469, 0, 1.4, 0),
(907140, 0, 1.4, 0), (907141, 0, 1.4, 0), (907142, 0, 1.4, 0), (907143, 0, 1.4, 0), (907144, 0, 1.4, 0),
(907145, 0, 1.4, 0), (907146, 0, 1.4, 0), (907147, 0, 1.4, 0), (907148, 0, 1.4, 0), (907149, 0, 1.4, 0),
(907150, 0, 1.4, 0), (907151, 0, 1.4, 0), (907152, 0, 1.4, 0), (907160, 0, 1.4, 0), (907161, 0, 1.4, 0),
(907162, 0, 1.4, 0), (907163, 0, 1.4, 0), (907164, 0, 1.4, 0), (907165, 0, 1.4, 0), (907166, 0, 1.4, 0),
(907167, 0, 1.4, 0), (907168, 0, 1.4, 0), (907169, 0, 1.4, 0), (907170, 0, 1.4, 0), (907171, 0, 1.4, 0),
(907172, 0, 1.4, 0), (907180, 0, 1.4, 0), (907181, 0, 1.4, 0), (907182, 0, 1.4, 0), (907183, 0, 1.4, 0),
(907184, 0, 1.4, 0), (907185, 0, 1.4, 0), (907186, 0, 1.4, 0), (907187, 0, 1.4, 0), (907188, 0, 1.4, 0),
(907189, 0, 1.4, 0), (907190, 0, 1.4, 0), (907191, 0, 1.4, 0), (907192, 0, 1.4, 0), (907200, 0, 1.4, 0),
(907201, 0, 1.4, 0), (907202, 0, 1.4, 0), (907203, 0, 1.4, 0), (907204, 0, 1.4, 0), (907205, 0, 1.4, 0),
(907206, 0, 1.4, 0), (907207, 0, 1.4, 0), (907208, 0, 1.4, 0), (907209, 0, 1.4, 0), (907210, 0, 1.4, 0),
(907211, 0, 1.4, 0), (907212, 0, 1.4, 0), (907220, 0, 1.4, 0), (907221, 0, 1.4, 0), (907222, 0, 1.4, 0),
(907223, 0, 1.4, 0), (907224, 0, 1.4, 0), (907225, 0, 1.4, 0), (907226, 0, 1.4, 0), (907227, 0, 1.4, 0),
(907228, 0, 1.4, 0), (907229, 0, 1.4, 0), (907230, 0, 1.4, 0), (907231, 0, 1.4, 0), (907232, 0, 1.4, 0),
(907240, 0, 1.4, 0), (907241, 0, 1.4, 0), (907242, 0, 1.4, 0), (907243, 0, 1.4, 0), (907244, 0, 1.4, 0),
(907245, 0, 1.4, 0), (907246, 0, 1.4, 0), (907247, 0, 1.4, 0), (907248, 0, 1.4, 0), (907249, 0, 1.4, 0),
(907250, 0, 1.4, 0), (907251, 0, 1.4, 0), (907252, 0, 1.4, 0), (907380, 0, 1.4, 0), (907381, 0, 1.4, 0),
(907382, 0, 1.4, 0), (907383, 0, 1.4, 0), (907384, 0, 1.4, 0), (907385, 0, 1.4, 0), (907386, 0, 1.4, 0),
(907387, 0, 1.4, 0), (907388, 0, 1.4, 0), (907400, 0, 1.4, 0), (907401, 0, 1.4, 0), (907402, 0, 1.4, 0),
(907403, 0, 1.4, 0), (907404, 0, 1.4, 0), (907405, 0, 1.4, 0), (907406, 0, 1.4, 0), (907407, 0, 1.4, 0),
(907408, 0, 1.4, 0), (907420, 0, 1.4, 0), (907421, 0, 1.4, 0), (907422, 0, 1.4, 0), (907423, 0, 1.4, 0),
(907424, 0, 1.4, 0), (907425, 0, 1.4, 0), (907426, 0, 1.4, 0), (907427, 0, 1.4, 0), (907428, 0, 1.4, 0),
(907440, 0, 1.4, 0), (907441, 0, 1.4, 0), (907442, 0, 1.4, 0), (907443, 0, 1.4, 0), (907444, 0, 1.4, 0),
(907445, 0, 1.4, 0), (907446, 0, 1.4, 0), (907447, 0, 1.4, 0), (907448, 0, 1.4, 0), (907460, 0, 1.4, 0),
(907461, 0, 1.4, 0), (907462, 0, 1.4, 0), (907463, 0, 1.4, 0), (907464, 0, 1.4, 0), (907465, 0, 1.4, 0),
(907466, 0, 1.4, 0), (907467, 0, 1.4, 0), (907468, 0, 1.4, 0), (907480, 0, 1.4, 0), (907481, 0, 1.4, 0),
(907482, 0, 1.4, 0), (907483, 0, 1.4, 0), (907484, 0, 1.4, 0), (907485, 0, 1.4, 0), (907486, 0, 1.4, 0),
(907487, 0, 1.4, 0), (907488, 0, 1.4, 0);
DELETE FROM `wcme_new_threat` WHERE `entry` IN (SELECT `entry` FROM `spell_threat`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_threat', `entry` FROM `wcme_new_threat`;
INSERT IGNORE INTO `spell_threat` SELECT * FROM `wcme_new_threat`;
DROP TEMPORARY TABLE `wcme_new_threat`;

-- Stormbound Shot joins the group of healing-reduction debuffs that do not stack (Mortal Strike, Aimed Shot, Wound Poison).
DELETE FROM `spell_group` WHERE `id` = 1061 AND `spell_id` = 904820;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES (1061, 904820);
