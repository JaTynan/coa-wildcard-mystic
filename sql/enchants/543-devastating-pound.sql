-- Devastating Pound (Epic enchant 997121, its later version 1590440 and the talent 285769): the ability's text promises
-- 5% more damage for each stack of your Lacerate on the target, but nothing ever gave it. Each of the three has the
-- effect for it (the target takes 5% more from your Devastate, up to 5 stacks, 15 sec) and no rule to start it: a hit of
-- Lacerate now adds one stack, as it adds one to Lacerate itself. The script
-- (patches/J8-small-enchant-repairs.ps1) keeps its stacks equal to Lacerate's, whose first rank stops at 3; a server
-- without the patch logs the name and counts up to 5. Safe to run again: 000-reset removes the spell_proc rows that
-- wcme_owned lists.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 285769), ('spell_proc', 997121), ('spell_proc', 1590440);
DELETE FROM `spell_proc` WHERE `SpellId` IN (285769, 997121, 1590440);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(285769, 0, 7, 0, 256, 0, 0x10, 1, 2, 0, 0, 1, 0, 100, 0, 0),
(997121, 0, 7, 0, 256, 0, 0x10, 1, 2, 0, 0, 1, 0, 100, 0, 0),
(1590440, 0, 7, 0, 256, 0, 0x10, 1, 2, 0, 0, 1, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_devastating_pound_lacerate';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(285771, 'spell_wcme_devastating_pound_lacerate'),
(997481, 'spell_wcme_devastating_pound_lacerate'),
(1590449, 'spell_wcme_devastating_pound_lacerate');
