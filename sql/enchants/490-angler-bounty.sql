-- The Anglers' daily board and the Tackle Box (fishing spec piece 7). client-patch/angler_bounty.py
-- writes this file; the client patch carries the box. Needs the build with patches/E9-angler-bounty.ps1,
-- which counts the catches and opens the box. Ids were checked free in the client's Item.dbc and the
-- core's world SQL. Safe to run again: 000-reset removes the owned quests, pools, creatures and item
-- first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('item_template', 9311031), ('item_dbc', 9311031),
('pool_template', 9790001), ('pool_template', 9790002), ('pool_template', 9790003), ('pool_template', 9790004), ('pool_template', 9790005), ('pool_template', 9790006), ('pool_template', 9790007), ('pool_template', 9790008), ('pool_template', 9790009), ('pool_template', 9790010);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('quest_template', 9790001), ('quest_template', 9790002), ('quest_template', 9790003), ('quest_template', 9790004), ('quest_template', 9790005), ('quest_template', 9790006), ('quest_template', 9790007), ('quest_template', 9790008), ('quest_template', 9790009), ('quest_template', 9790010), ('quest_template', 9790011), ('quest_template', 9790012), ('quest_template', 9790013), ('quest_template', 9790014), ('quest_template', 9790015), ('quest_template', 9790016), ('quest_template', 9790017), ('quest_template', 9790018), ('quest_template', 9790019), ('quest_template', 9790020), ('quest_template', 9790021), ('quest_template', 9790022), ('quest_template', 9790023), ('quest_template', 9790024), ('quest_template', 9790025), ('quest_template', 9790026), ('quest_template', 9790027), ('quest_template', 9790028), ('quest_template', 9790029), ('quest_template', 9790030), ('quest_template', 9790031), ('quest_template', 9790032), ('quest_template', 9790033), ('quest_template', 9790034), ('quest_template', 9790035), ('quest_template', 9790036), ('quest_template', 9790037), ('quest_template', 9790038), ('quest_template', 9790039), ('quest_template', 9790040), ('quest_template', 9790041), ('quest_template', 9790042), ('quest_template', 9790043), ('quest_template', 9790044), ('quest_template', 9790045), ('quest_template', 9790046), ('quest_template', 9790047), ('quest_template', 9790048), ('quest_template', 9790049), ('quest_template', 9790050), ('quest_template', 9790051), ('quest_template', 9790052), ('quest_template', 9790053), ('quest_template', 9790054), ('quest_template', 9790055), ('quest_template', 9790056), ('quest_template', 9790057), ('quest_template', 9790058), ('quest_template', 9790059), ('quest_template', 9790060), ('quest_template', 9790061), ('quest_template', 9790062), ('quest_template', 9790063), ('quest_template', 9790064), ('quest_template', 9790065), ('quest_template', 9790066), ('quest_template', 9790067), ('quest_template', 9790068), ('quest_template', 9790069), ('quest_template', 9790070), ('quest_template', 9790071), ('quest_template', 9790072), ('quest_template', 9790073), ('quest_template', 9790074), ('quest_template', 9790075), ('quest_template', 9790076), ('quest_template', 9790077), ('quest_template', 9790078), ('quest_template', 9790079), ('quest_template', 9790080), ('quest_template', 9790081), ('quest_template', 9790082), ('quest_template', 9790083), ('quest_template', 9790084), ('quest_template', 9790085), ('quest_template', 9790086), ('quest_template', 9790087), ('quest_template', 9790088), ('quest_template', 9790089);

