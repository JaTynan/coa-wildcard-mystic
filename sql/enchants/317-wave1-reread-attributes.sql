-- Spell attributes found missing in the phase 1 re-read of the wave 1 fixes (14 Dec 2026).
-- Dragon Roar ignores armor. Its tooltip makes the roar's damage
-- armor-piercing on every rank of both learnable versions (271895 ranks, CoA's 954250 ranks), but nothing set the
-- ignore-armor attribute, so armor reduced it like any physical hit. Pattern of file 218 (Colossus Smash).
-- Carnage Incarnate (276203): each second's damage (276218) is split among the enemies it hits, as its tooltip gives
-- it; every enemy took the full amount. Its self-heal is a separate effect and is not split.
-- Data only: no build. 000-reset removes every owned spell_custom_attr row.
-- Not tested in game: unverified until a player report or an automated test.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_custom_attr', 271895), ('spell_custom_attr', 271912),
('spell_custom_attr', 271913), ('spell_custom_attr', 271914), ('spell_custom_attr', 271915),
('spell_custom_attr', 271916), ('spell_custom_attr', 954250), ('spell_custom_attr', 954716),
('spell_custom_attr', 954717), ('spell_custom_attr', 954718), ('spell_custom_attr', 954719),
('spell_custom_attr', 954720), ('spell_custom_attr', 276218);
DELETE FROM `spell_custom_attr` WHERE `spell_id` IN (271895, 271912, 271913, 271914, 271915, 271916, 954250, 954716,
    954717, 954718, 954719, 954720, 276218);
INSERT INTO `spell_custom_attr` (`spell_id`, `attributes`) VALUES
(271895, 32768), (271912, 32768), (271913, 32768), (271914, 32768), (271915, 32768), (271916, 32768),
(954250, 32768), (954716, 32768), (954717, 32768), (954718, 32768), (954719, 32768), (954720, 32768),
(276218, 8);
