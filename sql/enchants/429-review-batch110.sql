-- Ability review batch 110 (22 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 110 group A (22 Dec 2026), ten talents and abilities of the example builds. Paraphrased; no
-- tooltip text.
-- 1. Corrupted Bear Form (36472, 271403): its extra Shadow hit (271411) promises high threat, but had no threat row.
--    That hit now makes 40% more threat, the project's usual number for that promise. Live at the next start.
-- 2. Cryotherapist (36463, 271313): the lasting heal of its Deep Freeze part (271303) chose its own random allies. It
--    now goes to the most hurt ones, like the direct heal. Live at the next start. That Icy Penance and Deep Freeze
--    heal three and five allies comes with the build (patch 55).
-- 3. Harbinger of Plague (36876, 276427): the disease bonus (276432) raised direct damage of the diseases it names,
--    which are all damage over time. It now has the missing periodic part, and five more diseases are on its list.
--    Live at the next start.
-- 4. Heavyweight (36624, 273378): the talent works. The Legendary (977700) never made Heroic Strike and Cleave
--    cheaper: helper 1192640 does it. Live at the next start.
-- 5. Master of Shadows (36796, 275491): its Shadow critical strike part (275502) ended two seconds before the damage
--    part. Live at the next start. The Legendary (980046) gets bleed ticks, Nightfall and critical extra hits with
--    the build (patch 55); its proc row and coefficients are here already and change nothing before it.
-- 6. Sunfire (37416, 283815 to 283827; Epic 977831 teaches 977832 to 977846): the same enemies for hit and burn (the
--    talent's own Sunfire) comes with the build (patch 55). The enchant's version never gave its 5% more damage and
--    critical strikes against the burning target (977833), and that aura only counted Druid spells. Live at the next
--    start.
-- Eldritch Wrath, Grove Ranger's Agility and Growing Corruption work: no change. Natural Selection is code only
-- (patch 55).
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting. Not tested
-- in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_threat', 271411),
('core_script', 271303),
('spell_dbc', 276432),
('spell_dbc', 275502),
('spell_dbc', 977833),
('spell_dbc', 1192640),
('spell_proc', 980046),
('spell_bonus_data', 980050),
('spell_bonus_data', 990248);

DELETE FROM `spell_threat` WHERE `entry` = 271411;
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES
(271411, 0, 1.4, 0);

DELETE FROM `spell_dbc` WHERE `ID` IN (276432, 275502, 977833, 1192640);
INSERT INTO `spell_dbc` VALUES
(276432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 31, 0, 0, 0, 0, 0, 1, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 14, 14, 14, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 22, 0, 22, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9112, 0, 0, 'Harbinger of Plague', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 40, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(275502, 0, 0, 0, 2147484032, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 29, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 0, 1, 0.0, 0.0, 0.0, 9, 0, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 71, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 275504, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 26950, 0, 0, 'Master of Shadows', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(977833, 0, 0, 0, 384, 136, 4, 458880, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 6, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 4, 4, -1, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 271, 330, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 126, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18965, 0, 0, 'Sunfire damage', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1192640, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -51, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 4194368, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18965, 0, 0, 'Heavyweight Cost', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

-- Infected Blood (twice), Frost Fever (two copies) and Rotting: diseases that Harbinger of Plague's list left out.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 979680 AND 979684;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(979680, 276432, 270355),
(979681, 276432, 81400),
(979682, 276432, 118828),
(979683, 276432, 365397),
(979684, 276432, 1583108);

DELETE FROM `spell_linked_spell` WHERE (`spell_trigger` = 977700 AND `spell_effect` = 1192640 AND `type` = 2)
    OR (`spell_trigger` IN (977832, 977834, 977835, 977836, 977837, 977838, 977839, 977840,
    977841, 977842, 977843, 977844, 977845, 977846) AND `spell_effect` = 977833 AND `type` = 2);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(977700, 1192640, 2, 'WCME: Heavyweight makes Heroic Strike and Cleave cheaper'),
(977832, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977834, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977835, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977836, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977837, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977838, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977839, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977840, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977841, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977842, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977843, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977844, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977845, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target'),
(977846, 977833, 2, 'WCME: Sunfire: more damage and crit against the burning target');

-- Master of Shadows (Legendary): melee hits, the bleed ticks and Shadow Bolt. This row used to be in file 022.
DELETE FROM `spell_proc` WHERE `SpellId` = 980046;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(980046, 0, 0, 0, 0, 0, 327696, 0, 3, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (980050, 990248);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(980050, 0.115, 0, 0.115, 0, 'WCME: Master of Shadows critical extra hit'),
(990248, 0.115, 0, 0.115, 0, 'WCME: Master of Shadows extra hit');

DELETE FROM `spell_script_names` WHERE `spell_id` = 271303 AND `ScriptName` = 'spell_ascension_mystic_atonement_heal';
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b110a_sunfire';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(271303, 'spell_ascension_mystic_atonement_heal'),
(283815, 'spell_wcme_b110a_sunfire'),
(283816, 'spell_wcme_b110a_sunfire'),
(283817, 'spell_wcme_b110a_sunfire'),
(283818, 'spell_wcme_b110a_sunfire'),
(283819, 'spell_wcme_b110a_sunfire'),
(283820, 'spell_wcme_b110a_sunfire'),
(283821, 'spell_wcme_b110a_sunfire'),
(283822, 'spell_wcme_b110a_sunfire'),
(283823, 'spell_wcme_b110a_sunfire'),
(283824, 'spell_wcme_b110a_sunfire'),
(283825, 'spell_wcme_b110a_sunfire'),
(283826, 'spell_wcme_b110a_sunfire'),
(283827, 'spell_wcme_b110a_sunfire');

-- Part B
-- Ability review batch 110, group B (22 Dec 2026): the elemental Swipes, Voltaic Bite, Tree of Wrath. Paraphrased; no
-- tooltip text.
-- 1. Frost Swipe (Bear) (138051, 912001 to 912008) and Arcane Swipe (Bear) (138059, 912081 to 912088): each hit took
--    all of your spell power and none of your attack power. Now 0.08125 of attack power and no spell power, as the
--    text says and as the Fire, Storm, Shadow and Light ones already do (file 288). Live at the next start.
-- 2. All six elemental Swipes (Bear): the Powerful, Critical, Brutal, Accurate and Focused Swipe (Bear) enchants
--    (87927, 87932, 87939, 87940, 87947) name their targets one by one and left these copies out. Live at the next
--    start. Nightmare Mauling's heal (script of batch 49) is bound to them too; it works wherever batch 49's script
--    does.
-- 3. The six elemental Swipes (Cat) (138048, 138050, 138052, 138054, 138056, 138058) need no data. Saber Fangs, and
--    for the Bear ones Corrupted Bear Form and Carnage Incarnate, count them with the build (patch 55).
-- 4. Voltaic Bite (36936, hits 277107 and 277115 to 277121; the hits 92830 and 93696 to 93702 of the kit of Lei
--    Shen's Legacy): each bite also took all of your spell power; the text gives weapon damage only. Hasty and
--    Concentrated Stormstrike (94288, 94290) now reach both versions, as the text gives it Stormstrike's modifiers.
--    Live at the next start.
-- 5. Tree of Wrath (36454, helper 86436): the mana discount on Druid healing over time spells left out Efflorescence,
--    which Tree of Life includes. Live at the next start. Tranquility, Penance, Earth Shield and the other spells
--    that heal allies through a helper, a totem or a script can be cast in the form with the build (patch 55).
-- Safe to run again: 000-reset removes the owned rows, every spell_wcme_ binding and wcme_spellaffect_dbc first; this
-- file deletes its own rows before inserting. No core row is replaced. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 86436),
('spell_bonus_data', 912001),
('spell_bonus_data', 912002),
('spell_bonus_data', 912003),
('spell_bonus_data', 912004),
('spell_bonus_data', 912005),
('spell_bonus_data', 912006),
('spell_bonus_data', 912007),
('spell_bonus_data', 912008),
('spell_bonus_data', 912081),
('spell_bonus_data', 912082),
('spell_bonus_data', 912083),
('spell_bonus_data', 912084),
('spell_bonus_data', 912085),
('spell_bonus_data', 912086),
('spell_bonus_data', 912087),
('spell_bonus_data', 912088),
('spell_bonus_data', 277107),
('spell_bonus_data', 277115),
('spell_bonus_data', 277116),
('spell_bonus_data', 277117),
('spell_bonus_data', 277118),
('spell_bonus_data', 277119),
('spell_bonus_data', 277120),
('spell_bonus_data', 277121),
('spell_bonus_data', 92830),
('spell_bonus_data', 93696),
('spell_bonus_data', 93697),
('spell_bonus_data', 93698),
('spell_bonus_data', 93699),
('spell_bonus_data', 93700),
('spell_bonus_data', 93701),
('spell_bonus_data', 93702);

DELETE FROM `spell_dbc` WHERE `ID` = 86436;
INSERT INTO `spell_dbc` VALUES
(86436, 0, 0, 0, 2281701760, 1024, 268435456, 0, 1048576, 0, 67108864, 268435456, 2, 32768, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -21, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 108, 42, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 86439, 0.0, 0.0, 0.0, 0, 0, 0, 80, 67108880, 268435456, 0, 0, 0, 0, 0, 25798, 0, 0, 'Tree of Wrath', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (
    912001, 912002, 912003, 912004, 912005, 912006, 912007, 912008, 912081, 912082, 912083, 912084, 912085,
    912086, 912087, 912088, 277107, 277115, 277116, 277117, 277118, 277119, 277120, 277121, 92830, 93696, 93697,
    93698, 93699, 93700, 93701, 93702);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(912001, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912002, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912003, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912004, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912005, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912006, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912007, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912008, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912081, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912082, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912083, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912084, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912085, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912086, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912087, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(912088, 0, 0, 0.08125, 0, 'WCME: School Swipe (Bear) (tooltip: 0.08125 AP, no spell power)'),
(277107, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(277115, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(277116, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(277117, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(277118, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(277119, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(277120, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(277121, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(92830, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(93696, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(93697, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(93698, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(93699, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(93700, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(93701, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)'),
(93702, 0, 0, 0, 0, 'WCME: Voltaic Bite hit (tooltip: weapon damage only)');

-- The target is minus the first rank (every rank of that chain), written as an unsigned number.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 979880 AND 979913;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(979880, 87927, 4294055315),
(979881, 87927, 4294055295),
(979882, 87927, 4294055275),
(979883, 87927, 4294055255),
(979884, 87927, 4294055235),
(979885, 87927, 4294055215),
(979886, 87932, 4294055315),
(979887, 87932, 4294055295),
(979888, 87932, 4294055275),
(979889, 87932, 4294055255),
(979890, 87932, 4294055235),
(979891, 87932, 4294055215),
(979892, 87939, 4294055315),
(979893, 87939, 4294055295),
(979894, 87939, 4294055275),
(979895, 87939, 4294055255),
(979896, 87939, 4294055235),
(979897, 87939, 4294055215),
(979898, 87940, 4294055315),
(979899, 87940, 4294055295),
(979900, 87940, 4294055275),
(979901, 87940, 4294055255),
(979902, 87940, 4294055235),
(979903, 87940, 4294055215),
(979904, 87947, 4294055315),
(979905, 87947, 4294055295),
(979906, 87947, 4294055275),
(979907, 87947, 4294055255),
(979908, 87947, 4294055235),
(979909, 87947, 4294055215),
(979910, 94288, 4294690215),
(979911, 94288, 4294874470),
(979912, 94290, 4294690215),
(979913, 94290, 4294874470);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b49n_nightmare_swipe' AND `spell_id` IN (
    911981, 911982, 911983, 911984, 911985, 911986, 911987, 911988, 912001, 912002, 912003, 912004, 912005,
    912006, 912007, 912008, 912021, 912022, 912023, 912024, 912025, 912026, 912027, 912028, 912041, 912042,
    912043, 912044, 912045, 912046, 912047, 912048, 912061, 912062, 912063, 912064, 912065, 912066, 912067,
    912068, 912081, 912082, 912083, 912084, 912085, 912086, 912087, 912088);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(911981, 'spell_wcme_b49n_nightmare_swipe'),
(911982, 'spell_wcme_b49n_nightmare_swipe'),
(911983, 'spell_wcme_b49n_nightmare_swipe'),
(911984, 'spell_wcme_b49n_nightmare_swipe'),
(911985, 'spell_wcme_b49n_nightmare_swipe'),
(911986, 'spell_wcme_b49n_nightmare_swipe'),
(911987, 'spell_wcme_b49n_nightmare_swipe'),
(911988, 'spell_wcme_b49n_nightmare_swipe'),
(912001, 'spell_wcme_b49n_nightmare_swipe'),
(912002, 'spell_wcme_b49n_nightmare_swipe'),
(912003, 'spell_wcme_b49n_nightmare_swipe'),
(912004, 'spell_wcme_b49n_nightmare_swipe'),
(912005, 'spell_wcme_b49n_nightmare_swipe'),
(912006, 'spell_wcme_b49n_nightmare_swipe'),
(912007, 'spell_wcme_b49n_nightmare_swipe'),
(912008, 'spell_wcme_b49n_nightmare_swipe'),
(912021, 'spell_wcme_b49n_nightmare_swipe'),
(912022, 'spell_wcme_b49n_nightmare_swipe'),
(912023, 'spell_wcme_b49n_nightmare_swipe'),
(912024, 'spell_wcme_b49n_nightmare_swipe'),
(912025, 'spell_wcme_b49n_nightmare_swipe'),
(912026, 'spell_wcme_b49n_nightmare_swipe'),
(912027, 'spell_wcme_b49n_nightmare_swipe'),
(912028, 'spell_wcme_b49n_nightmare_swipe'),
(912041, 'spell_wcme_b49n_nightmare_swipe'),
(912042, 'spell_wcme_b49n_nightmare_swipe'),
(912043, 'spell_wcme_b49n_nightmare_swipe'),
(912044, 'spell_wcme_b49n_nightmare_swipe'),
(912045, 'spell_wcme_b49n_nightmare_swipe'),
(912046, 'spell_wcme_b49n_nightmare_swipe'),
(912047, 'spell_wcme_b49n_nightmare_swipe'),
(912048, 'spell_wcme_b49n_nightmare_swipe'),
(912061, 'spell_wcme_b49n_nightmare_swipe'),
(912062, 'spell_wcme_b49n_nightmare_swipe'),
(912063, 'spell_wcme_b49n_nightmare_swipe'),
(912064, 'spell_wcme_b49n_nightmare_swipe'),
(912065, 'spell_wcme_b49n_nightmare_swipe'),
(912066, 'spell_wcme_b49n_nightmare_swipe'),
(912067, 'spell_wcme_b49n_nightmare_swipe'),
(912068, 'spell_wcme_b49n_nightmare_swipe'),
(912081, 'spell_wcme_b49n_nightmare_swipe'),
(912082, 'spell_wcme_b49n_nightmare_swipe'),
(912083, 'spell_wcme_b49n_nightmare_swipe'),
(912084, 'spell_wcme_b49n_nightmare_swipe'),
(912085, 'spell_wcme_b49n_nightmare_swipe'),
(912086, 'spell_wcme_b49n_nightmare_swipe'),
(912087, 'spell_wcme_b49n_nightmare_swipe'),
(912088, 'spell_wcme_b49n_nightmare_swipe');
