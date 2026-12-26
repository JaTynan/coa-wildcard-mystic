-- Mystic Enchants with a damage bonus that the core did not know (test-server retest, 26 Dec 2026). Paraphrased.
-- 1. Five enchants give an ability more damage through two modifier kinds the core ignores (against monsters, against
--    players), so the bonus was missing: Titanic Mutilate (954067, Whirlwind), Total Eclipse (965282, Insect Swarm, Moonfire
--    and Starfall), Ward of Light (977900, Divine Storm), Stormborn (977991, Lightning Shield; its text names no target, so
--    it counts for all) and Storm of Swords (983675, Slam). The part against players counts always; the rest is added
--    against monsters.
-- 2. Four Rare enchants raise an ability's share of attack power through a third kind the core ignores: Double the Pain
--    (979719, Searing Pain), Cryokinesis (979720, Cone of Cold), Don't Make Me Angry (979721, Wrath and Starfire) and Stab
--    in the Dark (979723, Shadow Bolt and Seed of Corruption's explosion). They use the server's own attack power share now,
--    as Preachers Curl (979722, file 468) does.
-- Data only; read at server start. Safe to run again. Replayed on the test server, not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 979719), ('spell_dbc', 979720), ('spell_dbc', 979721), ('spell_dbc', 979723);

DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` IN (250, 251) AND `enchant_spell` IN
    (954067, 965282, 977900, 977991, 983675);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(954067, 2, 250, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 0, 1,
    'WCME: Titanic Mutilate: Whirlwind deals 25 percent more to monsters'),
(965282, 1, 250, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 30, 1,
    'WCME: Total Eclipse: 40 percent more to monsters, with the effect for all'),
(965282, 0, 250, 'damage', '', 0, 1, '', '', '', 0, '', 0, 1,
    'WCME: Total Eclipse: Insect Swarm, Moonfire and Starfall deal 10 percent more to everyone'),
(977900, 1, 250, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 15, 1,
    'WCME: Ward of Light: Divine Storm deals 20 percent more to monsters, with the effect for all'),
(977900, 2, 250, 'damage', '', 0, 1, '', '', '', 0, '', 0, 1,
    'WCME: Ward of Light: Divine Storm deals 5 percent more to everyone'),
(977991, 2, 250, 'damage', '', 0, 1, '', '', '', 0, '', 0, 1,
    'WCME: Stormborn: Lightning Shield deals 75 percent more'),
(983675, 0, 250, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 75, 1,
    'WCME: Storm of Swords: Slam deals 100 percent more to monsters, with rule 251'),
(983675, 0, 251, 'damage', '', 0, 1, '', '', '', 0, '', 25, 1,
    'WCME: Storm of Swords: Slam deals 25 percent more to everyone');

DELETE FROM `spell_dbc` WHERE `ID` IN (979719, 979720, 979721, 979723);
INSERT INTO `spell_dbc` VALUES
(979719, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 19, -9, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 112, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 20032, 3, 0, 3, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 256, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 3592, 0, 0, 'Double the Pain', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(979721, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 19, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 112, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 20032, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2633, 0, 0, 'Don''t Make Me Angry', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(979723, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 14, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 112, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 20032, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 32768, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25418, 0, 0, 'Stab in the Dark', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(979720, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 24, 24, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 112, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 20032, 39, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 512, 0, 0, 512, 0, 0, 0, 0, 0, 0, 0, 2720, 0, 0, 'Cryokinesis', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0);
