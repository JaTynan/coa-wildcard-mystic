-- Ability review batch 70 (21 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Runic Focus (talent 41838, 61758-61762): file 301 raised ranks 1 and 2 to their texts' spell critical damage and
--    kept them to magic schools, as Fable's ruling of 10 Dec asks, but left ranks 3 and 4 a rank behind (about 180
--    and 190.5 percent where the texts give 190 and 195) and ranks 3 to 5 still raising melee and ranged criticals.
--    These rows give ranks 3 and 4 the ruling's 27 and 30 (about 190.5 and 195 percent on the 150 base) and ranks 3
--    to 5 the magic schools only (126); rank 5 keeps its 34 (about 201 percent) and its capstone effect unchanged.
--    Data only: live at the next start. The capstone (more damage to diseased enemies) is code in patch 55; with the
--    next build it also counts diseases without the infected mechanic (batch 70 group A section). Before the build
--    the capstone counts only diseases with that mechanic (Frost Fever, Blood Plague, Crypt Fever, Devouring Plague).
-- 2. Cat Form (ability 42073): no rows. With the next build a Hero in the CoA copy's form (1100768) gets all of
--    Agility as attack power, as that copy's text says; before it, a quarter, like the stock form.
-- 3. Bear Form (42083), Aimed Shot (40619) and Serpent Sting (40124): no change; wave 1's work is on main.
-- Safe to run again: 000-reset removes owned spell_dbc rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 61760), ('spell_dbc', 61761), ('spell_dbc', 61762);

DELETE FROM `spell_dbc` WHERE `ID` IN (61760, 61761, 61762);
INSERT INTO `spell_dbc` VALUES
(61760, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 26, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 163, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 2, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2432, 0, 0, 'Runic Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(61761, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 29, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 163, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 2, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2432, 0, 0, 'Runic Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(61762, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 16, 16, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 33, 3, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 163, 276, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 22, 0, 2, 127, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2432, 0, 0, 'Runic Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0);

-- Ability review batch 70, group B (21 Dec 2026; wave 1 re-check). The C++ is batch 70 group B at the end of
-- patches/55-talent-fixes.ps1. Paraphrased; no tooltip text.
--
-- 1. Beacon of Light, CoA copy (1153563, the copy a CharacterAdvancement entry teaches; talent entry 40995 is the stock
--    53563): its helper Light's Beacon (1153651, put on the Beacon's party and raid members around it) copied only
--    Holy Light, Flash of Light, Holy Shock and Lay on Hands (the core's row, family 10 mask), though its text says any
--    direct heal you cast. It gets the same proc row file 218 gave the stock helper 53651: any heal taken from a
--    magic-class spell, triggered heals included, heals cast from an item never. The core's script
--    (spell_pal_light_s_beacon, already bound to 1153651) still copies only heals from the Beacon's own caster and
--    never onto the Beacon itself. The helper's own amount was 100%; James's ruling (rulebook: Beacon copies 25%)
--    applies to every Beacon a Hero can get, so the server's copy of 1153651 carries 25% (effect 1 base 24), as
--    file 218 did for the stock helper 53651. Data only: live after a restart.
-- 2. Black Arrow (talent 40613): no row here. With the build its debuff raises all of the hunter's damage to the
--    target (code only). Before the build it raises the hunter's Hunter-family spells only, as now.
-- 3. Missile Barrage (talent 41006, 44404, 54486, 54488): its Fire and Frost companions (854480-854482) and its Align
--    companions (854492-854494, file 142) are bound to spell_wcme_b70b_barrage_thunder_lock: with the build, while you
--    have Arcane Thunder (276693, whose text bars Missile Barrage) they grant nothing, as the talent's own row
--    already does (core script). Before the build the server names the missing script in its startup
--    log and the companions work as now (Fire, Frost and Align can still grant it under Arcane Thunder).
-- 4. Exorcism, Hammer of the Righteous: no row here (file 218 and patch 55 already hold).
-- The binding is removed by 000-reset (every spell_wcme_ binding).
-- The proc row of 1153651 replaces a core row: 000-reset puts the core's row back with the core's own values (reset
-- line for the lead). The spell_dbc row is new (no core row), so 000-reset removes it through wcme_owned. Listed in
-- wcme_owned. Safe to run again: this file deletes its own row before inserting. Not
-- tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 1153651);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1153651);

-- Light's Beacon, CoA copy (1153651) with the 25% copy (effect 1 base 24, was 99); the rest is the client data's.
DELETE FROM `spell_dbc` WHERE `ID` = 1153651;
INSERT INTO `spell_dbc` VALUES
(1153651, 0, 0, 0, 134545792, 0, 4, 128, 557056, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 35360, 100, 0, 0, 60, 60, 39, 0, 0, 0, 0, 0, 14, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 24, 0, 0, 0, 0, 0, 56, 0, 0, 0, 0, 0, 48, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3032, 0, 0, 'Light''s Beacon', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` = 1153651;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1153651, 0, 0, 0x0, 0x0, 0x0, 0x8000, 0x2, 0x0, 0x0, 0x102, 0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b70b_barrage_thunder_lock';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(854480, 'spell_wcme_b70b_barrage_thunder_lock'),
(854481, 'spell_wcme_b70b_barrage_thunder_lock'),
(854482, 'spell_wcme_b70b_barrage_thunder_lock'),
(854492, 'spell_wcme_b70b_barrage_thunder_lock'),
(854493, 'spell_wcme_b70b_barrage_thunder_lock'),
(854494, 'spell_wcme_b70b_barrage_thunder_lock');
