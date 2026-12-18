-- Ability review batch 29 (18 Dec 2026), group A: priority-2 code rows. Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 29 group A) unless a row below says otherwise; these rows bind it and give it data.
-- 1. Power of Light (talent 853510-853512): the healing from attack power and melee crit parts of all three ranks are
--    restored in C++ (stock-shape table). Rank 3's capstone (853513, a share of base mana) gets its own proc row:
--    helpful spells that heal, on hit, every time; spell_wcme_b29a_power_of_light then lets only an untriggered heal
--    with a cast time that the paladin casts on himself through. Ranks 1 and 2 have no capstone.
-- 2. Sheath of Light (talent 53501-53503): C++ only (spell_pal_sheath_of_light, already bound to -53501); no rows.
--    Its effects 0 and 2 stay dummies: the card gives no spell power from attack power.
-- 3. Vampiric Embrace (15286): its heal 15290 is bound to spell_wcme_b29a_vampiric_embrace_heal (each heal at most 5
--    percent of the priest's maximum health; the party share skips the priest). Usable in every shapeshift form: C++.
-- 4. Remorseless Attacks (talent 14144, 14148; Mystic Enchant 1314148): rank 2 is bound to
--    spell_wcme_b29a_remorseless_attacks (Slice and Dice refreshed to its 5 combo point length when the talent
--    triggers); the Mystic Enchant is bound to spell_wcme_b29a_remorseless_enchant (no trigger while the talent is
--    known).
-- 5. Killing Spree (51690): C++ only (dagger bonus of its strikes, and of Mass Killing Spree's splash hit 1190030, in
--    the core's weapon damage); no rows.
-- Until the build with patch 55's batch 29 group A section, the binding names spell_wcme_b29a_* do not exist: the core
-- logs them at start and nothing changes, except that Power of Light rank 3's mana now comes from heals only (still
-- any heal, on any target). Safe to run again: 000-reset removes owned spell_proc rows and every spell_wcme_ binding
-- first; this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 853512);

