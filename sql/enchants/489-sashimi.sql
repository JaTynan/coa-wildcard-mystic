-- Sashimi (fishing spec piece 6). client-patch/sashimi.py writes this file; the client patch carries the
-- same items, recipes and Cooking rows, and file 150 the spells. Ids were checked free in the client's
-- Item.dbc and SkillLineAbility.dbc and the core's world SQL. Safe to run again: 000-reset removes the
-- owned items, Cooking rows and Well Fed group rows first, and the vendor rows with the Quartermaster.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('item_template', 9311011), ('item_dbc', 9311011), ('item_template', 9311012), ('item_dbc', 9311012), ('item_template', 9311013), ('item_dbc', 9311013), ('item_template', 9311014), ('item_dbc', 9311014), ('item_template', 9311015), ('item_dbc', 9311015), ('item_template', 9311016), ('item_dbc', 9311016), ('item_template', 9311017), ('item_dbc', 9311017), ('item_template', 9311018), ('item_dbc', 9311018), ('item_template', 9311019), ('item_dbc', 9311019), ('item_template', 9311021), ('item_dbc', 9311021), ('item_template', 9311022), ('item_dbc', 9311022), ('item_template', 9311023), ('item_dbc', 9311023), ('item_template', 9311024), ('item_dbc', 9311024), ('item_template', 9311025), ('item_dbc', 9311025), ('item_template', 9311026), ('item_dbc', 9311026), ('item_template', 9311027), ('item_dbc', 9311027), ('item_template', 9311028), ('item_dbc', 9311028), ('item_template', 9311029), ('item_dbc', 9311029),
('skilllineability_dbc', 760424), ('skilllineability_dbc', 760425), ('skilllineability_dbc', 760426), ('skilllineability_dbc', 760427), ('skilllineability_dbc', 760428), ('skilllineability_dbc', 760429), ('skilllineability_dbc', 760430), ('skilllineability_dbc', 760431), ('skilllineability_dbc', 760432);

-- The recipes' Cooking rows: listed in the Cooking window, they raise Cooking and roll a tier.
DELETE FROM `skilllineability_dbc` WHERE `ID` IN (760424, 760425, 760426, 760427, 760428, 760429, 760430, 760431, 760432);
INSERT INTO `skilllineability_dbc` (`ID`, `SkillLine`, `Spell`, `RaceMask`, `ClassMask`, `ExcludeRace`, `ExcludeClass`, `MinSkillLineRank`, `SupercededBySpell`, `AcquireMethod`, `TrivialSkillLineRankHigh`, `TrivialSkillLineRankLow`, `CharacterPoints_1`, `CharacterPoints_2`) VALUES
(760424, 185, 9990128, 0, 0, 0, 0, 1, 0, 0, 85, 45, 0, 0),
(760425, 185, 9990129, 0, 0, 0, 0, 1, 0, 0, 130, 90, 0, 0),
(760426, 185, 9990130, 0, 0, 0, 0, 1, 0, 0, 230, 190, 0, 0),
(760427, 185, 9990131, 0, 0, 0, 0, 1, 0, 0, 275, 250, 0, 0),
(760428, 185, 9990132, 0, 0, 0, 0, 1, 0, 0, 325, 300, 0, 0),
(760429, 185, 9990133, 0, 0, 0, 0, 1, 0, 0, 325, 300, 0, 0),
(760430, 185, 9990134, 0, 0, 0, 0, 1, 0, 0, 295, 275, 0, 0),
(760431, 185, 9990135, 0, 0, 0, 0, 1, 0, 0, 295, 275, 0, 0),
(760432, 185, 9990136, 0, 0, 0, 0, 1, 0, 0, 290, 265, 0, 0);

-- The sashimi's buffs share the core's Well Fed group (1001): one food buff at a time.
DELETE FROM `spell_group` WHERE `id` = 1001 AND `spell_id` IN (9990124, 9990125, 9990126, 9990127);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES (1001, 9990124), (1001, 9990125), (1001, 9990126), (1001, 9990127);

