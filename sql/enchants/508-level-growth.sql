-- Numbers that grow with your level as the texts say (26 Dec 2026). These texts give "level x growth + base", but the
-- server counted the growth from the level of the spell, stopped it between ranks, or used another growth.
-- points = what the effect has at the level of its spell, per_level = the growth in the text; the text's base is the
-- number the spell had. Black Widow Strike got the same earlier (its base in spell_dbc).
-- Read at server start by patch G2. The client's numbers are separate (client-patch): its texts add the growth
-- themselves. File 496 empties the table first and runs before this one. Safe to run again.
-- Replayed on the test server, not tested in game.
DELETE FROM `wcme_spell_tuning` WHERE `spell` IN
    (271912, 271913, 271914, 271915, 271916, 276013, 276218, 276920, 276936, 276937, 276938, 276939, 276940,
    276941, 276942, 276943, 276944, 276945, 276946, 281696, 283450, 283890, 284553, 284644, 284803, 284952,
    285071, 285079, 285149, 285694, 285730, 286035, 286036, 286037, 286038, 286039, 286040, 286041, 954637,
    986010, 1580666, 1589094);
INSERT INTO `wcme_spell_tuning` (`spell`, `effect`, `points`, `roll`, `per_level`) VALUES
(271912, 0, 314, NULL, 2.88), -- Dragon Roar
(271913, 0, 388, NULL, 2.88),
(271914, 0, 462, NULL, 2.88),
(271915, 0, 536, NULL, 2.88),
(271916, 0, 609, NULL, 2.88),
(276013, 0, 9, NULL, 4), -- Bitter Cold
(276218, 0, 81, NULL, 7), -- Carnage Incarnate
(276218, 1, 31, NULL, 1.5),
(276920, 0, 7, NULL, 0.72), -- Grove Medicine
(276936, 0, 10, NULL, 1.23), -- Medicinal Sting
(276937, 0, 18, NULL, 1.23),
(276938, 0, 33, NULL, 1.23),
(276939, 0, 42, NULL, 1.23),
(276940, 0, 51, NULL, 1.23),
(276941, 0, 59, NULL, 1.23),
(276942, 0, 73, NULL, 1.23),
(276943, 0, 78, NULL, 1.23),
(276944, 0, 83, NULL, 1.23),
(276945, 0, 87, NULL, 1.23),
(276946, 0, 119, NULL, 1.23),
(281696, 0, 42, NULL, 2), -- Ice Age
(283450, 0, 4, NULL, 3), -- Scattered Burst
(283890, 0, 8, NULL, 6), -- Spell Shield
(284553, 0, 39, NULL, 2.8), -- Psychic Trauma
(284644, 0, 25, NULL, 0.8), -- Disease Cloud
(284803, 1, 52, NULL, 1), -- Earthborer Acid
(284803, 2, 15, NULL, 1),
(284952, 0, 70, NULL, 2.89), -- Ragefire Cleave
(285071, 1, 11, NULL, 2.1), -- Shredding Shot
(285079, 0, 186, NULL, 4), -- Explosive Entrance
(285149, 0, 56, NULL, 3), -- Absolute Zero
(285694, 0, 37, NULL, 1.7), -- Hell Scream
(285730, 0, 1, NULL, 0.5), -- Earthen Restoration
(286035, 0, 71, NULL, 1.7), -- Hell Scream
(286036, 0, 104, NULL, 1.7),
(286037, 0, 138, NULL, 1.7),
(286038, 0, 173, NULL, 1.7),
(286039, 0, 209, NULL, 1.7),
(286040, 0, 240, NULL, 1.7),
(286041, 0, 274, NULL, 1.7),
(954637, 0, 611, NULL, 4), -- Timed Charge
(986010, 0, 2, NULL, 7), -- Carnage Incarnate
(1580666, 0, 42, NULL, 2), -- Ice Age
(1589094, 0, 56, NULL, 3); -- Absolute Zero
