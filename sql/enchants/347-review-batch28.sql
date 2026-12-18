-- Ability review batch 28 (18 Dec 2026), group A: priority-2 rows. Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 28 group A) unless a row below says otherwise; these rows bind it and give it data.
-- 1. Empowered Mana Shield (talent 102224-102226): effect 2 raised the chance to be missed by spells, not the chance
--    to be critically hit by them. Owned spell_dbc copies of the three ranks make it spell crit taken (aura 179, all
--    schools), the same size as effect 1's melee part; the rows are the client's own otherwise, their text left
--    out. The shield bonus and the rank 3 defense rating capstone are C++ in spell_mage_mana_shield (stock -1463
--    and CoA -1101463 Mana Shield, both already bound to it).
-- 2. Molten Fury (talent 31679, 31680; Mystic Enchant 931679): C++ only (class script value 37325 now counts for
--    spells, and the talent's ranks for weapon abilities too).
-- 3. Frost Warding (talent 11189, 28332): Shadow Ward (-6229, CoA -1106229) and Arcane Ward (-92171; CoA 1192171-
--    1192177, one by one: their client rank chain is broken) are bound to spell_wcme_b28a_frost_warding, the
--    talent's negate-and-mana chance for those wards. Fire Ward and Frost Ward keep spell_mage_fire_frost_ward. No
--    spell power part is added to Arcane Ward.
-- 4. Shattered Barrier (talent 44745, 54787, 854787): helper 1190089 (hidden, all damage done up by the amount the
--    script gives, 60 sec like Ice Barrier, so it can never outlast one) is the damage part for Ice Barrier rank 9
--    (43039) and the CoA Ice Barrier (-1111426), which have no effect for the talent to raise; both are bound to
--    spell_wcme_b28a_shattered_barrier, which keeps the helper on the mage for the barrier's remaining time and
--    removes it with the barrier. The capstone's haste and its sure shatter are C++.
-- 5. Thundering Blow (talent 282098 and its Mystic Enchant 1693047; Epic 81515 from Mystic Enchant 678): no longer
--    lent twin 1581997 (links removed from file 003: the twin hits for 15 percent and cuts at most 5 sec). Each gets
--    the twin's proc row with triggered spells let through (stock Shockwave hits through its triggered 846968 and
--    846969) and spell_wcme_b28a_thundering_blow (the twin's own script under a second name), which reads each
--    copy's own percent (25, 15); the 10 sec cap per cast, the cut on the Shockwave-family spell cast (and its
--    cooldown category) and "strongest copy only" are C++.
-- Until the build with patch 55's batch 28 group A section, the binding names spell_wcme_b28a_* do not exist: the core
-- logs them at start; Shadow Ward and Arcane Ward then negate nothing, rank 9 and CoA Ice Barrier give no damage, and
-- the helper is unused, and Thundering Blow (talent and Epic) does nothing (file 003 no longer lends the twin). The
-- Empowered Mana Shield crit fix works at once.
-- Safe to run again: 000-reset removes owned spell_proc and spell_dbc rows and every spell_wcme_ binding first; this
-- file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 102224), ('spell_dbc', 102225),
    ('spell_dbc', 102226), ('spell_dbc', 1190089), ('spell_proc', 282098), ('spell_proc', 81515);

