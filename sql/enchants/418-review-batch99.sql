-- Ability review batch 99 (22 Dec 2026): ten Paladin abilities and talents. Paraphrased; no tooltip text.
-- 1. Blessing of Sanctuary (42109; 20911, 25899): the Strength and Stamina part pointed at the caster, so a blessed ally never
--    got it. It now sits on the hidden buff that carries the 3 percent damage cut (67480), which the core script puts on
--    everyone the blessing reaches and takes off with it. That buff is already in the core's highest-only group with
--    Blessing of Kings (1038), so the two do not add up, whoever cast them. The mana return (57319) was refused while
--    your own bar showed rage or energy (warrior stances, Bear and Cat Form): it now counts in every form. The part that
--    lets it start in those forms is code (patch 55) and comes with the next build. The rest is live at the next start.
-- 2. Illumination (40664): the mana (20272) was refused in the same forms; live at the next start. Its Mystic Enchant
--    (1320215) had nothing behind it and gave no mana. It is bound to the talent's script under a name of its own
--    (spell_wcme_b99_illumination_enchant) that only the next build knows, because its text says it is idle while any
--    rank of the talent is known and that check is in the build. Until then it gives nothing, as before.
-- 3. Spiritual Attunement (41042): the mana spell (31786) had the same fault with forms. Its Mystic Enchant (965377) already
--    works: the core copies the talent's script and trigger to it. The two rows below only write that down. Live at the
--    next start.
-- 4. Eye for an Eye (40685): the Mystic Enchant (1325988) did nothing. Same rule as Illumination: bound to
--    spell_wcme_b99_eye_enchant, works with the next build, idle while any rank of the talent is known.
-- 5. Execution Sentence (42025), the Legendary Mystic Enchant (1398216, teaches 2304817 and its ranks): only the damage over
--    time worked. With the next build (patch 55) the final burst lands when it ends or is dispelled, 20% of your damage
--    to the target meanwhile is stored and released with it (helper 1192060, new, server only: no critical strike, no
--    further bonuses), and Judgement on that target has half its cooldown. The normal version (954817) already worked.
-- 6. Divinity (40658): the talent is unchanged. Its Mystic Enchant (1363650) added its 5 percent healing done to the talent,
--    though its text says it is idle while the talent is known. With the next build (spell_wcme_b99_divinity_enchant) it is.
-- Holy Shock, Crusader Strike, Divine Purpose and Divine Storm: no change.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 20911), ('spell_dbc', 25899), ('spell_dbc', 57319), ('spell_dbc', 20272), ('spell_dbc', 31786),
    ('spell_dbc', 1192060), ('spell_dbc', 67480),
    ('spell_proc', 1320215), ('spell_proc', 965377), ('spell_proc', 1325988), ('spell_proc', 1398216),
    ('core_script', 965377);

DELETE FROM `spell_dbc` WHERE `ID` IN (20911, 25899, 67480, 57319, 20272, 31786, 1192060);
INSERT INTO `spell_dbc` VALUES
(20911, 0, 1, 0, 327680, 0, 0, 67108864, 0, 0, 67108864, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 40, 100, 0, 0, 22, 22, 30, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 21, 0, 0, 33, 0, 0, 27, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7323, 0, 19, 0, 0, 'Blessing of Sanctuary', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1000, 0, 10, 268435456, 0, 0, 10, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(25899, 0, 1, 0, 327680, 0, 0, 67108864, 0, 0, 67108864, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 40, 100, 0, 0, 60, 60, 42, 0, 0, 0, 0, 0, 5, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 56, 0, 0, 0, 0, 0, 12, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7323, 0, 1804, 0, 0, 'Greater Blessing of Sanctuary', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 14, 133, 1000, 0, 10, 268435456, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(67480, 0, 0, 0, 134545792, 0, 0, 0, 0, 0, 67108864, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 30, 30, 42, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -4, 9, 9, 0, 0, 0, 21, 21, 21, 0, 0, 0, 0, 0, 0, 87, 137, 137, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 2, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19, 0, 0, 'Blessing of Sanctuary', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(57319, 0, 0, 0, 537133056, 1024, 536870912, 1073741824, 128, 0, 0, 268500992, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 166, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5560, 0, 206, 0, 0, 'Blessing of Sanctuary', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(20272, 0, 0, 0, 134217728, 0, 0, 196608, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 30, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 54, 0, 241, 0, 0, 'Illumination', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(31786, 0, 0, 0, 688128000, 1024, 0, 33554432, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 30, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5560, 0, 1949, 0, 0, 'Spiritual Attunement', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1192060, 0, 0, 0, 0, 0, 1610612740, 537198592, 256, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 111823, 0, 25178, 0, 0, 'Execution Sentence', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- The three enchants trigger as the talents do (the rows of 1320215 and 1325988 do nothing without their scripts);
-- 1398216 counts any damage you deal (the script stores it).
DELETE FROM `spell_proc` WHERE `SpellId` IN (1320215, 965377, 1325988, 1398216);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1320215, 0, 10, 3221225472, 65536, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0),
(965377, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0),
(1325988, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0, 0),
(1398216, 0, 0, 0, 0, 0, 332116, 1, 2, 0, 2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 965377 AND `ScriptName` = 'spell_pal_spiritual_attunement';
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b99_sentence_burst', 'spell_wcme_b99_sentence_store',
    'spell_wcme_b99_judgement_sentence', 'spell_wcme_b99_illumination_enchant', 'spell_wcme_b99_eye_enchant',
    'spell_wcme_b99_divinity_enchant');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1320215, 'spell_wcme_b99_illumination_enchant'),
(965377, 'spell_pal_spiritual_attunement'),
(1325988, 'spell_wcme_b99_eye_enchant'),
(1363650, 'spell_wcme_b99_divinity_enchant'),
(1398216, 'spell_wcme_b99_sentence_store'),
(2304818, 'spell_wcme_b99_sentence_burst'),
(2304979, 'spell_wcme_b99_sentence_burst'),
(2304980, 'spell_wcme_b99_sentence_burst'),
(2304981, 'spell_wcme_b99_sentence_burst'),
(2304982, 'spell_wcme_b99_sentence_burst'),
(2304983, 'spell_wcme_b99_sentence_burst'),
(2304984, 'spell_wcme_b99_sentence_burst'),
(2304990, 'spell_wcme_b99_sentence_burst'),
(20271, 'spell_wcme_b99_judgement_sentence'),
(53407, 'spell_wcme_b99_judgement_sentence'),
(53408, 'spell_wcme_b99_judgement_sentence'),
(1120271, 'spell_wcme_b99_judgement_sentence'),
(1153407, 'spell_wcme_b99_judgement_sentence'),
(1153408, 'spell_wcme_b99_judgement_sentence');
