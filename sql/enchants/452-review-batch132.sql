-- Ability review batch 132 (24 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 132, group A (24 Dec 2026): Lichborne to Bone Shield (Death Knight). Paraphrased; no tooltip text.
-- 1. Lichborne (41986; 49039, CoA 1149039): needs the build. Its undead state came as a form of its own, which ended stock
--    Frost Presence, warrior stances and any other form. The state now comes from the spell itself.
-- 2. Rime (41074; 49188 and its ranks, CoA 1149188 and its ranks): needs the build. It readied only the stock Howling Blast.
-- 3. Rune Strike (41943; CoA 1156815): its passive (1156816) triggered a spell that does not exist, so a dodge or parry never
--    allowed the CoA copy. It gives the same permission (56817) as the stock passive. Glyph of Rune Strike (118604) named
--    the stock Rune Strike alone for its damage reduction; the CoA copy counts too.
-- 4. Runic Power Mastery (41090; CoA 1149455, 1150147): raised runic power, which a Hero holds as rage. They now also raise
--    maximum rage by the same 15 and 30.
-- 5. Toughness (41069; 49042 and its ranks, CoA 1149042 and its ranks): needs the build. Dazed and slows without a mechanic in
--    their data kept their full duration.
-- 6. Anti-Magic Shell (41933; 48707, CoA 1148707): needs the build. Several hits together could pass its limit.
-- 7. Anti-Magic Zone (41988; 51052, CoA 1151052): its aura (50461, 1150461) reached your party only, now your raid too. Its
--    limit was 75 damage and is 10000 plus twice your attack power with the build.
-- 8. Bone Shield (41983; 49222, CoA 1149222): the core lets a bone go at most once every 2 seconds, as in the
--    original game. That stays; the tooltip says it now (client patch).
-- Mind Freeze (41927) and Unbreakable Armor (41976): already right, nothing here.
-- Live at the next start: 3, 4 and the reach of 7. The rest waits for the build with this version of
-- patches/55-talent-fixes.ps1; until then those behave as before.
-- Safe to run again: 000-reset removes the owned rows and the WCME: rules; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 1156816),
('spell_dbc', 1149455),
('spell_dbc', 1150147),
('spell_dbc', 50461),
('spell_dbc', 1150461);

