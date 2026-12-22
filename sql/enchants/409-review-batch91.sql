-- Ability review batch 91 (22 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Talonshrike (37003, 277790; Mystic Enchant 1693467 is the same spell): Raptor Strike took time off Fury of the Eagle
--    only 18% of the time (the row of file 007 left the chance open, so the client's 18 applied); the text says every
--    Raptor Strike. The six elemental Raptor Strikes (Mystic, Shadow, Light, Flame, Frost and Storm Talon) count too, as
--    they already did for the damage half. Live at the next start. With the next build both halves need one two-handed
--    weapon and an empty off hand (spell_wcme_b91a_talonshrike); before it, as now.
-- 2. Torrential Riptide (37591, 285267; Mystic Enchant 1693001 is the same spell): the buff (285268) was used up by
--    Riptide but never took its time off Downpour's cooldown, because it had no proc row. Now the Riptide it empowers
--    uses it up when the cast is finished, and the cut (1 sec per stack) happens. Live at the next start. With the next
--    build a Downpour heal on a full-health ally gives no stack, and the Downpour of Mystic Enchant 983523 is cut too.
-- 3. Tempered by Chaos (16606, 299180): with the next build an Incinerate gives Tempered Cleave when it really uses up a
--    Molten Core charge (spell_wcme_b91a_tempered_core on the Molten Core buffs); Chaos Bolt is in the patch.
-- 4. Temporal Distortion (36868, 276361): with the next build its stacks (276346) end when energy runs out.
-- 5. Time Bomb (37517, 284591): Divine Barrage (275465, 275467-275470), the Arcane and Holy version of Arcane Barrage,
--    also takes 8 sec off its cooldown (the script of file 179, already in the server). Live at the next start.
-- Tidecaller's Boon (36505), Swashbuckler: Shocktrooper (37200): patch only. Temple Guardian, Total Lunar Eclipse, Total Solar
-- Eclipse: no change here.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 277790), ('spell_proc', 285268);

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 277790 AND `rule` = 0;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(277790, 0, '2973 14260 14261 14262 14263 14264 14265 14266 27014 31566 32915 48995 48996 63087 355252 831566 1102973 1114260 1114261 1114262 1114263 1114264 1114265 1114266 1127014 1148995 1148996 1163087 904600 904601 904602 904603 904604 904605 904606 904607 904608 904609 904610 904620 904621 904622 904623 904624 904625 904626 904627 904628 904629 904630 904640 904641 904642 904643 904644 904645 904646 904647 904648 904649 904650 904660 904661 904662 904663 904664 904665 904666 904667 904668 904669 904670 904680 904681 904682 904683 904684 904685 904686 904687 904688 904689 904690 904700 904701 904702 904703 904704 904705 904706 904707 904708 904709 904710',
    0, '', '', 100, 0, 'reduce_cooldown', '277595 277596 852289 2334518', 4000,
    'Talonshrike: Raptor Strike takes 4 sec off Fury of the Eagle');

DELETE FROM `spell_proc` WHERE `SpellId` IN (277790, 285268);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(277790, 0, 0, 0, 0, 0, 87312, 0, 1, 0, 0, 0, 0, 100, 0, 0),
(285268, 0, 11, 0, 0, 16, 16384, 0, 4, 0, 8, 0, 0, 100, 0, 1);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b91a_talonshrike', 'spell_wcme_b91a_tempered_core',
    'spell_wcme_b91a_temporal_distortion', 'spell_wcme_b91a_torrential_riptide', 'spell_wcme_b91a_downpour_cut');
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_time_bomb_barrage' AND
    `spell_id` IN (275465, 275467, 275468, 275469, 275470);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(277790, 'spell_wcme_b91a_talonshrike'),
