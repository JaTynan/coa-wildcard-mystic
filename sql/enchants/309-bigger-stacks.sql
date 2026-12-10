-- Bigger stacks (James, 10 Dec 2026: WoW Forever style quality of life). Stock items only (entries up to 56806, the
-- highest stock 3.3.5 item); CoA's own items keep their sizes. Only items that stack to 5, 10 or 20 change:
--   trade goods (class 7: cloth, leather, ore and bars, herbs, meat, elemental, enchanting, parts, and engineering
--   explosives such as grenades and dynamite): 10 times
--   (20 to 200, 10 to 100, 5 to 50);
--   potions, elixirs, flasks, scrolls, food and drink, bandages (class 0, subclasses 1-5 and 7), reagents (class 15
--   subclass 1, class 5): 5 times (20 to 100, 10 to 50, 5 to 25).
-- Items with a carry limit (maxcount, for example battleground potions) keep theirs. About 1,600 stock items.
-- The client takes stack sizes from the server's item answer and caches it: players clear Cache\WDB once.
-- The auction house bot keeps listing stacks of at most 20 (server-settings.txt, ListingStack.MaxStackSize).
-- The first run keeps each changed item's old size in wcme_backup_item_stack; 000-reset puts it back first, so the
-- file is safe to run again and deleting it restores the old sizes (stacks players already hold above the old size
-- stay as they are). The backup is a snapshot: a later core change to one of these items' sizes is not picked up.
-- Data only, read at server start. Not tested in game.
INSERT IGNORE INTO `wcme_backup_item_stack` (`entry`, `stackable`)
SELECT `entry`, `stackable` FROM `item_template`
WHERE `entry` <= 56806 AND `maxcount` = 0 AND `stackable` IN (5, 10, 20)
    AND (`class` = 7 OR (`class` = 0 AND `subclass` IN (1, 2, 3, 4, 5, 7)) OR (`class` = 15 AND `subclass` = 1)
        OR `class` = 5);
UPDATE `item_template` `t` JOIN `wcme_backup_item_stack` `b` ON `b`.`entry` = `t`.`entry`
SET `t`.`stackable` = `b`.`stackable` * IF(`t`.`class` = 7, 10, 5);
