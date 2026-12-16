-- Ability review batch 11 (16 Dec 2026; phase 1 re-read of the wave 2 fixes in #410). Paraphrased; no tooltip text.
-- Edits in file 234 (A Quick Death, Arcane Arrows, Will of Pa'ku) go with this file.
-- 1. Demonic Synergy (283397): the pet buff (283399) gave the pet's spells +30% crit, but its second effect (aura 187)
--    raised the crit chance of attacks against the pet instead of the pet's own melee crit. Our copy uses aura 52 (weapon
--    crit), which this core adds to a pet's melee and melee-ability crit. The talent's own row now leaves out periodic
--    damage (0x15550, the core row had 0x55550): only direct damage crits give the buff, as written. Wild Imps get the
--    buff too when it lands on the summoned demon (spell_wcme_demonic_synergy_share, needs the build).
-- 2. Savage Defense (62606, from 62600 and the talent ranks 277401/277402): the shield absorbed nothing (its own value
--    is 0 in the client data) and lasted one hit. It now holds 3 charges, spent by physical hits taken (school mask 1,
--    so a magic-school melee or ranged spell does not use one up). The script (needs the build) absorbs 3% of maximum
--    health plus the talent's 8% of attack power per hit, one hit from a player or a player's pet; a Savage Defense
--    triggered against a player or a player's pet then waits 8 sec (862601) before it can again
--    (spell_wcme_savage_defense_pvp). The Reborn copy (1162606, 25% of attack power) is unchanged.
-- 3. Arcane Arrows (284903): each Arcane Missiles hit refreshed the buff to its full 10 charges; now each hit adds one
--    charge, up to 10 (spell_wcme_arcane_arrows_charge, needs the build; until then the old behaviour stays).
-- Safe to run again: 000-reset removes every owned spell_dbc and spell_proc row and every spell_wcme_ script binding,
-- and puts back the core rows this file replaces (283397, 62606). Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 283399), ('spell_proc', 283397), ('spell_proc', 62606);
DELETE FROM `spell_dbc` WHERE `ID` IN (283399);
INSERT INTO `spell_dbc` VALUES
(283399, 0, 0, 0, 16, 1024, 4, 67239936, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 31, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 29, 29, -1, 0, 0, 0, 5, 5, 0, 0, 0, 0, 0, 0, 0, 71, 52, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3177, 0, 0, 'Demonic Synergy', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (283397, 62606);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(283397, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 0, 0, 0),
(62606, 1, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x403, 0x0, 0x0, 0, 0, 0, 3);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_demonic_synergy_share', 'spell_wcme_savage_defense_pvp',
    'spell_wcme_arcane_arrows_charge');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283399, 'spell_wcme_demonic_synergy_share'),
(62600, 'spell_wcme_savage_defense_pvp'),
(277401, 'spell_wcme_savage_defense_pvp'),
(277402, 'spell_wcme_savage_defense_pvp'),
(284903, 'spell_wcme_arcane_arrows_charge');
