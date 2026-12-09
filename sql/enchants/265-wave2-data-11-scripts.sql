-- Fix wave 2, data batch 11 (9 Dec 2026): script bindings for file 263. The Shield Finesse helper (285549) runs the core's rule engine
-- script, which is listed in wcme_owned as core_script. Safe to run again: 000-reset removes every core_script listed in wcme_owned.
-- Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 285549);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (285549) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(285549, 'spell_ascension_mystic_enchant_proc');
