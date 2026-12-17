-- Ability review batch 19 (17 Dec 2026), group E: priority-1 code rows. Paraphrased; no tooltip text. The behaviour
-- is C++ (patch 55, review batch 19 group E); these rows give it data.
-- 1. Runic Defense (288807, also Mystic Enchant 4292): it had no proc rule, so nothing fired. It now reacts to a melee
--    or ranged hit you dodge, parry or block, at most once every 6 sec; spell_wcme_b19e_runic_defense rolls the Death
--    Rune chance (doubled with Bone Shield) and gives the free Death Strike on a dodge or parry, and
--    spell_wcme_b19e_runic_defense_rune does the rune conversion of 288808. Until the build the proc fires and does
--    nothing (its script name is unknown), as before.
-- 2. Saber Slash (chain 284511): the Reborn twin's script spreads your Rupture to nearby enemies when it is used at 5
--    combo points; spell_wcme_b19e_saber_slash adds the per combo point attack power and spell power. The spread works
--    at once; the scaling comes with the build. The Reborn copy (1587522, taught to Heroes by Mystic Enchants 852370
--    and 982348) already spreads Rupture through the core's own binding; spell_wcme_b19e_saber_slash_reborn adds its
--    own level and per combo point attack power and spell power terms.
-- 3. Shadow Word: Gore (chain 285052): the tooltip's 10.51% spell power and 9.9% attack power per tick (no coefficient
--    row existed, so it dealt its base amount only). The bleed bonus is C++: spell_wcme_b19e_gore, bound to every rank
--    of the three Gore chains (285052, Epic-taught 983021, Reborn 1588841), keeps it on each Gore aura; it comes with
--    the build (until then only 983021 with the Epic enchant has it, as before).
-- Sawed Off Barrel (282052, 81498) and Say Your Prayers (278530) need no rows: the C++ reads their auras directly.
-- Safe to run again: 000-reset removes every owned spell_proc and spell_bonus_data row, every spell_wcme_ binding and
-- the core_script binding listed in wcme_owned. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 288807), ('spell_bonus_data', 285052), ('core_script', -284511);

DELETE FROM `spell_proc` WHERE `SpellId` = 288807;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(288807, 0, 0, 0x0, 0x0, 0x0, 0x2A8, 0x0, 0x0, 0x70, 0x0, 0x0, 0, 100, 6000, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 285052;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(285052, 0, 0.1051, 0, 0.099, 'WCME: Shadow Word: Gore, every rank: 10.51% spell power and 9.9% attack power per tick');

DELETE FROM `spell_script_names` WHERE `spell_id` = 288807 AND `ScriptName` = 'spell_wcme_b19e_runic_defense';
DELETE FROM `spell_script_names` WHERE `spell_id` = 288808 AND `ScriptName` = 'spell_wcme_b19e_runic_defense_rune';
DELETE FROM `spell_script_names` WHERE `spell_id` = -284511
    AND `ScriptName` IN ('spell_wcme_b19e_saber_slash', 'spell_ascension_reborn_saber_slash');
DELETE FROM `spell_script_names` WHERE `spell_id` = 1587522 AND `ScriptName` = 'spell_wcme_b19e_saber_slash_reborn';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (-285052, -983021, -1588841) AND `ScriptName` = 'spell_wcme_b19e_gore';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(288807, 'spell_wcme_b19e_runic_defense'),
(288808, 'spell_wcme_b19e_runic_defense_rune'),
(-284511, 'spell_wcme_b19e_saber_slash'),
(-284511, 'spell_ascension_reborn_saber_slash'),
(1587522, 'spell_wcme_b19e_saber_slash_reborn'),
(-285052, 'spell_wcme_b19e_gore'),
(-983021, 'spell_wcme_b19e_gore'),
(-1588841, 'spell_wcme_b19e_gore');

-- Ability review batch 19 (17 Dec 2026), group F: priority-1 code rows. Paraphrased; no tooltip text. The behaviour
-- is C++ (patch 55, review batch 19 group F); these rows only bind its spell scripts.
-- 1. Shoulder The Burden (280215, also taught by Mystic Enchant 850086): its dummy effect had no code.
--    spell_wcme_b19f_shoulder_the_burden moves half of the ally's threat on each enemy to the caster.
-- 2. Mass Entanglement (954507), for Spreading Roots (283456; Mystic Enchant copy 954646): both spread chains ran
--    for every caster. spell_wcme_b19f_mass_entanglement lets the talent's chain run only with 283456 and the
--    enchant's chain only with 954646 (and not 283456), so the spread needs the talent and happens once.
-- Shadow Word: Helpless Death (282078, 1581894), Skeleton King (299140) and Snatch (289342) need no rows: the C++
-- reads their auras and spells directly (Death Pact keeps its core binding, spell_dk_death_pact).
-- No 000-reset edits: both bindings are spell_wcme_ scripts. Safe to run again: 000-reset removes every spell_wcme_
-- binding first, and the DELETEs below clear these. Not tested in game: unverified. Until the build the script names
-- are unknown, so both spells behave as before.

DELETE FROM `spell_script_names` WHERE `spell_id` = 280215 AND `ScriptName` = 'spell_wcme_b19f_shoulder_the_burden';
DELETE FROM `spell_script_names` WHERE `spell_id` = 954507 AND `ScriptName` = 'spell_wcme_b19f_mass_entanglement';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280215, 'spell_wcme_b19f_shoulder_the_burden'),
(954507, 'spell_wcme_b19f_mass_entanglement');
