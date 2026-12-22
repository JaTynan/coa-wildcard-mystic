-- Ability review batch 73 (21 Dec 2026), group A: defects the last batches noted. Paraphrased; no tooltip text.
-- 1. Calibrate Aim (849100, taught by the Mystic Enchant 986100): script in patch 55's batch 73 group A section grants
--    Calibrated for a Shot started in the middle third of the channel (next build). Rows: the script's binding, its
--    hidden mark 1191020, and the gauge buff 849101 without its stack-removing helper, so it climbs with the channel.
--    Before the build: the gauge climbs, but still nothing grants Calibrated.
-- 2. Carnage Incarnate (Mystic Enchant 986008): the Consume Blood buff 986021 heals and spends a stack when you are hit
--    below 50% health, once every 10 seconds (proc row and health condition). The enchant's own proc row lets Maul and
--    Swipe (Bear) through to its script; Rend (Carnage) (986011, all ranks) gets the core's Rend script (its weapon
--    damage share) and ours. Before the build: every Maul and Swipe (Bear) hit draws one Consume Blood, without Taste
--    for Blood and without Carnage Incarnate at 12 stacks, and Rend (Carnage) keeps rank 1's flat part.
-- 3. Celestial Fury (Mystic Enchant 986118): Wrath cast under Nature's Grace gives a stack; an Arcane hit deals the area
--    damage and spends a stack, one per cast; the area damage gets its spell and attack power shares. Data only; the
--    stack is spent by an effect the build with batch 69 repaired.
-- 4. Stat to spell power auras (aura 174): no rows.
-- Safe to run again: 000-reset removes owned rows, WCME: conditions and spell_wcme_ bindings; this file deletes its own.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 849101), ('spell_dbc', 1191020),
    ('spell_proc', 986008), ('spell_proc', 986021), ('spell_proc', 986118), ('spell_proc', 986119),
    ('spell_bonus_data', 986121), ('core_script', -986011);

