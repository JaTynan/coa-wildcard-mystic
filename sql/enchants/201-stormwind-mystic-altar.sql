-- Permanent Mystic Enchanting altars in Stormwind's Trade District and Orgrimmar's Valley of Strength (James, 2 Dec
-- 2026: "First permanent mystic altar here", from .gps at the spot he stood: map 0, zone 1519, area 10221, X
-- -8828.8955, Y 634.6896, Z 94.57534, facing 3.8990746; then map 1, zone 1637, area 10228, X 1653.5858, Y -4431.4575, Z
-- 17.235819, facing 1.4255133). The core counts a player as at an altar when one of its altar objects is within 10
-- yards (AltarNearby in AscensionMysticEnchant.cpp); applying, buying, reforging and disenchanting enchants all need
-- that. The object is the Ancient Enchanting Altar (80148), the same one the core already places out in the world
-- (rev_20261006_00_ancient_enchanting_altars.sql), so its look and size are known to work. World data only; read at
-- server start. Guids 9750001 onward are in a range no core file uses; the next altar takes the next guid. Listed in
-- wcme_owned as gameobject. This file deletes and re-adds them by guid in one transaction, not 000-reset, so a patch
-- night that stops before this file (11 Dec) leaves the altars standing. Removing an altar needs a file that deletes
-- its guid. Safe to run again.
-- James moved the Stormwind altar in game on 10 Dec (the spawned altar overlapped everything); its position here is the
-- one he saved. An in-game move saves the row again without its Comment, so the delete here goes by
-- guid alone (Comment stays WCME: as a label). A later in-game move lasts only until the next start unless this file
-- is updated.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('gameobject', 9750001), ('gameobject', 9750002);
START TRANSACTION;
DELETE FROM `gameobject` WHERE `guid` IN (9750001, 9750002);
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`,
    `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`,
    `state`, `ScriptName`, `VerifiedBuild`, `Comment`) VALUES
(9750001, 80148, 0, 1519, 10221, 1, 1, -8797.83, 639.1, 94.3896, 3.32191, 0, 0, -0.995938, 0.090038, 300, 0,
    1, '', NULL, 'WCME: permanent Mystic altar, Stormwind Trade District'),
(9750002, 80148, 1, 1637, 10228, 1, 1, 1653.5858, -4431.4575, 17.235819, 1.4255133, 0, 0, 0.6539218, 0.7565621, 300, 0,
    1, '', NULL, 'WCME: permanent Mystic altar, Orgrimmar Valley of Strength');
COMMIT;
