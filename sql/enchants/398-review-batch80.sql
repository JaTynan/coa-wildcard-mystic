-- Ability review batch 80 (21 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text. Data only: live at the
-- next start (no build needed).
-- 1. Improved Victory Rush (talent 40385; 12324, 12876, 12877): the parry buff Victorious (965664) allows one Victory
--    Rush, but no proc row ever spent its charge (its client row has no proc flags), so Victory Rush could be used
--    again and again for the full 10 sec. It gets the same rule the kill buff 32216 has: a Victory Rush spends it.
-- 2. Intimidating Shout (ability 40173; 5246): the shouted-at target cowered for 5 sec instead of the 8 its text names
--    (20511 takes duration 31 like the shout itself; the rest of the row is the client's). The debuff on the other
--    enemies says they take more physical damage, but only the main target did: the hidden helper 1191160 gives them
--    the same 15% while they flee. The Reborn shout 1105246 does not say this, so its own row keeps the helper off.
-- 3. Improved Intercept (40673), Improved Whirlwind (40706), Piercing Howl (40384): checked, already working; no rows.
-- Every row added here is listed in wcme_owned or marked WCME:. No core row is changed in group A. Safe to run again: this file
-- deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 965664), ('spell_dbc', 20511),
    ('spell_dbc', 1191160);

DELETE FROM `spell_proc` WHERE `SpellId` = 965664;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(965664, 0, 4, 0x0, 0x100, 0x0, 0x10, 0x1, 0x4, 0x0, 0x0, 0x0, 0, 0, 0, 1);

DELETE FROM `spell_dbc` WHERE `ID` IN (20511, 1191160);
INSERT INTO `spell_dbc` VALUES
(20511, 0, 0, 5, 0, 0, 0, 589824, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0,
4718594, 0, 664232, 100, 0, 0, 20, 20, 31, 1, 0, 0, 0, 0, 11, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, 14, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 12, 87, 0, 0, 0, 0,
0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7518, 0, 148, 0,
50, 'Intimidating Shout', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 262144, 0, 0, 0, 1,
1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(1191160, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0,
1, 0, 0, 0.0, 0.0, 0.0, 14, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 87, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0,
0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7518, 0, 148, 0, 50, 'Intimidating Shout', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0,
0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_linked_spell` WHERE (`spell_trigger` = 5246 AND `spell_effect` = 1191160 AND `type` = 2) OR
    (`spell_trigger` = 1105246 AND `spell_effect` = -1191160 AND `type` = 2);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(5246, 1191160, 2, 'WCME: Intimidating Shout: feared enemies take 15% more physical damage'),
(1105246, -1191160, 2, 'WCME: Reborn Intimidating Shout: keeps the core from copying the extra physical damage');

-- Ability review batch 80 (21 Dec 2026), group B: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Unbridled Wrath (talent 40383, 12322 and 12999; copies 1112322 and 1112999): the text promises rage from melee
--    weapon damage, but the core rows listen to auto attacks only. Heroic Strike and Cleave replace the auto attack, so
--    using them switched the talent off for that swing. The rows now also listen to melee abilities that deal damage.
--    Same 3 and 6 procs a minute, by weapon speed; of the triggered hits only those the client marks as real attacks count. Replaces the core's four rows
--    (000-reset puts them back).
-- 2. Sidearm Specialization (talent 41119, rank 3 23586): its capstone threat cut (957339) was one aura shared by seven
--    talents. This talent switches off when no one-handed weapon is held, and that removed the shared aura even when
--    another of those talents still granted it; a reroll of any of them did the same. Each of the seven now links its
--    own copy (1191170-1191176), and spell group 2190445 lets only one cut count, so it is still 30% in total.
-- 3. Pummel (40191), Rampage (40709), Unending Fury (41017): no change here.
-- Data only: live at the next start. Safe to run again: 000-reset removes owned and WCME rows first; this file deletes
-- its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 12322), ('spell_proc', 12999),
    ('spell_proc', 1112322), ('spell_proc', 1112999), ('spell_dbc', 1191170);

DELETE FROM `spell_proc` WHERE `SpellId` IN (12322, 12999, 1112322, 1112999);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(12322, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 3, 0, 0, 0),
(12999, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 6, 0, 0, 0),
(1112322, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 3, 0, 0, 0),
(1112999, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 6, 0, 0, 0);

DELETE FROM `spell_dbc` WHERE `ID` = 1191170;
INSERT INTO `spell_dbc` VALUES
(1191170, 0, 0, 0, 2147745984, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -31, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 276, 0, 50, 'Generic Capstone Threat Reduction', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 23586 AND `spell_effect` IN (957339, 1191170) AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(23586, 1191170, 2, 'WCME: Sidearm Specialization final rank applies its own capstone threat cut');

DELETE FROM `spell_group` WHERE `id` = 2190445;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190445, 957339),
(2190445, 1191170);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2190445;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190445, 3, 'Capstone threat cuts: only one applies');

-- The other six talents: Quick Reflexes, Shadow Affinity, Subtlety, Healing Grace, Elemental Precision, Pyromaniac.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1191171), ('spell_dbc', 1191172), ('spell_dbc', 1191173), ('spell_dbc', 1191174), ('spell_dbc', 1191175), ('spell_dbc', 1191176);
DELETE FROM `spell_dbc` WHERE `ID` IN (1191171, 1191172, 1191173, 1191174, 1191175, 1191176);
INSERT INTO `spell_dbc` VALUES
(1191171, 0, 0, 0, 2147745984, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -31, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 276, 0, 50, 'Generic Capstone Threat Reduction', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1191172, 0, 0, 0, 2147745984, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -31, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 276, 0, 50, 'Generic Capstone Threat Reduction', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1191173, 0, 0, 0, 2147745984, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -31, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 276, 0, 50, 'Generic Capstone Threat Reduction', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1191174, 0, 0, 0, 2147745984, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -31, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 276, 0, 50, 'Generic Capstone Threat Reduction', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1191175, 0, 0, 0, 2147745984, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -31, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 276, 0, 50, 'Generic Capstone Threat Reduction', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1191176, 0, 0, 0, 2147745984, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -31, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 276, 0, 50, 'Generic Capstone Threat Reduction', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
DELETE FROM `spell_linked_spell` WHERE `type` = 2 AND `spell_trigger` IN (13789, 15320, 17120, 29191, 30674, 34296) AND
    `spell_effect` IN (957339, 1191171, 1191172, 1191173, 1191174, 1191175, 1191176);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(13789, 1191171, 2, 'WCME: Quick Reflexes final rank applies its own capstone threat cut'),
(15320, 1191172, 2, 'WCME: Shadow Affinity final rank applies its own capstone threat cut'),
(17120, 1191173, 2, 'WCME: Subtlety final rank applies its own capstone threat cut'),
(29191, 1191174, 2, 'WCME: Healing Grace final rank applies its own capstone threat cut'),
(30674, 1191175, 2, 'WCME: Elemental Precision final rank applies its own capstone threat cut'),
(34296, 1191176, 2, 'WCME: Pyromaniac final rank applies its own capstone threat cut');
DELETE FROM `spell_group` WHERE `id` = 2190445 AND `spell_id` IN (1191171, 1191172, 1191173, 1191174, 1191175, 1191176);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190445, 1191171),
(2190445, 1191172),
(2190445, 1191173),
(2190445, 1191174),
(2190445, 1191175),
(2190445, 1191176);
