-- 46 Mystic Enchants that work through server code but could not roll: the dud check (SkipDudSpells) sees no effect
-- in their own spell and leaves them out of the scrolls (James, 26 Dec 2026: "Add them all"). Each was run with and
-- without the enchant on the test server and gave its effect. Fire Walk With Me (952120) and Blood Drinker (965389)
-- also could not roll; both had a fault, so patches/G4-crash-and-speed-field.ps1 fixes them and lets them roll from
-- that build on. Data only; read at server start. Safe to run again. Tested on the test server, not in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 983604);

DELETE FROM `wcme_enchant_override` WHERE `enchant_spell` IN
    (982567, 982572, 982605, 81503, 81216, 81110, 84453, 81522, 118636, 81453, 918182, 978709, 81186, 979777, 81446,
    850068, 81213, 997217, 850070, 850069, 81255, 850071, 850072, 954126, 81090, 81506, 81188, 979050, 81466, 984696,
    81181, 84378, 954636, 84471, 911167, 954626, 977988, 81472, 81263, 118704, 118033, 81140, 983600, 81096, 954646,
    850073);
INSERT INTO `wcme_enchant_override` (`enchant_spell`, `roll`, `comment`) VALUES
    (982567, 1, 'Abjurer''s Ward: Arcane: works through server code'),
    (982572, 1, 'Abjurer''s Ward: Fire: works through server code'),
    (982605, 1, 'Abjurer''s Ward: Frost: works through server code'),
    (81503, 1, 'Desperation: works through server code'),
    (81216, 1, 'Do The Stance Dance: works through server code'),
    (81110, 1, 'Duck Hunting: works through server code'),
    (84453, 1, 'Flash of Adrenaline: works through server code'),
    (81522, 1, 'Frost Reserve: works through server code'),
    (118636, 1, 'Glyph of Blood Strike: works through server code'),
    (81453, 1, 'Group Think: works through server code'),
    (918182, 1, 'Improved Life Tap: works through server code'),
    (978709, 1, 'Master of Arms: works through server code'),
    (81186, 1, 'Spectre: works through server code'),
    (979777, 1, 'Sword and Thunder: works through server code'),
    (81446, 1, 'Ursoc''s Blessing: works through server code'),
    (850068, 1, 'Aether Mangle: works through server code'),
    (81213, 1, 'Chilling Blows: works through server code'),
    (997217, 1, 'Consumed By Shadows: works through server code'),
    (850070, 1, 'Dawn Mangle: works through server code'),
    (850069, 1, 'Dusk Mangle: works through server code'),
    (81255, 1, 'Final Shield: works through server code'),
    (850071, 1, 'Flame Mangle: works through server code'),
    (850072, 1, 'Frost Mangle: works through server code'),
    (954126, 1, 'High Winds: works through server code'),
    (81090, 1, 'I Have The High Ground: works through server code'),
    (81506, 1, 'Lingering Death: works through server code'),
    (81188, 1, 'Pestilent Opportunist: works through server code'),
    (979050, 1, 'Predatory Nature: works through server code'),
    (81466, 1, 'Roots of The Forest: works through server code'),
    (984696, 1, 'Saber Fangs: works through server code'),
    (81181, 1, 'Shooting Stars: works through server code'),
    (84378, 1, 'Suffocating Roots: works through server code'),
    (954636, 1, 'Timed Charge: works through server code'),
    (84471, 1, 'Twilight: works through server code'),
    (911167, 1, 'Unstoppable Force: works through server code'),
    (954626, 1, 'Void Teleportation: works through server code'),
    (977988, 1, 'Deter and Punish: works through server code'),
    (81472, 1, 'Dominant Word: Shield: works through server code'),
    (81263, 1, 'Down For The Count: works through server code'),
    (118704, 1, 'Glyph of Mirror Image: works through server code'),
    (118033, 1, 'Glyph of Swiftmend: works through server code'),
    (81140, 1, 'Lightning Mastery: works through server code'),
    (983600, 1, 'Ol'' Bloodsurge: works through server code'),
    (81096, 1, 'Raising Hell: works through server code'),
    (954646, 1, 'Spreading Roots: works through server code'),
    (850073, 1, 'Storm Mangle: works through server code');

-- Ol' Bloodsurge (983600): its buff (983604) was never used up, so every Slam for 6 sec was free and the 20% for the
-- next ability never came. One Slam now uses it, as a stack: Slam is marked not to spend charges.
DELETE FROM `spell_proc` WHERE `SpellId` = 983604;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(983604, 0, 4, 0x200000, 0, 0, 87312, 7, 4, 0, 24, 0, 0, 100, 0, 0);

-- Their scrolls. A card whose scroll is not in item_template stays out of every roll, and some scrolls exist only as
-- an "Ascension Appearance" placeholder made from Item.dbc. A missing scroll is added and a placeholder gets the
-- values its siblings have; a scroll that is already right is left alone. 000-reset turns ours into placeholders and
-- never deletes them, because the server throws away a scroll in a player's bag whose item is gone. Five are
-- Worldforged cards, which no scroll gives: file 184 switches those on.
DROP TEMPORARY TABLE IF EXISTS `wcme_hidden_scroll`;
CREATE TEMPORARY TABLE `wcme_hidden_scroll` (`item` INT UNSIGNED NOT NULL PRIMARY KEY, `name` VARCHAR(255) NOT NULL,
    `display` INT UNSIGNED NOT NULL, `quality` TINYINT UNSIGNED NOT NULL, `spell` INT UNSIGNED NOT NULL);
