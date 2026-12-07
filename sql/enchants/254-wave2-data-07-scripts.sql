-- Fix wave 2, data batch 7 (6 Dec 2026): script bindings for file 252. The rule engine (spell_ascension_mystic_enchant_proc) and the
-- Bloodbath bleed script (aura_ascension_wildcard_bloodbath_damage) are the core's own scripts, listed in wcme_owned as core_script.
-- Blood Hunting (285068) is already bound by the core. Safe to run again: 000-reset removes every core_script listed in wcme_owned.
-- Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 284690),
('core_script', 284794),
('core_script', 982670),
('core_script', 1588133),
('core_script', 284979),
('core_script', 982875),
('core_script', 1588604),
('core_script', 1588872),
('core_script', 1589742),
('core_script', 997031),
('core_script', 285729),
('core_script', 286316),
('core_script', 984376),
('core_script', 286325),
('core_script', 984380),
('core_script', 901020),
('core_script', 901021),
('core_script', 901022),
('core_script', 901023);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (284690, 284794, 982670, 1588133, 284979, 982875, 1588604, 1588872, 1589742, 997031, 285729, 286316, 984376, 286325, 984380) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (901020, 901021, 901022, 901023) AND `ScriptName` = 'aura_ascension_wildcard_bloodbath_damage';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(284690, 'spell_ascension_mystic_enchant_proc'),
(284794, 'spell_ascension_mystic_enchant_proc'),
(982670, 'spell_ascension_mystic_enchant_proc'),
(1588133, 'spell_ascension_mystic_enchant_proc'),
(284979, 'spell_ascension_mystic_enchant_proc'),
(982875, 'spell_ascension_mystic_enchant_proc'),
(1588604, 'spell_ascension_mystic_enchant_proc'),
(1588872, 'spell_ascension_mystic_enchant_proc'),
(1589742, 'spell_ascension_mystic_enchant_proc'),
(997031, 'spell_ascension_mystic_enchant_proc'),
(285729, 'spell_ascension_mystic_enchant_proc'),
(286316, 'spell_ascension_mystic_enchant_proc'),
(984376, 'spell_ascension_mystic_enchant_proc'),
(286325, 'spell_ascension_mystic_enchant_proc'),
(984380, 'spell_ascension_mystic_enchant_proc'),
(901020, 'aura_ascension_wildcard_bloodbath_damage'),
(901021, 'aura_ascension_wildcard_bloodbath_damage'),
(901022, 'aura_ascension_wildcard_bloodbath_damage'),
(901023, 'aura_ascension_wildcard_bloodbath_damage');
