-- Ability review batch 18 (17 Dec 2026), group C: priority-1 code rows. Paraphrased; no tooltip text. The behaviour
-- is C++ (patch 55, review batch 18 group C); these rows give it data.
-- 1. Lichplague (280500-280505): the +20% per disease of yours on the enemy was a bonus rule keyed on the enchant that
--    teaches it (850110, file 313), so a Hero who learned the ability another way got nothing. The rule (moved here from
--    file 313, same key, effect and disease list) now also lists 850110 among its spells, which the C++ reads as the
--    ability's own clause: with the build it holds for every Hero who knows Lichplague; until then the server's
--    enchant-aura check keeps it for enchant holders exactly as before. One row, so it never counts twice. The
--    ability also gets its tooltip's 11% spell power and 7% attack power per tick (no coefficient row existed).
-- 2. Massacre (283139) and its Epic copy (415001): a kill that gives experience or honor fires them (proc rule) and the
--    kill script cuts Killing Spree's cooldown by 10 sec once. The stacks on Killing Spree strikes are C++ only. Until
--    the build the Epic cuts the cooldown through its own trigger and the talent does nothing new.
-- Molded by Darkness (299190), Poison Bomb (284169, 979114, 1586625) and Raging Riptide (278190) need no rows: the C++
-- reads their auras and spells directly, and Raging Riptide's heal (278191) gets its coefficients below.
-- 3. Raging Riptide's heal 278191: 10.92% spell power and 1.5% attack power, as its tooltip says.
-- Safe to run again: 000-reset removes WCME: bonus rules, every spell_wcme_ binding and every owned spell_proc and
-- spell_bonus_data row first. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 283139), ('spell_proc', 415001), ('spell_bonus_data', 280500), ('spell_bonus_data', 278191);

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` IN (850110, 280500) AND `comment` LIKE 'WCME: Lichplague%';
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(850110, 0, 0, 'damage', '850110 280500 280501 280502 280503 280504 280505', 0, 0, '', '', '55078 61951 61952 61953 61954 61955 61956 61957 61958 61959 61960 61961 1155078 55095 118828 365397 1155095 1255095 276431 276443 276444 276445 276446 276447 276448 276449 1577100 280500 280501 280502 280503 280504 280505', 0, '', 20, 1, 'WCME: Lichplague: +20% per disease of yours on the target (lists 850110 itself, so every Hero who knows it)');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (280500, 278191);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280500, 0, 0.11, 0, 0.07, 'WCME: Lichplague, every rank: 11% spell power and 7% attack power per tick'),
(278191, 0.1092, 0, 0.015, 0, 'WCME: Raging Riptide heal: 10.92% spell power and 1.5% attack power');

DELETE FROM `spell_proc` WHERE `SpellId` IN (283139, 415001);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(283139, 0, 0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0x0, 0x1, 0x0, 0, 100, 0, 0),
(415001, 0, 0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0x0, 0x1, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (283139, 415001) AND `ScriptName` = 'spell_wcme_b18c_massacre_kill';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283139, 'spell_wcme_b18c_massacre_kill'),
(415001, 'spell_wcme_b18c_massacre_kill');

-- Ability review batch 18, group D (17 Dec 2026). Paraphrased; no tooltip text. The behaviour is C++ (patch 55,
-- review batch 18 group D); these rows only give it data.
-- 1. Ready for Mayhem (285017, also Mystic Enchant 1692997; Reborn copy 1588724): no proc flags in its data, so it never
--    fired. Finishing moves now reach spell_wcme_finisher_combo at the cast, while the combo points are still held;
--    the script rolls 20% per combo point and gives 285019 (1588724: 1588725).
-- 2. Roll Back (280115): its script effect had no binding. spell_wcme_b18d_roll_back removes the newest harmful effect
--    on the ally and adds a stack of 280116; spell_wcme_b18d_roll_back_cost keeps 280116's cost increase on Roll Back.
-- Gaze of Ysera (289438) and Reaping Gallows (278400) need no rows (C++ only).
-- No 000-reset edits: the bindings are spell_wcme_ scripts and the spell_proc rows are listed in wcme_owned.
-- Safe to run again: 000-reset removes every owned spell_proc row and every spell_wcme_ binding.
-- Not tested in game: unverified. Until the build, Ready for Mayhem rolls on finishers and does nothing when it fires,
-- and Roll Back's script names are unknown, so it does nothing as before.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 285017), ('spell_proc', 1588724);

DELETE FROM `spell_proc` WHERE `SpellId` IN (285017, 1588724);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(285017, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1588724, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (285017, 1588724) AND `ScriptName` = 'spell_wcme_finisher_combo';
DELETE FROM `spell_script_names` WHERE `spell_id` = 280115 AND `ScriptName` = 'spell_wcme_b18d_roll_back';
DELETE FROM `spell_script_names` WHERE `spell_id` = 280116 AND `ScriptName` = 'spell_wcme_b18d_roll_back_cost';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(285017, 'spell_wcme_finisher_combo'),
(1588724, 'spell_wcme_finisher_combo'),
(280115, 'spell_wcme_b18d_roll_back'),
(280116, 'spell_wcme_b18d_roll_back_cost');
