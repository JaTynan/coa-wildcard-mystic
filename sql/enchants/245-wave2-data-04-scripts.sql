-- Fix wave 2, data batch 4 (6 Dec 2026): script bindings for file 243. The rule engine (spell_ascension_mystic_enchant_proc) is
-- the core's own script, listed in wcme_owned as core_script. Bitter Cold (276007) and Victorious Stand (275132) are already bound
-- by the core and are not listed. Safe to run again: 000-reset removes every core_script listed in wcme_owned. Not tested in game:
-- unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 274423),
('core_script', 274426),
('core_script', 274588),
('core_script', 274640),
('core_script', 274980),
('core_script', 274987),
('core_script', 276364);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (274423, 274426, 274588, 274640, 274980, 274987, 276364) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(274423, 'spell_ascension_mystic_enchant_proc'),
(274426, 'spell_ascension_mystic_enchant_proc'),
(274588, 'spell_ascension_mystic_enchant_proc'),
(274640, 'spell_ascension_mystic_enchant_proc'),
(274980, 'spell_ascension_mystic_enchant_proc'),
(274987, 'spell_ascension_mystic_enchant_proc'),
(276364, 'spell_ascension_mystic_enchant_proc');
