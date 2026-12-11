-- Fix wave 2, code batch 26 (10 Dec 2026): the code parts that data batch 26 (files 302 and 303) left out. Switches on the scripts
-- in patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 26", and makes the creatures they need:
--   Bear Attack (37122): creature 43283, a copy of Brown Bear 17345 with the summoned effects script, so the three bears of each
--     summon (talent 281383 casts 281384; enchant copies 81126 and 1579836 cast 81127 and 1579837) fight the caster's target.
--     Their summon properties (1161, as the stock Feral Spirit) make them guardians of the caster's level. Loot and gold zeroed.
--   Gravebound Champion (138230, 280520): creature 280522, a copy of the Necromancer's champion 500482 with the summoned effects
--     script; the script below summons it as a guardian and it casts 280521 (half its owner's damage taken goes to it).
--   Sun Gate (137869, 280155): the script leaves the Sun Cleric's gate (creature 50331, the core's own row) and blinks the caster.
--   Harvesting Grounds (138229, 280695): the script jumps an enemy leaving the ground back to its centre, as the Reaper's copy
--     (705413) does, and skips the summon of creature 280696 (never existed, and not needed for the pull).
--   Falcon's Call (137870, 280160): creature 280165, a copy of the Ranger's War Falcon 50264. Data only: 280160 already casts the
--     falcon summon 280162 once per enemy hit, as the Ranger's copy (804715) does with 50264.
-- Not done: Maggot Trap (37673) and Deathball (138313); see the pull request.
--
-- Until that build the bindings name scripts the server does not have (it logs it and goes on), and the bears and champion despawn
-- (no summoned effects row yet). The falcons work without the build. Needs data batch 26's 000-reset block (it removes the owned
-- creatures). Safe to run again: a creature id is made and owned only if the world data does not already have it; 000-reset
-- removes the owned creatures and every spell_wcme_ binding. Not tested in game: unverified.
CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_creature` VALUES (43283), (280522), (280165);
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;
DROP TEMPORARY TABLE `wcme_new_creature`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template` SELECT * FROM `creature_template` WHERE `entry` IN (17345, 500482, 50264);
UPDATE `wcme_tmp_creature_template` SET `lootid` = 0, `pickpocketloot` = 0, `skinloot` = 0, `mingold` = 0, `maxgold` = 0,
    `AIName` = '', `ScriptName` = 'npc_ascension_summoned_effect' WHERE `entry` IN (17345, 500482);
UPDATE `wcme_tmp_creature_template` SET `entry` = CASE `entry` WHEN 17345 THEN 43283 WHEN 500482 THEN 280522 ELSE 280165 END;
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_model`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_model` SELECT * FROM `creature_template_model` WHERE `CreatureID` IN (17345, 500482, 50264);
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = CASE `CreatureID` WHEN 17345 THEN 43283 WHEN 500482 THEN 280522 ELSE 280165 END;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_model`;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_w2c26_sun_gate', 'spell_wcme_w2c26_gravebound_champion',
    'spell_wcme_w2c26_harvesting_grounds');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280155, 'spell_wcme_w2c26_sun_gate'),
(280520, 'spell_wcme_w2c26_gravebound_champion'),
(280695, 'spell_wcme_w2c26_harvesting_grounds');
