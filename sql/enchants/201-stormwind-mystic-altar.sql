-- A permanent Mystic Enchanting altar in Stormwind's Trade District (James, 2 Dec 2026: "First permanent mystic altar
-- here", from .gps at the spot he stood: map 0, zone 1519, area 10221, X -8828.8955, Y 634.6896, Z 94.57534, facing
-- 3.8990746). The core counts a player as at an altar when one of its altar objects is within 10 yards
-- (AltarNearby in AscensionMysticEnchant.cpp); applying, buying, reforging and disenchanting enchants all need that.
-- The object is the Ancient Enchanting Altar (80148), the same one the core already places out in the world
-- (rev_20261006_00_ancient_enchanting_altars.sql), so its look and size are known to work. World data only; read at
-- server start. Guid 9750001 is in a range no core file uses. Listed in wcme_owned as gameobject, so 000-reset removes it first and
-- deleting this file removes the altar. Safe to run again.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('gameobject', 9750001);
DELETE FROM `gameobject` WHERE `guid` = 9750001;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `position_x`, `position_y`,
    `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`,
    `state`, `ScriptName`, `VerifiedBuild`, `Comment`) VALUES
(9750001, 80148, 0, 1519, 10221, 1, 1, -8828.8955, 634.6896, 94.57534, 3.8990746, 0, 0, 0.9291309, -0.3697510, 300, 0,
    1, '', NULL, 'WCME: permanent Mystic altar, Stormwind Trade District');
