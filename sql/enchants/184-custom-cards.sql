-- Mystic Enchant cards we add or switch on for Wildcard (client-patch/custom_cards.py writes this file; the
-- client patch carries the same cards and scrolls). Needs the build with LoadExtraCards in
-- patches/mystic-enchants-wildcard.patch; a server without it ignores wcme_mystic_enchant. Safe to run again:
-- 000-reset empties wcme_mystic_enchant and removes the scroll items listed in wcme_owned first.
INSERT INTO `wcme_mystic_enchant` (`id`, `spell`, `item`, `weight`, `quality`, `required_level`, `realms`, `class_mask`, `comment`) VALUES
(1235411, 1571194, 403833, 100.0, 4, 0, 1, 513, 'Echoing Warcry: sql/enchants/185-custom-card-effects-1.sql'),
(1725430, 275043, 9990001, 100.0, 4, 0, 1, 512, 'Assault and Battery: sql/enchants/185-custom-card-effects-1.sql'),
(1725431, 1576284, 9990002, 100.0, 4, 0, 1, 512, 'Corrupted Maelstrom Weapon: sql/enchants/185-custom-card-effects-1.sql'),
(1725432, 277850, 9990003, 100.0, 4, 0, 1, 512, 'Arcanesworn: patches/55-talent-fixes.ps1, sql/enchants/186-custom-card-effects-2.sql'),
(1725433, 275462, 9990004, 100.0, 4, 0, 1, 512, 'Arcane Divinity: patches/55-talent-fixes.ps1, sql/enchants/186-custom-card-effects-2.sql'),
(1725434, 277880, 9990005, 100.0, 5, 0, 1, 512, 'Arcane Crusade: patches/55-talent-fixes.ps1, sql/enchants/186-custom-card-effects-2.sql'),
(1725435, 9990069, 9990006, 100.0, 4, 0, 1, 512, 'Virulent Harvest: mystic-enchants-scripts.patch (wcme_virulent_harvest)'),
(1725436, 9990071, 9990007, 100.0, 4, 0, 1, 512, 'Feeding Frenzy: mystic-enchants-scripts.patch (spell_wcme_feeding_frenzy)'),
(1725437, 9990073, 9990008, 100.0, 4, 0, 1, 512, 'Accelerated Decay: mystic-enchants-scripts.patch, sql/enchants/238-dk-enchant-code.sql'),
(1725438, 9990075, 9990009, 100.0, 4, 0, 1, 512, 'Blighted Earth: patches/C2-disease-pull-rework.ps1'),
(1725439, 9990076, 9990010, 100.0, 4, 0, 1, 512, 'Polarity Shift: patches/D0-arcane-shield-enchants.ps1, sql/enchants/316-arcane-shield-enchants.sql'),
(1725440, 9990079, 9990011, 100.0, 4, 0, 1, 512, 'Arcane Reactor: patches/D0-arcane-shield-enchants.ps1, sql/enchants/316-arcane-shield-enchants.sql'),
(1725441, 9990084, 9990012, 100.0, 4, 0, 1, 512, 'Twilight Maelstrom: sql/enchants/324-twilight-maelstrom.sql'),
(1725442, 9990086, 9990013, 100.0, 5, 0, 1, 512, 'Phaseblade Vanguard: patches/D2-phaseblade-vanguard.ps1, sql/enchants/327-phaseblade-vanguard.sql'),
(1725443, 9990099, 9990014, 100.0, 4, 0, 1, 512, 'Second Companion: patches/D3-stable-companions.ps1'),
(1725444, 9990100, 9990015, 100.0, 4, 0, 1, 512, 'Third Companion: patches/D3-stable-companions.ps1'),
(4073, 982567, 132581, 100.0, 4, 0, 1, 512, 'Abjurer''s Ward: Arcane: sql/enchants/499-hidden-enchants.sql'),
(4074, 982572, 132582, 100.0, 4, 0, 1, 512, 'Abjurer''s Ward: Fire: sql/enchants/499-hidden-enchants.sql'),
(4078, 982605, 132586, 100.0, 4, 0, 1, 512, 'Abjurer''s Ward: Frost: sql/enchants/499-hidden-enchants.sql'),
(4152, 983600, 134890, 100.0, 4, 0, 1, 512, 'Ol'' Bloodsurge: sql/enchants/499-hidden-enchants.sql'),
(4249, 997217, 134409, 100.0, 4, 0, 1, 512, 'Consumed By Shadows: sql/enchants/499-hidden-enchants.sql');
-- Each new card's scroll: a copy of a Wildcard scroll of the same quality, renamed. INSERT IGNORE leaves an
-- item that already has the number alone (the card then rolls as that item: check the number is free).
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('item_template', 9990001), ('item_dbc', 9990001), ('item_template', 9990002), ('item_dbc', 9990002), ('item_template', 9990003), ('item_dbc', 9990003), ('item_template', 9990004), ('item_dbc', 9990004), ('item_template', 9990005), ('item_dbc', 9990005), ('item_template', 9990006), ('item_dbc', 9990006), ('item_template', 9990007), ('item_dbc', 9990007), ('item_template', 9990008), ('item_dbc', 9990008), ('item_template', 9990009), ('item_dbc', 9990009), ('item_template', 9990010), ('item_dbc', 9990010), ('item_template', 9990011), ('item_dbc', 9990011), ('item_template', 9990012), ('item_dbc', 9990012), ('item_template', 9990013), ('item_dbc', 9990013), ('item_template', 9990014), ('item_dbc', 9990014), ('item_template', 9990015), ('item_dbc', 9990015);
INSERT IGNORE INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`, `InventoryType`, `SheatheType`) VALUES (9990001, 0, 6, -1, 8, 24653, 0, 0), (9990002, 0, 6, -1, 8, 24653, 0, 0), (9990003, 0, 6, -1, 8, 24653, 0, 0), (9990004, 0, 6, -1, 8, 24653, 0, 0), (9990005, 0, 6, -1, 8, 137561, 0, 0), (9990006, 0, 6, -1, 8, 24653, 0, 0), (9990007, 0, 6, -1, 8, 24653, 0, 0), (9990008, 0, 6, -1, 8, 24653, 0, 0), (9990009, 0, 6, -1, 8, 24653, 0, 0), (9990010, 0, 6, -1, 8, 24653, 0, 0), (9990011, 0, 6, -1, 8, 24653, 0, 0), (9990012, 0, 6, -1, 8, 24653, 0, 0), (9990013, 0, 6, -1, 8, 137561, 0, 0), (9990014, 0, 6, -1, 8, 24653, 0, 0), (9990015, 0, 6, -1, 8, 24653, 0, 0);
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990001, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Assault and Battery');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990002, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Corrupted Maelstrom Weapon');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990003, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Arcanesworn');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990004, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Arcane Divinity');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175930;
UPDATE `wcme_card_scroll` SET `entry` = 9990005, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Arcane Crusade');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990006, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Virulent Harvest');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990007, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Feeding Frenzy');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990008, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Accelerated Decay');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990009, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Blighted Earth');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990010, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Polarity Shift');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990011, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Arcane Reactor');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990012, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Twilight Maelstrom');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175930;
UPDATE `wcme_card_scroll` SET `entry` = 9990013, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Phaseblade Vanguard');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990014, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Second Companion');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
CREATE TEMPORARY TABLE `wcme_card_scroll` AS SELECT * FROM `item_template` WHERE `entry` = 1175751;
UPDATE `wcme_card_scroll` SET `entry` = 9990015, `name` = CONCAT(SUBSTRING_INDEX(`name`, ': ', 1), ': Third Companion');
INSERT IGNORE INTO `item_template` SELECT * FROM `wcme_card_scroll`;
DROP TEMPORARY TABLE IF EXISTS `wcme_card_scroll`;
