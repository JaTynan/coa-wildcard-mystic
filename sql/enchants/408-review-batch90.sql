-- Ability review batch 90 (22 Dec 2026), group A. Paraphrased; no tooltip text.
-- 1. Preservation (talent 36858, 276273): spending the buff heals three allies around the one who had it. The script that
--    keeps the holder itself out of those three (spell_wcme_preservation_heal, in the server since patch 55's showcase
--    batch 4) was never bound to the heal (276258), so the holder could take one of the three heals. Bound here.
--    Data only: live at the next start.
-- 2. Relentless Reflexes (talent 36862, 276302, buff 276306): both spells asked for a shield, and the talent also for
--    Defensive Stance, Frost Presence, Righteous Fury or Mana-Forged Barrier. The text names neither, so for most Heroes
--    finishing moves gave nothing. Both rows are the client's own with those limits cleared. Data only: live at the
--    next start.
-- 3. Remorseless Execution (talent 36662, 273891): its text asks for the Remorseless Attacks talent, which only Random
--    mode (973827) waives; the core's rule asked for neither. It now needs any rank of that talent, or Random mode, as
--    Deadly Combo does with Sudden Death. 000-reset puts the core's rule back. Data only: live at the next start.
-- Photosynthesis, Plague Bearer, Raising Hell: patch 55 only. The other four entries: no change.
-- Safe to run again: 000-reset removes owned rows and every spell_wcme_ binding first; this file deletes its own rows
-- before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 276302), ('spell_dbc', 276306);

DELETE FROM `spell_dbc` WHERE `ID` IN (276302, 276306);
INSERT INTO `spell_dbc` VALUES
(276302, 0, 0, 0, 2147484096, 0, 0, 0, 0, 0, 536870912, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2224, 0, 0, 'Relentless Reflexes', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 10, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0),
(276306, 0, 0, 0, 16, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 387, 0, 0, 0, 0, 0, 1, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 3, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 14, 0, 0, 49, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19513, 0, 2224, 0, 0, 'Relentless Reflexes', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 10, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_preservation_heal';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(276258, 'spell_wcme_preservation_heal');

UPDATE `coa_mystic_enchant_proc` SET `requires_aura` =
    '14144 14148 914144 914148 1114144 1114148 1214144 1214148 1314148 973827'
    WHERE `enchant_spell` = 273891 AND `effect` = 1 AND `rule` = 0;

-- Ability review batch 90 (22 Dec 2026), group B: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Sinister Flurry (talent 37382, 283559; Legendary enchant 1585038): each does its own text again: the talent 50% for a
--    130% weapon strike, the Legendary 33% for a 75% strike and 10 energy, both with a combo point. File 004 had swapped
--    both for the Epic enchant 965303 (33%, 50% strike). Data only: live at the next start.
-- 2. Stay Frosty (talent 37302, 283073): Auto Shot damage builds the chance too (the core's rule asked for a magic school,
--    which Auto Shot never has), and the built-up chance is used up when Fingers of Frost triggers (it only ran out
--    with time, so it could climb to a sure thing). Data only. With the next build harmless casts (heals, buffs) no
--    longer count (spell_wcme_b90b_stay_frosty); before it, as now.
-- 3. Seed of Life (talent 36622, 273347): the heal over time gets the small share of healing power its text gives (data).
--    Its bonus to Bloom works with the next build (patch 55); before it, as now.
-- 4. Scorched Ground (37319), Shadow Visions (36567), Shadow of Death (36591): each talent does its own text, no longer
--    a twin's, with the next build (patch 55, which also passes over their old twin links). Before it, as now: these
--    rows do nothing without the scripts. 272530 must not be spent by melee abilities (spell_wcme_no_proc). Psychic
--    Surge's (272520) own damage modifier is made a plain marker: the core took a charge for it as well, so two went for
--    each hit; the script gives the bonus and takes the one charge. Nothing uses 272520 before the build. The
--    Shadow of Death strike 272815 cannot miss and adds nothing for level on top of its share.
-- 5. Runic Hurricane, Seal of Arcane Wrath, Shooting Stars: nothing here (they already work).
-- Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 272815), ('spell_dbc', 272520), ('spell_proc', 283200),
    ('spell_proc', 272524), ('spell_proc', 272816), ('spell_bonus_data', 273347);

-- The client's own rows count again.
DELETE FROM `spell_dbc` WHERE `ID` IN (283559, 1585038, 272815, 272520);
DELETE FROM `spell_linked_spell` WHERE `type` = 2 AND `spell_trigger` IN (283559, 1585038) AND `spell_effect` = 965303;
INSERT INTO `spell_dbc` VALUES
(272520, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 25, 0, 0, 0, 9, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 6, 1, 1, 0, 0.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 4, 0, 42, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 272521, 0.0, 0.0, 0.0, 8388608, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64217, 0, 0, 'Psychic Surge', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(272815, 0, 0, 0, 10485760, 0, 536870916, 604438528, 256, 0, 536870912, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 80, 1, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 1, 0, 0, 0.0, 0.0, 3, -1, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 986229, 0, 27423, 0, 0, 'Shadow of Death', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 0, 2, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

-- A Fingers of Frost effect being cast on its owner takes Stay Frosty's stacks away.
DELETE FROM `spell_linked_spell` WHERE `type` = 0 AND `spell_trigger` IN (74396, 1144544) AND
    `spell_effect` = -283075;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(74396, -283075, 0, 'WCME: Stay Frosty is used up when Fingers of Frost triggers'),
(1144544, -283075, 0, 'WCME: Stay Frosty is used up when the Reborn Fingers of Frost triggers');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 283073;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(283073, 2, 200, 'damage', 0, '75 992834 1100075 1110075 1350075', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Stay Frosty: Auto Shot damage (core rule 2/1 asks for a magic school)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 273347;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(273347, 0, 0.000804375, 0, 0, 'WCME: Seed of Life heal over time, per stack');

DELETE FROM `spell_proc` WHERE `SpellId` IN (283200, 272524, 272816);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(283200, 0, 3, 0, 0x10000, 0, 0x10000, 0x1, 0x2, 0, 0x2, 0, 0, 100, 8000, 0),
(272524, 0, 6, 0, 0, 0, 0x50000, 0, 0x2, 0, 0x2, 0, 0, 100, 0, 0),
(272816, 0, 0, 0, 0, 0, 0x10, 0x1, 0x2, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_wcme\_b90b\_%' OR
    (`spell_id` = 272530 AND `ScriptName` = 'spell_wcme_no_proc');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283200, 'spell_wcme_b90b_scorched_ground'),
(272524, 'spell_wcme_b90b_shadow_visions'),
(272530, 'spell_wcme_no_proc'),
(272816, 'spell_wcme_b90b_shadow_of_death'),
(283073, 'spell_wcme_b90b_stay_frosty');
