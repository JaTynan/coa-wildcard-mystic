-- Ability review batch 16 (17 Dec 2026), group C: priority-1 code rows. Paraphrased; no tooltip text. The behaviour
-- is C++ (patch 55, review batch 16 group C).
-- 1. Elemental Surge of Light (281315, Mystic Enchant twin 1579540): both Surge of Light talent ranks (33150, 33154;
--    no spell_ranks chain, so each is bound) get aura script spell_wcme_elemental_surge_of_light, which lets the
--    buffed Smite or Flash Heal crit when a non-Holy spell triggered the buff. Until the build the script name is
--    unknown and the talent works as before.
-- Consumed By Shadows (285859) and Defile the Grove (288828) need no data: the C++ reads their auras directly.
-- Safe to run again: 000-reset removes every spell_wcme_ binding first. Not tested in game: unverified.

DELETE FROM `spell_script_names` WHERE `spell_id` IN (33150, 33154)
    AND `ScriptName` = 'spell_wcme_elemental_surge_of_light';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(33150, 'spell_wcme_elemental_surge_of_light'),
(33154, 'spell_wcme_elemental_surge_of_light');

-- Ability review batch 16, group D (17 Dec 2026; priority-1 code rows). Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 16 group D); these rows only give it data.
-- 1. Arcane Aiming (284138): the buff it gives when a Clearcasting is used up (284140) had no proc rule. Its three
--    charges are now spent by hunter shots, at the cast (script spell_wcme_arcane_aiming). Each shot adds Arc Aim
--    (284143), which gets 25% of spell power and 25% of ranged attack power on top of its level-based base.
-- 2. Dark Justicar (286224, Mystic Enchant copy 902162): spending 10 stacks deals Justicar's Vengeance (286225), which
--    gets 58% of spell power and 58% of attack power.
-- Critical Time, Elemental Conviction and Fangs of Ashamane need no rows (C++ only). Fangs of Ashamane's existing proc
-- rule is left alone: its spell_proc row has chance 0, so the spell's own 18% applies before the rule's 100%.
-- No 000-reset edits: the binding is a spell_wcme_ script and the other rows are listed in wcme_owned.
-- Safe to run again: 000-reset removes every owned spell_proc and spell_bonus_data row and every spell_wcme_ binding.
-- Not tested in game: unverified. Until the build, 284140 spends its charges on hunter shots and does nothing else.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 284140), ('spell_bonus_data', 284143), ('spell_bonus_data', 286225);

DELETE FROM `spell_proc` WHERE `SpellId` IN (284140);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(284140, 0, 9, 0x0, 0x0, 0x0, 0x100, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 284140 AND `ScriptName` = 'spell_wcme_arcane_aiming';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (284140, 'spell_wcme_arcane_aiming');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (284143, 286225);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(284143, 0.25, 0, 0.25, 0, 'WCME: Arc Aim (Arcane Aiming), 25% spell power and ranged attack power'),
(286225, 0.58, 0, 0.58, 0, 'WCME: Justicar''s Vengeance (Dark Justicar), 58% spell power and attack power');

-- Ability review batch 16, follow-up group X (17 Dec 2026). Paraphrased; no tooltip text. The behaviour is C++ (patch 55,
-- review batch 16 follow-up X); these rows only give it data.
-- 1. Improved Judgements capstone (25958): the core gives Unsealed (825958) only after the stock Judgements
--    (20271, 53407, 53408). Its CoA copies (1120271, 1153407, 1153408) now get the same core script, so every Judgement
--    copy grants it. The capstone's seal trigger itself is C++ and needs no row.
-- 2. Surge of Light rank 2 (33154): the server's rebuild of this rank (file 298) has no proc flags, and the core's proc
--    row (-33150) reaches only rank 1 because no rank chain links the two. Rank 2 gets its own row with rank 1's
--    settings (direct spell crits, 6 sec cooldown); its 50% chance comes from the spell itself.
-- Dark Justicar's 10-stack cap needs no row (C++ reads the auras directly).
-- Safe to run again: 000-reset removes owned core_script bindings and owned spell_proc rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 1120271), ('core_script', 1153407), ('core_script', 1153408), ('spell_proc', 33154);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (1120271, 1153407, 1153408)
    AND `ScriptName` = 'spell_hero_paladin_judgement_unsealed';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1120271, 'spell_hero_paladin_judgement_unsealed'),
(1153407, 'spell_hero_paladin_judgement_unsealed'),
(1153408, 'spell_hero_paladin_judgement_unsealed');

DELETE FROM `spell_proc` WHERE `SpellId` IN (33154);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(33154, 0, 0, 0x0, 0x0, 0x0, 0x14000, 0x3, 0x2, 0x2, 0x2, 0x0, 0, 0, 6000, 0);
