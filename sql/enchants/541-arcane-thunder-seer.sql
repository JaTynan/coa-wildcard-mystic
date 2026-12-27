-- Arcane Thunder Seer (Mystic Enchant 997055), with patches/J5-arcane-thunder-seer.ps1: the missiles of Arcane Overload
-- (997060) take 19.5% of spell power and 12.68% of attack power (65% of Arcane Overload's text), and never
-- hit the target of your Arcane Missiles. The missiles' level growth is in file 496.
-- Safe to run again: 000-reset restores the owned rows. Tried on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 997060), ('core_script', 997060);

DELETE FROM `spell_bonus_data` WHERE `entry` = 997060;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(997060, 0.195, 0, 0.1268, 0, 'WCME: Spellstorm Missile (Arcane Overload)');

DELETE FROM `spell_script_names` WHERE `spell_id` = 997060;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(997060, 'spell_wcme_spellstorm_missile');
