-- Fix wave 2, data batch 1 (4 Dec 2026): script bindings for file 234. A Quick Death (283565) runs the action table
-- (spell_wcme_enchant_action, every build since build6); Blast Wave Arsenal (278098) runs the core's rule engine
-- (spell_ascension_mystic_enchant_proc). Safe to run again: 000-reset removes every spell_wcme_ binding and every
-- core_script listed in wcme_owned. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 278098);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (283565, 278098) AND (`ScriptName` LIKE 'spell\_wcme\_%' OR `ScriptName` = 'spell_ascension_mystic_enchant_proc');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283565, 'spell_wcme_enchant_action'), (278098, 'spell_ascension_mystic_enchant_proc');
