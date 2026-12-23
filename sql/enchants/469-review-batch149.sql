-- Ability review batch 149 (25 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 149, group A (25 Dec 2026): priest talents, Spell Warding to Mind Blast. Paraphrased; no tooltip
-- text.
-- 1. Darkness (40454): the CoA copy (1115259, 1115307 to 1115310) raised a list of priest spells only; its text says all of
--    your Shadow spell damage, as the other copies do. Every Shadow spell counts now.
-- 2. Dispersion (40912; 47585 and CoA 1147585): the regeneration (60069, 1160069) paid the power of the bar you were
--    showing, so energy or rage in a druid form. It always pays mana now.
-- 3. Improved Mind Blast (40458): the Mystic Enchant 1315316 knew the CoA Shadowform only; the stock one counts too.
--    Its chance is 100 percent, as written, and no longer cut to the client's 20.
-- 4. Improved Spirit Tap (40933): the stock talent (15337, 15338) counts every direct Shadow spell, not a priest list, and
--    its critical strike rating (49694, 59000) counts for melee and ranged attacks as well as spells. The Mystic Enchant
--    1315338 had no proc row, so any harmful spell hit set it off; it now needs a critical hit of its own three spells.
-- 5. Mind Blast (40204): Endless Void (1180580) counted the CoA Mind Blast only, and lengthened only the CoA Void Eruption's
--    buff (2110185); the stock ones (760185) count too. Echoing Shadows (1181250) gave its Shadow Orb for the CoA Shadow
--    Word: Pain, Devouring Plague and Vampiric Touch only. Dark and Holy Power Well (1582884, 1582800) knew the CoA spells
--    of a few classes only, as the three mage ones did before file 460: every damaging cast of the school counts now, one
--    roll per cast, and the free cast (1582885, 1582801) pays for one spell; it made everything of the other schools free
--    for 10 seconds.
-- Spell Warding (40449), Spiritual Guidance (40443), Improved Psychic Scream (40465) and Improved Shadow Word: Pain (40459)
-- were right.
-- Live at the next start: everything above, except that Improved Spirit Tap goes on counting only the stock Mind Blast,
-- Shadow Word: Death and Mind Flay until the build. Needs the build: the CoA versions of those spells and other classes'
-- Shadow spells for Improved Spirit Tap, and its use of the CoA Spirit Tap; the second chance for Mind Trauma leaving
-- (CoA Improved Mind Blast); the CoA Vampiric Embrace (1115286) healing the party for a quarter, from any single-target
-- Shadow spell and without a limit; the CoA Dispersion showing itself on a mount; a Dark or Holy
-- Power Well's free cast being free while something else raises costs.
-- Safe to run again: 000-reset removes the owned rows and puts back the core's; this file deletes its own rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 1115259), ('spell_dbc', 1115307), ('spell_dbc', 1115308), ('spell_dbc', 1115309), ('spell_dbc', 1115310),
('spell_dbc', 60069), ('spell_dbc', 1160069), ('spell_dbc', 49694), ('spell_dbc', 59000),
('spell_proc', -15337), ('spell_proc', 1315338), ('core_script', 1315338),
('spell_dbc', 1180581), ('spell_proc', 1582801), ('spell_proc', 1582885), ('spell_proc', 1315316);

-- 1, 2, 4 and 5: whole client rows with only the named change.
DELETE FROM `spell_dbc` WHERE `ID` IN (1115259, 1115307, 1115308, 1115309, 1115310, 60069, 1160069, 49694, 59000,
    1180581);
INSERT INTO `spell_dbc` VALUES
(1115259, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 79, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 164, 0, 0, 'Darkness', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1115307, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 79, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 164, 0, 0, 'Darkness', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1115308, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 79, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 164, 0, 0, 'Darkness', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1115309, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 79, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 164, 0, 0, 'Darkness', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1115310, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 9, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 79, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 164, 0, 0, 'Darkness', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(60069, 0, 0, 0, 2164523152, 131104, 0, 0, 0, 0, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 60, 60, 32, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 21, 0, 0, 1000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2875, 0, 0, 'Dispersion', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1160069, 0, 0, 0, 17039504, 131104, 0, 0, 0, 0, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 60, 60, 32, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 21, 0, 0, 1000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2875, 0, 0, 'Dispersion', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712172, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 262144, 1024, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(49694, 0, 0, 0, 134283520, 268435456, 524288, 0, 0, 0, 0, 0, 134217728, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 4, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1792, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 152, 0, 0, 'Improved Spirit Tap', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 4096, 1024, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(59000, 0, 0, 0, 134283520, 268435456, 524288, 0, 0, 0, 0, 0, 134217728, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 9, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1792, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 152, 0, 0, 'Improved Spirit Tap', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 4096, 1024, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(1180581, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 177, 177, 0, 1, 1, 1, 0.0, 0.0, 0.0, 4999, 4999, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 2110185, 760185, 0, 1, 1, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Endless Void', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 3: the core's row of 1315316 names no chance, so the client's 20 percent was rolled before the rule's 100.
-- 5: a Power Well's free cast is used up by the next spell of another school, as file 460 does it.
-- 4: any critical direct Shadow spell of yours for the stock talent (item effects left out); Mind Blast, Shadow Word: Death
-- and Mind Flay for the Mystic Enchant, as the CoA talent's core row.
DELETE FROM `spell_proc` WHERE `SpellId` IN (-15337, 15337, 15338, 1315338, 1582801, 1582885, 1315316);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-15337, 32, 0, 0, 0, 0, 0x10000, 0x1, 0x2, 0x2, 0x102, 0, 0, 0, 0, 0),
(1315338, 0, 6, 0x802000, 0x2, 0, 0x10000, 0x1, 0x2, 0x2, 0x2, 0, 0, 0, 0, 0),
(1315316, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 100, 0, 0),
(1582801, 125, 0, 0, 0, 0, 87376, 0, 1, 0, 4, 0, 0, 100, 0, 1),
(1582885, 95, 0, 0, 0, 0, 87376, 0, 1, 0, 4, 0, 0, 100, 0, 1);

DELETE FROM `spell_script_names` WHERE `spell_id` = 1315338 AND `ScriptName` = 'spell_pri_improved_spirit_tap';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (1315338, 'spell_pri_improved_spirit_tap');

-- 5: only casts that deal damage set a Power Well off, and a spell that was paid for does not use up the free cast (both
-- scripts are in patch 55 since batches 90 and 140).
DELETE FROM `spell_script_names` WHERE (`spell_id`, `ScriptName`) IN ((1582800, 'spell_wcme_b90b_stay_frosty'),
    (1582884, 'spell_wcme_b90b_stay_frosty'), (1582801, 'spell_wcme_b140a_free_cast'),
    (1582885, 'spell_wcme_b140a_free_cast'));
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1582800, 'spell_wcme_b90b_stay_frosty'),
(1582884, 'spell_wcme_b90b_stay_frosty'),
(1582801, 'spell_wcme_b140a_free_cast'),
(1582885, 'spell_wcme_b140a_free_cast');

-- 5: the core's own Power Well rules roll once per target hit; they count casts now. 000-reset puts them back.
UPDATE `coa_mystic_enchant_proc` SET `event` = 'cast',
    `trigger_spells` = CASE `enchant_spell` WHEN 1582800 THEN '1582801' ELSE '1582885' END
    WHERE `enchant_spell` IN (1582800, 1582884) AND `effect` = 0 AND `rule` = 0;

-- 3 and 5: the versions that the core's own rules of each enchant leave out.
DELETE FROM `coa_mystic_enchant_proc` WHERE (`enchant_spell`, `effect`, `rule`) IN ((1315316, 2, 200), (1180580, 0, 200),
    (1181250, 0, 200), (1582800, 0, 240), (1582884, 0, 240));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1315316, 2, 200, 'damage', 0, '8092 8102 8103 8104 8105 8106 10945 10946 10947 25372 25375 48126 48127 1108092 1108102 1108103 1108104 1108105 1108106 1110945 1110946 1110947 1125372 1125375 1148126 1148127',
    100, 0, '15473', '', '', '', '', 0, 0, 'WCME: Improved Mind Blast: Mind Trauma in the stock Shadowform too'),
(1180580, 0, 200, 'cast', 0, '8092 8102 8103 8104 8105 8106 10945 10946 10947 25372 25375 48126 48127',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Endless Void: the stock Mind Blast too'),
(1181250, 0, 200, 'cast', 0, CONCAT('589 594 970 992 2767 10892 10893 10894 25367 25368 27605 48124 48125 ',
    '2944 19276 19277 19278 19279 19280 25467 48299 48300 34914 34916 34917 34918 48159 48160 64085'),
    100, 0, '', '', '', '', '1544912', 0, 0,
    'WCME: Echoing Shadows: the stock Shadow Word: Pain, Devouring Plague and Vampiric Touch too'),
(1582800, 0, 240, 'cast', 2, '', 100, 0, '', '', '', '', '1582801', 0, 0,
    'WCME: Holy Power Well: every damaging Holy spell'),
(1582884, 0, 240, 'cast', 32, '', 100, 0, '', '', '', '', '1582885', 0, 0,
    'WCME: Dark Power Well: every damaging Shadow spell');

-- Part B
-- Ability review batch 149, group B (25 Dec 2026): priest Shadow, Mind Soothe to Spirit Tap. Paraphrased; no tooltip text.
-- 1. Psychic Scream (40205): Incessant Screams (290190) knew the stock ranks only; the CoA ones set it off too. Chaotic
--    Scream (982126: Chaos Bolt hits harder on a target under your Psychic Scream) did nothing.
-- 2. Shadow Word: Pain (40042): Psychic Infusion (1180990) knew the CoA ranks only on its target. Pain and Punishment
--    (982117), Dark Torment (982118), Black Blood (982119), Rot the Blood (982133) and the critical strike part of Light
--    and Shadow (1180840) did nothing: the core has no rule for them.
-- 3. Shadowfiend (40271; helpers 34650, 1134650): its mana was lost while you were in a form or stance that shows energy,
--    rage or runic power. It always arrives now. Madness of the Old Gods (1571378) knew the CoA Shadowfiend only.
-- 4. Spirit Tap (40456): the stock buff (15271) says that it does not stack with similar effects, but it stacked with the
--    CoA Spirit Tap (1115271) and the CoA Improved Spirit Tap (1149694, 1159000). The strongest counts now. Shadow Reserves
--    (1180670, buff 1180671) came from any kill, with or without Spirit Tap; it now lasts exactly as long as Spirit Tap.
-- Mind Soothe (40028) and Silence (40464) were right. Shadow Protection (40073) needs a text only (client patch).
-- Live at the next start: everything above. Needs the build: Shadow Focus (40455) for every Shadow spell and mana only,
-- Shadow Weaving (40453) for the Shadow spells it missed, Shadowform (40463) refusing the CoA healing spells, and the 35%
-- less mana of the Epic Endless Void (81156).
-- Safe to run again: 000-reset removes the owned rows and puts back the core's; this file deletes its own rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 34650), ('spell_dbc', 1134650), ('spell_dbc', 1180671), ('aura_link', 1180670);

-- 3 and 4: whole client rows with only the named change (AttributesEx7 0x10000; no end of its own).
DELETE FROM `spell_dbc` WHERE `ID` IN (34650, 1134650, 1180671);
INSERT INTO `spell_dbc` VALUES
(34650, 0, 0, 0, 0, 0, 524292, 262144, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 137, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 4, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8226, 0, 1942, 0, 0, 'Mana Leech', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(1134650, 0, 0, 0, 0, 0, 524292, 0, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 137, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 4, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8226, 0, 1942, 0, 0, 'Mana Leech', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(1180671, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 15, 15, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -51, 9, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 33587200, 0, 0, 33587200, 0, 0, 0, 0, 0, 0, 0, 3501, 0, 0, 'Shadow Reserves', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 4: Shadow Reserves follows Spirit Tap; the core's rule for any kill is switched off (000-reset puts it back).
UPDATE `coa_mystic_enchant_proc` SET `chance` = 0 WHERE `enchant_spell` = 1180670 AND `effect` = 0 AND `rule` = 0;
DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 1180670;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1180670, '15271 1115271', 1180671, 'WCME: Shadow Reserves: with either Spirit Tap');

-- 1, 2 and 3: the versions the core's rules do not list.
DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 214 AND `enchant_spell` IN (290190, 1180990, 1571378);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(290190, 0, 214, 'cast', 0, '1108122 1108124 1110888 1110890', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Incessant Screams: the CoA Psychic Scream'),
(1180990, 0, 214, 'hit', 0,
    '8122 8124 10888 10890 15398 27610 290192 304278 1108122 1108124 1110888 1110890 1115398 1127610', 100, 0, '',
    '589 594 970 992 2767 10892 10893 10894 25367 25368 27605 48124 48125', '', '', '', 0, 0,
    'WCME: Psychic Infusion: the stock Shadow Word: Pain on the target'),
(1571378, 1, 214, 'cast', 0, '34433', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Madness of the Old Gods: the stock Shadowfiend');

-- 1 and 2: the enchants that did nothing. The amount is the enchant's own, times its stacks. Rot the Blood lists its spells
-- (Shadow Word: Gore uses the modifiers of Shadow Word: Pain): its class mask also reaches most other priest spells.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` = 240 AND `enchant_spell` IN (982117, 982118, 982119, 982126, 982133, 1180840);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(982117, 0, 240, 'damage', '', 0, 1, '',
    '589 594 970 992 2767 10892 10893 10894 25367 25368 27605 48124 48125 143039 144836 370390 372187 750606 975194 1100589 1100594 1100970 1100992 1102767 1110892 1110893 1110894 1125367 1125368 1127605 1148124 1148125 1401089 1401094 1401470 1401492 1403267 1411394',
    '', 0, '', 0, 1, 'WCME: Pain and Punishment: Wrath on a target with your Shadow Word: Pain'),
(982118, 0, 240, 'damage', '3674 3675 63668 63669 63670 63671 63672 284130 286270 286388 965696 1103674 1163668 1163669 1163670 1163671 1163672 1590876', 0, 0, '',
    '589 594 970 992 2767 10892 10893 10894 25367 25368 27605 48124 48125 143039 144836 370390 372187 750606 975194 1100589 1100594 1100970 1100992 1102767 1110892 1110893 1110894 1125367 1125368 1127605 1148124 1148125 1401089 1401094 1401470 1401492 1403267 1411394',
    '', 0, '', 0, 1, 'WCME: Dark Torment: Black Arrow on a target with your Shadow Word: Pain'),
(982119, 0, 240, 'damage', '16511 16512 17347 17348 26864 48660 102229 1116511 1117347 1117348 1126864 1148660 1216511', 0, 0, '',
    '589 594 970 992 2767 10892 10893 10894 25367 25368 27605 48124 48125 143039 144836 370390 372187 750606 975194 1100589 1100594 1100970 1100992 1102767 1110892 1110893 1110894 1125367 1125368 1127605 1148124 1148125 1401089 1401094 1401470 1401492 1403267 1411394',
    '', 0, '', 0, 1, 'WCME: Black Blood: Hemorrhage on a target with your Shadow Word: Pain'),
(982126, 0, 240, 'damage', '', 0, 1, '',
    '8122 8124 10888 10890 27610 290192 1108122 1108124 1110888 1110890 1127610',
    '', 0, '', 0, 1, 'WCME: Chaotic Scream: Chaos Bolt on a target with your Psychic Scream'),
(982133, 0, 240, 'damage', '589 594 970 992 2767 10892 10893 10894 25367 25368 27605 48124 48125 143039 144836 285052 285053 285054 285055 285056 285057 285058 285059 285060 285061 285062 285063 370390 372187 750606 975194 983021 983022 983023 983024 983025 983026 983027 983028 983029 983030 983031 983032 1100589 1100594 1100970 1100992 1102767 1110892 1110893 1110894 1125367 1125368 1127605 1148124 1148125 1401089 1401094 1401470 1401492 1403267 1411394 1588841 1588842 1588843 1588844 1588845 1588846 1588847 1588848 1588849 1588850 1588851 1588852', 0, 0, '',
    '1943 8639 8640 11273 11274 11275 14874 14903 15583 26867 48671 48672 156943 384294 1101943 1108639 1108640 1111273 1111274 1111275 1114874 1114903 1115583 1126867 1148671 1148672',
    '', 0, '', 0, 1, 'WCME: Rot the Blood: Shadow Word: Pain on a target with your Rupture'),
(1180840, 0, 240, 'crit', '', 0, 1, '',
    '589 594 970 992 2767 10892 10893 10894 25367 25368 27605 48124 48125 93824 143039 144836 370390 372187 750606 975194 1100589 1100594 1100970 1100992 1102767 1110892 1110893 1110894 1125367 1125368 1127605 1148124 1148125 1401089 1401094 1401470 1401492 1403267 1411394',
    '', 0, '', 0, 1, 'WCME: Light and Shadow: Smite critical strikes on a target with your Shadow Word: Pain');

-- 4: Spirit Tap and similar effects: the strongest counts (rule 4). Both groups hold first ranks.
DELETE FROM `spell_group` WHERE `id` IN (2191700, 2191701);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2191700, 15271), (2191700, 1115271), (2191701, 15271), (2191701, 1149694);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2191700, 2191701);
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2191700, 4, 'Spirit Tap: stock and CoA'),
(2191701, 4, 'Spirit Tap (stock) and Improved Spirit Tap (CoA)');