DELETE FROM `spell_dbc` WHERE `ID` IN (849101, 1191020);
INSERT INTO `spell_dbc` VALUES
(849101, 0, 0, 0, 262160, 132096, 0, 67108864, 128, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 60, 60, 65, 3, 0, 0, 0, 0, 1, 0.0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 42, 4, 0, 2000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 849054, 0, 0.0, 0.0, 0.0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24957, 0, 0, 'Calibrating...', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 1, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1191020, 0, 0, 0, 448, 132096, 1073741824, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 60, 60, 407, 3, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 262143, 262143, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2236, 0, 0, 'Calibration attempt', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (986008, 986021, 986118, 986119);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(986008, 0, 7, 0x800, 0x100000, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0x1, 0, 100, 0, 0),
(986021, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x2, 0x0, 0x2, 0x2, 0, 100, 10000, 0),
(986118, 0, 7, 0x1, 0x0, 0x0, 0x10000, 0x0, 0x1, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(986119, 64, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x2, 0x2, 0, 100, 100, 0);

-- 24 = a proc's condition. Target 0 = who acts, 1 = who is acted on. 38 = health percent (2 = below); 1 = has this aura.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 24 AND `SourceEntry` IN (986021, 986118)
    AND `Comment` LIKE 'WCME:%';
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(24, 0, 986021, 0, 0, 38, 1, 50, 2, 0, 0, 0, 0, '', 'WCME: Consume Blood heals only when hit below 50% health'),
(24, 0, 986118, 0, 0, 1, 0, 16886, 0, 0, 0, 0, 0, '', 'WCME: Celestial Fury stack only under Nature''s Grace');

DELETE FROM `spell_bonus_data` WHERE `entry` = 986121;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(986121, 0.065, 0, 0.42, 0, 'WCME: Celestial Fury (Mystic Enchant 986118)');

DELETE FROM `spell_script_names` WHERE (`spell_id` = 849100 AND `ScriptName` = 'spell_wcme_b73a_calibrate_aim')
    OR (`spell_id` = 986008 AND `ScriptName` = 'spell_wcme_b73a_draw_blood')
    OR (`spell_id` = -986011 AND `ScriptName` IN ('spell_warr_rend', 'spell_wcme_b73a_rend_carnage'));
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(849100, 'spell_wcme_b73a_calibrate_aim'),
(986008, 'spell_wcme_b73a_draw_blood'),
(-986011, 'spell_warr_rend'),
(-986011, 'spell_wcme_b73a_rend_carnage');

-- Ability review batch 73 (21 Dec 2026), group B: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Molten Core (talent 40602; 47245-47247, CoA 1147245-1147247): with Fel Core, one Chaos Bolt spent two of the three
--    charges. The helper that takes the charge (276073) carries two charge effects, one for rank 3's buff and one for
--    rank 1's, and the server lets either effect find any rank of the buff (CoA ranks too), so both hit the same one.
--    A Chaos Bolt spends one charge now, as Incinerate and Soul Fire do: the first effect finds every stock rank and
--    the CoA rank 3, and the other two name CoA ranks 2 and 1, which are not one rank chain.
-- 2. Nemesis (talent 40889; 63117, 63121, 63123): the 6 second window of the rank 3 bonus (863121) had one proc charge
--    and an empty damage modifier for every Warlock spell, so another instant-hit Warlock spell (Immolate, Conflagrate)
--    used the window up and Hand of Gul'dan went on cooldown before its second cast. The window has no charge or proc
--    now; its scripts (patch 55) alone open and close it.
--    The CoA Ritual of Doom (1118540) lacked the class flag the stock one carries, so the stock ranks' cooldown cut
--    missed it; it has the flag now. The client patch gives the client the same flag for the cooldown it shows.
-- 3. Ritual of Doom (40228): the CoA copy (1118540) names a portal, game object 1177193, that the world data does not
--    have, so the cast made nothing. The portal is a copy of the stock one (177193): five participants, the same
--    sacrifice and the same Doomguard. It is made and owned only if the world data does not already have it.
-- 4. Ritual of Summoning (40055, stock 698): refused while the High-Risk ruleset (1004019) is on, as its text says. The
--    CoA copy's text has no such line, so it is left alone.
-- 5. Shadow Ward, Summon Felhunter: checked, no change.
-- Data only: live at the next start. Safe to run again: 000-reset removes the owned rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 863121), ('spell_dbc', 1118540), ('spell_dbc', 276073);
DELETE FROM `spell_dbc` WHERE `ID` IN (863121, 1118540, 276073);
INSERT INTO `spell_dbc` VALUES
(863121, 0, 0, 0, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3315, 0, 0, 'Nemesis', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1118540, 0, 0, 0, 33619968, 131077, 0, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7, 1800000, 0, 31, 0, 48142, 0, 101, 0, 0, 60, 60, 3, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 16583, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 50, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 47, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1177193, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4963, 0, 99, 0, 50, 'Ritual of Doom', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 80, 133, 1500, 0, 5, 0, 0, 1048640, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(276073, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 65536, 100, 3, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 171, 171, 171, 0, 0, 0, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 71165, 1171162, 1147383, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 15050, 0, 2366, 0, 0, 'Molten Core charge removal', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'gameobject_template', 1177193 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM `gameobject_template` WHERE `entry` = 1177193);
DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_gameobject_template`;
CREATE TEMPORARY TABLE `wcme_tmp_gameobject_template` SELECT * FROM `gameobject_template` WHERE `entry` = 177193;
UPDATE `wcme_tmp_gameobject_template` SET `entry` = 1177193;
INSERT IGNORE INTO `gameobject_template` SELECT * FROM `wcme_tmp_gameobject_template`
WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'gameobject_template');
DROP TEMPORARY TABLE `wcme_tmp_gameobject_template`;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 698 AND `Comment` LIKE 'WCME:%';
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
  `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
  `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 698, 0, 0, 1, 0, 1004019, 0, 0, 1, 60, 0, '', 'WCME: Ritual of Summoning refused in High-Risk mode');
