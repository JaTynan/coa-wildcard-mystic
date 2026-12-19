-- Ability review batch 31 (19 Dec 2026), group A: CODE-IDS rows. Paraphrased; no tooltip text. The Rip copies'
-- damage, the Firefall/Frostfall final-star check and the Fall spells' cancel rules are C++ (patch 55, review batch 31
-- group A); these rows give it data.
-- 1. Manaripper, Duskripper, Dawnripper, Flameripper and Frostripper (chains 904000, 904020, 904040, 904060, 904080,
--    11 ranks each; Mystic Enchants 852015-852019 teach them): bound to spell_wcme_b31a_ripper, which adds 1.28% of
--    (attack power + spell power) per combo point to each tick. Nothing was bound, so only the base damage ran.
-- 2. Firefall, Frostfall and Shadowfall (Wildcard chains 284677, 284664, 284650; Mystic Enchants 852384/852383/852382
--    teach them; Mystic Enchants 982536/982535/982534 teach the copies 1587884/1587840/1587796 through file 006):
--    every star tick now drops its stars (2 enemies in line of sight per tick, 16 in all), and every splash skips the
--    star's own target. Firefall's and Frostfall's ticks (all ranks, both copies) and the Shadowfall copy's ticks use
--    the core's spell_dru_starfall_dummy (284679 and 284665 already had it), so the stars fall before the build too.
--    The Wildcard Shadowfall ticks keep the core's Shadowfall tick script, which patch 55 changes the same way.
--    Every rank of all six chains is bound to spell_wcme_b31a_fall_cancel: changing shapeshift form, losing control
--    or mounting ends the effect, as every copy's text says (Starfall's script only held the stars).
--    The Mystic Enchant copies' text names plain Fire, Frost and Shadow damage, while the Wildcard chains' stars are
--    Spellfire, Spellfrost and Spellshadow. The Frostfall and Shadowfall copies' ticks now drop
--    the client's own plain-school stars and splashes (1587851-1587864, 1587807-1587820, same numbers and look). The
--    client has no plain-Fire star, so the Firefall copy keeps the Spellfire stars (a server-only copy would be
--    invisible and nameless in the combat log).
--    Firefall's rank-1 star and splash (983370, 983372) are moved into the druid family with Starfall's class flag, so
--    Starfall modifiers reach them as they reach ranks 2-4. Frostfall rank 3's stars (983407 and the copy's 1587858)
--    exploded with rank 2's splash; they now use their own (983409, 1587860), like the other two spells.
--    The Firefall and Frostfall Wildcard chains are bound to spell_wcme_b31a_fall_final_star: the final star's Hot
--    Streak or Fingers of Frost needs the talent (or the Random-mode rune 973827).
-- 3. Judged Infection (299990) and Judged Retaliation (299952): a rule 200 copy of each core rule (same event and
--    chance) for the CoA Judgements 1120271, 1153407 and 1153408; the core rows list only 20271, 53407 and 53408.
-- Lead: 000-reset's core_script list carries 'spell_dru_starfall_dummy', 'spell_dru_starfall_aoe' and
-- 'spell_ascension_wildcard_shadowfall_tick'.
-- Until the build, the Rip copies, the final-star check and the cancel rules do nothing (their script names are
-- unknown and logged); the stars, splashes, family, school and Judgement rows work at once.
-- Safe to run again: 000-reset removes owned core_script bindings and spell_dbc rows, every spell_wcme_ binding and
-- every WCME: rule first; this file deletes its own rows before inserting. Not tested in game: unverified.

DELETE FROM `spell_script_names` WHERE `spell_id` IN (-904000, -904020, -904040, -904060, -904080) AND
    `ScriptName` = 'spell_wcme_b31a_ripper';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-904000, 'spell_wcme_b31a_ripper'),
