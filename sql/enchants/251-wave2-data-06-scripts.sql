-- Fix wave 2, data batch 6 (6 Dec 2026): script bindings for file 249. The rule engine (spell_ascension_mystic_enchant_proc) is the
-- core's own script, listed in wcme_owned as core_script. Swift Avenger (283422) and Zephyr (284414) are already bound by the core.
-- Safe to run again: 000-reset removes every core_script listed in wcme_owned. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 283302),
('core_script', 284198),
('core_script', 979119),
('core_script', 1586675),
('core_script', 284261),
('core_script', 284269),
('core_script', 979210),
('core_script', 284484),
('core_script', 284396),
('core_script', 1587176);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (283302, 284198, 979119, 1586675, 284261, 284269, 979210, 284484, 284396, 1587176) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283302, 'spell_ascension_mystic_enchant_proc'),
(284198, 'spell_ascension_mystic_enchant_proc'),
(979119, 'spell_ascension_mystic_enchant_proc'),
(1586675, 'spell_ascension_mystic_enchant_proc'),
(284261, 'spell_ascension_mystic_enchant_proc'),
(284269, 'spell_ascension_mystic_enchant_proc'),
(979210, 'spell_ascension_mystic_enchant_proc'),
(284484, 'spell_ascension_mystic_enchant_proc'),
(284396, 'spell_ascension_mystic_enchant_proc'),
(1587176, 'spell_ascension_mystic_enchant_proc');
