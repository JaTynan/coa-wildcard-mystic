-- Ability review batch 74 (21 Dec 2026), group B: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Cataclysm (Mystic Enchant 917778; talent 40550): the enchant's damage bonus names Inferno, but its class mask only
--    had the bit of an unused Inferno spell (22699), not the one of the meteor that Inferno casts (22703). Effect 1's
--    mask now has both, as the talent's ranks do. The talent itself (17778-17780) is unchanged and works.
--    Data only: live at the next start.
-- 2. Chaos Bolt (40896), Abyssal Insight (41867): code in patch 55's batch 74 group B section (next build). Before the
--    build: absorb shields and partial resists still cut a Hero's Chaos Bolt, and Abyssal Insight's spell penetration
--    only grows at the next login. No rows.
-- 3. Aftermath (40561), Bane (40551): no change here.
-- Safe to run again: 000-reset removes owned spell_dbc rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 917778);

DELETE FROM `spell_dbc` WHERE `ID` = 917778;
INSERT INTO `spell_dbc` VALUES
(917778, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 2, 2, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 96, 4096, 33554689, 96, 4096, 33554432, 0, 0, 0, 0, 0, 1197, 0, 0, 'Cataclysm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0);
