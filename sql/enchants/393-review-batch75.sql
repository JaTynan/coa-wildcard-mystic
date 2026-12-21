-- Ability review batch 75 (21 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text. Data only: live at the
-- next start (no build needed).
-- 1. Improved Shadow Bolt (talent 40552). The talent ranks already work. Its Rare Mystic Enchant 965910 promises only
--    2% more Shadow Bolt damage, but file 004 linked it to the crossover enchant 1317803 (10% damage and a spell crit
--    debuff on every Shadow Bolt) and replaced its own 2% with a placeholder. The link and the placeholder go, so the
--    enchant gives the 2% per copy from the client data.
--    The crossover enchant 1317803 had no proc row, so any harmful spell put its crit debuff on the target. It gets
--    the talent's row (Shadow Bolt hits only).
-- 2. Emberstorm (40557), Hellfire (40121), Immolate (40023), Improved Searing Pain (40556): checked, already working;
--    no rows.
-- Safe to run again: file 004 puts its rows back on every run and this file removes them after it; the proc row is
-- deleted before it is inserted and is listed in wcme_owned. Not tested in game: unverified.

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 965910 AND `spell_effect` = 1317803 AND `type` = 2;
DELETE FROM `spell_dbc` WHERE `ID` = 965910;

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 1317803);
DELETE FROM `spell_proc` WHERE `SpellId` = 1317803;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1317803, 0, 5, 0x1, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0x0, 0, 0, 0, 0);

-- Ability review batch 75 (21 Dec 2026), group B: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Pyroclasm (talent ability 40564; 18096, 18073, 63245): the talent also names Scorch, but the core's proc row reads
--    warlock spells only (Searing Pain, Conflagrate), and Scorch is a mage spell, so a Scorch critical hit gave
--    nothing. Each rank now also holds a hidden passive (1191070, 1191071, 1191072: copies of the rank's own row on
--    the mage family with the Scorch class flag) that gives the same fire and shadow damage buff (18093, 63243, 63244)
--    on a critical Scorch hit. The fire school check keeps out the Frost spell that shares the flag. The core row
--    -18096 is unchanged. The CoA copy (1118096, 1118073, 1163245) does not name Scorch. The core copies a stock
--    spell's links to its CoA copy unless the copy has a link row of its own, so each CoA rank gets a neutral one:
--    immunity to an unused test spell (29515), which nobody can cast.
-- 2. Pyroclasm (Mystic Enchant 918073): its +1% per stack named only the stock buffs in the client data; it now also
--    reaches the CoA copy's buffs (1118093, 1163243, 1163244).
-- 3. Intensity (40563), Molten Skin (40892), Searing Pain (40179), Shadow Bolt (40050): no change needed.
-- Data only: live at the next start. Safe to run again: 000-reset removes the owned spell_dbc and spell_proc rows, the
-- WCME: links and the extra SpellAffect rows first; this file deletes its own rows before inserting. Not tested in
-- game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1191070), ('spell_dbc', 1191071),
    ('spell_dbc', 1191072), ('spell_proc', 1191070), ('spell_proc', 1191071), ('spell_proc', 1191072);

DELETE FROM `spell_dbc` WHERE `ID` IN (1191070, 1191071, 1191072);
INSERT INTO `spell_dbc` VALUES
(1191070, 0, 0, 0, 464, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
65536, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0,
0, 0, 0, 0, 0, 0, 2188, 0, 0, 0, 0, 0, 18093, 0, 0, 0.0, 0.0, 0.0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1137, 0, 0,
'Pyroclasm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0,
1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(1191071, 0, 0, 0, 464, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
65536, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0,
0, 0, 0, 0, 0, 0, 2189, 0, 0, 0, 0, 0, 63243, 0, 0, 0.0, 0.0, 0.0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1137, 0, 0,
'Pyroclasm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0,
1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(1191072, 0, 0, 0, 464, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
65536, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0,
0, 0, 0, 0, 0, 0, 2189, 0, 0, 0, 0, 0, 63244, 0, 0, 0.0, 0.0, 0.0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1137, 0, 0,
'Pyroclasm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0,
1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (1191070, 1191071, 1191072);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1191070, 4, 3, 0x10, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x2, 0x0, 0x0, 0, 100, 0, 0),
(1191071, 4, 3, 0x10, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x2, 0x0, 0x0, 0, 100, 0, 0),
(1191072, 4, 3, 0x10, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x2, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `type` = 2 AND `spell_trigger` IN (18096, 18073, 63245, 1118096, 1118073,
    1163245) AND `spell_effect` IN (1191070, 1191071, 1191072, -29515);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(18096, 1191070, 2, 'WCME: Pyroclasm rank 1: Scorch critical hits count too'),
(18073, 1191071, 2, 'WCME: Pyroclasm rank 2: Scorch critical hits count too'),
(63245, 1191072, 2, 'WCME: Pyroclasm rank 3: Scorch critical hits count too'),
(1118096, -29515, 2, 'WCME: Pyroclasm CoA copy rank 1: neutral row, keeps the Scorch link off this copy'),
(1118073, -29515, 2, 'WCME: Pyroclasm CoA copy rank 2: neutral row, keeps the Scorch link off this copy'),
(1163245, -29515, 2, 'WCME: Pyroclasm CoA copy rank 3: neutral row, keeps the Scorch link off this copy');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 972580 AND 972582;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(972580, 918073, 1118093),
(972581, 918073, 1163243),
(972582, 918073, 1163244);