(-904020, 'spell_wcme_b31a_ripper'),
(-904040, 'spell_wcme_b31a_ripper'),
(-904060, 'spell_wcme_b31a_ripper'),
(-904080, 'spell_wcme_b31a_ripper');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 284656), ('core_script', 284657),
    ('core_script', 284658), ('core_script', 983393), ('core_script', 983397), ('core_script', 983401),
    ('core_script', 983405), ('core_script', 983409), ('core_script', 983413), ('core_script', 982681),
    ('core_script', 983381), ('core_script', 983385), ('core_script', 983389), ('core_script', 1587852),
    ('core_script', 1587856), ('core_script', 1587860), ('core_script', 1587864), ('core_script', 1587808),
    ('core_script', 1587812), ('core_script', 1587816), ('core_script', 1587820), ('core_script', 284683),
    ('core_script', 284684), ('core_script', 284685), ('core_script', 284669), ('core_script', 284670),
    ('core_script', 284671), ('core_script', 1587885), ('core_script', 1587889), ('core_script', 1587890),
    ('core_script', 1587891), ('core_script', 1587841), ('core_script', 1587845), ('core_script', 1587846),
    ('core_script', 1587847), ('core_script', 1587797), ('core_script', 1587801), ('core_script', 1587802),
    ('core_script', 1587803);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (284683, 284684, 284685, 284669, 284670,
    284671, 1587885, 1587889, 1587890, 1587891, 1587841, 1587845, 1587846, 1587847, 1587797, 1587801, 1587802,
    1587803) AND `ScriptName` = 'spell_dru_starfall_dummy';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(284683, 'spell_dru_starfall_dummy'),
(284684, 'spell_dru_starfall_dummy'),
(284685, 'spell_dru_starfall_dummy'),
(284669, 'spell_dru_starfall_dummy'),
(284670, 'spell_dru_starfall_dummy'),
(284671, 'spell_dru_starfall_dummy'),
(1587885, 'spell_dru_starfall_dummy'),
(1587889, 'spell_dru_starfall_dummy'),
(1587890, 'spell_dru_starfall_dummy'),
(1587891, 'spell_dru_starfall_dummy'),
(1587841, 'spell_dru_starfall_dummy'),
(1587845, 'spell_dru_starfall_dummy'),
(1587846, 'spell_dru_starfall_dummy'),
(1587847, 'spell_dru_starfall_dummy'),
(1587797, 'spell_dru_starfall_dummy'),
(1587801, 'spell_dru_starfall_dummy'),
(1587802, 'spell_dru_starfall_dummy'),
(1587803, 'spell_dru_starfall_dummy');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (284656, 284657, 284658)
    AND `ScriptName` = 'spell_ascension_wildcard_shadowfall_tick';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(284656, 'spell_ascension_wildcard_shadowfall_tick'),
(284657, 'spell_ascension_wildcard_shadowfall_tick'),
(284658, 'spell_ascension_wildcard_shadowfall_tick');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (983393, 983397, 983401, 983405, 983409, 983413, 982681,
    983381, 983385, 983389, 1587852, 1587856, 1587860, 1587864, 1587808, 1587812, 1587816,
    1587820) AND `ScriptName` = 'spell_dru_starfall_aoe';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983393, 'spell_dru_starfall_aoe'),
(983397, 'spell_dru_starfall_aoe'),
(983401, 'spell_dru_starfall_aoe'),
(983405, 'spell_dru_starfall_aoe'),
(983409, 'spell_dru_starfall_aoe'),
(983413, 'spell_dru_starfall_aoe'),
(982681, 'spell_dru_starfall_aoe'),
(983381, 'spell_dru_starfall_aoe'),
(983385, 'spell_dru_starfall_aoe'),
(983389, 'spell_dru_starfall_aoe'),
(1587852, 'spell_dru_starfall_aoe'),
(1587856, 'spell_dru_starfall_aoe'),
(1587860, 'spell_dru_starfall_aoe'),
(1587864, 'spell_dru_starfall_aoe'),
(1587808, 'spell_dru_starfall_aoe'),
(1587812, 'spell_dru_starfall_aoe'),
(1587816, 'spell_dru_starfall_aoe'),
(1587820, 'spell_dru_starfall_aoe');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (-284677, -284664, -284650, -1587884, -1587840, -1587796) AND
    `ScriptName` = 'spell_wcme_b31a_fall_cancel';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-284677, 'spell_wcme_b31a_fall_cancel'),
(-284664, 'spell_wcme_b31a_fall_cancel'),
(-284650, 'spell_wcme_b31a_fall_cancel'),
(-1587884, 'spell_wcme_b31a_fall_cancel'),
(-1587840, 'spell_wcme_b31a_fall_cancel'),
(-1587796, 'spell_wcme_b31a_fall_cancel');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (-284677, -284664) AND
    `ScriptName` = 'spell_wcme_b31a_fall_final_star';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-284677, 'spell_wcme_b31a_fall_final_star'),
(-284664, 'spell_wcme_b31a_fall_final_star');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 983370), ('spell_dbc', 983372), ('spell_dbc',
    983407), ('spell_dbc', 1587841), ('spell_dbc', 1587845), ('spell_dbc', 1587846), ('spell_dbc', 1587847), ('spell_dbc', 1587797), ('spell_dbc',
    1587801), ('spell_dbc', 1587802), ('spell_dbc', 1587803), ('spell_dbc', 1587858);
