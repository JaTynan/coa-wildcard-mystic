-- Ability review batch 9 (16 Dec 2026; phase 1 re-read of the wave 2 batch 2 fixes, #408). Paraphrased; no tooltip text.
-- 1. Echoing Power (285510): two of its three boons raised damage taken instead of lowering it. The Frost Shock boon
--    (285511, first effect: 2% all damage taken) and the Flame Shock shield (285514, second effect: 3% magic damage
--    taken) carry positive amounts on the damage-taken aura, which this core reads as more damage taken; the Earth
--    boon (285512) is negative and right. Our copies change only those amounts to -2 and -3. The tank copy (1590069) and
--    the enchant (986090) use other spells and are unchanged.
-- 2. Taste of Success, Mystic Enchant version (84370, enchant 699): never fired. #408 gave the talent (282170) and its
--    tank copy their proc rows; the enchant had none and no proc flags, so its Victory Rush never gave the 50% shield
--    (84371). Same rows as the talent: Victory Rush hits fire the first effect only, and the shield takes the next
--    physical hit, then its one charge is used.
-- Data only: no build. Safe to run again: 000-reset removes every owned spell_dbc and spell_proc row.
-- Not tested in game: unverified until a player report or an automated test.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 285511), ('spell_dbc', 285514),
('spell_proc', 84370), ('spell_proc', 84371);
DELETE FROM `spell_dbc` WHERE `ID` IN (285511, 285514);
INSERT INTO `spell_dbc` VALUES
(285511, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -3, 7, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 87, 10, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 16, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 27581, 0, 0, 'Echoing Frost', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(285514, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 3.0, 0.0, 0.0, -1, -4, 7, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 15, 87, 10, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 126, 4, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24722, 0, 0, 'Echoing Flame', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (84370, 84371);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(84370, 0, 4, 0, 256, 0, 16, 1, 2, 0, 0, 6, 0, 100, 0, 0),
(84371, 1, 0, 0, 0, 0, 131752, 1, 2, 0, 0, 0, 0, 100, 0, 1);
