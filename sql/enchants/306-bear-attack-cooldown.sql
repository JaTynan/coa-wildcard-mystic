-- Bear Attack (talent 281383, Mystic Enchant 1693067): at most one proc every 30 seconds (James, 10 Dec 2026). Its 3 percent
-- chance rolled on every hit, area hits included, so area builds and bots could keep several packs of three bears up at once.
-- Replaces the core's proc row (pending migration 20261024_12) with the same values plus the cooldown; 000-reset puts the core's
-- row back. Data only, read at server start. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 281383);

DELETE FROM `spell_proc` WHERE `SpellId` IN (281383);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(281383, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 30000, 0);
