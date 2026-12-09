-- Fix wave 2, code batch 13 (9 Dec 2026): the code parts that data batch 13 (files 269 and 270) left out. Switches on the scripts
-- in patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 13":
--   Armor of Faith (282208): your Greater Heal or Flash Heal on an ally with Weakened Soul gives them the client's Armor of Faith
--     buff (282209), which stores the heal; the next damage they take heals them for 35% of it, 10% when a player dealt the
--     damage. The buff's own client data gives it one charge and 6 sec. Code grants it; the proc row and binding are below.
--   Mass Killing Spree (283140): each Killing Spree hit (57841, CoA 1157841) also hits up to 5 other enemies within 10 yards of
--     the target, nearest first, with the new helper 1190030 (a copy of 57841 without its off-hand follow-up). The target itself
--     is never hit twice, and the helper has no script, so it cannot start another round.
--   Critical Cycles (283770): while Solar Eclipse (48517, 1148517) is up your periodic Nature damage, and while Lunar Eclipse
--     (48518, 1148518) is up your periodic Arcane damage, is raised by the percentage in 283772 / 283773 (60). Code only.
--   Frostflame Shock! (272446): a Frostflame Shock cast while you hold the Brain Freeze helper (272448, file 269's aura link)
--     uses up one Brain Freeze, which also drops the helper.
--   Forked Lightning (37118, fork aura 1579747 from file 270): each second the fork strikes its target and one other enemy within
--     10 yards of it (0.01713 spell power each, file 269), and does nothing while no other enemy is near. The client chain
--     1579750-1579752 is not used: its targets are the aura holder only, so it cannot find the nearby enemy.
-- The Epic texts replace their twins: Armor of Faith no longer links 1582341, Mass Killing Spree no longer links 1583677 (a
-- jump-target change on a spell the stock Killing Spree does not cast) and Critical Cycles no longer links 1585634 (a different
-- design); the twins stay on their own enchants.
--
-- Needs the build with this version of patches/55-talent-fixes.ps1; until then the bindings below name scripts the server does
-- not have (it logs them and goes on). Safe to run again: 000-reset removes every spell_wcme_ binding, WCME: link and owned
-- spell_dbc and spell_proc row. Not tested in game: unverified.
DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND (`spell_trigger`, `spell_effect`) IN ((282208, 1582341),
    (283140, 1583677), (283770, 1585634));

CREATE TEMPORARY TABLE `wcme_new_spell` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_spell` VALUES (1190030);
DELETE FROM `wcme_new_spell` WHERE `id` IN (SELECT `ID` FROM `spell_dbc`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_dbc', `id` FROM `wcme_new_spell`;
DROP TEMPORARY TABLE `wcme_new_spell`;
INSERT IGNORE INTO `spell_dbc` VALUES
(1190030, 0, 0, 0, 2424848, 512, 1073741824, 1074267649, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 3, 0, 0, 0, 0, 3, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 173555, 0, 121, 0, 31, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, 129, 0, 0, 0, 6, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 39, 0, 2008, 0, 50, 'Killing Spree', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 2097152, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 282209);
DELETE FROM `spell_proc` WHERE `SpellId` = 282209;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(282209, 0, 0, 0x0, 0x0, 0x0, 0x1202a8, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_w2c13_armor_of_faith', 'spell_wcme_w2c13_mass_killing_spree',
    'spell_wcme_w2c13_frostflame_shock', 'spell_wcme_w2c13_forked_lightning');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(282209, 'spell_wcme_w2c13_armor_of_faith'),
(57841, 'spell_wcme_w2c13_mass_killing_spree'), (1157841, 'spell_wcme_w2c13_mass_killing_spree'),
(272429, 'spell_wcme_w2c13_frostflame_shock'), (272434, 'spell_wcme_w2c13_frostflame_shock'),
(272435, 'spell_wcme_w2c13_frostflame_shock'), (272436, 'spell_wcme_w2c13_frostflame_shock'),
(272437, 'spell_wcme_w2c13_frostflame_shock'), (272438, 'spell_wcme_w2c13_frostflame_shock'),
(272439, 'spell_wcme_w2c13_frostflame_shock'), (272440, 'spell_wcme_w2c13_frostflame_shock'),
(272441, 'spell_wcme_w2c13_frostflame_shock'),
(990171, 'spell_wcme_w2c13_frostflame_shock'), (990172, 'spell_wcme_w2c13_frostflame_shock'),
(990173, 'spell_wcme_w2c13_frostflame_shock'), (990174, 'spell_wcme_w2c13_frostflame_shock'),
(990175, 'spell_wcme_w2c13_frostflame_shock'), (990176, 'spell_wcme_w2c13_frostflame_shock'),
(990177, 'spell_wcme_w2c13_frostflame_shock'), (990178, 'spell_wcme_w2c13_frostflame_shock'),
(990179, 'spell_wcme_w2c13_frostflame_shock'),
(1570545, 'spell_wcme_w2c13_frostflame_shock'), (1570547, 'spell_wcme_w2c13_frostflame_shock'),
(1570548, 'spell_wcme_w2c13_frostflame_shock'), (1570549, 'spell_wcme_w2c13_frostflame_shock'),
(1570550, 'spell_wcme_w2c13_frostflame_shock'), (1570551, 'spell_wcme_w2c13_frostflame_shock'),
(1570552, 'spell_wcme_w2c13_frostflame_shock'), (1570553, 'spell_wcme_w2c13_frostflame_shock'),
(1570554, 'spell_wcme_w2c13_frostflame_shock'),
(1579747, 'spell_wcme_w2c13_forked_lightning');
