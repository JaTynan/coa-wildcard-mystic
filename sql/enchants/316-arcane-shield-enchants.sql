-- Polarity Shift and Arcane Reactor: two new Epic Mystic Enchants for the Arcane tank, beside Aegis Overdrive
-- (James, 12 Dec 2026). Needs the build with patches/D0-arcane-shield-enchants.ps1 and the client patch (spells in
-- client-patch/custom_spells.py, rows in 150-custom-spells.sql; cards in custom_cards.py, rows in 184-custom-cards.sql).
-- - Polarity Shift (card spell 9990076) teaches Polarity Shift (9990077). Its buff procs on enemy hits taken (melee,
--   ranged, spell; normal, critical, blocked or absorbed), answering each with a missile (9990078) or a strike (9990082).
-- - Arcane Reactor (9990079) counts damage your absorb shields soak in Mana-forged Barrier, from every kind of hit and
--   periodic damage, triggered enemy spells included (AttributesMask 2).
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 9990077), ('spell_proc', 9990079);
DELETE FROM `spell_proc` WHERE `SpellId` IN (9990077, 9990079);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(9990077, 0, 0, 0, 0, 0, 139944, 1, 2, 1091, 0, 0, 0, 100, 0, 0),
(9990079, 0, 0, 0, 0, 0, 664232, 1, 2, 1024, 2, 0, 0, 100, 0, 0);
DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 9990076;
INSERT INTO `wcme_enchant_teach` (`enchant_spell`, `taught_spell`, `comment`) VALUES
(9990076, 9990077, 'Polarity Shift teaches Polarity Shift (patches/D0-arcane-shield-enchants.ps1)');
