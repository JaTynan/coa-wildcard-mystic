-- Ability review batch 22 (17 Dec 2026), group C. Paraphrased; no tooltip text. Demolisher and Ready to Demolish! are
-- C++ (patch 55, review batch 22 group C); these rows give it data. Warbringer and Master of Ghouls need no rows.
-- 1. Demolisher (talent 273786, also its Mystic Enchant 1692906): its proc rule now also sees auto attacks (0x4 added
--    to the core's own flags 0x15550, everything else as the core has it), so the C++ (spell_wcme_b22c_demolisher, a
--    second script beside the core's enchant rule engine) can count every melee critical strike on your Demolish:
--    each adds a stack, and at full stacks the next one spends it. Mortal Strike still applies Demolish through the
--    core's rule (and file 170's rule for the other copy of Mortal Strike).
-- 2. Ready to Demolish! (talent 273801, also its Mystic Enchant 1692664): spending a full Demolish gives the buff 273796
--    and its two hidden helpers (273803 Counterattack, 954095 Mongoose Bite). spell_wcme_b22c_ready_to_demolish on
--    all three makes them one state: when one is used or runs out, the other two go.
-- Until the build, Demolisher stacks only from Mortal Strike as before and Ready to Demolish! does nothing (the script
-- names are unknown and logged).
-- 000-reset puts the core's own 273786 proc row back, so dropping this file restores it.
-- Safe to run again: 000-reset removes owned spell_proc rows and every spell_wcme_ binding first. Not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 273786);

DELETE FROM `spell_proc` WHERE `SpellId` = 273786;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(273786, 0, 0, 0x0, 0x0, 0x0, 0x15554, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 273786 AND `ScriptName` = 'spell_wcme_b22c_demolisher';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (273796, 273803, 954095) AND
    `ScriptName` = 'spell_wcme_b22c_ready_to_demolish';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(273786, 'spell_wcme_b22c_demolisher'),
(273796, 'spell_wcme_b22c_ready_to_demolish'),
(273803, 'spell_wcme_b22c_ready_to_demolish'),
(954095, 'spell_wcme_b22c_ready_to_demolish');

-- Ability review batch 22 (17 Dec 2026), group D: priority-2 rows. Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 22 group D); these rows give it data.
-- 1. Feral Aggression (talent 16858-16860): spell_wcme_b22d_feral_aggression refreshes attack power when the talent's
--    form-only aura comes or goes; the attack power update adds 50/100/150% of the level in Cat, Bear and Dire Bear
--    Form (top rank held).
-- 2. Survival Instincts (61336 and its copies 1161336, 1511336): spell_wcme_b22d_survival_instincts allows the cast
--    only in Cat, Bear or Dire Bear Form. The copy 1511336 (an advancement you can pick) had no script at all, so it
--    gave no health: it now uses the core's spell_dru_survival_instincts, as 61336 and 1161336 already do.
-- 3. Survival Instincts triples Nurturing Instinct's healing received through SpellAffect data, which the core already
--    reads: SpellAffect.dbc names 47179/47180 (the helpers both the talent and its Reborn copy teach), and the two
--    rows below name the Reborn helpers 1147179/1147180 too, so every helper id gets the same x3 and nothing more.
--    Nurturing Instinct stays Cat Form only, as its talent tooltip says, so the x3 shows in Cat Form.
-- Typhoon, Mystic Companion and Adumbral Companion need no rows (already live; see the batch report).
-- Until the build, the spell_wcme_b22d_ names are unknown and logged; the 1511336 binding and the SpellAffect rows need
-- no build.
-- Lead: 'spell_dru_survival_instincts' is in 000-reset's core_script list.
-- Safe to run again: 000-reset removes owned core_script bindings, every spell_wcme_ binding and every
-- wcme_spellaffect_dbc row first, and this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 1511336);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (16858, 16859, 16860) AND
    `ScriptName` = 'spell_wcme_b22d_feral_aggression';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (61336, 1161336, 1511336) AND
    `ScriptName` = 'spell_wcme_b22d_survival_instincts';
DELETE FROM `spell_script_names` WHERE `spell_id` = 1511336 AND `ScriptName` = 'spell_dru_survival_instincts';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(16858, 'spell_wcme_b22d_feral_aggression'),
(16859, 'spell_wcme_b22d_feral_aggression'),
(16860, 'spell_wcme_b22d_feral_aggression'),
(61336, 'spell_wcme_b22d_survival_instincts'),
(1161336, 'spell_wcme_b22d_survival_instincts'),
(1511336, 'spell_wcme_b22d_survival_instincts'),
(1511336, 'spell_dru_survival_instincts');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (962060, 962061);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(962060, 61336, 1147179),
(962061, 61336, 1147180);
