-- Ability review batch 94 (22 Dec 2026; Death Knight). Paraphrased; no tooltip text.
-- Icy Talons (talent 41101, 50880, 50884-50887): the attack speed never came when Frost Fever landed. The core's row
--    leaves the trigger to the talent's own data, which waits for spells with no damage class (0x1000) or melee ones
--    (0x10), but Frost Fever (55095) is a magic spell here (0x10000), and its attack speed slow (55139) comes on as a
--    linked aura, which sets nothing off. Only Pestilence with Glyph of Disease gave the buff. The row now names all
--    three kinds; everything else is the core's row, so still only Frost Fever counts (class mask).
-- In patch 55 (next build): Icebound Fortitude, Threat of Thassarian, Death Grip, Crypt Fever, and draining diseases for
-- Obliterate and Blood-Caked Blade. Improved Frost Presence, Path of Frost and Corpse Explosion: no change.
-- This file is data only: live at the next start.
-- Safe to run again: 000-reset removes the owned row and puts the core's back; this file deletes it before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', -50880);

DELETE FROM `spell_proc` WHERE `SpellId` = -50880;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-50880, 0, 15, 0x0, 0x4000000, 0x0, 0x11010, 0x0, 0x2, 0x0, 0x2, 0, 0, 0, 0, 0);
