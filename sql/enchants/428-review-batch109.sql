-- Ability review batch 109 (22 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 109 (22 Dec 2026), group A: Warlock, Death Knight and General. Paraphrased; no tooltip text.
-- 1. Reign of Dread (138321, 288912 and ranks to 288925): the text burns every enemy below you, but its hits (288913,
--    288916, 288918, 288920, 288922, 288924, 288926) reached only a 104 degree cone in front of you. They now reach
--    every enemy within the same 10 yards around you. Damage and number of hits are unchanged. Live at the next start.
-- 2. Hand of Gul'dan (41964): the version that the Mystic Enchant 1398206 teaches (2304611, hit 2304612) left out the
--    0.36 of spell power its text adds, and its four Wild Imps (creature 855352) were invisible. The hit has its row
--    and the creature looks and counts like the other version's Wild Imp (855350). Live at the next start. The
--    version of the ability card (954611) was right.
-- 3. Unending Resolve (41962): the version that the Mystic Enchant 1398195 teaches (2304512) also promises immunity to
--    casting pushback (hidden helper 1192580 while it lasts; live at the next start) and 60% less damage taken in Dark
--    Apotheosis (spell_wcme_b109a_unending_resolve, with the next build, patch 55; until then 30%, as before).
-- 4. Frenzied Unholy Presence (28350, 102227): its class flag is shared by Vendetta, so Vendetta healed for 10% more of
--    maximum health per kill. The talent names Unholy Presence (48265) alone now. File 301 holds the
--    talent's row. Live at the next start.
-- 5. Inner Demons (38792, helper 101443): it doubles the Demonic Embrace Mystic Enchant (1318699) too, not only the
--    talent. Live at the next start.
-- Improved Demon Skin, Incinerate, Fortified Frost Presence, Unholy Frenzy and Battle Charge: no change.
-- Safe to run again: 000-reset removes owned rows and empties wcme_spellaffect_dbc first and puts creature 855352 back;
-- this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 288913),
('spell_dbc', 288916),
('spell_dbc', 288918),
('spell_dbc', 288920),
('spell_dbc', 288922),
('spell_dbc', 288924),
('spell_dbc', 288926),
('spell_dbc', 1192580),
('spell_bonus_data', 2304612);

