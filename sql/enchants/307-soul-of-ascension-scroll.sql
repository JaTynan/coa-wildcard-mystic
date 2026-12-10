-- Icy Onslaught's scroll (card 1725407, spell 299100) is item 9200838, which the core's harvested data (pending migration
-- 20261005_01) makes an orange stackable reagent called "Soul of Ascension" (class 15, subclass 1). The enchant window's
-- scroll list and right-click take only class 0, subclass 6 scrolls, so players could neither list nor use it (James,
-- 10 Dec 2026). It becomes a scroll like its siblings 9200839-9200841: same type, quality, flags, price and level, named
-- after its enchant. Copies players already hold change with it (same item number). The client patch types the item the
-- same way (client-patch/custom_cards.py, SCROLL_TYPE_FIXES). 000-reset puts the core's values back first. Data only,
-- read at server start. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('item_dbc', 9200838);

UPDATE `item_template` SET `class` = 0, `subclass` = 6, `SoundOverrideSubclass` = -1,
    `name` = 'Mystic Scroll: Icy Onslaught', `Quality` = 4, `Flags` = 134217792, `FlagsExtra` = 0, `BuyPrice` = 300000,
    `SellPrice` = 1, `InventoryType` = 0, `AllowableClass` = 512, `AllowableRace` = -1, `ItemLevel` = 60,
    `RequiredLevel` = 0, `maxcount` = 0, `stackable` = 1, `bonding` = 0
WHERE `entry` = 9200838;

DELETE FROM `item_dbc` WHERE `ID` = 9200838;
INSERT INTO `item_dbc` (`ID`, `ClassID`, `SubclassID`, `Sound_Override_Subclassid`, `Material`, `DisplayInfoID`,
    `InventoryType`, `SheatheType`) VALUES
(9200838, 0, 6, -1, 8, 24164, 0, 0);
