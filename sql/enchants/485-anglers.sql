-- Nat Pagle's Anglers (fishing spec piece 2). client-patch/anglers.py writes this file; the client
-- patch carries the same faction and items. Trophy hand-ins, first-catch reputation and Angler's Bounty
-- need the build with patches/E5-anglers.ps1; without it the Quartermasters still sell their wares.
-- Ids were checked free in the client's Faction.dbc, FactionTemplate.dbc and Item.dbc and in the core's
-- world SQL. Each Quartermaster stands beside the capital's fishing trainer (2.5 yards ahead and 2 to the
-- side of the trainer's spawn); not placed in game. Guids 9760001-9760006 are in a range no core file
-- uses. Safe to run again: 000-reset removes the owned faction, template, creature, spawns, wares and
-- items first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('faction_dbc', 2290), ('factiontemplate_dbc', 2600), ('item_template', 9311001), ('item_dbc', 9311001), ('item_template', 9311002), ('item_dbc', 9311002), ('item_template', 9311003), ('item_dbc', 9311003);
DELETE FROM `faction_dbc` WHERE `ID` = 2290;
INSERT INTO `faction_dbc` VALUES (2290, 119, 1791, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1118, 0, 0, 0, 0, 'Nat Pagle''s Anglers', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 16712190, 'Anglers of every race who prize a trophy catch. Their Quartermasters wait in each capital.', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 16712190);
DELETE FROM `factiontemplate_dbc` WHERE `ID` = 2600;
INSERT INTO `factiontemplate_dbc` VALUES (2600, 2290, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

-- The Quartermaster: a copy of Kilxx with the Anglers' faction, gossip and wares. INSERT IGNORE leaves a
-- creature that already has the number alone.
CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_creature` VALUES (9760001);
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;
DROP TEMPORARY TABLE IF EXISTS `wcme_angler_creature`;
CREATE TEMPORARY TABLE `wcme_angler_creature` SELECT * FROM `creature_template` WHERE `entry` = 3497 AND 9760001 IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_angler_creature` SET `entry` = 9760001, `name` = 'Angler Quartermaster', `subname` = 'Nat Pagle''s Anglers', `IconName` = NULL, `gossip_menu_id` = 0, `minlevel` = 60, `maxlevel` = 60, `faction` = 2600, `npcflag` = 129, `unit_flags` = 0, `lootid` = 0, `pickpocketloot` = 0, `skinloot` = 0, `mingold` = 0, `maxgold` = 0, `AIName` = '', `ScriptName` = 'wcme_angler_quartermaster';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_angler_creature`;
INSERT IGNORE INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) SELECT 9760001, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild` FROM `creature_template_model` WHERE `CreatureID` = 3497 AND 9760001 IN (SELECT `id` FROM `wcme_new_creature`);
DROP TEMPORARY TABLE IF EXISTS `wcme_angler_creature`;
DROP TEMPORARY TABLE `wcme_new_creature`;
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('creature', 9760001), ('creature', 9760002), ('creature', 9760003), ('creature', 9760004), ('creature', 9760005), ('creature', 9760006);
START TRANSACTION;
DELETE FROM `creature` WHERE `guid` IN (9760001, 9760002, 9760003, 9760004, 9760005, 9760006);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `MovementType`, `Comment`) VALUES
(9760001, 9760001, 0, 1519, 1, 1, -8800.658, 770.031, 96.4213, 1.6057, 300, 0, 0, 'WCME: Angler Quartermaster, Stormwind, beside Arnold Leland'),
(9760002, 9760001, 0, 1537, 1, 1, -4603.119, -1095.486, 511.731, 0.05236, 300, 0, 0, 'WCME: Angler Quartermaster, Ironforge, beside Grimnur Stonebrand'),
(9760003, 9760001, 1, 1657, 1, 1, 9839.13, 2428.411, 1315.81, 5.58505, 300, 0, 0, 'WCME: Angler Quartermaster, Darnassus, beside Astaia'),
(9760004, 9760001, 1, 1637, 1, 1, 2000.36, -4662.851, 26.7387, 5.3058, 300, 0, 0, 'WCME: Angler Quartermaster, Orgrimmar, beside Lumak'),
(9760005, 9760001, 0, 1497, 1, 1, 1678.257, 102.175, -61.9458, 2.11185, 300, 0, 0, 'WCME: Angler Quartermaster, Undercity, beside Armand Cromwell'),
(9760006, 9760001, 1, 1638, 1, 1, -1175.485, -67.553, 162.284, 3.26377, 300, 0, 0, 'WCME: Angler Quartermaster, Thunder Bluff, beside Kah Mistrunner');
COMMIT;

