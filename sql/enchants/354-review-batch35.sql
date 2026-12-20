-- Ability review batch 35 (20 Dec 2026), group A: CODE-IDS rows (Wildcard Hero copies of CoA class abilities).
-- Paraphrased; no tooltip text. The script bindings need the next server build (patch 55's batch 35 group A section);
-- the links, coefficients, cooldown category and proc row work at once.
-- 1. Boulder Dash (Wildcard 281160, ability 138280): while rolling, the Hero is immune to crowd control and cannot
--    attack (the Primalist copy's own helpers 680473 and 681302, now linked to 281160 too), the roll's damage helper
--    281161 is cleared with the roll, and each enemy rolled over takes the helper's base plus a quarter of attack power
--    and a quarter of spell power (it had no share). The cast lock while rolling is in patch 55.
-- 2. Hemostasis (Wildcard 281190, ability 138283): the stun opens a reactivation window (281193) that swaps Hemostasis
--    for Blood Burst (281192), which pops the trapped target's orb, strikes it and cuts its healing taken (281194).
--    Nothing opened the window before. Blood Burst gets half of attack power and half of spell power (it had only the
--    client's 0.45 spell power share).
-- 3. Seismic Tremor (Wildcard 281240-281244, ability 138288): the direct hit gets 0.1875 of spell power and 0.1875 of
--    attack power at rank 1 and 0.25 of each at ranks 2-5, as each rank's text says (it had none); the damage over
--    time starts low and builds up each tick, same total (patch 55); and the five ranks move into Seismic Wave's
--    (280875-280881) cooldown category 5137, so the two Seismic spells share their cooldown (owned spell_dbc rows: the
--    client rows with only the category changed).
-- 4. Spite (Wildcard 281250, ability 138289): the three shots come first and the leap back after the third, as on the
--    Barbarian's copy; 281250 is bound to the Barbarian volley script under a Wildcard name (patch 55), which also
--    stops the core's leap at the cast. Before the build Spite keeps leaping first.
-- 5. Inferno Barrier (Wildcard 289428-289433, ability 138341): any direct damage (melee, ranged or spell) dealt to the
--    shielded ally burns the attacker for the rank's Fire damage plus a tenth of the caster's Spirit, like the
--    Pyromancer's copy (504380). Before the build only melee hits burn, without the Spirit share.
-- Lead: no core_script names to add to 000-reset (every binding here is a spell_wcme_ name).
-- Safe to run again: 000-reset removes owned spell_bonus_data, spell_proc and spell_dbc rows, every spell_wcme_
-- binding and every WCME: linked spell; this file deletes its own rows before inserting. Not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 281161), ('spell_bonus_data', 281192),
    ('spell_bonus_data', 281240), ('spell_bonus_data', 281241), ('spell_bonus_data', 281242),
    ('spell_bonus_data', 281243), ('spell_bonus_data', 281244), ('spell_dbc', 281240), ('spell_dbc', 281241),
    ('spell_dbc', 281242), ('spell_dbc', 281243), ('spell_dbc', 281244), ('spell_proc', -289428);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 281160 AND `spell_effect` IN (680473, 681302, 281161);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(281160, 680473, 2, 'WCME: Boulder Dash (Wildcard): crowd-control immunity while rolling'),
(281160, 681302, 2, 'WCME: Boulder Dash (Wildcard): remaining immunities and no attacks while rolling'),
(281160, 281161, 2, 'WCME: Boulder Dash (Wildcard): cast lock helper, cleared with the roll');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (281161, 281192, 281240, 281241, 281242, 281243, 281244);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(281161, 0.25, 0, 0.25, 0, 'Boulder Dash (Wildcard): damage per enemy rolled over, spell power and attack power'),
(281192, 0.5, 0, 0.5, 0, 'Blood Burst (Wildcard Hemostasis): spell power and attack power'),
(281240, 0.1875, 0, 0.1875, 0, 'Seismic Tremor (Wildcard, rank 1): direct hit, spell power and attack power'),
(281241, 0.25, 0, 0.25, 0, 'Seismic Tremor (Wildcard, rank 2): direct hit, spell power and attack power'),
(281242, 0.25, 0, 0.25, 0, 'Seismic Tremor (Wildcard, rank 3): direct hit, spell power and attack power'),
(281243, 0.25, 0, 0.25, 0, 'Seismic Tremor (Wildcard, rank 4): direct hit, spell power and attack power'),
(281244, 0.25, 0, 0.25, 0, 'Seismic Tremor (Wildcard, rank 5): direct hit, spell power and attack power');

DELETE FROM `spell_dbc` WHERE `ID` IN (281240, 281241, 281242, 281243, 281244);
INSERT INTO `spell_dbc` VALUES
(281240, 5137, 1, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 8000, 0, 0, 0, 0, 0, 0, 25, 10, 10, 106, 0, 0, 0, 0, 0, 3, 17.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 0, 14, 1, 0, 3.5, 0.5, 0.0, 49, 30, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 3000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 999, 0, 225048, 0, 0, 'Seismic Tremor', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 12, 133, 1250, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(281241, 5137, 1, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 8000, 0, 0, 0, 0, 0, 0, 34, 26, 26, 106, 0, 0, 0, 0, 0, 3, 30.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 0, 13, 1, 0, 2.5999999046325684, 0.625, 0.0, 150, 95, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 3000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 999, 0, 225048, 0, 0, 'Seismic Tremor', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 12, 133, 1250, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(281242, 5137, 1, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 8000, 0, 0, 0, 0, 0, 0, 46, 36, 36, 106, 0, 0, 0, 0, 0, 3, 30.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 0, 49, 1, 0, 2.924999952316284, 0.824999988079071, 0.0, 228, 132, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 3000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 999, 0, 225048, 0, 0, 'Seismic Tremor', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 12, 133, 1250, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(281243, 5137, 1, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 8000, 0, 0, 0, 0, 0, 0, 56, 48, 48, 106, 0, 0, 0, 0, 0, 3, 30.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 0, 84, 1, 0, 4.390620231628418, 1.6406199932098389, 0.0, 352, 182, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 3000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 999, 0, 225048, 0, 0, 'Seismic Tremor', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 4', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 12, 133, 1250, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(281244, 5137, 1, 0, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 8000, 0, 0, 0, 0, 0, 0, 68, 58, 58, 106, 0, 0, 0, 0, 0, 3, 30.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 0, 129, 1, 0, 5.037499904632568, 1.8125, 0.0, 504, 244, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 3000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 999, 0, 225048, 0, 0, 'Seismic Tremor', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 5', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 12, 133, 1250, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` = -289428;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-289428, 0, 0, 0, 0, 0, 139944, 1, 2, 1027, 2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b35a_hemostasis',
    'spell_wcme_b35a_hemostasis_ready', 'spell_wcme_b35a_blood_burst', 'spell_wcme_b35a_seismic_tremor_ramp',
    'spell_wcme_b35a_spite_volley', 'spell_wcme_b35a_inferno_barrier');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(281190, 'spell_wcme_b35a_hemostasis'),
(281193, 'spell_wcme_b35a_hemostasis_ready'),
(281192, 'spell_wcme_b35a_blood_burst'),
(-281240, 'spell_wcme_b35a_seismic_tremor_ramp'),
(281250, 'spell_wcme_b35a_spite_volley'),
(-289428, 'spell_wcme_b35a_inferno_barrier');

-- Ability review batch 35 (20 Dec 2026), group B: CODE-IDS rows. Paraphrased; no tooltip text. Every entry needs the
-- next server build (patch 55's batch 35 group B section) for its core part.
-- 1. Build: Repulsion Unit (280300): C++ only (patch 55), no rows here. The summon builds the Tinker's Repulsion Unit
--    (500366) instead of a creature that does not exist, and the device takes a Hero as its owner.
-- 2. Spectral Warden (280770; Mystic Enchant 850139 teaches it): C++ only (patch 55), no rows here. The summon calls the
--    Reaper's Spectral Warden guardian (100481) instead of a missing creature, with the Reaper's guardian damage, and
--    the party shield adds 1.5 times Stamina for any caster.
-- 3. Death's Due (280360; Mystic Enchant 850095 teaches it): the closing strike (280361) gets 0.4 of spell power and
--    0.2 of attack power (it had none). The curse is bound to spell_wcme_b35b_deaths_due, which lets the strike land
--    only when the target is below 20% health as the curse ends.
-- 4. Dark Tonic (289270-289274; Mystic Enchant 850203 teaches rank 1): every rank is bound to the core's Witch Hunter
--    tonic script, which patch 55 widens so these ranks heal for three times Stamina more, for any drinker.
-- 5. Tracer Augmentation (280655; Mystic Enchant 850129 teaches it): bound to the core's Tinker augmentation script,
--    which patch 55 widens to take this copy for any caster with a gun (enchant 280658 for an hour). The gun's passive
--    (280656) had no proc data: it now fires on each ranged auto attack hit, adding 5% weapon damage as Fire (280657).
-- Lead: 000-reset's core_script list gains 'spell_ascension_witch_hunter_dark_tonic' and
-- 'spell_ascension_tinker_augmentation'.
-- Until the build, the new and widened scripts are unknown or refuse these ids (logged), so Repulsion Unit, Spectral
-- Warden's guardian and Stamina share, Death's Due's health check, Dark Tonic's Stamina share and Tracer Augmentation
-- keep the old behaviour; Death's Due's spell power and attack power shares and the passive's proc row work at once
-- (the passive is never applied before the build).
-- Safe to run again: 000-reset removes owned spell_bonus_data, spell_proc and core_script rows and every spell_wcme_
-- binding; this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 280361), ('spell_proc', 280656),
    ('core_script', -289270), ('core_script', 280655);

DELETE FROM `spell_bonus_data` WHERE `entry` = 280361;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280361, 0.4, 0, 0.2, 0, 'Death''s Due: closing Shadowfrost strike, spell power and attack power');

DELETE FROM `spell_script_names` WHERE `spell_id` = 280360 AND `ScriptName` = 'spell_wcme_b35b_deaths_due';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280360, 'spell_wcme_b35b_deaths_due');

DELETE FROM `spell_script_names` WHERE `spell_id` = -289270 AND
    `ScriptName` = 'spell_ascension_witch_hunter_dark_tonic';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-289270, 'spell_ascension_witch_hunter_dark_tonic');

DELETE FROM `spell_script_names` WHERE `spell_id` = 280655 AND `ScriptName` = 'spell_ascension_tinker_augmentation';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280655, 'spell_ascension_tinker_augmentation');

DELETE FROM `spell_proc` WHERE `SpellId` = 280656;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(280656, 0, 0, 0x0, 0x0, 0x0, 0x40, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);
