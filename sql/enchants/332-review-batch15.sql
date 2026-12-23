-- Ability review batch 15 (17 Dec 2026), group A: class-copy scripts the Wildcard ids lacked.
-- Paraphrased; no tooltip text. The behaviour is C++ (patch 55, review batch 15 group A). Until that build: Ancient of
-- War gets the class copy's 30% slow instead of 50%, Backtrack works, Firepot Drone and Dimensional Divergence still
-- refuse a Hero, and spell_wcme_bonds_of_justice is logged as missing.
-- 1. Ancient of War (281261): bound to the class copy's form script, which keeps the 50% movement slow (281262) on you
--    while transformed. Weariness on party members was already done (file 266).
-- 2. Backtrack (280080): bound to the class copy's mark script; the marked enemy is put back where it stood when the
--    mark expires (3.5 sec).
-- 3. Bonds of Justice (280100): new Wildcard script; at 10 yd or on expiry (8 sec) the target is pulled back to you and
--    takes 280101's damage, which gets the tooltip's 50% spell power and 30% attack power here.
-- 4. Build: Firepot Drone (289190): bound to the Tinker build script, which now builds the drone for a Hero.
-- 5. Dimensional Divergence (281120): bound to the class copy's swap script, which now lets a Hero swap on this id.
-- Safe to run again: 000-reset removes core_script bindings, spell_wcme_ bindings and owned spell_bonus_data rows
-- first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 281261), ('core_script', 280080), ('core_script', 289190), ('core_script', 281120),
('spell_bonus_data', 280101);

DELETE FROM `spell_script_names` WHERE `spell_id` = 281261 AND `ScriptName` = 'aura_ascension_ancient_war';
DELETE FROM `spell_script_names` WHERE `spell_id` = 280080 AND `ScriptName` = 'aura_ascension_backtrack';
DELETE FROM `spell_script_names` WHERE `spell_id` = 289190 AND `ScriptName` = 'spell_ascension_tinker_ability';
DELETE FROM `spell_script_names` WHERE `spell_id` = 281120 AND `ScriptName` = 'spell_ascension_dimensional_divergence';
DELETE FROM `spell_script_names` WHERE `spell_id` = 280100 AND `ScriptName` = 'spell_wcme_bonds_of_justice';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(281261, 'aura_ascension_ancient_war'),
(280080, 'aura_ascension_backtrack'),
(289190, 'spell_ascension_tinker_ability'),
(281120, 'spell_ascension_dimensional_divergence'),
(280100, 'spell_wcme_bonds_of_justice');

DELETE FROM `spell_bonus_data` WHERE `entry` = 280101;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280101, 0.5, 0, 0.3, 0, 'WCME: Bonds of Justice pull damage (tooltip: 50% spell power, 30% attack power)');

-- Ability review batch 15, group B (17 Dec 2026). Paraphrased; no tooltip text. The amounts are C++ (patch 55, review
-- batch 15 group B); only Bloody Resets needs rows here.
-- Bloody Resets (276300): its passive aura now listens for your Hemorrhage and Ghostly Strike hits (spell_proc: melee
-- ability damage you deal, on hit) and rolls your Sword and Board talent's chance (spell_wcme_bloody_resets).
-- Blood Drinker (283624), Blunt Force Trauma (283508), Defiance (280010) and Desperation (282063) need no bindings:
-- their code keys on the aura, inside scripts that are already bound (wcme_epic_batch3_spells,
-- spell_warr_damage_shield, spell_warr_bloodthirst) or in the core's damage-taken step. Blunt Force Trauma's bleed gets
-- a coefficient row below.
-- Safe to run again: 000-reset removes spell_wcme_% bindings and owned spell_proc rows first. Not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 276300), ('spell_bonus_data', 283510);
DELETE FROM `spell_script_names` WHERE `spell_id` = 276300 AND `ScriptName` = 'spell_wcme_bloody_resets';
DELETE FROM `spell_proc` WHERE `SpellId` = 276300;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(276300, 0, 0, 0, 0, 0, 16, 1, 2, 0, 0, 0, 0, 100, 0, 0);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(276300, 'spell_wcme_bloody_resets');

-- Blunt Force Trauma's bleed (283510) had no coefficient row; its tooltip adds 4% of spell power and 4% of attack power
-- per tick.
DELETE FROM `spell_bonus_data` WHERE `entry` = 283510;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(283510, 0, 0.04, 0, 0.04, 'WCME: Blunt Force Trauma bleed (tooltip: 4% spell power and 4% attack power per tick)');