DELETE FROM `spell_dbc` WHERE `ID` IN (102224, 102225, 102226);
INSERT INTO `spell_dbc` VALUES
(102224, 0, 0, 0, 262352, 0, 0, 0, 0, 0, 0, 0, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 32, -3, -3, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 187, 179, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 5744, 0, 0, 'Empowered Mana Shield', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(102225, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 65, -5, -5, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 187, 179, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 5744, 0, 0, 'Empowered Mana Shield', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(102226, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 99, -7, -7, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 187, 179, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 127, 100, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 5744, 0, 0, 'Empowered Mana Shield', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (-6229, -1106229, -92171, 1192171, 1192172, 1192173, 1192174,
    1192175, 1192176, 1192177) AND `ScriptName` = 'spell_wcme_b28a_frost_warding';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-6229, 'spell_wcme_b28a_frost_warding'),
(-1106229, 'spell_wcme_b28a_frost_warding'),
(-92171, 'spell_wcme_b28a_frost_warding'),
(1192171, 'spell_wcme_b28a_frost_warding'),
(1192172, 'spell_wcme_b28a_frost_warding'),
(1192173, 'spell_wcme_b28a_frost_warding'),
(1192174, 'spell_wcme_b28a_frost_warding'),
(1192175, 'spell_wcme_b28a_frost_warding'),
(1192176, 'spell_wcme_b28a_frost_warding'),
(1192177, 'spell_wcme_b28a_frost_warding');

DELETE FROM `spell_dbc` WHERE `ID` = 1190089;
INSERT INTO `spell_dbc` VALUES
(1190089, 0, 0, 0, 400, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 79, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2945, 0, 50, 'Shattered Barrier', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (43039, -1111426) AND
    `ScriptName` = 'spell_wcme_b28a_shattered_barrier';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(43039, 'spell_wcme_b28a_shattered_barrier'),
(-1111426, 'spell_wcme_b28a_shattered_barrier');

DELETE FROM `spell_proc` WHERE `SpellId` IN (282098, 81515);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(282098, 0, 4, 0x0, 0x8000, 0x0, 0x110, 0x1, 0x2, 0x3, 0x2, 0x0, 0, 100, 0, 0),
(81515, 0, 4, 0x0, 0x8000, 0x0, 0x110, 0x1, 0x2, 0x3, 0x2, 0x0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (282098, 81515) AND
    `ScriptName` = 'spell_wcme_b28a_thundering_blow';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(282098, 'spell_wcme_b28a_thundering_blow'),
(81515, 'spell_wcme_b28a_thundering_blow');

-- Ability review batch 28 (18 Dec 2026), group B: priority-2 rows. Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 28 group B); these rows bind it.
-- 6. Seal of Ebon Vengeance (288847, Mystic Enchant 852461): already whole since patch C3 (bound in file 150); no rows.
-- 7. Blessed Hands (talent 53660, 53661, 853661): already whole (rank mods in the client data; the last rank's healing
--    bonus since fix wave 2 code batch 12); no rows. The hidden companions 853662-853665 stay unlinked: their mana
--    cost, cooldown and Hand of Protection parts are not on the talent's card.
-- 8. Sacred Shield (53601, ranks 53674-53676; shields 58597, 58636-58638): ranks 2-4 get the rank 1 proc row (taken
--    damage) and its script spell_pal_sacred_shield_dummy (casts the rank's own shield, once per 6 sec), and their
--    shields get the absorb script spell_pal_sacred_shield (75% of spell power on top). The Flash of Light crit bonus
--    of every rank is C++ (Unit::SpellTakenCritChance).
-- 9. Seal of Righteousness (21084) and 10. Ardent Defender (31850-31852): C++ only (spell_paladin.cpp, Unit::Kill,
--    spell_rogue.cpp, WcmeEnchantScripts.cpp); no rows.
-- Until the build with patch 55's batch 28 group B section, ranks 2-4 of Sacred Shield already shield their target
-- (the scripts exist in the core); only the Flash of Light crit part waits for the build. Safe to run again: 000-reset
-- removes owned spell_proc rows and owned core_script bindings first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 53674), ('spell_proc', 53675),
    ('spell_proc', 53676), ('core_script', 53674), ('core_script', 53675), ('core_script', 53676),
    ('core_script', 58636), ('core_script', 58637), ('core_script', 58638);

DELETE FROM `spell_proc` WHERE `SpellId` IN (53674, 53675, 53676);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(53674, 0, 0, 0x0, 0x0, 0x0, 0x100000, 0x0, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0),
(53675, 0, 0, 0x0, 0x0, 0x0, 0x100000, 0x0, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0),
(53676, 0, 0, 0x0, 0x0, 0x0, 0x100000, 0x0, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (53674, 53675, 53676) AND
    `ScriptName` = 'spell_pal_sacred_shield_dummy';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (53674, 'spell_pal_sacred_shield_dummy'),
    (53675, 'spell_pal_sacred_shield_dummy'), (53676, 'spell_pal_sacred_shield_dummy');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (58636, 58637, 58638) AND `ScriptName` = 'spell_pal_sacred_shield';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (58636, 'spell_pal_sacred_shield'),
    (58637, 'spell_pal_sacred_shield'), (58638, 'spell_pal_sacred_shield');
