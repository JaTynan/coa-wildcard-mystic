-- Wind Slam (Epic 979187, 25 Dec 2026, found by the combat sim). Paraphrased.
-- A Windfury hit grants a buff (979188) that your next Slam, Judgement, Shield Slam or Shield of Righteousness uses up to
-- hit the enemies around you. The core has no rule for that buff: every weapon ability set the slam off, for the
-- 6 seconds the buff lasts (each Windfury hit renews it), and nothing used it up. Now, as the talent's buff is meant to work (284261, files 249 and 433):
-- 1. Shield Slam or Shield of Righteousness uses it up and casts the slam that also slows attacks (979189).
-- 2. Slam or a Judgement (all their versions) uses it up and casts the slam without the slow (979185).
-- 3. The 10% more chance for Windfury comes with the enchant itself, as its text has it. It was on the buff's second
--    effect, so it was only there for 15 seconds after an ability. That effect now casts the slam without the slow.
-- The rules name no spell of their own: each effect casts the one in its data. A rule that names one skips the step that
-- uses the buff up (seen in the sim, 25 Dec).
-- Data only; read at server start. Safe to run again. Replayed in the sim, not tested in game.
DELETE FROM `spell_dbc` WHERE `ID` IN (979187, 979188);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 979187), ('spell_dbc', 979188), ('core_script', 979188);
INSERT INTO `spell_dbc` VALUES
(979187, 0, 0, 0, 464, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 16, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 64, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, 9, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 979188, 0, 0, 0.0, 0.0, 0.0, 8388608, 0, 0, 0, 0, 256, 0, 0, 0, 0, 0, 23595, 0, 0, 'Wind Slam', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 4', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 10146847, 20, 20, 20, 20, 20, 20, 20, 20, 0, 0, 0, 0, 0, 0, 0, 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1065353216.0, 1065353216.0, 1065353216.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(979188, 0, 0, 0, 0, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 272, 100, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 979189, 979185, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 23595, 0, 0, 'Wind Slam', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 10146987, 20, 20, 20, 20, 20, 20, 20, 20, 0, 0, 0, 0, 0, 0, 0, 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1065353216.0, 1065353216.0, 1065353216.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 979188 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (979188, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 979188 AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(979188, 0, 200, 'direct_damage', 0,
    '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 911005 911006 911007 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411',
    100, 0, '', '', '', '979188', '', 0, 0,
    'WCME: Wind Slam (Epic): Shield Slam or Shield of Righteousness uses the buff up: slam and slow'),
(979188, 1, 200, 'direct_damage', 0,
    '20187 20467 31804 31898 50782 50783 53726 53733 54158 271905 272096 275048 275052 275053 275054 275055 275056 275057 275058 277551 277857 288850 902139 902231 902232 902233 902234 902235 902236 902237 902238 903242 903243 903244 903245 903246 903247 954260 954426 975096 978826 978992 978993 978994 978995 978996 978997 978998 984296 984764 984765 984766 984767 984768 984769 984770 984771 1120187 1120467 1131804 1131898 1150782 1150783 1153726 1153733 1154158 1569424 1574554 1574555 1574556 1574557 1574558 1574559 1574560 1574561 1579334',
    100, 0, '', '', '', '979188', '', 0, 0,
    'WCME: Wind Slam (Epic): Slam or a Judgement uses the buff up: slam without the slow');
