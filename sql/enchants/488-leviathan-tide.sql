-- The Leviathan Tide, lite (fishing spec piece 5). client-patch/leviathan_tide.py writes this file; the
-- client patch carries the same item. Tidewrath, its storm pools and tether totems are placed by the
-- build with patches/E8-leviathan-tide.ps1. Ids were checked free in the client's Item.dbc and the
-- core's world SQL. Safe to run again: 000-reset removes the owned creature, objects and item first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('item_template', 9311004), ('item_dbc', 9311004), ('gameobject_template', 9770011), ('gameobject_template', 9770012);

-- Tidewrath: a copy of the Sea Giant. It can't be attacked until its Fury is spent (patch E8).
CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_creature` VALUES (9760011);
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;
DROP TEMPORARY TABLE IF EXISTS `wcme_tide_creature`;
CREATE TEMPORARY TABLE `wcme_tide_creature` SELECT * FROM `creature_template` WHERE `entry` = 90 AND 9760011 IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_tide_creature` SET `entry` = 9760011, `name` = 'Tidewrath', `subname` = 'The Leviathan Tide', `minlevel` = 60, `maxlevel` = 60, `faction` = 14, `rank` = 1, `unit_flags` = 258, `lootid` = 0, `pickpocketloot` = 0, `skinloot` = 0, `mingold` = 0, `maxgold` = 0, `AIName` = '', `RegenHealth` = 0, `ScriptName` = 'wcme_tidewrath';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tide_creature`;
INSERT IGNORE INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) SELECT 9760011, `Idx`, `CreatureDisplayID`, 2 * `DisplayScale`, `Probability`, `VerifiedBuild` FROM `creature_template_model` WHERE `CreatureID` = 90 AND 9760011 IN (SELECT `id` FROM `wcme_new_creature`);
DROP TEMPORARY TABLE IF EXISTS `wcme_tide_creature`;
DROP TEMPORARY TABLE `wcme_new_creature`;

-- The storm pools (catches within reach cut the Fury) and tether totems (shelter from the Storm Wave).
DELETE FROM `gameobject_template` WHERE `entry` IN (9770011, 9770012);
INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `size`) VALUES
(9770011, 5, 6435, 'Storm Pool', 1),
(9770012, 5, 731, 'Tether Totem', 1);
DELETE FROM `gameobject_template_addon` WHERE `entry` IN (9770011, 9770012);
INSERT INTO `gameobject_template_addon` (`entry`, `faction`, `flags`) VALUES
(9770011, 0, 16),
(9770012, 0, 16);

-- Stormcaller's Lure: a Tidewrath Spoils reward, a copy of the Aquadynamic Fish Attractor.
DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;
CREATE TEMPORARY TABLE `wcme_angler_item` SELECT * FROM `item_template` WHERE `entry` = 6533;
UPDATE `wcme_angler_item` SET `entry` = 9311004, `class` = 7, `subclass` = 3, `SoundOverrideSubclass` = -1, `Material` = -1, `displayid` = 9434, `InventoryType` = 0, `sheath` = 0, `name` = 'Stormcaller''s Lure', `description` = 'It hums when a storm is coming.', `Quality` = 3, `Flags` = 0, `FlagsExtra` = 0, `flagsCustom` = 0, `BuyPrice` = 0, `SellPrice` = 0, `ItemLevel` = 60, `RequiredLevel` = 0, `AllowableClass` = -1, `AllowableRace` = -1, `RequiredSkill` = 0, `RequiredSkillRank` = 0, `requiredspell` = 0, `RequiredReputationFaction` = 0, `RequiredReputationRank` = 0, `maxcount` = 1, `stackable` = 1, `bonding` = 1, `RandomProperty` = 0, `RandomSuffix` = 0, `itemset` = 0, `startquest` = 0, `ScriptName` = '', `duration` = 0, `ItemLimitCategory` = 0, `HolidayId` = 0, `BagFamily` = 0, `ScalingStatDistribution` = 0, `ScalingStatValue` = 0, `stat_type1` = 0, `stat_value1` = 0, `stat_type2` = 0, `stat_value2` = 0, `stat_type3` = 0, `stat_value3` = 0, `stat_type4` = 0, `stat_value4` = 0, `stat_type5` = 0, `stat_value5` = 0, `stat_type6` = 0, `stat_value6` = 0, `stat_type7` = 0, `stat_value7` = 0, `stat_type8` = 0, `stat_value8` = 0, `stat_type9` = 0, `stat_value9` = 0, `stat_type10` = 0, `stat_value10` = 0, `spellid_1` = 9990118, `spelltrigger_1` = 0, `spellcharges_1` = 0, `spellppmRate_1` = 0, `spellcooldown_1` = 0, `spellcategory_1` = 0, `spellcategorycooldown_1` = -1, `spellid_2` = 0, `spelltrigger_2` = 0, `spellcharges_2` = 0, `spellppmRate_2` = 0, `spellcooldown_2` = -1, `spellcategory_2` = 0, `spellcategorycooldown_2` = -1, `spellid_3` = 0, `spelltrigger_3` = 0, `spellcharges_3` = 0, `spellppmRate_3` = 0, `spellcooldown_3` = -1, `spellcategory_3` = 0, `spellcategorycooldown_3` = -1, `spellid_4` = 0, `spelltrigger_4` = 0, `spellcharges_4` = 0, `spellppmRate_4` = 0, `spellcooldown_4` = -1, `spellcategory_4` = 0, `spellcategorycooldown_4` = -1, `spellid_5` = 0, `spelltrigger_5` = 0, `spellcharges_5` = 0, `spellppmRate_5` = 0, `spellcooldown_5` = -1, `spellcategory_5` = 0, `spellcategorycooldown_5` = -1 WHERE `entry` = 6533;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_angler_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_angler_item`;
DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;