DELETE FROM `spell_dbc` WHERE `ID` IN (288913, 288916, 288918, 288920, 288922, 288924, 288926, 1192580);
INSERT INTO `spell_dbc` VALUES
(288913, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 29, 20, 20, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 26, 1, 1, 0.0, 0.0, 0.0, 118, -1, -1, 0, 0, 0, 22, 0, 0, 15, 0, 0, 13, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22288, 0, 6045, 0, 0, 'Reign of Dread', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288916, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 39, 30, 30, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 51, 1, 1, 0.0, 0.0, 0.0, 205, -1, -1, 0, 0, 0, 22, 0, 0, 15, 0, 0, 13, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22288, 0, 6045, 0, 0, 'Reign of Dread', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288918, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 49, 40, 40, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 76, 1, 1, 0.0, 0.0, 0.0, 337, -1, -1, 0, 0, 0, 22, 0, 0, 15, 0, 0, 13, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22288, 0, 6045, 0, 0, 'Reign of Dread', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288920, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 59, 50, 50, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 114, 1, 1, 0.0, 0.0, 0.0, 487, -1, -1, 0, 0, 0, 22, 0, 0, 15, 0, 0, 13, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22288, 0, 6045, 0, 0, 'Reign of Dread', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288922, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 69, 60, 60, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 151, 1, 1, 0.0, 0.0, 0.0, 662, -1, -1, 0, 0, 0, 22, 0, 0, 15, 0, 0, 13, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22288, 0, 6045, 0, 0, 'Reign of Dread', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288924, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 79, 70, 70, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 201, 1, 1, 0.0, 0.0, 0.0, 862, -1, -1, 0, 0, 0, 22, 0, 0, 15, 0, 0, 13, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22288, 0, 6045, 0, 0, 'Reign of Dread', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288926, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 80, 80, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 251, 1, 1, 0.0, 0.0, 0.0, 1099, -1, -1, 0, 0, 0, 22, 0, 0, 15, 0, 0, 13, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22288, 0, 6045, 0, 0, 'Reign of Dread', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1192580, 0, 0, 0, 400, 0, 0, 0, 0, 512, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 31, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 99, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 149, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1981, 0, 50, 'Unending Resolve', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (979280, 979281);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(979280, 102227, 48265),
(979281, 101443, 1318699);

DELETE FROM `spell_bonus_data` WHERE `entry` = 2304612;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(2304612, 0.36, 0, 0, 0, 'WCME: Warlock - Hand of Gul''dan (taught by the Mystic Enchant 1398206)');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 2304512 AND `spell_effect` = 1192580;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(2304512, 1192580, 2, 'WCME: Unending Resolve holds its immunity to casting pushback');

UPDATE `creature_template` SET `name` = 'Wild Imp', `unit_class` = 8, `family` = 23, `type` = 3, `HealthModifier` = 0.42
    WHERE `entry` = 855352;
UPDATE `creature_template_model` SET `CreatureDisplayID` = 4449 WHERE `CreatureID` = 855352 AND `Idx` = 0;

DELETE FROM `spell_script_names` WHERE `spell_id` = 2304512 AND `ScriptName` = 'spell_wcme_b109a_unending_resolve';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(2304512, 'spell_wcme_b109a_unending_resolve');

-- Part B
-- Ability review batch 109, group B (22 Dec 2026): General. Paraphrased; no tooltip text.
-- 1. Blood Arrow (36916, 276810 and ranks): each bleed tick took all of your spell power, because its spell (276818)
--    had no scaling row. It now takes 11% of spell power and 1.65% of ranged attack power a tick. Live at the next
--    start. With the next build its heal no longer counts percent damage bonuses twice.
-- 2. Blooming Shot (36919, 276884 and ranks): the hit had no scaling and the heal had the wrong one. The hit takes
--    9.42% of spell power and of ranged attack power, the heal 5% and 10.027%. Live at the next start. With the next
--    build ranks 2 to 11 also start Blooming and use Nature's Power, as rank 1 does, and scale in full at low levels.
-- 3. Dark Arrows (36915, 276808): each arrow gave 1% of maximum mana instead of 2%, and none in a form or stance with
--    another power (276844). Live at the next start.
-- 4. Compound Power (36782, 275317): the talent is right. Its Mystic Enchant (979740) did only the combo points.
--    Slice and Dice now also gives 30% ranged attack speed (1192610, linked). Live at the next start. The Steady Shot
--    bonus and the enchant's own Compound Shot in place of Aimed Shot come with the next build.
-- 5. Compound Shot (36784, 275320 and ranks; the enchant's 826679 and ranks): bindings for the follow-up Combo Shot.
--    They do nothing until the next build, which also stops the flat damage from being multiplied.
-- 6. Bulwark (36772, 275166): the pulse (275168) hit all round; it is in front of you now. Live at the next start.
-- 7. Cauterizing Fire (36459, 271205 and ranks): friends who are immune to damage were still healed at every rank.
--    The core bound its heal scripts to the damage spells of ranks 2 to 16, and their check never said yes. The heals
--    (271235 to 271263, odd ids) have the scripts now. The check itself is repaired with the next build (patch 55);
--    until then nothing changes.
-- Thunder Slam (36762, 275048 and ranks): build only. Pistol Shot and Thrust: no change.
-- Safe to run again: 000-reset removes owned spell_dbc, spell_bonus_data, aura_link and core_script rows and every
-- spell_wcme_ binding first; this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 275168),
('spell_dbc', 276844),
('spell_dbc', 1192610),
('spell_bonus_data', 276818),
('spell_bonus_data', 276884),
('spell_bonus_data', 276926),
('aura_link', 979740),
('core_script', 271235),
('core_script', 271237),
('core_script', 271239),
('core_script', 271241),
('core_script', 271243),
('core_script', 271245),
('core_script', 271247),
('core_script', 271249),
('core_script', 271251),
('core_script', 271253),
('core_script', 271255),
('core_script', 271257),
('core_script', 271259),
('core_script', 271261),
('core_script', 271263);

DELETE FROM `spell_dbc` WHERE `ID` IN (275168, 276844, 1192610);
INSERT INTO `spell_dbc` VALUES
(1192610, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 29, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 140, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 63806, 0, 0, 'Compound Power', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(276844, 0, 0, 0, 0, 0, 1073741824, 67109376, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 137, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2901, 18103, 0, 'Dark Arrows Mana Restore', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(275168, 1209, 0, 0, 65552, 134217728, 0, 65536, 128, 0, 8388864, 0, 131072, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 64, 0, 0, 2, 0, 1, 14, 1, 0.0, 4.0, 0.0, -1, 1, -1, 0, 0, 0, 0, 104, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 413, 0, 0, 'Bulwark', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 4, 0, 512, 0, 0, 2, 2, 0, 2.0, 2.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (276818, 276884, 276926);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(276818, 0, 0.11, 0, 0.0165, 'WCME: Blood Arrow bleed, each tick'),
(276884, 0.0942, 0, 0.0942, 0, 'WCME: Blooming Shot, all ranks'),
(276926, 0.05, 0, 0.10027, 0, 'WCME: Blooming Shot heal');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 979740;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(979740, '5171 6774', 1192610, 'WCME: Compound Power: ranged attack speed while Slice and Dice is up');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (271235, 271237, 271239, 271241, 271243, 271245, 271247, 271249, 271251, 271253, 271255, 271257, 271259, 271261, 271263)
    AND `ScriptName` IN ('spell_wildcard_cauterizing_heal', 'aura_wildcard_cauterizing_hot');
DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_wcme\_b109b\_%';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(271235, 'spell_wildcard_cauterizing_heal'),
(271235, 'aura_wildcard_cauterizing_hot'),
(271237, 'spell_wildcard_cauterizing_heal'),
(271237, 'aura_wildcard_cauterizing_hot'),
(271239, 'spell_wildcard_cauterizing_heal'),
(271239, 'aura_wildcard_cauterizing_hot'),
(271241, 'spell_wildcard_cauterizing_heal'),
(271241, 'aura_wildcard_cauterizing_hot'),
(271243, 'spell_wildcard_cauterizing_heal'),
(271243, 'aura_wildcard_cauterizing_hot'),
(271245, 'spell_wildcard_cauterizing_heal'),
(271245, 'aura_wildcard_cauterizing_hot'),
(271247, 'spell_wildcard_cauterizing_heal'),
(271247, 'aura_wildcard_cauterizing_hot'),
(271249, 'spell_wildcard_cauterizing_heal'),
(271249, 'aura_wildcard_cauterizing_hot'),
(271251, 'spell_wildcard_cauterizing_heal'),
(271251, 'aura_wildcard_cauterizing_hot'),
(271253, 'spell_wildcard_cauterizing_heal'),
(271253, 'aura_wildcard_cauterizing_hot'),
(271255, 'spell_wildcard_cauterizing_heal'),
(271255, 'aura_wildcard_cauterizing_hot'),
(271257, 'spell_wildcard_cauterizing_heal'),
(271257, 'aura_wildcard_cauterizing_hot'),
(271259, 'spell_wildcard_cauterizing_heal'),
(271259, 'aura_wildcard_cauterizing_hot'),
(271261, 'spell_wildcard_cauterizing_heal'),
(271261, 'aura_wildcard_cauterizing_hot'),
(271263, 'spell_wildcard_cauterizing_heal'),
(271263, 'aura_wildcard_cauterizing_hot'),
(275320, 'spell_wcme_b109b_compound_shot'),
(275330, 'spell_wcme_b109b_compound_shot'),
(275331, 'spell_wcme_b109b_compound_shot'),
(275332, 'spell_wcme_b109b_compound_shot'),
(275333, 'spell_wcme_b109b_compound_shot'),
(275334, 'spell_wcme_b109b_compound_shot'),
(275335, 'spell_wcme_b109b_compound_shot'),
(826679, 'spell_wcme_b109b_compound_shot'),
(826681, 'spell_wcme_b109b_compound_shot'),
(826682, 'spell_wcme_b109b_compound_shot'),
(826683, 'spell_wcme_b109b_compound_shot'),
(826684, 'spell_wcme_b109b_compound_shot'),
(826685, 'spell_wcme_b109b_compound_shot'),
(826686, 'spell_wcme_b109b_compound_shot'),
(275321, 'spell_wcme_b109b_combo_shot'),
(275321, 'spell_wcme_b109b_combo_shot_cone'),
(850517, 'spell_wcme_b109b_combo_shot_cone');