DELETE FROM `spell_proc` WHERE `SpellId` = 853512;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(853512, 0, 0, 0x0, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` = 853512 AND `ScriptName` = 'spell_wcme_b29a_power_of_light';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (853512, 'spell_wcme_b29a_power_of_light');

DELETE FROM `spell_script_names` WHERE `spell_id` = 15290 AND `ScriptName` = 'spell_wcme_b29a_vampiric_embrace_heal';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (15290, 'spell_wcme_b29a_vampiric_embrace_heal');

DELETE FROM `spell_script_names` WHERE `spell_id` = 14148 AND `ScriptName` = 'spell_wcme_b29a_remorseless_attacks';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (14148, 'spell_wcme_b29a_remorseless_attacks');
DELETE FROM `spell_script_names` WHERE `spell_id` = 1314148 AND `ScriptName` = 'spell_wcme_b29a_remorseless_enchant';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (1314148, 'spell_wcme_b29a_remorseless_enchant');

-- Ability review batch 29 (18 Dec 2026), group B: priority-2 rows. Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 29 group B) unless a row below says otherwise; these rows bind it and give it data.
-- 1. Relentless Strikes (talent 14179, 58422, 58423): C++ (the talent becomes the core's finisher target trigger:
--    7/14/20 percent chance per combo point to restore 25 energy, 35/70/100 at 5 points). Its crossover enchant
--    (1358425) works on its own (CoA effect 1114181) and now rests beside the talent; file 003 no longer links it to
--    914179 (3 more energy on the talent's 14181, which the enchant alone never uses), so the idle enchant adds
--    nothing to the talent.
-- 2. Tidal Force (55198): bound to spell_wcme_b29b_tidal_force (no critical-heal charges). Healing Wave (331 chain,
--    14 ranks) and Lesser Healing Wave (8004 chain, 9 ranks) are bound one by one to spell_wcme_b29b_tidal_force_heal
--    (the echo heal and Restoring Tide while the buff is up); Healing Rain's tick auras (954834, 955063-955068, ranks
--    1-7) to spell_wcme_b29b_tidal_force_rain (they last as long as the lengthened rain). Helper 1190097 (Tidal Echo:
--    a nature heal on a friendly target, no crit, no spell power, the amount the script passes) is the echo.
-- 3. Siphon Life (63108): its heal (63106) is bound to spell_wcme_b29b_siphon_life_heal (the maximum health cap). Its
--    damage bonus to Corruption, Seed of Corruption and Unstable Affliction is the talent's own data (already live).
-- 4. Demonic Circle: Summon (48018): C++ only (Teleport 48020 is held, unsaved, with it, and leaves the action bars
--    when the Summon is forgotten); no rows.
-- 5. Demonic Leap (954521, and 2304521 that an enchant teaches): bound to spell_wcme_b29b_demonic_leap (the 1 sec
--    window and the second leap 954539; the full cooldown starts from the second press). Demonic Burst counts a
--    double leap once (C++).
-- Until the build with patch 55's batch 29 group B section, the binding names spell_wcme_b29b_* do not exist: the core
-- logs them at start and these spells behave as before; helper 1190097 is unused. Safe to run again: 000-reset
-- removes owned spell_dbc rows and every spell_wcme_ binding first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190097);

DELETE FROM `spell_dbc` WHERE `ID` = 1190097;
INSERT INTO `spell_dbc` VALUES
(1190097, 0, 0, 0, 0, 0, 536870912, 536870912, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 58, 0, 176, 0, 0, 'Tidal Echo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 55198 AND `ScriptName` = 'spell_wcme_b29b_tidal_force';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (55198, 'spell_wcme_b29b_tidal_force');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (331, 332, 547, 913, 939, 959, 8005, 10395, 10396, 25357,
    25391, 25396, 49272, 49273, 8004, 8008, 8010, 10466, 10467, 10468, 25420, 49275, 49276) AND
    `ScriptName` = 'spell_wcme_b29b_tidal_force_heal';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(331, 'spell_wcme_b29b_tidal_force_heal'),
(332, 'spell_wcme_b29b_tidal_force_heal'),
(547, 'spell_wcme_b29b_tidal_force_heal'),
(913, 'spell_wcme_b29b_tidal_force_heal'),
(939, 'spell_wcme_b29b_tidal_force_heal'),
(959, 'spell_wcme_b29b_tidal_force_heal'),
(8005, 'spell_wcme_b29b_tidal_force_heal'),
(10395, 'spell_wcme_b29b_tidal_force_heal'),
(10396, 'spell_wcme_b29b_tidal_force_heal'),
(25357, 'spell_wcme_b29b_tidal_force_heal'),
(25391, 'spell_wcme_b29b_tidal_force_heal'),
(25396, 'spell_wcme_b29b_tidal_force_heal'),
(49272, 'spell_wcme_b29b_tidal_force_heal'),
(49273, 'spell_wcme_b29b_tidal_force_heal'),
(8004, 'spell_wcme_b29b_tidal_force_heal'),
(8008, 'spell_wcme_b29b_tidal_force_heal'),
(8010, 'spell_wcme_b29b_tidal_force_heal'),
(10466, 'spell_wcme_b29b_tidal_force_heal'),
(10467, 'spell_wcme_b29b_tidal_force_heal'),
(10468, 'spell_wcme_b29b_tidal_force_heal'),
(25420, 'spell_wcme_b29b_tidal_force_heal'),
(49275, 'spell_wcme_b29b_tidal_force_heal'),
(49276, 'spell_wcme_b29b_tidal_force_heal');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (954834, 955063, 955064, 955065, 955066, 955067, 955068) AND
    `ScriptName` = 'spell_wcme_b29b_tidal_force_rain';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(954834, 'spell_wcme_b29b_tidal_force_rain'),
(955063, 'spell_wcme_b29b_tidal_force_rain'),
(955064, 'spell_wcme_b29b_tidal_force_rain'),
(955065, 'spell_wcme_b29b_tidal_force_rain'),
(955066, 'spell_wcme_b29b_tidal_force_rain'),
(955067, 'spell_wcme_b29b_tidal_force_rain'),
(955068, 'spell_wcme_b29b_tidal_force_rain');

DELETE FROM `spell_script_names` WHERE `spell_id` = 63106 AND `ScriptName` = 'spell_wcme_b29b_siphon_life_heal';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (63106, 'spell_wcme_b29b_siphon_life_heal');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (954521, 2304521) AND
    `ScriptName` = 'spell_wcme_b29b_demonic_leap';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (954521, 'spell_wcme_b29b_demonic_leap'),
    (2304521, 'spell_wcme_b29b_demonic_leap');