-- The items: each a copy of its cooked dish (look, stack, food cooldown) with its own name and spell; the
-- recipes: copies of Recipe: Slitherskin Mackerel that teach the craft.
DROP TEMPORARY TABLE IF EXISTS `wcme_sashimi_item`;
CREATE TEMPORARY TABLE `wcme_sashimi_item` SELECT * FROM `item_template` WHERE 0;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 787;
UPDATE `wcme_sashimi_item` SET `entry` = 9311011, `name` = 'Mackerel Bites', `description` = 'Quick to eat.', `spellid_1` = 9990119;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6326;
UPDATE `wcme_sashimi_item` SET `entry` = 9311021, `name` = 'Recipe: Mackerel Bites', `description` = 'Teaches you how to prepare Mackerel Bites.', `RequiredSkillRank` = 1, `spellid_2` = 9990128, `BuyPrice` = 10000, `SellPrice` = 2500;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 4592;
UPDATE `wcme_sashimi_item` SET `entry` = 9311012, `name` = 'Mud Snapper Bites', `description` = 'Quick to eat.', `spellid_1` = 9990120;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6326;
UPDATE `wcme_sashimi_item` SET `entry` = 9311022, `name` = 'Recipe: Mud Snapper Bites', `description` = 'Teaches you how to prepare Mud Snapper Bites.', `RequiredSkillRank` = 50, `spellid_2` = 9990129, `BuyPrice` = 10000, `SellPrice` = 2500;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 4594;
UPDATE `wcme_sashimi_item` SET `entry` = 9311013, `name` = 'Rockscale Bites', `description` = 'Quick to eat.', `spellid_1` = 9990121;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6326;
UPDATE `wcme_sashimi_item` SET `entry` = 9311023, `name` = 'Recipe: Rockscale Bites', `description` = 'Teaches you how to prepare Rockscale Bites.', `RequiredSkillRank` = 175, `spellid_2` = 9990130, `BuyPrice` = 10000, `SellPrice` = 2500;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6887;
UPDATE `wcme_sashimi_item` SET `entry` = 9311014, `name` = 'Yellowtail Bites', `description` = 'Quick to eat.', `spellid_1` = 9990122;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6326;
UPDATE `wcme_sashimi_item` SET `entry` = 9311024, `name` = 'Recipe: Yellowtail Bites', `description` = 'Teaches you how to prepare Yellowtail Bites.', `RequiredSkillRank` = 225, `spellid_2` = 9990131, `BuyPrice` = 10000, `SellPrice` = 2500;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 13935;
UPDATE `wcme_sashimi_item` SET `entry` = 9311015, `name` = 'Salmon Bites', `description` = 'Quick to eat.', `spellid_1` = 9990123;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6326;
UPDATE `wcme_sashimi_item` SET `entry` = 9311025, `name` = 'Recipe: Salmon Bites', `description` = 'Teaches you how to prepare Salmon Bites.', `RequiredSkillRank` = 275, `spellid_2` = 9990132, `BuyPrice` = 10000, `SellPrice` = 2500;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 13934;
UPDATE `wcme_sashimi_item` SET `entry` = 9311016, `name` = 'Mightfish Sashimi', `description` = 'No fire needed.', `spellid_1` = 9990124, `spellcategory_1` = 0, `spellcategorycooldown_1` = -1;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6326;
UPDATE `wcme_sashimi_item` SET `entry` = 9311026, `name` = 'Recipe: Mightfish Sashimi', `description` = 'Teaches you how to prepare Mightfish Sashimi.', `RequiredSkillRank` = 275, `spellid_2` = 9990133, `BuyPrice` = 40000, `SellPrice` = 10000;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 13931;
UPDATE `wcme_sashimi_item` SET `entry` = 9311017, `name` = 'Nightfin Sashimi', `description` = 'No fire needed.', `spellid_1` = 9990125, `spellcategory_1` = 0, `spellcategorycooldown_1` = -1;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6326;
UPDATE `wcme_sashimi_item` SET `entry` = 9311027, `name` = 'Recipe: Nightfin Sashimi', `description` = 'Teaches you how to prepare Nightfin Sashimi.', `RequiredSkillRank` = 275, `spellid_2` = 9990134, `BuyPrice` = 40000, `SellPrice` = 10000;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 13932;
UPDATE `wcme_sashimi_item` SET `entry` = 9311018, `name` = 'Sunscale Sashimi', `description` = 'No fire needed.', `spellid_1` = 9990126, `spellcategory_1` = 0, `spellcategorycooldown_1` = -1;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6326;
UPDATE `wcme_sashimi_item` SET `entry` = 9311028, `name` = 'Recipe: Sunscale Sashimi', `description` = 'Teaches you how to prepare Sunscale Sashimi.', `RequiredSkillRank` = 275, `spellid_2` = 9990135, `BuyPrice` = 40000, `SellPrice` = 10000;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 13928;
UPDATE `wcme_sashimi_item` SET `entry` = 9311019, `name` = 'Squid Sashimi', `description` = 'No fire needed.', `spellid_1` = 9990127, `spellcategory_1` = 0, `spellcategorycooldown_1` = -1;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DELETE FROM `wcme_sashimi_item`;
INSERT INTO `wcme_sashimi_item` SELECT * FROM `item_template` WHERE `entry` = 6326;
UPDATE `wcme_sashimi_item` SET `entry` = 9311029, `name` = 'Recipe: Squid Sashimi', `description` = 'Teaches you how to prepare Squid Sashimi.', `RequiredSkillRank` = 275, `spellid_2` = 9990136, `BuyPrice` = 40000, `SellPrice` = 10000;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_sashimi_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_sashimi_item`;
DROP TEMPORARY TABLE IF EXISTS `wcme_sashimi_item`;

-- The items' quality tier copies (file 483 lists them; the items didn't exist yet when it ran).
DROP TEMPORARY TABLE IF EXISTS `wcme_quality_copy`;
CREATE TEMPORARY TABLE `wcme_quality_copy` AS SELECT `q`.`item` AS `copy_entry`, `q`.`tier` AS `copy_tier`, `i`.* FROM `item_template` `i` JOIN `wcme_quality_item` `q` ON `q`.`base` = `i`.`entry` AND `q`.`base` IN (9311011, 9311012, 9311013, 9311014, 9311015, 9311016, 9311017, 9311018, 9311019);
UPDATE `wcme_quality_copy` SET `entry` = `copy_entry`, `Quality` = GREATEST(`Quality`, `copy_tier` + 1), `description` = ELT(`copy_tier`, 'Uncommon quality: 5% stronger.', 'Rare quality: 10% stronger.', 'Epic quality: 15% stronger.', 'Legendary quality: 20% stronger.');
ALTER TABLE `wcme_quality_copy` DROP COLUMN `copy_entry`, DROP COLUMN `copy_tier`;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_quality_copy`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_quality_copy`;
DROP TEMPORARY TABLE IF EXISTS `wcme_quality_copy`;

-- The recipes, sold by the Angler Quartermaster: quick bites from Friendly, sashimi from Honored.
DELETE FROM `npc_vendor` WHERE `entry` = 9760001 AND `item` BETWEEN 9311021 AND 9311029;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 9760001 AND `SourceEntry` BETWEEN 9311021 AND 9311029;
INSERT INTO `npc_vendor` (`entry`, `slot`, `item`, `maxcount`, `incrtime`, `ExtendedCost`) VALUES
(9760001, 200, 9311021, 0, 0, 0),
(9760001, 201, 9311022, 0, 0, 0),
(9760001, 202, 9311023, 0, 0, 0),
(9760001, 203, 9311024, 0, 0, 0),
(9760001, 204, 9311025, 0, 0, 0),
(9760001, 205, 9311026, 0, 0, 0),
(9760001, 206, 9311027, 0, 0, 0),
(9760001, 207, 9311028, 0, 0, 0),
(9760001, 208, 9311029, 0, 0, 0);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 9760001, 9311021, 0, 0, 5, 0, 2290, 240, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 4'),
(23, 9760001, 9311022, 0, 0, 5, 0, 2290, 240, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 4'),
(23, 9760001, 9311023, 0, 0, 5, 0, 2290, 240, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 4'),
(23, 9760001, 9311024, 0, 0, 5, 0, 2290, 240, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 4'),
(23, 9760001, 9311025, 0, 0, 5, 0, 2290, 240, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 4'),
(23, 9760001, 9311026, 0, 0, 5, 0, 2290, 224, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 5'),
(23, 9760001, 9311027, 0, 0, 5, 0, 2290, 224, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 5'),
(23, 9760001, 9311028, 0, 0, 5, 0, 2290, 224, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 5'),
(23, 9760001, 9311029, 0, 0, 5, 0, 2290, 224, 0, 0, 0, 0, '', 'WCME: Angler Quartermaster sells this from rank 5');
