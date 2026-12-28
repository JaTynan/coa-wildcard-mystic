-- Tactical Mastery (talent 12295, 12676, 12677) gives nothing with a shield (James, 28 December 2026).
-- The armor, Stamina and Devastate parts (812295, 812676, 812677; files 141 and 349) get the script that sets them to 0
-- while a shield is in the off hand; the stagger (20231, file 349) asks for no shield in its own script. The code is in
-- patches/K2-tactical-mastery-shield.ps1.
-- Safe to run again. Tried on the test server, not tested in game.

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_tactical_mastery';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(812295, 'spell_wcme_tactical_mastery'),
(812676, 'spell_wcme_tactical_mastery'),
(812677, 'spell_wcme_tactical_mastery');