(47383, 'spell_wcme_b91a_tempered_core'),
(71162, 'spell_wcme_b91a_tempered_core'),
(71165, 'spell_wcme_b91a_tempered_core'),
(1147383, 'spell_wcme_b91a_tempered_core'),
(1171162, 'spell_wcme_b91a_tempered_core'),
(1171165, 'spell_wcme_b91a_tempered_core'),
(276346, 'spell_wcme_b91a_temporal_distortion'),
(285267, 'spell_wcme_b91a_torrential_riptide'),
(285270, 'spell_wcme_b91a_downpour_cut'),
(275465, 'spell_wcme_time_bomb_barrage'),
(275467, 'spell_wcme_time_bomb_barrage'),
(275468, 'spell_wcme_time_bomb_barrage'),
(275469, 'spell_wcme_time_bomb_barrage'),
(275470, 'spell_wcme_time_bomb_barrage');

-- Ability review batch 91 (22 Dec 2026), group B: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Trauma Care (talent 36688, 274205): its buff (274211) holds two charges and lets Greater Heal reach a second
--    target, but a charge went for each target, so one cast could spend both. Now one charge per cast.
-- 2. Twisted Mind (ability 37497, 284448; the enchant copy 978703; the Reborn copy 1587342): the spell power follows your
--    level (it was a flat 60, also for a level 40 Hero who learned it from the enchant 852367), 978703 also
--    carries the healing and absorb penalty, and it cannot be cast in a stance or form (as Frozen Mind, file 363).
--    Taking a stance, a form or another Mind while it is up ends it with the next build (patch 55,
--    wcme_b91b_twisted_mind); before it, as now.
-- 3. Unchained (talent 36773, 275203): the slow also comes with the other Blinks a Hero can hold (Unchained Blink,
--    Faerie Blink), whose texts say Blink's modifiers count for them. The Epic enchant 978727 swaps Blink for 978728, so
--    its slow never came at all.
-- 4. Vampirism (talent 41046, 277003): the share of healing power for its redirected heal (277004). Used with the next
--    build (patch 55); before it nothing casts 277004.
-- 5. Water Nova (ability 36524, 272031): 0.19 of spell power plus 0.1235 of attack power, as its text (it had 0.243 of
--    spell power and no attack power). The enchant 852210 no longer also teaches a second Water Nova (file 006).
-- War Mage and Ursoc's Blessing: patch 55 only. Vampiric Death, Vampiric Tonic, Vengeful Plague: nothing (they work).
-- Data is live at the next start. Safe to run again. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 274211), ('spell_dbc', 284448),
    ('spell_bonus_data', 272031), ('spell_bonus_data', 277004);

DELETE FROM `spell_proc` WHERE `SpellId` = 274211;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(274211, 0, 0, 0, 0, 0, 0x4000, 0x7, 0x4, 0, 0x8, 0, 0, 100, 0, 2);

DELETE FROM `spell_dbc` WHERE `ID` = 284448;
INSERT INTO `spell_dbc` VALUES
(284448, 61, 0, 0, 184811520, 131072, 16, 65536, 2621440, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1500, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 1.0, 1.0, 0.0, -1, -1, 2, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 345, 4, 333, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 126, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7578, 0, 27307, 122, 0, 'Twisted Mind', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 13, 133, 1500, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 978703 AND `spell_effect` = 978705 AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(978703, 978705, 2, 'WCME: Twisted Mind (enchant copy) applies its healing and absorb penalty');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (284448, 978703, 1587342) AND
    `ScriptName` = 'spell_wcme_b45f_frozen_mind';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(284448, 'spell_wcme_b45f_frozen_mind'),
(978703, 'spell_wcme_b45f_frozen_mind'),
(1587342, 'spell_wcme_b45f_frozen_mind');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 275203;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(275203, 1, 200, 'cast', 0, '92426 275204 282949 978728 1101953 1574803 1583151', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Unchained: the other Blinks slow too (core rule 1/0 is Blink 1953)');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (272031, 277004);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(272031, 0.19, 0, 0.1235, 0, 'WCME: Water Nova: shares from its text'),
(277004, 0.05, 0, 0, 0, 'WCME: Vampirism: healing power on each redirected heal');
