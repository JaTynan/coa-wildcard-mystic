-- Fix wave 2, data batch 8 (9 Dec 2026): script bindings for file 257. The rule engine (spell_ascension_mystic_enchant_proc) and the
-- Living Seed script (spell_dru_living_seed) are the core's own scripts, listed in wcme_owned as core_script. The three Living Seed
-- passives are held by the talent ranks (file 257) and run the same script as the druid ranks.
-- Safe to run again: 000-reset removes every core_script listed in wcme_owned. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 284205),
('core_script', 284210),
('core_script', 280416),
('core_script', 280830),
('core_script', 748496),
('core_script', 748499),
('core_script', 748500);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (284205, 284210, 280416, 280830) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (748496, 748499, 748500) AND `ScriptName` = 'spell_dru_living_seed';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(284205, 'spell_ascension_mystic_enchant_proc'),
(284210, 'spell_ascension_mystic_enchant_proc'),
(280416, 'spell_ascension_mystic_enchant_proc'),
(280830, 'spell_ascension_mystic_enchant_proc'),
(748496, 'spell_dru_living_seed'),
(748499, 'spell_dru_living_seed'),
(748500, 'spell_dru_living_seed');
