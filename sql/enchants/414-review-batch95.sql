-- Ability review batch 95 (22 Dec 2026): Death Knight, Death Strike to Raise Dead. Paraphrased; no tooltip text.
-- 1. Grave Coil (ability 41928; 47541 and its 9 later ranks): its text names the glyph that refunds 20 when the coil heals.
--    The stock glyph (58677) has the core's rule for it. The version a Hero can get (Mystic Enchant 118616, 20 rage) had
--    none, so the server made a rule from bare client data: every spell of any kind that landed gave 20 rage. It now
--    answers only Grave Coil's heal (47633), as the stock glyph does.
-- 2. Impurity (41082) and Raise Dead (41925) are code only (patch 55, batch 95).
-- 3. No change needed: Death Strike (41940), Death and Decay (41919), Dominate Undead (41916), Ebon Plaguebringer (41102),
--    Improved Unholy Presence (41086), Necrosis (41104), Raise Ally (41945).
-- Live at the next start. Safe to run again: 000-reset removes owned rows first; this file deletes its own row before
-- inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 118616);

DELETE FROM `spell_proc` WHERE `SpellId` = 118616;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(118616, 0, 15, 0x00002000, 0, 0, 0, 0x2, 0x2, 0, 0x2, 0, 0, 0, 0, 0);
