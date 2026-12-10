-- Fix wave 2, code batch 17 (9 Dec 2026): the code parts that data batch 17 (files 281 and 282) left out. Switches on the scripts
-- in patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 17"; that section's Vampiric Bite part needs no rows:
--   Vampiric Bite (37659, 285759 and 285761-285765; Reborn 1590429-1590433): its periodic damage can critically strike
--     (the coefficients of all eleven ids are in file 281).
--   Mayhem (37563, 285018 and 285020-285024; twin 982941-982946; Reborn 1588745-1588750, all three with the same text): each
--     combo point spent adds 0.1495 SP and 0.097175 AP. The rows below set the coefficients to 0 so the Spell.dbc coefficient
--     is not added on top. On the old binary (before the build with this version of patch 55) the rows alone take Mayhem's
--     spell power share away and nothing adds it back.
--   Tectonic Shockwave (37603): each enemy its damage spell 285340 hits grants the caster one stack of Tectonic Echo (285344);
--     the twins 983636 and 1589596 grant their own Echo (983637, 1589597). File 282 makes one cast fire 285340 once.
--
-- Until that build the bindings below name scripts the server does not have (it logs them and goes on). Safe to run again:
-- 000-reset removes every spell_wcme_ binding and owned spell_bonus_data row. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 285018),
('spell_bonus_data', 285020),
('spell_bonus_data', 285021),
('spell_bonus_data', 285022),
('spell_bonus_data', 285023),
('spell_bonus_data', 285024),
('spell_bonus_data', 982941),
('spell_bonus_data', 982942),
('spell_bonus_data', 982943),
('spell_bonus_data', 982944),
('spell_bonus_data', 982945),
('spell_bonus_data', 982946),
('spell_bonus_data', 1588745),
('spell_bonus_data', 1588746),
('spell_bonus_data', 1588747),
('spell_bonus_data', 1588748),
('spell_bonus_data', 1588749),
('spell_bonus_data', 1588750);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (285018, 285020, 285021, 285022, 285023, 285024, 982941, 982942, 982943,
    982944, 982945, 982946, 1588745, 1588746, 1588747, 1588748, 1588749, 1588750);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(285018, 0, 0, 0, 0, 'WCME: Mayhem rank 1 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(285020, 0, 0, 0, 0, 'WCME: Mayhem rank 2 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(285021, 0, 0, 0, 0, 'WCME: Mayhem rank 3 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(285022, 0, 0, 0, 0, 'WCME: Mayhem rank 4 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(285023, 0, 0, 0, 0, 'WCME: Mayhem rank 5 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(285024, 0, 0, 0, 0, 'WCME: Mayhem rank 6 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(982941, 0, 0, 0, 0, 'WCME: Mayhem (twin) rank 1 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(982942, 0, 0, 0, 0, 'WCME: Mayhem (twin) rank 2 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(982943, 0, 0, 0, 0, 'WCME: Mayhem (twin) rank 3 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(982944, 0, 0, 0, 0, 'WCME: Mayhem (twin) rank 4 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(982945, 0, 0, 0, 0, 'WCME: Mayhem (twin) rank 5 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(982946, 0, 0, 0, 0, 'WCME: Mayhem (twin) rank 6 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(1588745, 0, 0, 0, 0, 'WCME: Mayhem (Reborn copy) rank 1 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(1588746, 0, 0, 0, 0, 'WCME: Mayhem (Reborn copy) rank 2 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(1588747, 0, 0, 0, 0, 'WCME: Mayhem (Reborn copy) rank 3 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(1588748, 0, 0, 0, 0, 'WCME: Mayhem (Reborn copy) rank 4 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(1588749, 0, 0, 0, 0, 'WCME: Mayhem (Reborn copy) rank 5 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)'),
(1588750, 0, 0, 0, 0, 'WCME: Mayhem (Reborn copy) rank 6 (per combo point: 0.1495 SP, 0.097175 AP from spell_wcme_w2c17_mayhem)');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_w2c17_mayhem', 'spell_wcme_w2c17_tectonic_shockwave');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(285018, 'spell_wcme_w2c17_mayhem'),
(285020, 'spell_wcme_w2c17_mayhem'),
(285021, 'spell_wcme_w2c17_mayhem'),
(285022, 'spell_wcme_w2c17_mayhem'),
(285023, 'spell_wcme_w2c17_mayhem'),
(285024, 'spell_wcme_w2c17_mayhem'),
(982941, 'spell_wcme_w2c17_mayhem'),
(982942, 'spell_wcme_w2c17_mayhem'),
(982943, 'spell_wcme_w2c17_mayhem'),
(982944, 'spell_wcme_w2c17_mayhem'),
(982945, 'spell_wcme_w2c17_mayhem'),
(982946, 'spell_wcme_w2c17_mayhem'),
(1588745, 'spell_wcme_w2c17_mayhem'),
(1588746, 'spell_wcme_w2c17_mayhem'),
(1588747, 'spell_wcme_w2c17_mayhem'),
(1588748, 'spell_wcme_w2c17_mayhem'),
(1588749, 'spell_wcme_w2c17_mayhem'),
(1588750, 'spell_wcme_w2c17_mayhem'),
(285340, 'spell_wcme_w2c17_tectonic_shockwave'),
(983636, 'spell_wcme_w2c17_tectonic_shockwave'),
(1589596, 'spell_wcme_w2c17_tectonic_shockwave');
