-- Arcane Thunder Seer (Mystic Enchant 997055), with patches/J5-arcane-thunder-seer.ps1: the missiles of Arcane Overload
-- (997060) take 12% of spell power and 7.8% of attack power, 40% of the shares in Arcane Overload's text, and never
-- hit the target of your Arcane Missiles. The missiles' level growth is in file 496.
-- Safe to run again: 000-reset restores the owned rows. Tried on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 997060), ('core_script', 997060);

DELETE FROM `spell_bonus_data` WHERE `entry` = 997060;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(997060, 0.12, 0, 0.078, 0, 'WCME: Spellstorm Missile (Arcane Overload)');

DELETE FROM `spell_script_names` WHERE `spell_id` = 997060;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(997060, 'spell_wcme_spellstorm_missile');