-- The wares, each hidden until the rank it needs (the core checks the same condition when buying).
DELETE FROM `npc_vendor` WHERE `entry` = 9760001;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`) VALUES
(9760001, 0, 6533, 0, 0, 0),
(9760001, 1, 6367, 0, 0, 0),
(9760001, 2, 19972, 0, 0, 0),
(9760001, 3, 19969, 0, 0, 0),
(9760001, 4, 9311001, 0, 0, 0),
(9760001, 5, 19970, 0, 0, 0),
(9760001, 6, 9311002, 0, 0, 0),
(9760001, 7, 19947, 0, 0, 0),
(9760001, 8, 27445, 0, 0, 0),
(9760001, 9, 23720, 0, 0, 0),
(9760001, 10, 9311003, 0, 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 9760001;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 9760001, 6533, 0, 0, 5, 0, 2290, 240, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 4'),
(23, 9760001, 6367, 0, 0, 5, 0, 2290, 240, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 4'),
(23, 9760001, 19972, 0, 0, 5, 0, 2290, 224, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 5'),
(23, 9760001, 19969, 0, 0, 5, 0, 2290, 224, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 5'),
(23, 9760001, 9311001, 0, 0, 5, 0, 2290, 224, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 5'),
(23, 9760001, 19970, 0, 0, 5, 0, 2290, 192, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 6'),
(23, 9760001, 9311002, 0, 0, 5, 0, 2290, 192, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 6'),
(23, 9760001, 19947, 0, 0, 5, 0, 2290, 192, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 6'),
(23, 9760001, 27445, 0, 0, 5, 0, 2290, 192, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 6'),
(23, 9760001, 23720, 0, 0, 5, 0, 2290, 128, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 7'),
(23, 9760001, 9311003, 0, 0, 5, 0, 2290, 128, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 7');

-- The new reward items: copies of a stock item of the same kind (its look and armor), with their
-- own name, quality, stats and spells.
DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;
CREATE TEMPORARY TABLE `wcme_angler_item` SELECT * FROM `item_template` WHERE `entry` IN (34955, 9512, 19947);
UPDATE `wcme_angler_item` SET `entry` = 9311001, `class` = 15, `subclass` = 0, `SoundOverrideSubclass` = -1, `Material` = -1, `displayid` = 9434, `InventoryType` = 0, `sheath` = 0, `name` = 'Angler''s Waterwalking Charm', `description` = 'Never sold to anyone who was not already wet.', `Quality` = 3, `Flags` = 0, `FlagsExtra` = 0, `flagsCustom` = 0, `BuyPrice` = 50000, `SellPrice` = 12500, `ItemLevel` = 45, `RequiredLevel` = 0, `AllowableClass` = -1, `AllowableRace` = -1, `RequiredSkill` = 0, `RequiredSkillRank` = 0, `requiredspell` = 0, `RequiredReputationFaction` = 0, `RequiredReputationRank` = 0, `maxcount` = 1, `stackable` = 1, `bonding` = 1, `RandomProperty` = 0, `RandomSuffix` = 0, `itemset` = 0, `startquest` = 0, `ScriptName` = '', `duration` = 0, `ItemLimitCategory` = 0, `HolidayId` = 0, `BagFamily` = 0, `ScalingStatDistribution` = 0, `ScalingStatValue` = 0, `stat_type1` = 0, `stat_value1` = 0, `stat_type2` = 0, `stat_value2` = 0, `stat_type3` = 0, `stat_value3` = 0, `stat_type4` = 0, `stat_value4` = 0, `stat_type5` = 0, `stat_value5` = 0, `stat_type6` = 0, `stat_value6` = 0, `stat_type7` = 0, `stat_value7` = 0, `stat_type8` = 0, `stat_value8` = 0, `stat_type9` = 0, `stat_value9` = 0, `stat_type10` = 0, `stat_value10` = 0, `spellid_1` = 11319, `spelltrigger_1` = 0, `spellcharges_1` = 0, `spellppmRate_1` = 0, `spellcooldown_1` = 1800000, `spellcategory_1` = 0, `spellcategorycooldown_1` = -1, `spellid_2` = 0, `spelltrigger_2` = 0, `spellcharges_2` = 0, `spellppmRate_2` = 0, `spellcooldown_2` = -1, `spellcategory_2` = 0, `spellcategorycooldown_2` = -1, `spellid_3` = 0, `spelltrigger_3` = 0, `spellcharges_3` = 0, `spellppmRate_3` = 0, `spellcooldown_3` = -1, `spellcategory_3` = 0, `spellcategorycooldown_3` = -1, `spellid_4` = 0, `spelltrigger_4` = 0, `spellcharges_4` = 0, `spellppmRate_4` = 0, `spellcooldown_4` = -1, `spellcategory_4` = 0, `spellcategorycooldown_4` = -1, `spellid_5` = 0, `spelltrigger_5` = 0, `spellcharges_5` = 0, `spellppmRate_5` = 0, `spellcooldown_5` = -1, `spellcategory_5` = 0, `spellcategorycooldown_5` = -1 WHERE `entry` = 34955;
UPDATE `wcme_angler_item` SET `entry` = 9311002, `class` = 4, `subclass` = 1, `SoundOverrideSubclass` = -1, `Material` = 7, `displayid` = 17847, `InventoryType` = 16, `sheath` = 0, `name` = 'Seafarer''s Cloak', `description` = 'Smells faintly of kelp, whatever you wash it in.', `Quality` = 3, `Flags` = 0, `FlagsExtra` = 0, `flagsCustom` = 0, `BuyPrice` = 100000, `SellPrice` = 25000, `ItemLevel` = 50, `RequiredLevel` = 40, `AllowableClass` = -1, `AllowableRace` = -1, `RequiredSkill` = 0, `RequiredSkillRank` = 0, `requiredspell` = 0, `RequiredReputationFaction` = 0, `RequiredReputationRank` = 0, `maxcount` = 1, `stackable` = 1, `bonding` = 1, `RandomProperty` = 0, `RandomSuffix` = 0, `itemset` = 0, `startquest` = 0, `ScriptName` = '', `duration` = 0, `ItemLimitCategory` = 0, `HolidayId` = 0, `BagFamily` = 0, `ScalingStatDistribution` = 0, `ScalingStatValue` = 0, `stat_type1` = 0, `stat_value1` = 0, `stat_type2` = 0, `stat_value2` = 0, `stat_type3` = 0, `stat_value3` = 0, `stat_type4` = 0, `stat_value4` = 0, `stat_type5` = 0, `stat_value5` = 0, `stat_type6` = 0, `stat_value6` = 0, `stat_type7` = 0, `stat_value7` = 0, `stat_type8` = 0, `stat_value8` = 0, `stat_type9` = 0, `stat_value9` = 0, `stat_type10` = 0, `stat_value10` = 0, `spellid_1` = 9990112, `spelltrigger_1` = 1, `spellcharges_1` = 0, `spellppmRate_1` = 0, `spellcooldown_1` = 0, `spellcategory_1` = 0, `spellcategorycooldown_1` = -1, `spellid_2` = 0, `spelltrigger_2` = 0, `spellcharges_2` = 0, `spellppmRate_2` = 0, `spellcooldown_2` = -1, `spellcategory_2` = 0, `spellcategorycooldown_2` = -1, `spellid_3` = 0, `spelltrigger_3` = 0, `spellcharges_3` = 0, `spellppmRate_3` = 0, `spellcooldown_3` = -1, `spellcategory_3` = 0, `spellcategorycooldown_3` = -1, `spellid_4` = 0, `spelltrigger_4` = 0, `spellcharges_4` = 0, `spellppmRate_4` = 0, `spellcooldown_4` = -1, `spellcategory_4` = 0, `spellcategorycooldown_4` = -1, `spellid_5` = 0, `spelltrigger_5` = 0, `spellcharges_5` = 0, `spellppmRate_5` = 0, `spellcooldown_5` = -1, `spellcategory_5` = 0, `spellcategorycooldown_5` = -1 WHERE `entry` = 9512;
UPDATE `wcme_angler_item` SET `entry` = 9311003, `class` = 4, `subclass` = 0, `SoundOverrideSubclass` = -1, `Material` = 1, `displayid` = 16111, `InventoryType` = 12, `sheath` = 0, `name` = 'Mark of the Master Angler', `description` = 'Given only to those the Anglers call master.', `Quality` = 4, `Flags` = 0, `FlagsExtra` = 0, `flagsCustom` = 0, `BuyPrice` = 250000, `SellPrice` = 62500, `ItemLevel` = 65, `RequiredLevel` = 60, `AllowableClass` = -1, `AllowableRace` = -1, `RequiredSkill` = 0, `RequiredSkillRank` = 0, `requiredspell` = 0, `RequiredReputationFaction` = 0, `RequiredReputationRank` = 0, `maxcount` = 1, `stackable` = 1, `bonding` = 1, `RandomProperty` = 0, `RandomSuffix` = 0, `itemset` = 0, `startquest` = 0, `ScriptName` = '', `duration` = 0, `ItemLimitCategory` = 0, `HolidayId` = 0, `BagFamily` = 0, `ScalingStatDistribution` = 0, `ScalingStatValue` = 0, `stat_type1` = 7, `stat_value1` = 16, `stat_type2` = 0, `stat_value2` = 0, `stat_type3` = 0, `stat_value3` = 0, `stat_type4` = 0, `stat_value4` = 0, `stat_type5` = 0, `stat_value5` = 0, `stat_type6` = 0, `stat_value6` = 0, `stat_type7` = 0, `stat_value7` = 0, `stat_type8` = 0, `stat_value8` = 0, `stat_type9` = 0, `stat_value9` = 0, `stat_type10` = 0, `stat_value10` = 0, `spellid_1` = 9990113, `spelltrigger_1` = 0, `spellcharges_1` = 0, `spellppmRate_1` = 0, `spellcooldown_1` = 120000, `spellcategory_1` = 0, `spellcategorycooldown_1` = -1, `spellid_2` = 9990114, `spelltrigger_2` = 0, `spellcharges_2` = 0, `spellppmRate_2` = 0, `spellcooldown_2` = 120000, `spellcategory_2` = 0, `spellcategorycooldown_2` = -1, `spellid_3` = 0, `spelltrigger_3` = 0, `spellcharges_3` = 0, `spellppmRate_3` = 0, `spellcooldown_3` = -1, `spellcategory_3` = 0, `spellcategorycooldown_3` = -1, `spellid_4` = 0, `spelltrigger_4` = 0, `spellcharges_4` = 0, `spellppmRate_4` = 0, `spellcooldown_4` = -1, `spellcategory_4` = 0, `spellcategorycooldown_4` = -1, `spellid_5` = 0, `spelltrigger_5` = 0, `spellcharges_5` = 0, `spellppmRate_5` = 0, `spellcooldown_5` = -1, `spellcategory_5` = 0, `spellcategorycooldown_5` = -1 WHERE `entry` = 19947;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_angler_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_angler_item`;
DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;