-- 3, 4 and 7: whole client rows with only the named change.
DELETE FROM `spell_dbc` WHERE `ID` IN (1156816, 1149455, 1150147, 50461, 1150461);
INSERT INTO `spell_dbc` VALUES
(1156816, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 139304, 100, 0, 0, 67, 67, 0, 6, 0, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 56817, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3007, 0, 0, 'Rune Strike', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712172, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1149455, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 149, 149, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 35, 35, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 1, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 533504, 288, 0, 1048576, 0, 0, 0, 384, 0, 0, 0, 1954, 0, 0, 'Runic Power Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1150147, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 299, 299, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 35, 35, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 1, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1048576, 0, 0, 1582080, 32, 0, 0, 384, 0, 0, 0, 1954, 0, 0, 'Runic Power Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(50461, 0, 0, 0, 262144, 68, 0, 1048576, 1, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 55, 55, 9, 5, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 65, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 74, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 37, 0, 0, 69, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11242, 0, 3144, 0, 0, 'Anti-Magic Zone', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 524288, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 824, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1150461, 0, 0, 0, 262144, 68, 0, 1048576, 0, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 55, 55, 9, 5, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 65, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 74, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 37, 0, 0, 69, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11242, 0, 3144, 0, 0, 'Anti-Magic Zone', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 524288, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 824, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 3: Glyph of Rune Strike.
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 118604 AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `spells`, `chance`,
    `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `comment`) VALUES
(118604, 0, 200, 'cast', '1156815', 100, '', '', '', '', 'WCME: Glyph of Rune Strike: the CoA Rune Strike too');

-- Part B
-- Ability review batch 132, group 132B (24 Dec 2026): Dirge, Magic Suppression, Night of the Dead.
-- Checked and already right: Death Gate, Desecration, Desolation, Epidemic, Ghoul Frenzy, Outbreak.
--
-- 1. Dirge (49223, 49599; CoA copies 1149223, 1149599): Obliterate gave the extra rage or runic power too. The text names
--    Death Strike, Plague Strike and Scourge Strike only, so only those (and the Siphons, which use Death Strike's
--    modifiers) count now. Replaces two core spell_proc rows; 000-reset puts the core's values back.
-- 2. Magic Suppression (49224, 49610, 49611; CoA copies): its 8, 16 or 25 points for Anti-Magic Shell also went to Tundra
--    Stalker ranks 2 to 5, which carry the same class flag, so 15% more damage against Frost Fever became 40%. The flag is
--    taken off Tundra Stalker: the CoA ranks (1150127 to 1150130) here, the stock ranks (50127 to 50130) in file 273.
-- 3. Night of the Dead (55620, 55623): loses a cut of 45 or 90 sec to Raise Dead that its text never names (it only did
--    anything for the CoA Raise Dead, the stock one has no cooldown). The CoA talent (1155620, 1155623), whose text
--    has it, keeps it. That copy's protection for your pet, and the Gargoyle's, are server code (patches/55).
-- 4. Morbidity (48963): the CoA Death Coil (1147541 and its ranks) had no script, so it neither hurt nor healed and Morbidity had
--    nothing to raise. It gets the core's own Death Coil script.
--
-- Live at the next start: everything here. Needs the build: the pet half of 3. Until then a Gargoyle keeps its own 90% with
-- the stock talent, but still drops to 45% with rank 1 of the CoA talent.
-- Safe to run again: 000-reset removes the owned rows; this file deletes its own rows before inserting. Not tested in game:
-- unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', -49223),
('spell_proc', -1149223),
('spell_dbc', 55620),
('spell_dbc', 55623),
('spell_dbc', 1150127),
('spell_dbc', 1150128),
('spell_dbc', 1150129),
('spell_dbc', 1150130);

-- 1. As the core's rows, without the Obliterate flag (0x20000).
DELETE FROM `spell_proc` WHERE `SpellId` IN (-49223, -1149223);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-49223, 0, 15, 0x11, 0x8000000, 0, 0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-1149223, 0, 15, 0x11, 0x8000000, 0, 0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);

-- 2 and 3. Whole client rows with only the named change.
DELETE FROM `spell_dbc` WHERE `ID` IN (55620, 55623, 1150127, 1150128, 1150129, 1150130);
INSERT INTO `spell_dbc` VALUES
(55620, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 6, 0, 1, 1, 0.0, 0.0, 0.0, 0, -120001, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 107, 79, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 11, 127, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 2718, 0, 0, 'Night of the Dead', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(55623, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 6, 0, 1, 1, 0.0, 0.0, 0.0, 0, -240001, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 107, 79, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 11, 127, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 2718, 0, 0, 'Night of the Dead', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1150127, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 5, 1, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 112, 333, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7277, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 21242899, 738394406, 9, 0, 0, 0, 0, 131074, 0, 0, 0, 100, 0, 0, 'Tundra Stalker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1150128, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 8, 2, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 112, 333, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7277, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 21242899, 739442982, 8, 0, 0, 0, 0, 131074, 0, 0, 0, 100, 0, 0, 'Tundra Stalker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1150129, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 11, 3, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 112, 333, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7277, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 21242899, 771952934, 9, 0, 0, 0, 0, 131074, 0, 0, 0, 100, 0, 0, 'Tundra Stalker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1150130, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 14, 4, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 112, 333, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7277, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 21241875, 771948838, 9, 0, 0, 0, 0, 0, 0, 0, 0, 100, 0, 0, 'Tundra Stalker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 4. The CoA Death Coil and its ranks use the core's script.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', -1147541);
DELETE FROM `spell_script_names` WHERE `spell_id` = -1147541 AND `ScriptName` = 'spell_dk_death_coil';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (-1147541, 'spell_dk_death_coil');
