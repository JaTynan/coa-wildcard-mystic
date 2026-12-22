-- Ability review batch 107 (22 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- 1. Ravager (11604; 293180, 293217 to 293220): the core's script knew rank 1 only, so ranks 2 to 5 showed no whirling
--    weapon. They get the same script here; it does nothing for them until the build (patch 55), which also makes the
--    main hand hit with every weapon set and the off hand hit as well when it holds a one-handed weapon.
-- 2. Thunderstruck (Mystic Enchant 979727): its Thunder Clap part was an empty placeholder. Each copy adds 5% of spell
--    power to Thunder Clap now, and to the elemental Smashes, whose texts say they use its modifiers. Live at the next
--    start. With the build (patch 55) it is 3% against players, and Storm Smash and Thunder Blast, which carry Thunder
--    Clap's class flag but not that text, no longer gain it.
-- Skull Banner (41946) is code only (patch 55). Anger Management, Death Wish, Improved Execute, Sharpened Edges,
-- Improved Disciplines, the Thunderstruck talent, Raze and Bind Elemental: no change.
-- Safe to run again: 000-reset removes owned rows first and puts the core's rows back; this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 979727),
('core_script', 293217),
('core_script', 293218),
('core_script', 293219),
('core_script', 293220);

DELETE FROM `spell_dbc` WHERE `ID` = 979727;
INSERT INTO `spell_dbc` VALUES
(979727, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 4, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 112, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 20041, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 128, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 25757, 0, 0, 'Thunderstruck', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (293217, 293218, 293219, 293220) AND
    `ScriptName` = 'spell_ascension_summoned_effect_summon';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(293217, 'spell_ascension_summoned_effect_summon'),
(293218, 'spell_ascension_summoned_effect_summon'),
(293219, 'spell_ascension_summoned_effect_summon'),
(293220, 'spell_ascension_summoned_effect_summon');

-- Part B
-- Ability review batch 107 group B (22 Dec 2026), Mage (Arcane), Shaman and Rogue. Paraphrased; no tooltip text.
-- 1. Power Surge (41118; 828574 to 828576, buff 828577): a form mark let it work only in Mana-forged Barrier, which the
--    text does not say; the mark is gone (client patch too: client-patch/racials.py). Only damage of the magic class
--    could grant a stack, and Physical damage of that class did too. Every direct hit of a magic school counts now,
--    also melee and ranged abilities; items do not. The chance per rank is unchanged. Live at the next start. With the
--    build (patch 55) a Mana Shield that is cast again while the old one is still up takes the stacks too.
-- 2. Spell Power (40851; 835581 to 835583, ranks 3 to 5): file 301 raised ranks 1 and 2 only. Ranks 3 and 4 gave less
--    critical damage than their text (180 and 190 percent for 190 and 195), and ranks 3 to 5 also raised Physical
--    criticals. They are 27, 30 and 33 on the 150 base now, magic schools only, as in the other talents of the no-stack
--    group 2106089. The capstone (835583) counts direct critical hits of a magic school of every damage class, not of
--    items. Live at the next start.
-- 3. Armory of the Archmage (38463; 101458): it doubled the talent's resistances but not those of the Magic Absorption
--    Mystic Enchant (1329444). Live at the next start.
-- 4. Cloudburst Totem (41283): the copy that the Mystic Enchant 1398170 teaches (2110009) could not be recalled: its
--    second cast (2110008) took off the other version's buff. Live at the next start. With the build (patch 55) direct
--    heals on other people are stored; until then only heals over time and heals on yourself are, as before.
-- 5. Crimson Tempest (42027; 954809 and ranks): the hit gained all of your spell power on top of the share in its combo
--    point formula (the same fault as Eviscerate, file 415). Live at the next start.
-- 6. Shuriken Toss (42028): the seven ranks are right. The copy that the Mystic Enchant 1398219 teaches (2304835) did a
--    flat 20 damage at every level; it gains the ranks' share of spell power and ranged attack power. Live at the next
--    start.
-- Arcane Flows, Arcane Ward, Mana-forged Barrier and Vigor: no change.
-- Safe to run again: 000-reset removes owned rows first and puts the core's rows back; this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 828574),
('spell_dbc', 828575),
('spell_dbc', 828576),
('spell_dbc', 828577),
('spell_dbc', 835581),
('spell_dbc', 835582),
('spell_dbc', 835583),
('spell_dbc', 2110008),
('spell_proc', 828574),
('spell_proc', 828575),
('spell_proc', 828576),
('spell_proc', 835583),
('spell_bonus_data', 954809),
('spell_bonus_data', 2304835);

DELETE FROM `spell_dbc` WHERE `ID` IN (828574, 828575, 828576, 828577, 835581, 835582, 835583, 2110008);
INSERT INTO `spell_dbc` VALUES
(828574, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 33, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 828577, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5356, 0, 0, 'Power Surge', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(828575, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 66, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 828577, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5356, 0, 0, 'Power Surge', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(828576, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 828577, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5356, 0, 0, 'Power Surge', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(828577, 0, 0, 0, 0, 0, 0, 0, 0, 512, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1048576, 100, 0, 0, 0, 0, 185, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -3, 19, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 87, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5356, 0, 0, 'Power Surge', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(835581, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 26, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 163, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 2, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2281, 0, 50, 'Spell Power', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(835582, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 29, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 163, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 2, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2281, 0, 50, 'Spell Power', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(835583, 0, 0, 0, 464, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 0, 0, 0.0, 0.0, 0.0, 32, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 163, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 2, 0, 0, 0, 835584, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2281, 0, 50, 'Spell Power', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(2110008, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 33554432, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2110010, 0, 0, 0, 1, 0, 500, 0, 0, 0, 0, 101, 0, 0, 26, 26, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 164, 3, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2110010, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 364, 0, 2011, 0, 0, 'Cloudburst Totem - Release', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 11, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 5, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (828574, 828575, 828576, 835583);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(828574, 126, 0, 0, 0, 0, 69904, 1, 2, 0, 256, 0, 0, 0, 0, 0),
(828575, 126, 0, 0, 0, 0, 69904, 1, 2, 0, 256, 0, 0, 0, 0, 0),
(828576, 126, 0, 0, 0, 0, 69904, 1, 2, 0, 256, 0, 0, 0, 0, 0),
(835583, 126, 0, 0, 0, 0, 69904, 1, 2, 2, 256, 0, 0, 0, 30000, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (954809, 2304835);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(954809, 0, 0, 0, 0, 'WCME: Rogue - Crimson Tempest (spell power is in the combo point formula)'),
(2304835, 0.375, 0, 0.4, 0, 'WCME: Rogue - Shuriken Toss (taught by the Mystic Enchant 1398219)');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` = 978680;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(978680, 101458, 1329444);