-- The catches the bounties count: invisible stalker copies, never spawned (the server credits them).
CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_creature` VALUES (9761001), (9761002), (9761003), (9761004), (9761005), (9761006), (9761007), (9761008), (9761009), (9761010), (9761011), (9761012), (9761013), (9761014), (9761015), (9761016), (9761017), (9761018), (9761019), (9761020), (9761021), (9761022), (9761023), (9761024), (9761025), (9761026), (9761027), (9761028), (9761029), (9761030), (9761031), (9761032), (9761033), (9761034), (9761035), (9761036), (9761037), (9761038), (9761039), (9761040);
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;
DROP TEMPORARY TABLE IF EXISTS `wcme_bounty_creature`;
CREATE TEMPORARY TABLE `wcme_bounty_creature` SELECT * FROM `creature_template` WHERE `entry` = 18814;
UPDATE `wcme_bounty_creature` SET `entry` = 9761001, `name` = 'Fish caught in Dun Morogh';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761002, `name` = 'Fish caught in Elwynn Forest';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761003, `name` = 'Fish caught in Tirisfal Glades';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761004, `name` = 'Fish caught in Loch Modan';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761005, `name` = 'Fish caught in Westfall';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761006, `name` = 'Fish caught in Silverpine Forest';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761007, `name` = 'Fish caught in Redridge Mountains';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761008, `name` = 'Fish caught in Duskwood';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761009, `name` = 'Fish caught in Wetlands';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761010, `name` = 'Fish caught in Hillsbrad Foothills';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761011, `name` = 'Fish caught in Alterac Mountains';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761012, `name` = 'Fish caught in Arathi Highlands';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761013, `name` = 'Fish caught in Stranglethorn Vale';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761014, `name` = 'Fish caught in Swamp of Sorrows';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761015, `name` = 'Fish caught in The Hinterlands';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761016, `name` = 'Fish caught in Western Plaguelands';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761017, `name` = 'Fish caught in Deadwind Pass';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761018, `name` = 'Fish caught in Burning Steppes';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761019, `name` = 'Fish caught in Eastern Plaguelands';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761020, `name` = 'Fish caught in Durotar';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761021, `name` = 'Fish caught in Mulgore';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761022, `name` = 'Fish caught in Teldrassil';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761023, `name` = 'Fish caught in The Barrens';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761024, `name` = 'Fish caught in Darkshore';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761025, `name` = 'Fish caught in Ashenvale';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761026, `name` = 'Fish caught in Stonetalon Mountains';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761027, `name` = 'Fish caught in Dustwallow Marsh';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761028, `name` = 'Fish caught in Thousand Needles';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761029, `name` = 'Fish caught in Desolace';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761030, `name` = 'Fish caught in Azshara';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761031, `name` = 'Fish caught in Feralas';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761032, `name` = 'Fish caught in Felwood';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761033, `name` = 'Fish caught in Tanaris';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761034, `name` = 'Fish caught in Un''Goro Crater';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761035, `name` = 'Fish caught in Moonglade';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761036, `name` = 'Fish caught in Winterspring';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761037, `name` = 'Fish caught in Silithus';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761038, `name` = 'Fish caught at night (9 pm to 5 am, server time)';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761039, `name` = 'Fish caught in rain or snow';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
UPDATE `wcme_bounty_creature` SET `entry` = 9761040, `name` = 'Fish caught from a fish school raised with bait';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_bounty_creature` WHERE `entry` IN (SELECT `id` FROM `wcme_new_creature`);
INSERT IGNORE INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`) SELECT `n`.`id`, `m`.`Idx`, `m`.`CreatureDisplayID`, `m`.`DisplayScale`, `m`.`Probability`, `m`.`VerifiedBuild` FROM `creature_template_model` `m` JOIN `wcme_new_creature` `n` WHERE `m`.`CreatureID` = 18814;
DROP TEMPORARY TABLE IF EXISTS `wcme_bounty_creature`;
DROP TEMPORARY TABLE `wcme_new_creature`;

-- Which catches count where (patch E9 loads it).
DELETE FROM `wcme_angler_bounty`;
INSERT INTO `wcme_angler_bounty` (`credit`, `zone`, `condition`) VALUES
(9761001, 1, 0),
(9761002, 12, 0),
(9761003, 85, 0),
(9761004, 38, 0),
(9761005, 40, 0),
(9761006, 130, 0),
(9761007, 44, 0),
(9761008, 10, 0),
(9761009, 11, 0),
(9761010, 267, 0),
(9761011, 36, 0),
(9761012, 45, 0),
(9761013, 33, 0),
(9761014, 8, 0),
(9761015, 47, 0),
(9761016, 28, 0),
(9761017, 41, 0),
(9761018, 46, 0),
(9761019, 139, 0),
(9761020, 14, 0),
(9761021, 215, 0),
(9761022, 141, 0),
(9761023, 17, 0),
(9761024, 148, 0),
(9761025, 331, 0),
(9761026, 406, 0),
(9761027, 15, 0),
(9761028, 400, 0),
(9761029, 405, 0),
(9761030, 16, 0),
(9761031, 357, 0),
(9761032, 361, 0),
(9761033, 440, 0),
(9761034, 490, 0),
(9761035, 493, 0),
(9761036, 618, 0),
(9761037, 1377, 0),
(9761038, 0, 1),
(9761039, 0, 2),
(9761040, 0, 3);

-- The bounties: daily, at your own level, given and taken by every Angler Quartermaster.
DELETE FROM `quest_template` WHERE `ID` IN (9790001, 9790002, 9790003, 9790004, 9790005, 9790006, 9790007, 9790008, 9790009, 9790010, 9790011, 9790012, 9790013, 9790014, 9790015, 9790016, 9790017, 9790018, 9790019, 9790020, 9790021, 9790022, 9790023, 9790024, 9790025, 9790026, 9790027, 9790028, 9790029, 9790030, 9790031, 9790032, 9790033, 9790034, 9790035, 9790036, 9790037, 9790038, 9790039, 9790040, 9790041, 9790042, 9790043, 9790044, 9790045, 9790046, 9790047, 9790048, 9790049, 9790050, 9790051, 9790052, 9790053, 9790054, 9790055, 9790056, 9790057, 9790058, 9790059, 9790060, 9790061, 9790062, 9790063, 9790064, 9790065, 9790066, 9790067, 9790068, 9790069, 9790070, 9790071, 9790072, 9790073, 9790074, 9790075, 9790076, 9790077, 9790078, 9790079, 9790080, 9790081, 9790082, 9790083, 9790084, 9790085, 9790086, 9790087, 9790088, 9790089);
INSERT INTO `quest_template` (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `RewardMoney`, `Flags`, `RewardItem1`, `RewardAmount1`, `RewardFactionID1`, `RewardFactionOverride1`, `LogTitle`, `LogDescription`, `QuestDescription`, `QuestCompletionLog`, `RequiredNpcOrGo1`, `RequiredNpcOrGoCount1`, `ObjectiveText1`, `RequiredItemId1`, `RequiredItemCount1`) VALUES
(9790001, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Dun Morogh Waters', 'Catch 10 fish in Dun Morogh.', 'The Anglers want a fresh count of what bites in Dun Morogh. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761001, 10, 'Fish caught in Dun Morogh', 0, 0),
(9790002, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Elwynn Forest Waters', 'Catch 10 fish in Elwynn Forest.', 'The Anglers want a fresh count of what bites in Elwynn Forest. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761002, 10, 'Fish caught in Elwynn Forest', 0, 0),
(9790003, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Tirisfal Glades Waters', 'Catch 10 fish in Tirisfal Glades.', 'The Anglers want a fresh count of what bites in Tirisfal Glades. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761003, 10, 'Fish caught in Tirisfal Glades', 0, 0),
(9790004, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Loch Modan Waters', 'Catch 10 fish in Loch Modan.', 'The Anglers want a fresh count of what bites in Loch Modan. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761004, 10, 'Fish caught in Loch Modan', 0, 0),
(9790005, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Westfall Waters', 'Catch 10 fish in Westfall.', 'The Anglers want a fresh count of what bites in Westfall. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761005, 10, 'Fish caught in Westfall', 0, 0),
(9790006, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Silverpine Forest Waters', 'Catch 10 fish in Silverpine Forest.', 'The Anglers want a fresh count of what bites in Silverpine Forest. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761006, 10, 'Fish caught in Silverpine Forest', 0, 0),
(9790007, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Durotar Waters', 'Catch 10 fish in Durotar.', 'The Anglers want a fresh count of what bites in Durotar. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761020, 10, 'Fish caught in Durotar', 0, 0),
(9790008, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Mulgore Waters', 'Catch 10 fish in Mulgore.', 'The Anglers want a fresh count of what bites in Mulgore. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761021, 10, 'Fish caught in Mulgore', 0, 0),
(9790009, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Teldrassil Waters', 'Catch 10 fish in Teldrassil.', 'The Anglers want a fresh count of what bites in Teldrassil. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761022, 10, 'Fish caught in Teldrassil', 0, 0),
(9790010, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: The Barrens Waters', 'Catch 10 fish in The Barrens.', 'The Anglers want a fresh count of what bites in The Barrens. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761023, 10, 'Fish caught in The Barrens', 0, 0),
(9790011, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Darkshore Waters', 'Catch 10 fish in Darkshore.', 'The Anglers want a fresh count of what bites in Darkshore. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761024, 10, 'Fish caught in Darkshore', 0, 0),
(9790012, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Frostgill Trout', 'Bring a Frostgill Trout from Dun Morogh.', 'A collector has asked the Anglers for a Frostgill Trout, caught in Dun Morogh. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310001, 1),
(9790013, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Goldshire Perch', 'Bring a Goldshire Perch from Elwynn Forest.', 'A collector has asked the Anglers for a Goldshire Perch, caught in Elwynn Forest. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310004, 1),
(9790014, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Brill Mudsucker', 'Bring a Brill Mudsucker from Tirisfal Glades.', 'A collector has asked the Anglers for a Brill Mudsucker, caught in Tirisfal Glades. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310007, 1),
(9790015, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Dam Breaker Carp', 'Bring a Dam Breaker Carp from Loch Modan.', 'A collector has asked the Anglers for a Dam Breaker Carp, caught in Loch Modan. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310010, 1),
(9790016, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Moonbrook Mullet', 'Bring a Moonbrook Mullet from Westfall.', 'A collector has asked the Anglers for a Moonbrook Mullet, caught in Westfall. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310013, 1),
(9790017, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Pyrewood Pike', 'Bring a Pyrewood Pike from Silverpine Forest.', 'A collector has asked the Anglers for a Pyrewood Pike, caught in Silverpine Forest. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310016, 1),
(9790018, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Razor Hill Snapper', 'Bring a Razor Hill Snapper from Durotar.', 'A collector has asked the Anglers for a Razor Hill Snapper, caught in Durotar. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310058, 1),
(9790019, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Bloodhoof Minnow', 'Bring a Bloodhoof Minnow from Mulgore.', 'A collector has asked the Anglers for a Bloodhoof Minnow, caught in Mulgore. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310061, 1),
(9790020, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Dolanaar Moonminnow', 'Bring a Dolanaar Moonminnow from Teldrassil.', 'A collector has asked the Anglers for a Dolanaar Moonminnow, caught in Teldrassil. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310064, 1),
(9790021, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Ratchet Grouper', 'Bring a Ratchet Grouper from The Barrens.', 'A collector has asked the Anglers for a Ratchet Grouper, caught in The Barrens. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310067, 1),
(9790022, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Auberdine Herring', 'Bring a Auberdine Herring from Darkshore.', 'A collector has asked the Anglers for a Auberdine Herring, caught in Darkshore. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310070, 1),
(9790023, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Night Fishing', 'Catch 5 fish at night (9 pm to 5 am, server time).', 'Some fish only show themselves at the right moment. Catch 5 fish at night (9 pm to 5 am, server time), anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761038, 5, 'Fish caught at night (9 pm to 5 am, server time)', 0, 0),
(9790024, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Rain on the Water', 'Catch 5 fish in rain or snow.', 'Some fish only show themselves at the right moment. Catch 5 fish in rain or snow, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761039, 5, 'Fish caught in rain or snow', 0, 0),
(9790025, 2, -1, 1, 3000, 4224, 9311031, 1, 2290, 25000, 'Bounty: School Run', 'Catch 5 fish from a fish school raised with bait.', 'Some fish only show themselves at the right moment. Catch 5 fish from a fish school raised with bait, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761040, 5, 'Fish caught from a fish school raised with bait', 0, 0),
(9790026, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Redridge Mountains Waters', 'Catch 10 fish in Redridge Mountains.', 'The Anglers want a fresh count of what bites in Redridge Mountains. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761007, 10, 'Fish caught in Redridge Mountains', 0, 0),
(9790027, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Duskwood Waters', 'Catch 10 fish in Duskwood.', 'The Anglers want a fresh count of what bites in Duskwood. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761008, 10, 'Fish caught in Duskwood', 0, 0),
(9790028, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Wetlands Waters', 'Catch 10 fish in Wetlands.', 'The Anglers want a fresh count of what bites in Wetlands. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761009, 10, 'Fish caught in Wetlands', 0, 0),
(9790029, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Hillsbrad Foothills Waters', 'Catch 10 fish in Hillsbrad Foothills.', 'The Anglers want a fresh count of what bites in Hillsbrad Foothills. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761010, 10, 'Fish caught in Hillsbrad Foothills', 0, 0),
(9790030, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Ashenvale Waters', 'Catch 10 fish in Ashenvale.', 'The Anglers want a fresh count of what bites in Ashenvale. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761025, 10, 'Fish caught in Ashenvale', 0, 0),
(9790031, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Stonetalon Mountains Waters', 'Catch 10 fish in Stonetalon Mountains.', 'The Anglers want a fresh count of what bites in Stonetalon Mountains. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761026, 10, 'Fish caught in Stonetalon Mountains', 0, 0),
(9790032, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Lakeshire Bass', 'Bring a Lakeshire Bass from Redridge Mountains.', 'A collector has asked the Anglers for a Lakeshire Bass, caught in Redridge Mountains. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310019, 1),
(9790033, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Raven Hill Catfish', 'Bring a Raven Hill Catfish from Duskwood.', 'A collector has asked the Anglers for a Raven Hill Catfish, caught in Duskwood. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310022, 1),
(9790034, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Menethil Mudskipper', 'Bring a Menethil Mudskipper from Wetlands.', 'A collector has asked the Anglers for a Menethil Mudskipper, caught in Wetlands. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310025, 1),
(9790035, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Southshore Flounder', 'Bring a Southshore Flounder from Hillsbrad Foothills.', 'A collector has asked the Anglers for a Southshore Flounder, caught in Hillsbrad Foothills. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310028, 1),
(9790036, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Astranaar Perch', 'Bring a Astranaar Perch from Ashenvale.', 'A collector has asked the Anglers for a Astranaar Perch, caught in Ashenvale. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310073, 1),
(9790037, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Sun Rock Trout', 'Bring a Sun Rock Trout from Stonetalon Mountains.', 'A collector has asked the Anglers for a Sun Rock Trout, caught in Stonetalon Mountains. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310076, 1),
(9790038, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Night Fishing', 'Catch 5 fish at night (9 pm to 5 am, server time).', 'Some fish only show themselves at the right moment. Catch 5 fish at night (9 pm to 5 am, server time), anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761038, 5, 'Fish caught at night (9 pm to 5 am, server time)', 0, 0),
(9790039, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Rain on the Water', 'Catch 5 fish in rain or snow.', 'Some fish only show themselves at the right moment. Catch 5 fish in rain or snow, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761039, 5, 'Fish caught in rain or snow', 0, 0),
(9790040, 2, -1, 20, 10000, 4224, 9311031, 1, 2290, 25000, 'Bounty: School Run', 'Catch 5 fish from a fish school raised with bait.', 'Some fish only show themselves at the right moment. Catch 5 fish from a fish school raised with bait, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761040, 5, 'Fish caught from a fish school raised with bait', 0, 0),
(9790041, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Alterac Mountains Waters', 'Catch 10 fish in Alterac Mountains.', 'The Anglers want a fresh count of what bites in Alterac Mountains. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761011, 10, 'Fish caught in Alterac Mountains', 0, 0),
(9790042, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Arathi Highlands Waters', 'Catch 10 fish in Arathi Highlands.', 'The Anglers want a fresh count of what bites in Arathi Highlands. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761012, 10, 'Fish caught in Arathi Highlands', 0, 0),
(9790043, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Stranglethorn Vale Waters', 'Catch 10 fish in Stranglethorn Vale.', 'The Anglers want a fresh count of what bites in Stranglethorn Vale. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761013, 10, 'Fish caught in Stranglethorn Vale', 0, 0),
(9790044, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Swamp of Sorrows Waters', 'Catch 10 fish in Swamp of Sorrows.', 'The Anglers want a fresh count of what bites in Swamp of Sorrows. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761014, 10, 'Fish caught in Swamp of Sorrows', 0, 0),
(9790045, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Dustwallow Marsh Waters', 'Catch 10 fish in Dustwallow Marsh.', 'The Anglers want a fresh count of what bites in Dustwallow Marsh. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761027, 10, 'Fish caught in Dustwallow Marsh', 0, 0),
(9790046, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Thousand Needles Waters', 'Catch 10 fish in Thousand Needles.', 'The Anglers want a fresh count of what bites in Thousand Needles. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761028, 10, 'Fish caught in Thousand Needles', 0, 0),
(9790047, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Desolace Waters', 'Catch 10 fish in Desolace.', 'The Anglers want a fresh count of what bites in Desolace. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761029, 10, 'Fish caught in Desolace', 0, 0),
(9790048, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Snowmelt Trout', 'Bring a Snowmelt Trout from Alterac Mountains.', 'A collector has asked the Anglers for a Snowmelt Trout, caught in Alterac Mountains. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310031, 1),
(9790049, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Refuge Pointe Perch', 'Bring a Refuge Pointe Perch from Arathi Highlands.', 'A collector has asked the Anglers for a Refuge Pointe Perch, caught in Arathi Highlands. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310034, 1),
(9790050, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Booty Bay Barracuda', 'Bring a Booty Bay Barracuda from Stranglethorn Vale.', 'A collector has asked the Anglers for a Booty Bay Barracuda, caught in Stranglethorn Vale. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310037, 1),
(9790051, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Stonard Bogfish', 'Bring a Stonard Bogfish from Swamp of Sorrows.', 'A collector has asked the Anglers for a Stonard Bogfish, caught in Swamp of Sorrows. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310040, 1),
(9790052, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Brackenwall Bogeel', 'Bring a Brackenwall Bogeel from Dustwallow Marsh.', 'A collector has asked the Anglers for a Brackenwall Bogeel, caught in Dustwallow Marsh. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310079, 1),
(9790053, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Freewind Cliffjumper', 'Bring a Freewind Cliffjumper from Thousand Needles.', 'A collector has asked the Anglers for a Freewind Cliffjumper, caught in Thousand Needles. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310082, 1),
(9790054, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Shadowprey Bonefish', 'Bring a Shadowprey Bonefish from Desolace.', 'A collector has asked the Anglers for a Shadowprey Bonefish, caught in Desolace. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310085, 1),
(9790055, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Night Fishing', 'Catch 5 fish at night (9 pm to 5 am, server time).', 'Some fish only show themselves at the right moment. Catch 5 fish at night (9 pm to 5 am, server time), anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761038, 5, 'Fish caught at night (9 pm to 5 am, server time)', 0, 0),
(9790056, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Rain on the Water', 'Catch 5 fish in rain or snow.', 'Some fish only show themselves at the right moment. Catch 5 fish in rain or snow, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761039, 5, 'Fish caught in rain or snow', 0, 0),
(9790057, 2, -1, 30, 20000, 4224, 9311031, 1, 2290, 25000, 'Bounty: School Run', 'Catch 5 fish from a fish school raised with bait.', 'Some fish only show themselves at the right moment. Catch 5 fish from a fish school raised with bait, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761040, 5, 'Fish caught from a fish school raised with bait', 0, 0),
(9790058, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: The Hinterlands Waters', 'Catch 10 fish in The Hinterlands.', 'The Anglers want a fresh count of what bites in The Hinterlands. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761015, 10, 'Fish caught in The Hinterlands', 0, 0),
(9790059, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Western Plaguelands Waters', 'Catch 10 fish in Western Plaguelands.', 'The Anglers want a fresh count of what bites in Western Plaguelands. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761016, 10, 'Fish caught in Western Plaguelands', 0, 0),
(9790060, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Azshara Waters', 'Catch 10 fish in Azshara.', 'The Anglers want a fresh count of what bites in Azshara. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761030, 10, 'Fish caught in Azshara', 0, 0),
(9790061, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Feralas Waters', 'Catch 10 fish in Feralas.', 'The Anglers want a fresh count of what bites in Feralas. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761031, 10, 'Fish caught in Feralas', 0, 0),
(9790062, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Felwood Waters', 'Catch 10 fish in Felwood.', 'The Anglers want a fresh count of what bites in Felwood. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761032, 10, 'Fish caught in Felwood', 0, 0),
(9790063, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Tanaris Waters', 'Catch 10 fish in Tanaris.', 'The Anglers want a fresh count of what bites in Tanaris. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761033, 10, 'Fish caught in Tanaris', 0, 0),
(9790064, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Un''Goro Crater Waters', 'Catch 10 fish in Un''Goro Crater.', 'The Anglers want a fresh count of what bites in Un''Goro Crater. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761034, 10, 'Fish caught in Un''Goro Crater', 0, 0),
(9790065, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Moonglade Waters', 'Catch 10 fish in Moonglade.', 'The Anglers want a fresh count of what bites in Moonglade. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761035, 10, 'Fish caught in Moonglade', 0, 0),
(9790066, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Aerie Peak Salmon', 'Bring a Aerie Peak Salmon from The Hinterlands.', 'A collector has asked the Anglers for a Aerie Peak Salmon, caught in The Hinterlands. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310043, 1),
(9790067, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Andorhal Bonefish', 'Bring a Andorhal Bonefish from Western Plaguelands.', 'A collector has asked the Anglers for a Andorhal Bonefish, caught in Western Plaguelands. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310046, 1),
(9790068, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Talrendis Snapper', 'Bring a Talrendis Snapper from Azshara.', 'A collector has asked the Anglers for a Talrendis Snapper, caught in Azshara. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310088, 1),
(9790069, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Feathermoon Ahi', 'Bring a Feathermoon Ahi from Feralas.', 'A collector has asked the Anglers for a Feathermoon Ahi, caught in Feralas. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310091, 1),
(9790070, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Bloodvenom Lamprey', 'Bring a Bloodvenom Lamprey from Felwood.', 'A collector has asked the Anglers for a Bloodvenom Lamprey, caught in Felwood. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310094, 1),
(9790071, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Gadgetzan Sandfish', 'Bring a Gadgetzan Sandfish from Tanaris.', 'A collector has asked the Anglers for a Gadgetzan Sandfish, caught in Tanaris. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310097, 1),
(9790072, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Golakka Hotspring Carp', 'Bring a Golakka Hotspring Carp from Un''Goro Crater.', 'A collector has asked the Anglers for a Golakka Hotspring Carp, caught in Un''Goro Crater. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310100, 1),
(9790073, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Lake Elune''ara Moonfin', 'Bring a Lake Elune''ara Moonfin from Moonglade.', 'A collector has asked the Anglers for a Lake Elune''ara Moonfin, caught in Moonglade. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310103, 1),
(9790074, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Night Fishing', 'Catch 5 fish at night (9 pm to 5 am, server time).', 'Some fish only show themselves at the right moment. Catch 5 fish at night (9 pm to 5 am, server time), anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761038, 5, 'Fish caught at night (9 pm to 5 am, server time)', 0, 0),
(9790075, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Rain on the Water', 'Catch 5 fish in rain or snow.', 'Some fish only show themselves at the right moment. Catch 5 fish in rain or snow, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761039, 5, 'Fish caught in rain or snow', 0, 0),
(9790076, 2, -1, 40, 35000, 4224, 9311031, 1, 2290, 25000, 'Bounty: School Run', 'Catch 5 fish from a fish school raised with bait.', 'Some fish only show themselves at the right moment. Catch 5 fish from a fish school raised with bait, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761040, 5, 'Fish caught from a fish school raised with bait', 0, 0),
(9790077, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Deadwind Pass Waters', 'Catch 10 fish in Deadwind Pass.', 'The Anglers want a fresh count of what bites in Deadwind Pass. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761017, 10, 'Fish caught in Deadwind Pass', 0, 0),
(9790078, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Burning Steppes Waters', 'Catch 10 fish in Burning Steppes.', 'The Anglers want a fresh count of what bites in Burning Steppes. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761018, 10, 'Fish caught in Burning Steppes', 0, 0),
(9790079, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Eastern Plaguelands Waters', 'Catch 10 fish in Eastern Plaguelands.', 'The Anglers want a fresh count of what bites in Eastern Plaguelands. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761019, 10, 'Fish caught in Eastern Plaguelands', 0, 0),
(9790080, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Winterspring Waters', 'Catch 10 fish in Winterspring.', 'The Anglers want a fresh count of what bites in Winterspring. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761036, 10, 'Fish caught in Winterspring', 0, 0),
(9790081, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Silithus Waters', 'Catch 10 fish in Silithus.', 'The Anglers want a fresh count of what bites in Silithus. Catch 10 fish there, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761037, 10, 'Fish caught in Silithus', 0, 0),
(9790082, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Karazhan Shadowcarp', 'Bring a Karazhan Shadowcarp from Deadwind Pass.', 'A collector has asked the Anglers for a Karazhan Shadowcarp, caught in Deadwind Pass. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310049, 1),
(9790083, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Ash-Coated Snapper', 'Bring a Ash-Coated Snapper from Burning Steppes.', 'A collector has asked the Anglers for a Ash-Coated Snapper, caught in Burning Steppes. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310052, 1),
(9790084, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Stratholme Bloater', 'Bring a Stratholme Bloater from Eastern Plaguelands.', 'A collector has asked the Anglers for a Stratholme Bloater, caught in Eastern Plaguelands. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310055, 1),
(9790085, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Everlook Icefin', 'Bring a Everlook Icefin from Winterspring.', 'A collector has asked the Anglers for a Everlook Icefin, caught in Winterspring. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310106, 1),
(9790086, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Cenarion Hold Sandeel', 'Bring a Cenarion Hold Sandeel from Silithus.', 'A collector has asked the Anglers for a Cenarion Hold Sandeel, caught in Silithus. Bring one to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 0, 0, '', 9310109, 1),
(9790087, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Night Fishing', 'Catch 5 fish at night (9 pm to 5 am, server time).', 'Some fish only show themselves at the right moment. Catch 5 fish at night (9 pm to 5 am, server time), anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761038, 5, 'Fish caught at night (9 pm to 5 am, server time)', 0, 0),
(9790088, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: Rain on the Water', 'Catch 5 fish in rain or snow.', 'Some fish only show themselves at the right moment. Catch 5 fish in rain or snow, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761039, 5, 'Fish caught in rain or snow', 0, 0),
(9790089, 2, -1, 50, 55000, 4224, 9311031, 1, 2290, 25000, 'Bounty: School Run', 'Catch 5 fish from a fish school raised with bait.', 'Some fish only show themselves at the right moment. Catch 5 fish from a fish school raised with bait, anywhere, then report to any Angler Quartermaster.', 'Report to an Angler Quartermaster in any capital.', 9761040, 5, 'Fish caught from a fish school raised with bait', 0, 0);
DELETE FROM `quest_template_addon` WHERE `ID` IN (9790001, 9790002, 9790003, 9790004, 9790005, 9790006, 9790007, 9790008, 9790009, 9790010, 9790011, 9790012, 9790013, 9790014, 9790015, 9790016, 9790017, 9790018, 9790019, 9790020, 9790021, 9790022, 9790023, 9790024, 9790025, 9790026, 9790027, 9790028, 9790029, 9790030, 9790031, 9790032, 9790033, 9790034, 9790035, 9790036, 9790037, 9790038, 9790039, 9790040, 9790041, 9790042, 9790043, 9790044, 9790045, 9790046, 9790047, 9790048, 9790049, 9790050, 9790051, 9790052, 9790053, 9790054, 9790055, 9790056, 9790057, 9790058, 9790059, 9790060, 9790061, 9790062, 9790063, 9790064, 9790065, 9790066, 9790067, 9790068, 9790069, 9790070, 9790071, 9790072, 9790073, 9790074, 9790075, 9790076, 9790077, 9790078, 9790079, 9790080, 9790081, 9790082, 9790083, 9790084, 9790085, 9790086, 9790087, 9790088, 9790089);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `SpecialFlags`) VALUES
(9790001, 19, 1),
(9790002, 19, 1),
(9790003, 19, 1),
(9790004, 19, 1),
(9790005, 19, 1),
(9790006, 19, 1),
(9790007, 19, 1),
(9790008, 19, 1),
(9790009, 19, 1),
(9790010, 19, 1),
(9790011, 19, 1),
(9790012, 19, 1),
(9790013, 19, 1),
(9790014, 19, 1),
(9790015, 19, 1),
(9790016, 19, 1),
(9790017, 19, 1),
(9790018, 19, 1),
(9790019, 19, 1),
(9790020, 19, 1),
(9790021, 19, 1),
(9790022, 19, 1),
(9790023, 19, 1),
(9790024, 19, 1),
(9790025, 19, 1),
(9790026, 29, 1),
(9790027, 29, 1),
(9790028, 29, 1),
(9790029, 29, 1),
(9790030, 29, 1),
(9790031, 29, 1),
(9790032, 29, 1),
(9790033, 29, 1),
(9790034, 29, 1),
(9790035, 29, 1),
(9790036, 29, 1),
(9790037, 29, 1),
(9790038, 29, 1),
(9790039, 29, 1),
(9790040, 29, 1),
(9790041, 39, 1),
(9790042, 39, 1),
(9790043, 39, 1),
(9790044, 39, 1),
(9790045, 39, 1),
(9790046, 39, 1),
(9790047, 39, 1),
(9790048, 39, 1),
(9790049, 39, 1),
(9790050, 39, 1),
(9790051, 39, 1),
(9790052, 39, 1),
(9790053, 39, 1),
(9790054, 39, 1),
(9790055, 39, 1),
(9790056, 39, 1),
(9790057, 39, 1),
(9790058, 49, 1),
(9790059, 49, 1),
(9790060, 49, 1),
(9790061, 49, 1),
(9790062, 49, 1),
(9790063, 49, 1),
(9790064, 49, 1),
(9790065, 49, 1),
(9790066, 49, 1),
(9790067, 49, 1),
(9790068, 49, 1),
(9790069, 49, 1),
(9790070, 49, 1),
(9790071, 49, 1),
(9790072, 49, 1),
(9790073, 49, 1),
(9790074, 49, 1),
(9790075, 49, 1),
(9790076, 49, 1),
(9790077, 255, 1),
(9790078, 255, 1),
(9790079, 255, 1),
(9790080, 255, 1),
(9790081, 255, 1),
(9790082, 255, 1),
(9790083, 255, 1),
(9790084, 255, 1),
(9790085, 255, 1),
(9790086, 255, 1),
(9790087, 255, 1),
(9790088, 255, 1),
(9790089, 255, 1);
DELETE FROM `creature_queststarter` WHERE `quest` IN (9790001, 9790002, 9790003, 9790004, 9790005, 9790006, 9790007, 9790008, 9790009, 9790010, 9790011, 9790012, 9790013, 9790014, 9790015, 9790016, 9790017, 9790018, 9790019, 9790020, 9790021, 9790022, 9790023, 9790024, 9790025, 9790026, 9790027, 9790028, 9790029, 9790030, 9790031, 9790032, 9790033, 9790034, 9790035, 9790036, 9790037, 9790038, 9790039, 9790040, 9790041, 9790042, 9790043, 9790044, 9790045, 9790046, 9790047, 9790048, 9790049, 9790050, 9790051, 9790052, 9790053, 9790054, 9790055, 9790056, 9790057, 9790058, 9790059, 9790060, 9790061, 9790062, 9790063, 9790064, 9790065, 9790066, 9790067, 9790068, 9790069, 9790070, 9790071, 9790072, 9790073, 9790074, 9790075, 9790076, 9790077, 9790078, 9790079, 9790080, 9790081, 9790082, 9790083, 9790084, 9790085, 9790086, 9790087, 9790088, 9790089);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(9760001, 9790001),
(9760001, 9790002),
(9760001, 9790003),
(9760001, 9790004),
(9760001, 9790005),
(9760001, 9790006),
(9760001, 9790007),
(9760001, 9790008),
(9760001, 9790009),
(9760001, 9790010),
(9760001, 9790011),
(9760001, 9790012),
(9760001, 9790013),
(9760001, 9790014),
(9760001, 9790015),
(9760001, 9790016),
(9760001, 9790017),
(9760001, 9790018),
(9760001, 9790019),
(9760001, 9790020),
(9760001, 9790021),
(9760001, 9790022),
(9760001, 9790023),
(9760001, 9790024),
(9760001, 9790025),
(9760001, 9790026),
(9760001, 9790027),
(9760001, 9790028),
(9760001, 9790029),
(9760001, 9790030),
(9760001, 9790031),
(9760001, 9790032),
(9760001, 9790033),
(9760001, 9790034),
(9760001, 9790035),
(9760001, 9790036),
(9760001, 9790037),
(9760001, 9790038),
(9760001, 9790039),
(9760001, 9790040),
(9760001, 9790041),
(9760001, 9790042),
(9760001, 9790043),
(9760001, 9790044),
(9760001, 9790045),
(9760001, 9790046),
(9760001, 9790047),
(9760001, 9790048),
(9760001, 9790049),
(9760001, 9790050),
(9760001, 9790051),
(9760001, 9790052),
(9760001, 9790053),
(9760001, 9790054),
(9760001, 9790055),
(9760001, 9790056),
(9760001, 9790057),
(9760001, 9790058),
(9760001, 9790059),
(9760001, 9790060),
(9760001, 9790061),
(9760001, 9790062),
(9760001, 9790063),
(9760001, 9790064),
(9760001, 9790065),
(9760001, 9790066),
(9760001, 9790067),
(9760001, 9790068),
(9760001, 9790069),
(9760001, 9790070),
(9760001, 9790071),
(9760001, 9790072),
(9760001, 9790073),
(9760001, 9790074),
(9760001, 9790075),
(9760001, 9790076),
(9760001, 9790077),
(9760001, 9790078),
(9760001, 9790079),
(9760001, 9790080),
(9760001, 9790081),
(9760001, 9790082),
(9760001, 9790083),
(9760001, 9790084),
(9760001, 9790085),
(9760001, 9790086),
(9760001, 9790087),
(9760001, 9790088),
(9760001, 9790089);
DELETE FROM `creature_questender` WHERE `quest` IN (9790001, 9790002, 9790003, 9790004, 9790005, 9790006, 9790007, 9790008, 9790009, 9790010, 9790011, 9790012, 9790013, 9790014, 9790015, 9790016, 9790017, 9790018, 9790019, 9790020, 9790021, 9790022, 9790023, 9790024, 9790025, 9790026, 9790027, 9790028, 9790029, 9790030, 9790031, 9790032, 9790033, 9790034, 9790035, 9790036, 9790037, 9790038, 9790039, 9790040, 9790041, 9790042, 9790043, 9790044, 9790045, 9790046, 9790047, 9790048, 9790049, 9790050, 9790051, 9790052, 9790053, 9790054, 9790055, 9790056, 9790057, 9790058, 9790059, 9790060, 9790061, 9790062, 9790063, 9790064, 9790065, 9790066, 9790067, 9790068, 9790069, 9790070, 9790071, 9790072, 9790073, 9790074, 9790075, 9790076, 9790077, 9790078, 9790079, 9790080, 9790081, 9790082, 9790083, 9790084, 9790085, 9790086, 9790087, 9790088, 9790089);
INSERT INTO `creature_questender` (`id`, `quest`) VALUES
(9760001, 9790001),
(9760001, 9790002),
(9760001, 9790003),
(9760001, 9790004),
(9760001, 9790005),
(9760001, 9790006),
(9760001, 9790007),
(9760001, 9790008),
(9760001, 9790009),
(9760001, 9790010),
(9760001, 9790011),
(9760001, 9790012),
(9760001, 9790013),
(9760001, 9790014),
(9760001, 9790015),
(9760001, 9790016),
(9760001, 9790017),
(9760001, 9790018),
(9760001, 9790019),
(9760001, 9790020),
(9760001, 9790021),
(9760001, 9790022),
(9760001, 9790023),
(9760001, 9790024),
(9760001, 9790025),
(9760001, 9790026),
(9760001, 9790027),
(9760001, 9790028),
(9760001, 9790029),
(9760001, 9790030),
(9760001, 9790031),
(9760001, 9790032),
(9760001, 9790033),
(9760001, 9790034),
(9760001, 9790035),
(9760001, 9790036),
(9760001, 9790037),
(9760001, 9790038),
(9760001, 9790039),
(9760001, 9790040),
(9760001, 9790041),
(9760001, 9790042),
(9760001, 9790043),
(9760001, 9790044),
(9760001, 9790045),
(9760001, 9790046),
(9760001, 9790047),
(9760001, 9790048),
(9760001, 9790049),
(9760001, 9790050),
(9760001, 9790051),
(9760001, 9790052),
(9760001, 9790053),
(9760001, 9790054),
(9760001, 9790055),
(9760001, 9790056),
(9760001, 9790057),
(9760001, 9790058),
(9760001, 9790059),
(9760001, 9790060),
(9760001, 9790061),
(9760001, 9790062),
(9760001, 9790063),
(9760001, 9790064),
(9760001, 9790065),
(9760001, 9790066),
(9760001, 9790067),
(9760001, 9790068),
(9760001, 9790069),
(9760001, 9790070),
(9760001, 9790071),
(9760001, 9790072),
(9760001, 9790073),
(9760001, 9790074),
(9760001, 9790075),
(9760001, 9790076),
(9760001, 9790077),
(9760001, 9790078),
(9760001, 9790079),
(9760001, 9790080),
(9760001, 9790081),
(9760001, 9790082),
(9760001, 9790083),
(9760001, 9790084),
(9760001, 9790085),
(9760001, 9790086),
(9760001, 9790087),
(9760001, 9790088),
(9760001, 9790089);

-- Two pools per bracket, one bounty a day from each: the bracket's travel bounties, then its trophy and
-- condition bounties.
DELETE FROM `pool_quest` WHERE `entry` IN (9790001, 9790002, 9790003, 9790004, 9790005, 9790006, 9790007, 9790008, 9790009, 9790010, 9790011, 9790012, 9790013, 9790014, 9790015, 9790016, 9790017, 9790018, 9790019, 9790020, 9790021, 9790022, 9790023, 9790024, 9790025, 9790026, 9790027, 9790028, 9790029, 9790030, 9790031, 9790032, 9790033, 9790034, 9790035, 9790036, 9790037, 9790038, 9790039, 9790040, 9790041, 9790042, 9790043, 9790044, 9790045, 9790046, 9790047, 9790048, 9790049, 9790050, 9790051, 9790052, 9790053, 9790054, 9790055, 9790056, 9790057, 9790058, 9790059, 9790060, 9790061, 9790062, 9790063, 9790064, 9790065, 9790066, 9790067, 9790068, 9790069, 9790070, 9790071, 9790072, 9790073, 9790074, 9790075, 9790076, 9790077, 9790078, 9790079, 9790080, 9790081, 9790082, 9790083, 9790084, 9790085, 9790086, 9790087, 9790088, 9790089);
DELETE FROM `pool_template` WHERE `entry` IN (9790001, 9790002, 9790003, 9790004, 9790005, 9790006, 9790007, 9790008, 9790009, 9790010);
INSERT INTO `pool_template` (`entry`, `max_limit`, `description`) VALUES
(9790001, 1, 'WCME: Angler bounties, travel, bracket start'),
(9790002, 1, 'WCME: Angler bounties, trophy or condition, bracket start'),
(9790003, 1, 'WCME: Angler bounties, travel, bracket 55'),
(9790004, 1, 'WCME: Angler bounties, trophy or condition, bracket 55'),
(9790005, 1, 'WCME: Angler bounties, travel, bracket 130'),
(9790006, 1, 'WCME: Angler bounties, trophy or condition, bracket 130'),
(9790007, 1, 'WCME: Angler bounties, travel, bracket 205'),
(9790008, 1, 'WCME: Angler bounties, trophy or condition, bracket 205'),
(9790009, 1, 'WCME: Angler bounties, travel, bracket 330'),
(9790010, 1, 'WCME: Angler bounties, trophy or condition, bracket 330');
INSERT INTO `pool_quest` (`entry`, `pool_entry`, `description`) VALUES
(9790001, 9790001, 'Bounty: Dun Morogh Waters'),
(9790002, 9790001, 'Bounty: Elwynn Forest Waters'),
(9790003, 9790001, 'Bounty: Tirisfal Glades Waters'),
(9790004, 9790001, 'Bounty: Loch Modan Waters'),
(9790005, 9790001, 'Bounty: Westfall Waters'),
(9790006, 9790001, 'Bounty: Silverpine Forest Waters'),
(9790007, 9790001, 'Bounty: Durotar Waters'),
(9790008, 9790001, 'Bounty: Mulgore Waters'),
(9790009, 9790001, 'Bounty: Teldrassil Waters'),
(9790010, 9790001, 'Bounty: The Barrens Waters'),
(9790011, 9790001, 'Bounty: Darkshore Waters'),
(9790012, 9790002, 'Bounty: Frostgill Trout'),
(9790013, 9790002, 'Bounty: Goldshire Perch'),
(9790014, 9790002, 'Bounty: Brill Mudsucker'),
(9790015, 9790002, 'Bounty: Dam Breaker Carp'),
(9790016, 9790002, 'Bounty: Moonbrook Mullet'),
(9790017, 9790002, 'Bounty: Pyrewood Pike'),
(9790018, 9790002, 'Bounty: Razor Hill Snapper'),
(9790019, 9790002, 'Bounty: Bloodhoof Minnow'),
(9790020, 9790002, 'Bounty: Dolanaar Moonminnow'),
(9790021, 9790002, 'Bounty: Ratchet Grouper'),
(9790022, 9790002, 'Bounty: Auberdine Herring'),
(9790023, 9790002, 'Bounty: Night Fishing'),
(9790024, 9790002, 'Bounty: Rain on the Water'),
(9790025, 9790002, 'Bounty: School Run'),
(9790026, 9790003, 'Bounty: Redridge Mountains Waters'),
(9790027, 9790003, 'Bounty: Duskwood Waters'),
(9790028, 9790003, 'Bounty: Wetlands Waters'),
(9790029, 9790003, 'Bounty: Hillsbrad Foothills Waters'),
(9790030, 9790003, 'Bounty: Ashenvale Waters'),
(9790031, 9790003, 'Bounty: Stonetalon Mountains Waters'),
(9790032, 9790004, 'Bounty: Lakeshire Bass'),
(9790033, 9790004, 'Bounty: Raven Hill Catfish'),
(9790034, 9790004, 'Bounty: Menethil Mudskipper'),
(9790035, 9790004, 'Bounty: Southshore Flounder'),
(9790036, 9790004, 'Bounty: Astranaar Perch'),
(9790037, 9790004, 'Bounty: Sun Rock Trout'),
(9790038, 9790004, 'Bounty: Night Fishing'),
(9790039, 9790004, 'Bounty: Rain on the Water'),
(9790040, 9790004, 'Bounty: School Run'),
(9790041, 9790005, 'Bounty: Alterac Mountains Waters'),
(9790042, 9790005, 'Bounty: Arathi Highlands Waters'),
(9790043, 9790005, 'Bounty: Stranglethorn Vale Waters'),
(9790044, 9790005, 'Bounty: Swamp of Sorrows Waters'),
(9790045, 9790005, 'Bounty: Dustwallow Marsh Waters'),
(9790046, 9790005, 'Bounty: Thousand Needles Waters'),
(9790047, 9790005, 'Bounty: Desolace Waters'),
(9790048, 9790006, 'Bounty: Snowmelt Trout'),
(9790049, 9790006, 'Bounty: Refuge Pointe Perch'),
(9790050, 9790006, 'Bounty: Booty Bay Barracuda'),
(9790051, 9790006, 'Bounty: Stonard Bogfish'),
(9790052, 9790006, 'Bounty: Brackenwall Bogeel'),
(9790053, 9790006, 'Bounty: Freewind Cliffjumper'),
(9790054, 9790006, 'Bounty: Shadowprey Bonefish'),
(9790055, 9790006, 'Bounty: Night Fishing'),
(9790056, 9790006, 'Bounty: Rain on the Water'),
(9790057, 9790006, 'Bounty: School Run'),
(9790058, 9790007, 'Bounty: The Hinterlands Waters'),
(9790059, 9790007, 'Bounty: Western Plaguelands Waters'),
(9790060, 9790007, 'Bounty: Azshara Waters'),
(9790061, 9790007, 'Bounty: Feralas Waters'),
(9790062, 9790007, 'Bounty: Felwood Waters'),
(9790063, 9790007, 'Bounty: Tanaris Waters'),
(9790064, 9790007, 'Bounty: Un''Goro Crater Waters'),
(9790065, 9790007, 'Bounty: Moonglade Waters'),
(9790066, 9790008, 'Bounty: Aerie Peak Salmon'),
(9790067, 9790008, 'Bounty: Andorhal Bonefish'),
(9790068, 9790008, 'Bounty: Talrendis Snapper'),
(9790069, 9790008, 'Bounty: Feathermoon Ahi'),
(9790070, 9790008, 'Bounty: Bloodvenom Lamprey'),
(9790071, 9790008, 'Bounty: Gadgetzan Sandfish'),
(9790072, 9790008, 'Bounty: Golakka Hotspring Carp'),
(9790073, 9790008, 'Bounty: Lake Elune''ara Moonfin'),
(9790074, 9790008, 'Bounty: Night Fishing'),
(9790075, 9790008, 'Bounty: Rain on the Water'),
(9790076, 9790008, 'Bounty: School Run'),
(9790077, 9790009, 'Bounty: Deadwind Pass Waters'),
(9790078, 9790009, 'Bounty: Burning Steppes Waters'),
(9790079, 9790009, 'Bounty: Eastern Plaguelands Waters'),
(9790080, 9790009, 'Bounty: Winterspring Waters'),
(9790081, 9790009, 'Bounty: Silithus Waters'),
(9790082, 9790010, 'Bounty: Karazhan Shadowcarp'),
(9790083, 9790010, 'Bounty: Ash-Coated Snapper'),
(9790084, 9790010, 'Bounty: Stratholme Bloater'),
(9790085, 9790010, 'Bounty: Everlook Icefin'),
(9790086, 9790010, 'Bounty: Cenarion Hold Sandeel'),
(9790087, 9790010, 'Bounty: Night Fishing'),
(9790088, 9790010, 'Bounty: Rain on the Water'),
(9790089, 9790010, 'Bounty: School Run');

-- The Tackle Box: opened with its own spell (patch E9 rolls what is inside).
DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;
CREATE TEMPORARY TABLE `wcme_angler_item` SELECT * FROM `item_template` WHERE `entry` = 6351;
UPDATE `wcme_angler_item` SET `entry` = 9311031, `class` = 15, `subclass` = 0, `SoundOverrideSubclass` = -1, `Material` = 2, `displayid` = 9342, `InventoryType` = 0, `sheath` = 0, `name` = 'Tackle Box', `description` = 'Rewarded by the Anglers. Right-click to open.', `Quality` = 2, `Flags` = 0, `FlagsExtra` = 0, `flagsCustom` = 0, `BuyPrice` = 0, `SellPrice` = 0, `ItemLevel` = 20, `RequiredLevel` = 0, `AllowableClass` = -1, `AllowableRace` = -1, `RequiredSkill` = 0, `RequiredSkillRank` = 0, `requiredspell` = 0, `RequiredReputationFaction` = 0, `RequiredReputationRank` = 0, `maxcount` = 0, `stackable` = 20, `bonding` = 1, `RandomProperty` = 0, `RandomSuffix` = 0, `itemset` = 0, `startquest` = 0, `ScriptName` = '', `duration` = 0, `ItemLimitCategory` = 0, `HolidayId` = 0, `BagFamily` = 0, `ScalingStatDistribution` = 0, `ScalingStatValue` = 0, `stat_type1` = 0, `stat_value1` = 0, `stat_type2` = 0, `stat_value2` = 0, `stat_type3` = 0, `stat_value3` = 0, `stat_type4` = 0, `stat_value4` = 0, `stat_type5` = 0, `stat_value5` = 0, `stat_type6` = 0, `stat_value6` = 0, `stat_type7` = 0, `stat_value7` = 0, `stat_type8` = 0, `stat_value8` = 0, `stat_type9` = 0, `stat_value9` = 0, `stat_type10` = 0, `stat_value10` = 0, `spellid_1` = 9990137, `spelltrigger_1` = 0, `spellcharges_1` = -1, `spellppmRate_1` = 0, `spellcooldown_1` = -1, `spellcategory_1` = 0, `spellcategorycooldown_1` = -1, `spellid_2` = 0, `spelltrigger_2` = 0, `spellcharges_2` = 0, `spellppmRate_2` = 0, `spellcooldown_2` = -1, `spellcategory_2` = 0, `spellcategorycooldown_2` = -1, `spellid_3` = 0, `spelltrigger_3` = 0, `spellcharges_3` = 0, `spellppmRate_3` = 0, `spellcooldown_3` = -1, `spellcategory_3` = 0, `spellcategorycooldown_3` = -1, `spellid_4` = 0, `spelltrigger_4` = 0, `spellcharges_4` = 0, `spellppmRate_4` = 0, `spellcooldown_4` = -1, `spellcategory_4` = 0, `spellcategorycooldown_4` = -1, `spellid_5` = 0, `spelltrigger_5` = 0, `spellcharges_5` = 0, `spellppmRate_5` = 0, `spellcooldown_5` = -1, `spellcategory_5` = 0, `spellcategorycooldown_5` = -1 WHERE `entry` = 6351;
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_angler_item`;
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) SELECT `entry`, `class`, `subclass`, `SoundOverrideSubclass`, `Material`, `displayid`, `InventoryType`, `sheath` FROM `wcme_angler_item`;
DROP TEMPORARY TABLE IF EXISTS `wcme_angler_item`;
