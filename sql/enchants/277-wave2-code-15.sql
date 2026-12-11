-- Fix wave 2, code batch 15 (9 Dec 2026): the code parts that data batch 15 (files 275 and 276) left out. Switches on the script
-- in patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 15"; that section's other two parts need no rows:
--   Agonizing Coil (37018): Death Coil deals 25% more damage to players (a server hook).
--   Consuming Flames (37235): stock Ignite (12654) takes the 15% from 282113 where it is cast (it ignores caster modifiers;
--     CoA Ignite 1112654 takes file 276's modifier).
--   Everlasting Fire (37149, 281571): the proc row below (moved here from file 275) covers the five abilities' family flags plus
--     Judgement of Justice (word 2 0x8, which word 0 misses); the script keeps only Crusader Strike, Divine Storm, Exorcism,
--     Hammer of Wrath and the Judgement casts (stock and CoA), so Hammer of the Righteous, Crusader's Justice, Arcane Strike,
--     the Cascades, the reaver spells, Zealots Rush, Energized Judgement, Exorcist's Slash and Xi'ri's Wrath no longer add to
--     Holy Fire, and a Judgement adds once (its cast, not the judgement damage spell).
--
-- Needs the build with this version of patches/55-talent-fixes.ps1; until then the binding below names a script the server does
-- not have (it logs it and goes on) and the proc row alone lets every spell under those flags add to Holy Fire. Safe to run
-- again: 000-reset removes every spell_wcme_ binding and owned spell_proc row. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 281571);
DELETE FROM `spell_proc` WHERE `SpellId` = 281571;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(281571, 0, 10, 0x800000, 0x68082, 0x8, 0x15550, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_w2c15_everlasting_fire';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (281571, 'spell_wcme_w2c15_everlasting_fire');
