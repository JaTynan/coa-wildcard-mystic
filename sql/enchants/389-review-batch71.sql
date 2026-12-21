-- Ability review batch 71 (21 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text. Data only, live at the
-- next start (no build needed).
-- 1. Flash Heal (ability 40128, ranks 2061, 9472, 9473, 9474, 10915, 10916, 10917, 25233, 25235, 48070, 48071): the
--    text adds 7.2% of attack power to every rank's heal. Wave 1 (file 221) set it on the first rank's row only, but the
--    core ships its own row for each rank, so ranks 2-11 still got no attack power share. Their rows now carry it.
--    The spell power share stays the core's 0.8057 (wave 1's open question for James, the same pattern as Power Word:
--    Shield's ruling). The core's rows for ranks 2-11 are put back by 000-reset (restore line added there).
--    Rank 1 stays with file 221.
-- Power Word: Shield (40002), Circle of Healing (40840) and Sinister Strike (40109): checked, already working; no
-- rows here. Poison Mastery (42435): item 2 below; its poisons' 2-hour duration is batch 71 group B's C++.
-- Safe to run again: 000-reset removes owned spell_bonus_data rows and restores the core's; this file deletes its own
-- rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 9472), ('spell_bonus_data', 9473),
    ('spell_bonus_data', 9474), ('spell_bonus_data', 10915), ('spell_bonus_data', 10916),
    ('spell_bonus_data', 10917), ('spell_bonus_data', 25233), ('spell_bonus_data', 25235),
    ('spell_bonus_data', 48070), ('spell_bonus_data', 48071);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (9472, 9473, 9474, 10915, 10916, 10917, 25233, 25235, 48070, 48071);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(9472, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 2 (text: 7.2% of attack power)'),
(9473, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 3 (text: 7.2% of attack power)'),
(9474, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 4 (text: 7.2% of attack power)'),
(10915, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 5 (text: 7.2% of attack power)'),
(10916, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 6 (text: 7.2% of attack power)'),
(10917, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 7 (text: 7.2% of attack power)'),
(25233, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 8 (text: 7.2% of attack power)'),
(25235, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 9 (text: 7.2% of attack power)'),
(48070, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 10 (text: 7.2% of attack power)'),
(48071, 0.8057, 0, 0.072, 0, 'WCME: Priest - Flash Heal rank 11 (text: 7.2% of attack power)');

-- 2. Poison Mastery (talent 42435): the poisons it teaches (Instant 208679, Deadly 202823, Wound 2013219) and their
--    higher ranks (the @req copies 208686 ... 2057978) each name an attack power share in their own text, lower
--    than the core's rows for the shared proc spells: Instant 6% per hit (core 10%), Deadly 6% over its 4 ticks for
--    ranks 1-7 (core 3% a tick = 12%), Wound 1.2% per hit (core 4%). The tooltip wins, so those rows now carry the
--    text's shares. Deadly ranks 8-9 (57969, 57970) keep the core's 3% a tick: their copies' text (2057972,
--    2057973) says 12% over the duration. The stock item poisons (Rogue-only items) share these proc spells; their
--    text says 10% / 12% for Instant and Deadly and 1.2% for Wound. 000-reset puts the core's rows back.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 8680), ('spell_bonus_data', 8685),
    ('spell_bonus_data', 8689), ('spell_bonus_data', 11335), ('spell_bonus_data', 11336),
    ('spell_bonus_data', 11337), ('spell_bonus_data', 26890), ('spell_bonus_data', 57964),
    ('spell_bonus_data', 57965), ('spell_bonus_data', 2818), ('spell_bonus_data', 2819), ('spell_bonus_data', 11353),
    ('spell_bonus_data', 11354), ('spell_bonus_data', 25349), ('spell_bonus_data', 26968),
    ('spell_bonus_data', 27187), ('spell_bonus_data', 13218), ('spell_bonus_data', 13222),
    ('spell_bonus_data', 13223), ('spell_bonus_data', 13224), ('spell_bonus_data', 27189),
    ('spell_bonus_data', 57974), ('spell_bonus_data', 57975);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (8680, 8685, 8689, 11335, 11336, 11337, 26890, 57964, 57965, 2818,
    2819, 11353, 11354, 25349, 26968, 27187, 13218, 13222, 13223, 13224, 27189, 57974, 57975);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(8680, 0, 0, 0.06, 0, 'WCME: Rogue - Instant Poison rank 1 (text: 6% of attack power)'),
(8685, 0, 0, 0.06, 0, 'WCME: Rogue - Instant Poison rank 2 (text: 6% of attack power)'),
(8689, 0, 0, 0.06, 0, 'WCME: Rogue - Instant Poison rank 3 (text: 6% of attack power)'),
(11335, 0, 0, 0.06, 0, 'WCME: Rogue - Instant Poison rank 4 (text: 6% of attack power)'),
(11336, 0, 0, 0.06, 0, 'WCME: Rogue - Instant Poison rank 5 (text: 6% of attack power)'),
(11337, 0, 0, 0.06, 0, 'WCME: Rogue - Instant Poison rank 6 (text: 6% of attack power)'),
(26890, 0, 0, 0.06, 0, 'WCME: Rogue - Instant Poison rank 7 (text: 6% of attack power)'),
(57964, 0, 0, 0.06, 0, 'WCME: Rogue - Instant Poison rank 8 (text: 6% of attack power)'),
(57965, 0, 0, 0.06, 0, 'WCME: Rogue - Instant Poison rank 9 (text: 6% of attack power)'),
(2818, 0, 0, 0, 0.015, 'WCME: Rogue - Deadly Poison rank 1 (text: 6% of attack power over 4 ticks)'),
(2819, 0, 0, 0, 0.015, 'WCME: Rogue - Deadly Poison rank 2 (text: 6% of attack power over 4 ticks)'),
(11353, 0, 0, 0, 0.015, 'WCME: Rogue - Deadly Poison rank 3 (text: 6% of attack power over 4 ticks)'),
(11354, 0, 0, 0, 0.015, 'WCME: Rogue - Deadly Poison rank 4 (text: 6% of attack power over 4 ticks)'),
(25349, 0, 0, 0, 0.015, 'WCME: Rogue - Deadly Poison rank 5 (text: 6% of attack power over 4 ticks)'),
(26968, 0, 0, 0, 0.015, 'WCME: Rogue - Deadly Poison rank 6 (text: 6% of attack power over 4 ticks)'),
(27187, 0, 0, 0, 0.015, 'WCME: Rogue - Deadly Poison rank 7 (text: 6% of attack power over 4 ticks)'),
(13218, 0, 0, 0.012, 0, 'WCME: Rogue - Wound Poison rank 1 (text: 1.2% of attack power)'),
(13222, 0, 0, 0.012, 0, 'WCME: Rogue - Wound Poison rank 2 (text: 1.2% of attack power)'),
(13223, 0, 0, 0.012, 0, 'WCME: Rogue - Wound Poison rank 3 (text: 1.2% of attack power)'),
(13224, 0, 0, 0.012, 0, 'WCME: Rogue - Wound Poison rank 4 (text: 1.2% of attack power)'),
(27189, 0, 0, 0.012, 0, 'WCME: Rogue - Wound Poison rank 5 (text: 1.2% of attack power)'),
(57974, 0, 0, 0.012, 0, 'WCME: Rogue - Wound Poison rank 6 (text: 1.2% of attack power)'),
(57975, 0, 0, 0.012, 0, 'WCME: Rogue - Wound Poison rank 7 (text: 1.2% of attack power)');
