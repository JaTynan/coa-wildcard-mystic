-- Ability review batch 103 (22 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 103 group A (22 Dec 2026), Mage (sql/enchants/422-review-batch103.sql). Paraphrased; no tooltip
-- text.
-- 1. Arcane Missiles (40164, 5143 to 42846): rank 2 (5146) fired faster and longer than its text and the ranks around
--    it; it now fires once a second for 3 sec. It also was the one rank that did not clear Arcane Blast's stacking
--    debuff at the end of the channel. Live at the next start.
-- 2. Conjure Mana Gem (40061; gems 5514, 5513, 8007, 8008): the first four gems had one charge, the text says three for
--    every rank. Live at the next start, for new gems. That gems also restore mana in Bear Form, Cat Form and the like
--    comes with the build (patch 55).
-- 3. Focus Magic (41007, 54646): only the target's damage crits gave the caster the bonus; critical heals do too now.
--    The Mystic Enchant (1398255) taught the hidden bonus itself (1154648, file 008); it now teaches its own Focus
--    Magic (1504646), which gets the script and the row it lacked. Live at the next start.
-- 4. Hot Streak (40860, 44445 to 44448): ranks 1 and 2 rolled their chance twice (once for every hit and once for the
--    reward), and only some Mage spells counted. Every direct Fire hit is seen now. Live at the next start; the script
--    half (patch 55) comes with the build. Until then a crit of Arctis does not count.
-- 5. Ignite (40321, 11119 to 12848): only Mage spells counted, and periodic crits too; now direct Fire crits of any
--    class. The Mystic Enchant (1312848) gets its row and script by name. Live at the next start; the enchant burns for
--    8% until the build and for its full 40% after it.
-- 6. Incanter's Absorption (40854, 44394 to 44396): Arcane Ward's script (spell_wcme_b103a_arcane_ward). It waits for
--    the build, like the rest of this fix.
-- Arcane Potency and the Glyph of Mirror Image are code only (patch 55). Fireball and Living Bomb: no change.
-- Safe to run again: 000-reset removes owned rows first and puts the core's rows back; this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 5146),
('spell_proc', 54646),
('spell_proc', 1504646),
('spell_proc', -44445),
('spell_proc', -11119),
('spell_proc', 1312848),
('core_script', 1504646),
('core_script', 1312848);

DELETE FROM `spell_dbc` WHERE `ID` = 5146;
INSERT INTO `spell_dbc` VALUES
(5146, 4505, 0, 0, 536936704, 335561860, 1073741824, 0, 134217728, 8192, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 15, 0, 31756, 0, 101, 0, 16, 8, 8, 27, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 1, 0, 0, 0, 0, 0, 0, 0, 4, 23, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7271, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 262, 0, 225, 0, 50, 'Arcane Missiles', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 31, 133, 1500, 0, 3, 2048, 0, 0, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = -5146 AND `spell_effect` = -36032;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(-5146, -36032, 0, 'WCME: Arcane Missiles (5146): the end of the channel clears Arcane Blast');

UPDATE `item_template` SET `spellcharges_2` = -3 WHERE `entry` IN (5513, 5514, 8007, 8008);

DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 1398255;

DELETE FROM `spell_proc` WHERE `SpellId` IN (54646, 1504646, -44445, -11119, 1312848);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(54646, 0, 0, 0, 0, 0, 0, 3, 2, 2, 0, 0, 0, 0, 0, 0),
(1504646, 0, 0, 0, 0, 0, 0, 3, 2, 2, 0, 0, 0, 0, 0, 0),
(-44445, 4, 0, 0, 0, 0, 69904, 1, 2, 0, 256, 0, 0, 100, 0, 0),
(-11119, 4, 0, 0, 0, 0, 69904, 1, 2, 2, 256, 0, 0, 100, 0, 0),
(1312848, 4, 0, 0, 0, 0, 69904, 1, 2, 2, 256, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE (`spell_id` = 1504646 AND `ScriptName` = 'spell_mage_focus_magic') OR
    (`spell_id` = 1312848 AND `ScriptName` = 'spell_mage_ignite') OR
    (`spell_id` = -92171 AND `ScriptName` = 'spell_wcme_b103a_arcane_ward');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1504646, 'spell_mage_focus_magic'),
(1312848, 'spell_mage_ignite'),
(-92171, 'spell_wcme_b103a_arcane_ward');

-- Part B
-- 1. Master of Elements (40692, 29074 to 29076): only Mage Fire and Frost criticals counted. Every class's offensive
--    spells count now, live at the next start. With the build (patch 55) a cast pays once however many targets it hits,
--    a free triggered cast pays nothing, and the mana arrives in Cat, Bear and the other forms.
--    The Mystic Enchant (1329076) had no script and did nothing; it now uses the talent's, live at the next start.
-- 2. Pyroblast (40316): the talent is right. The copy that the Mystic Enchant 1398236 teaches (1461366 and its ranks)
--    got no spell power on its damage over time; it now gets the talent's share. Live at the next start.
-- 3. Tame Dragonkin (41953, 91634): taming took all of your armor instead of a tenth. Live at the next start. The
--    second copy that the Mystic Enchant 1398163 teaches (1441634) did the same and skipped the level and exotic pet
--    checks; it has the same armor loss and script now. Live at the next start.
-- 4. Deep Freeze (40867, 44572): rank 1's damage to stun-immune monsters (71757) took ranks 2 to 5's spell power share,
--    not the smaller one plus attack power that its own text names. Ranks 2 to 5 (71790 to 71793) read rank 1's row, so
--    they get rows of their own with the values they had. Live at the next start.
-- 5. Ring of Frost (42020): the marker of the Mystic Enchant copy (2304856) could not sit next to another player's, so
--    two rings on one enemy froze it again and again. Same settings as the talent's marker (954856). Live at the next
--    start; the rest of the Ring of Frost fix is code (patch 55).
-- Cold Snap is code only (patch 55). Blizzard, Improved Blizzard, Summon Water Elemental and Ice Lance: no change.
-- Safe to run again: 000-reset removes owned rows first and puts the core's rows back; this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 91634),
('spell_dbc', 1441634),
('spell_dbc', 2304856),
('spell_proc', -29074),
('spell_proc', 1329076),
('spell_bonus_data', 1461366),
('spell_bonus_data', 71757),
('spell_bonus_data', 71790),
('spell_bonus_data', 71791),
('spell_bonus_data', 71792),
('spell_bonus_data', 71793),
('core_script', 1329076),
('core_script', 1441634);

DELETE FROM `spell_dbc` WHERE `ID` IN (91634, 1441634, 2304856);
INSERT INTO `spell_dbc` VALUES
(91634, 0, 0, 0, 65536, 147460, 67175424, 0, 0, 8192, 33554432, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 41, 0, 48140, 0, 101, 0, 0, 10, 1, 18, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 0, 1, 1, 0.0, 0.0, 0.0, 0, -1, -11, 0, 0, 0, 6, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 101, 0, 18000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 91632, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20301, 0, 5452, 0, 0, 'Tame Dragonkin', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 48, 133, 1500, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1441634, 0, 0, 0, 65536, 147460, 67175424, 0, 0, 8192, 33554432, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 41, 0, 48140, 0, 101, 0, 0, 10, 1, 18, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 0, 1, 1, 0.0, 0.0, 0.0, 0, -1, -11, 0, 0, 0, 6, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 101, 0, 18000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1441632, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20301, 0, 5452, 0, 0, 'Tame Dragonkin', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 48, 133, 1500, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(2304856, 0, 0, 0, 384, 1024, 4, 458880, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Ring of Frost marker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (-29074, 1329076);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-29074, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 8, 0),
(1329076, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 8, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (1461366, 71757, 71790, 71791, 71792, 71793);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1461366, 1.15, 0.05, 0, 0, 'WCME: Pyroblast (Mystic Enchant copy)'),
(71757, 1.0715, 0, 0.357, 0, 'WCME: Deep Freeze rank 1'),
(71790, 2.143, 0, 0, 0, 'WCME: Deep Freeze rank 2'),
(71791, 2.143, 0, 0, 0, 'WCME: Deep Freeze rank 3'),
(71792, 2.143, 0, 0, 0, 'WCME: Deep Freeze rank 4'),
(71793, 2.143, 0, 0, 0, 'WCME: Deep Freeze rank 5');

DELETE FROM `spell_script_names` WHERE (`spell_id` = 1329076 AND `ScriptName` = 'spell_mage_master_of_elements') OR
    (`spell_id` = 1441634 AND `ScriptName` = 'spell_hun_tame_beast');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1329076, 'spell_mage_master_of_elements'),
(1441634, 'spell_hun_tame_beast');
