-- Ability review batch 78, group A. Works after a restart, no build needed.
-- 41015 Taste for Blood (Warrior): the talent ranks and their CoA copies already have a proc row. The crossover Mystic
--    Enchant copy (1356638) had none, so the core built one from the spell's own class mask, which names Mortal Strike and
--    not Rend, and the enchant never fired. It now has the talent's row: Rend damage, about 6 sec between procs, the
--    enchant's own 100 percent chance.
DELETE FROM `spell_proc` WHERE `SpellId` = 1356638;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1356638, 0, 4, 0x20, 0x0, 0x0, 0x40000, 0x0, 0x2, 0x0, 0x0, 0x0, 0, 100, 5800, 0);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 1356638);

-- Ability review batch 78 (21 Dec 2026), group B: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Battle Shout (ability 42087; 6673 and its 8 later ranks): its text rules out stacking with similar buffs, but the
--    core only kept it apart from Blessing of Might (groups 1003 and 1004, from the days when both gave attack power).
--    Both now give Strength and Agility, by the same amount as Horn of Winter and Strength of Earth Totem at level 60,
--    and added up with them. The core's own highest-only group for those buffs (1088: Horn of Winter, Strength of
--    Earth, the Strength and Agility scrolls) now also holds Battle Shout (6673) and Blessing of Might (19740; Greater
--    Blessing of Might 25782 is a later rank of it), whose text and the totem's say the same. The strongest one counts.
-- 2. Booming Voice (talent 40382; 12321, 12835; Mystic Enchant 1312835): the core copies a stock spell's links to its
--    copies, so file 141's Demoralizing Shout helpers (411140, 411141) also came with the Mystic Enchant and the CoA
--    ranks (1112321, 1112835), whose text only names area and duration. A copy with a link row of its own keeps that
--    instead: each gets a neutral one, immunity to an unused test spell (29515), as review batch 75 does. The talent
--    itself is unchanged.
-- 3. Berserker Rage (40227), Berserker Stance (42078), Blood Craze (40501): no change needed.
-- Data only: live at the next start. Safe to run again: 000-reset removes the two group rows and the WCME: links first;
-- this file deletes its own rows before inserting. Not tested in game: unverified.

DELETE FROM `spell_group` WHERE `id` = 1088 AND `spell_id` IN (-1002, -1003, 6673, 19740, 25782);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(1088, 6673),
(1088, 19740);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (1312835, 1112321, 1112835) AND `spell_effect` = -29515
    AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(1312835, -29515, 2, 'WCME: Booming Voice enchant keeps out the talent''s Demoralizing Shout helper'),
(1112321, -29515, 2, 'WCME: Booming Voice CoA rank 1 keeps out the talent''s Demoralizing Shout helper'),
(1112835, -29515, 2, 'WCME: Booming Voice CoA rank 2 keeps out the talent''s Demoralizing Shout helper');
