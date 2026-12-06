-- Fix wave 2, data batch 3 (6 Dec 2026): script bindings for file 239. The rule engine (spell_ascension_mystic_enchant_proc)
-- and the Vindication check (aura_wildcard_vindication) are the core's own scripts and listed in wcme_owned as core_script;
-- the action table (spell_wcme_enchant_action) has been in every build since build6. Safe to run again: 000-reset removes
-- every spell_wcme_ binding and every core_script listed in wcme_owned (it names aura_wildcard_vindication since this file).
-- Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 275865),
('core_script', 271206),
('core_script', 272809),
('core_script', 273750),
('core_script', 272762),
('core_script', 272360),
('core_script', 274421),
('core_script', 272728),
('core_script', 9452),
('core_script', 26016);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (275865, 271206, 272809, 273750, 272762, 272360, 274421, 272728, 271985, 276308, 9452, 26016) AND (`ScriptName` LIKE 'spell\_wcme\_%' OR `ScriptName` IN ('spell_ascension_mystic_enchant_proc', 'aura_wildcard_vindication'));
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(275865, 'spell_ascension_mystic_enchant_proc'),
(271206, 'spell_ascension_mystic_enchant_proc'),
(272809, 'spell_ascension_mystic_enchant_proc'),
(273750, 'spell_ascension_mystic_enchant_proc'),
(272762, 'spell_ascension_mystic_enchant_proc'),
(272360, 'spell_ascension_mystic_enchant_proc'),
(274421, 'spell_ascension_mystic_enchant_proc'),
(272728, 'spell_ascension_mystic_enchant_proc'),
(271985, 'spell_wcme_enchant_action'),
(276308, 'spell_wcme_enchant_action'),
(9452, 'aura_wildcard_vindication'),
(26016, 'aura_wildcard_vindication');
