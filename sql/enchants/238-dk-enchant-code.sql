-- WCME: Death Knight enchant code (James, 4 Dec 2026): the two Gargoyle links file 237 left for code, and the custom
-- card Accelerated Decay. The scripts are in mystic-enchants-scripts.patch (needs the build with them; until then these
-- rows do nothing and the unknown script names are only logged).
-- 1. Unholy Commander (288945): a Grave Coil hit (DK family flag 0x2000, every rank) runs spell_wcme_unholy_commander,
--    which has your active Gargoyle (creature 27829, from every Summon Gargoyle rank) cast Gargoyle's Wrath (288946)
--    at the target. Its cooldown and cost changes are its own data and already worked.
-- 2. Gravebound Assault (288983): its proc trigger had no proc flags, so Scourge Strike never marked the target. A
--    Scourge Strike hit (family flag 0x8000000 in the second mask, every rank) now applies the mark (288984); the extra
--    Gargoyle damage on marked targets is wcme_gravebound_gargoyle (the mark's own aura names no spells, so it did
--    nothing).
-- 3. Accelerated Decay (custom card 9990008, spell 9990073): a Scourge Strike hit runs spell_wcme_accelerated_decay.
-- Safe to run again: 000-reset removes owned spell_proc rows and spell_wcme_ script names.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 288945), ('spell_proc', 288983), ('spell_proc', 9990073);
DELETE FROM `spell_proc` WHERE `SpellId` IN (288945, 288983, 9990073);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(288945, 0, 15, 0x2000, 0, 0, 0x11000, 0x1, 0x2, 0x0, 0x0, 0x6, 0, 100, 0, 0),
(288983, 0, 15, 0, 0x8000000, 0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x6, 0, 100, 0, 0),
(9990073, 0, 15, 0, 0x8000000, 0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` = 288945 AND `ScriptName` = 'spell_wcme_unholy_commander';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (288945, 'spell_wcme_unholy_commander');