DELETE FROM `spell_dbc` WHERE `ID` IN (983370, 983372, 983407, 1587841, 1587845, 1587846, 1587847, 1587797, 1587801,
    1587802, 1587803, 1587858);
INSERT INTO `spell_dbc` VALUES
(983370, 0, 0, 0, 0, 128, 1073741828, 1049089, 128, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 69, 60, 60, 0, 0, 0, 0, 0, 0, 3, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 64, 0, 16, 0, 0, 1.2333300113677979, 0.0, 0.0, 120, 0, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 983372, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 80877, 0, 53220, 0, 0, 'Firefall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 8388608, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 68, 0, 0, 0, 0.30000001192092896, 0.0, 0.0, 0, 0),
(983372, 0, 0, 0, 327680, 136, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 8, 0, 0, 0, 101, 0, 69, 60, 60, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, 0, 0.21111099421977997, 0.0, 0.0, 21, 0, 0, 0, 0, 0, 53, 0, 0, 16, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 53220, 0, 0, 'Firefall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 7, 0, 8388608, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 68, 0, 0, 0, 0.12999999523162842, 0.0, 0.0, 0, 0),
(983407, 0, 0, 0, 0, 128, 1073741828, 1049089, 128, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 79, 75, 75, 0, 0, 0, 0, 0, 0, 3, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 64, 0, 54, 0, 0, 0.0, 0.0, 0.0, 385, 0, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 983409, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25244, 0, 63282, 0, 0, 'Frostfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 8388608, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 80, 0, 0, 0, 0.30000001192092896, 0.0, 0.0, 0, 0),
(1587841, 0, 0, 0, 384, 525448, 0, 196608, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 69, 60, 60, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1587850, 0, 0, 0, 0, 0, 22, 0, 0, 15, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 122, 0, 0, 'Frostfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 1500, 0, 7, 0, 0, 256, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1587845, 0, 0, 0, 384, 525448, 0, 196608, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 74, 70, 70, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1587853, 0, 0, 0, 0, 0, 22, 0, 0, 15, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 122, 0, 0, 'Frostfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 1500, 0, 7, 0, 0, 256, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1587846, 0, 0, 0, 384, 525448, 0, 196608, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 79, 75, 75, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1587857, 0, 0, 0, 0, 0, 22, 0, 0, 15, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 122, 0, 0, 'Frostfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 1500, 0, 7, 0, 0, 256, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1587847, 0, 0, 0, 384, 525448, 0, 196608, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 84, 80, 80, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1587861, 0, 0, 0, 0, 0, 22, 0, 0, 15, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 122, 0, 0, 'Frostfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 4', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 1500, 0, 7, 0, 0, 256, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1587797, 0, 0, 0, 384, 525448, 0, 196608, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 69, 60, 60, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1587806, 0, 0, 0, 0, 0, 22, 0, 0, 15, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 62792, 0, 0, 'Shadowfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 1500, 0, 7, 0, 0, 256, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1587801, 0, 0, 0, 384, 525448, 0, 196608, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 74, 70, 70, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1587810, 0, 0, 0, 0, 0, 22, 0, 0, 15, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 62792, 0, 0, 'Shadowfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 1500, 0, 7, 0, 0, 256, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1587802, 0, 0, 0, 384, 525448, 0, 196608, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 79, 75, 75, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1587814, 0, 0, 0, 0, 0, 22, 0, 0, 15, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 62792, 0, 0, 'Shadowfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 1500, 0, 7, 0, 0, 256, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1587803, 0, 0, 0, 384, 525448, 0, 196608, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 84, 80, 80, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1587818, 0, 0, 0, 0, 0, 22, 0, 0, 15, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 62792, 0, 0, 'Shadowfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 4', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 1500, 0, 7, 0, 0, 256, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1587858, 0, 0, 0, 0, 128, 1073741828, 1049089, 128, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 79, 75, 75, 0, 0, 0, 0, 0, 0, 3, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 64, 0, 54, 0, 0, 0.0, 0.0, 0.0, 385, 0, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1587860, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25244, 0, 63282, 0, 0, 'Frostfall', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 8388608, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.30000001192092896, 0.0, 0.0, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (299990, 299952) AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(299990, 0, 200, 'cast', 0, '1120271 1153407 1153408', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Judged Infection: the CoA Judgements (core rule 0/0 lists only the stock ones)'),
(299952, 0, 200, 'cast', 0, '1120271 1153407 1153408', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Judged Retaliation: the CoA Judgements (core rule 0/0 lists only the stock ones)');
