-- Arcane Thunder Seer (Mystic Enchant 997055), with patches/J5-arcane-thunder-seer.ps1: the missiles of Arcane Overload
-- (997060) take 16.5% of spell power and 10.73% of attack power, 55% of the shares in Arcane Overload's text, and never
-- hit the target of your Arcane Missiles. Arcane Thunder's 4% (was 5%) and the missiles' level growth are in file 496.
-- Arcane Thunder (997056) raises Chain Lightning too, not only Lightning Bolt.
-- Safe to run again: 000-reset restores the owned rows and empties wcme_spellaffect_dbc. Tried on the test server, not
-- tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 997060), ('core_script', 997060);

DELETE FROM `spell_bonus_data` WHERE `entry` = 997060;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(997060, 0.165, 0, 0.1073, 0, 'WCME: Spellstorm Missile (Arcane Overload)');

DELETE FROM `spell_script_names` WHERE `spell_id` = 997060;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(997060, 'spell_wcme_spellstorm_missile');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ModifierSpellID` = 997056;
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 1010912 AND 1010932;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(1010912, 997056, 421),
(1010913, 997056, 492),
(1010914, 997056, 493),
(1010915, 997056, 930),
(1010916, 997056, 2860),
(1010917, 997056, 10605),
(1010918, 997056, 25439),
(1010919, 997056, 25442),
(1010920, 997056, 49270),
(1010921, 997056, 49271),
(1010922, 997056, 1100421),
(1010923, 997056, 1100422),
(1010924, 997056, 1100930),
(1010925, 997056, 1102860),
(1010926, 997056, 1110605),
(1010927, 997056, 1125439),
(1010928, 997056, 1125442),
(1010929, 997056, 1149270),
(1010930, 997056, 1149271),
(1010931, 997056, 1400921),
(1010932, 997056, 1401430);
