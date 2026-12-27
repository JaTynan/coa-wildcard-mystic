-- Three Legendary enchants cut after the full check of every ability, talent and enchant (27 Dec 2026). The other cuts
-- are in 496-balance-numbers.sql (client-patch/tuning_rows.py) and in the files that own each spell's power shares.
-- 1. Hoplite (978217): Shield Strike, every rank, deals 40% less. The learnable
--    ability of the same name (274264) is another spell and keeps its numbers.
-- 2. Battle Fervor (84459): Victory Rush and Battle Charge deal 55% less, only while you have the enchant.
-- 3. Molten Earth (965308, the pool of 965307): 70% less. The spell had no row, so the server used the 24.3% and 8.3% of
--    spell power in its own data; now 7.3% on impact and 2.5% a tick. Its growth per level is in file 496.
-- Data only, read when the server starts. Safe to run again: 000-reset removes the rows first. Not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 965308);

DELETE FROM `spell_bonus_data` WHERE `entry` = 965308;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(965308, 0.073, 0.025, 0, 0, 'WCME: Molten Earth (Legendary)');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` BETWEEN 250 AND 253 AND `enchant_spell` IN (978217, 84459);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(978217, 0, 250, 'damage', '978533 978901 978902 978903 978904 978905 978906 978907', 0, 0, '', '', '', 0, '', -40, 1,
    'WCME: Hoplite: Shield Strike deals 40% less, for balance'),
(84459, 1, 250, 'damage', '34428 1134428', 0, 0, '', '', '', 0, '', -55, 1,
    'WCME: Battle Fervor: Victory Rush deals 55% less, for balance'),
(84459, 1, 251, 'damage',
    '270693 983875 984545 984546 984547 984548 984549 984550 984551 984552 1567864', 0, 0, '', '', '', 0, '', -55, 1,
    'WCME: Battle Fervor: Battle Charge deals 55% less, for balance');
