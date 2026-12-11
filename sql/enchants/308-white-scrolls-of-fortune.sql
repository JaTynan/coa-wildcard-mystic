-- Scrolls of Fortune become white (Common) items instead of Artifact (James, 10 Dec 2026). The client's loot toast
-- pops up for every item of Epic quality or higher that lands in the bags, one toast per item number, and a Case of
-- Fortune holds twenty different scrolls (one per specialization, core migration 39_manastorm_fortune_case_loot), so
-- each case opened gave about twenty popups. Toasts skip anything below Epic. Bots also announced every Artifact
-- scroll they looted (server-settings.txt, BroadcastChanceLootingItemArtifact). The sixty numbered scrolls change:
-- I to XX plain, Abilities and Talents (all Quality 6 in acore_world and acore_world_wildcard on 10 Dec). The cases
-- and the class 13 "Scroll of Fortune" credit (101399, which the client never toasts) keep their quality. Quality is
-- not in the client's Item.dbc: the client takes it from the server's item answer and caches it, so players clear
-- Cache\WDB once. 000-reset puts Quality 6 back first. Data only, read at server start. Not tested in game.
UPDATE `item_template` SET `Quality` = 1 WHERE `entry` IN (97913, 97914, 97915, 97916, 97917, 97918, 97919, 97920,
    97921, 97922, 97923, 97924, 97925, 97926, 97927, 97928, 97929, 97930, 97931, 97932, 97933, 97934, 97935, 97936,
    97937, 97938, 97939, 97940, 97941, 97942, 97943, 97944, 97945, 97946, 97947, 97948, 97949, 97950, 97951, 97952,
    752026, 752027, 752028, 752029, 752039, 752040, 752041, 752042, 752043, 752044, 752045, 752046, 1101244, 1111244,
    1121244, 1131244, 1141244, 1151244, 1161244, 1171244);
