-- Ability review batch 106 (22 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 106 group A (22 Dec 2026), Warrior. Paraphrased; no tooltip text.
-- 1. Sudden Death (40712; 29723, 29725, 29724): its trigger chance was 0, so it never went off. It now has the chance
--    of its own first effect, 4, 8 and 12 percent, on every direct hit that does damage: weapon attacks and spells,
--    of any class, as Tricks of the Trade (group B) reads the same words. Damage over time does not count.
--    At most once every 6 seconds, the hidden internal cooldown of the client data (411167), which the Mystic Enchant
--    Sudden Death (929723) shortens by a second for each copy; that part comes with the build (patch 55). Its buff
--    (52437) is spent when Execute (or an elemental Execution) is cast, not after it, so the hit of that Execute can
--    grant a new one. Mongoose Fury (982211) raises this chance by a tenth of itself, at all three ranks: it raised a
--    rate that is not used here, and only for rank 3. Live at the next start.
-- 2. Retaliation (40236; 20230): a strike that is fully absorbed or blocked is answered too. Live at the next start.
-- 3. Second Wind (40713; 29834, 29838): rank 2 started again at every damage tick of a root or stun; now only when
--    the effect lands, as rank 1. Live at the next start. Stuns and roots without a mechanic come with the build
--    (patch 55).
-- 4. Two-Handed Weapon Mastery (40711; companion 829623): staves count as two-handed weapons. Live at the next start.
-- 5. Concussion Blow (40376; 12809): 40 percent more threat, for the extra threat its text promises. Live at the next
--    start. Its damage takes your damage bonuses with the build (patch 55).
-- 6. Improved Spell Reflection (41028; 59088, 59089; Mystic Enchant copy 1359089): the group reflection (59725)
--    reached 4 yards; now 20. The Warrior no longer uses up one of the four places (count 5 in the hidden effect).
--    The enchant copy only had the lower hit chance; it gets the group reflection too. Live at the next start. With
--    the build (patch 55) pets take no place and the enchant does not add up with the talent.
-- Armored to the Teeth (enchant copy 1361222) is code only (patch 55). Single-Minded Fury, Slam and Damage Shield: no
-- change.
-- Safe to run again: 000-reset removes owned rows first and puts the core's rows back; this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', -29723), ('spell_proc', 29723), ('spell_proc', 29725), ('spell_proc', 29724),
('spell_proc', 52437), ('spell_proc', 20230), ('spell_proc', -29834), ('spell_proc', 1359089),
('spell_dbc', 982211), ('spell_dbc', 829623), ('spell_dbc', 59725), ('spell_dbc', 59088),
('spell_dbc', 59089), ('spell_dbc', 1359089), ('spell_threat', 12809), ('core_script', 1359089);

DELETE FROM `spell_dbc` WHERE `ID` IN (982211, 829623, 59725, 59088, 59089, 1359089);
INSERT INTO `spell_dbc` VALUES
(982211, 0, 0, 0, 2147483664, 1024, 0, 131072, 2097152, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 31, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 9, 19, 9, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 38, 36, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 536870912, 0, 0, 536870912, 0, 0, 13458, 0, 5157, 0, 0, 'Mongoose Fury', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(829623, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 1378, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 24, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 213, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1962, 0, 0, 'Two-Handed Weapon Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(59725, 0, 0, 0, 134545424, 0, 4, 2, 524288, 0, 67108864, 0, 196608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 10000, 0, 0, 0, 0, 139936, 100, 1, 0, 64, 64, 28, 1, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 99, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 12, 0, 0, 28, 0, 0, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7962, 0, 1935, 0, 0, 'Spell Reflection', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712172, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 2, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(59088, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 131072, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, 4, -3, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 42, 186, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1935, 0, 0, 'Improved Spell Reflection', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(59089, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 131072, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, 4, -5, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 42, 186, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1935, 0, 0, 'Improved Spell Reflection', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1359089, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, 4, -5, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 4, 186, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1935, 0, 0, 'Improved Spell Reflection', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (978080, 978081);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(978080, 982211, 29723),
(978081, 982211, 29725);

DELETE FROM `spell_proc` WHERE `SpellId` IN (-29723, 29723, 29725, 29724, 52437, 20230, -29834, 1359089);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(29723, 0, 0, 0, 0, 0, 69972, 1, 2, 0, 256, 0, 0, 4, 6000, 0),
(29725, 0, 0, 0, 0, 0, 69972, 1, 2, 0, 256, 0, 0, 8, 6000, 0),
(29724, 0, 0, 0, 0, 0, 69972, 1, 2, 0, 256, 0, 0, 12, 6000, 0),
(52437, 1, 4, 536870912, 0, 0, 16, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(20230, 0, 0, 0, 0, 0, 0, 7, 0, 9283, 0, 0, 0, 0, 0, 0),
(-29834, 0, 0, 0, 0, 0, 174760, 5, 0, 0, 0, 0, 0, 0, 0, 0),
(1359089, 0, 4, 0, 2, 0, 1024, 4, 4, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_threat` WHERE `entry` = 12809;
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES (12809, 0, 1.4, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 1359089 AND `ScriptName` = 'spell_warr_improved_spell_reflection';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (1359089, 'spell_warr_improved_spell_reflection');

-- Part B
-- Ability review batch 106 group B (22 Dec 2026), Rogue. Paraphrased; no tooltip text.
-- 1. Tricks of the Trade (40295, 57934): only melee and ranged attacks started the handover, so a spell attack did
--    nothing, and an ability without damage could start it. Any damaging attack or spell does it now. Live at the
--    next start.
-- 2. Recuperate (42107): the talent works. The Mystic Enchant (1398232) teaches its own copy (2315425), whose
--    extension on a kill was missing. The proc row and its script (spell_wcme_b106b_recuperate_kill) come here; the
--    script itself comes with the next build (patch 55). Until then the kill does nothing, as before.
-- Master of Subtlety, Overkill and Ghostly Strike are code only (patch 55). Last Stand, Safeguard, Slice and Dice,
-- Grappling Hook, Shiv and Preparation: no change.
-- Safe to run again: 000-reset removes owned rows first and this file deletes its own rows before inserting. The
-- core has no row of its own for these. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 57934),
('spell_proc', 1398232);

DELETE FROM `spell_proc` WHERE `SpellId` IN (57934, 1398232);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(57934, 0, 0, 0, 0, 0, 69972, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(1398232, 0, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 1398232 AND `ScriptName` = 'spell_wcme_b106b_recuperate_kill';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1398232, 'spell_wcme_b106b_recuperate_kill');