INSERT INTO `wcme_hidden_scroll` (`item`, `name`, `display`, `quality`, `spell`) VALUES
    (132108, 'Timed Charge', 61954, 4, 954636),
    (132133, 'Spreading Roots', 138808, 4, 954646),
    (132256, 'Predatory Nature', 139904, 4, 979050),
    (132581, 'Abjurer''s Ward: Arcane', 139915, 4, 982567),
    (132582, 'Abjurer''s Ward: Fire', 139965, 4, 982572),
    (132586, 'Abjurer''s Ward: Frost', 139975, 4, 982605),
    (134409, 'Consumed By Shadows', 139947, 4, 997217),
    (134890, 'Ol'' Bloodsurge', 138248, 4, 983600),
    (200643, 'Saber Fangs', 138728, 4, 984696),
    (200704, 'Aether Mangle', 170601, 3, 850068),
    (200789, 'Dusk Mangle', 170602, 3, 850069),
    (200926, 'Dawn Mangle', 170603, 3, 850070),
    (200927, 'Flame Mangle', 170604, 3, 850071),
    (200966, 'Frost Mangle', 170605, 3, 850072),
    (200967, 'Storm Mangle', 170606, 3, 850073),
    (202603, 'Glyph of Swiftmend', 46087, 2, 118033),
    (202854, 'Glyph of Blood Strike', 137703, 2, 118636),
    (202877, 'Glyph of Mirror Image', 5612, 2, 118704),
    (1175767, 'Improved Life Tap', 45337, 3, 918182),
    (1175922, 'I Have The High Ground', 137893, 4, 81090),
    (1175926, 'Raising Hell', 137528, 4, 81096),
    (1175933, 'Duck Hunting', 138987, 4, 81110),
    (1175944, 'Lightning Mastery', 31685, 4, 81140),
    (1175957, 'Shooting Stars', 137747, 4, 81181),
    (1175960, 'Spectre', 137885, 4, 81186),
    (1175961, 'Pestilent Opportunist', 139172, 4, 81188),
    (1175966, 'Chilling Blows', 137775, 4, 81213),
    (1175969, 'Do The Stance Dance', 137411, 4, 81216),
    (1175982, 'Final Shield', 16334, 4, 81255),
    (1175985, 'Down For The Count', 137769, 4, 81263),
    (1176040, 'Ursoc''s Blessing', 5933, 4, 81446),
    (1176042, 'Group Think', 46188, 4, 81453),
    (1176045, 'Roots of The Forest', 41705, 4, 81466),
    (1176049, 'Dominant Word: Shield', 139556, 5, 81472),
    (1176057, 'Desperation', 137991, 4, 81503),
    (1176059, 'Lingering Death', 137953, 4, 81506),
    (1176069, 'Frost Reserve', 139254, 4, 81522),
    (1176090, 'Suffocating Roots', 138023, 4, 84378),
    (1176102, 'Flash of Adrenaline', 138137, 4, 84453),
    (1176107, 'Twilight', 139212, 4, 84471),
    (1178415, 'Unstoppable Force', 137514, 4, 911167),
    (1178426, 'Fire Walk With Me', 15251, 4, 952120),
    (1178441, 'High Winds', 137739, 4, 954126),
    (1178512, 'Blood Drinker', 137397, 4, 965389),
    (1178668, 'Deter and Punish', 138050, 4, 977988),
    (1178704, 'Master of Arms', 139412, 4, 978709),
    (1178760, 'Sword and Thunder', 51793, 4, 979777),
    (1234982, 'Void Teleportation', 137346, 4, 954626);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`)
SELECT 'item_scroll', `s`.`item` FROM `wcme_hidden_scroll` `s`
LEFT JOIN `item_template` `i` ON `i`.`entry` = `s`.`item` WHERE `i`.`entry` IS NULL;
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`)
SELECT 'item_scroll', `s`.`item` FROM `wcme_hidden_scroll` `s`
JOIN `item_template` `i` ON `i`.`entry` = `s`.`item` AND `i`.`name` = CONCAT('Ascension Appearance ', `s`.`item`);
INSERT IGNORE INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`,
    `Quality`)
SELECT `item`, 0, 6, -1, `name`, `display`, `quality` FROM `wcme_hidden_scroll`;
UPDATE `item_template` `i` JOIN `wcme_hidden_scroll` `s` ON `s`.`item` = `i`.`entry`
JOIN `wcme_owned` `o` ON `o`.`id` = `i`.`entry` AND `o`.`tbl` = 'item_scroll'
SET `i`.`name` = CONCAT('Mystic Scroll: ', `s`.`name`), `i`.`Quality` = `s`.`quality`, `i`.`Flags` = 134217792,
    `i`.`SellPrice` = 1, `i`.`AllowableClass` = 512, `i`.`AllowableRace` = -1, `i`.`ItemLevel` = 60,
    `i`.`RequiredLevel` = 0, `i`.`stackable` = 1, `i`.`description` = CONCAT('@re:', `s`.`spell`, ':0@');
DROP TEMPORARY TABLE IF EXISTS `wcme_hidden_scroll`;
