-- Loa's Assault (277550): the ability drops its Shards of Gonk by itself. Until now only the Rare enchant that teaches it
-- (852449) carried the shard script, so a hero who had rolled the ability got none. The script now sits on one hidden
-- passive (1195016), held while you know the ability (`wcme_spell_companion`). The enchant teaches the ability, so it
-- holds the same passive and nobody gets two shards for one hit.
-- Safe to run again. Needs the server build with patch I3; before it the passive does nothing.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1195016), ('spell_proc', 1195016);

DELETE FROM `spell_dbc` WHERE `ID` = 1195016;
INSERT INTO `spell_dbc` VALUES
(1195016, 0, 1, 0, 2147484112, 1024, 4, 393216, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Loa''s Assault: Shards of Gonk', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

DELETE FROM `wcme_spell_companion` WHERE `passive_spell` = 1195016;
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(277550, 1195016, 0, 'Loa''s Assault: a hit drops a Shard of Gonk');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_loas_assault';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1195016, 'spell_wcme_loas_assault');

DELETE FROM `spell_proc` WHERE `SpellId` IN (852449, 1195016);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1195016, 0, 0, 0, 0, 0, 16, 1, 2, 0, 2, 0, 0, 100, 0, 0);
