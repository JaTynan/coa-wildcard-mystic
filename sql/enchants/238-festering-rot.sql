-- WCME: Festering Rot (custom Epic card 9990006, spell 9990069; client-patch/custom_cards.py and custom_spells.py).
-- Melee auto attacks add a stack of Festering (9990070) to the target about 10 times a minute: procs per minute on
-- auto attacks only, so slow and fast weapons build stacks at the same rate (abilities would add more for slow weapons). The extra disease and bleed
-- damage is wcme_festering_rot in mystic-enchants-scripts.patch (needs the build with it; without it the stacks show
-- but add nothing). Safe to run again; 000-reset removes the row through wcme_owned.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 9990069);
DELETE FROM `spell_proc` WHERE `SpellId` = 9990069;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(9990069, 0, 0, 0, 0, 0, 0x4, 0x1, 0x2, 0x0, 0x0, 0x0, 10, 0, 0, 0);
