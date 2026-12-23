-- Ability review batch 136 (25 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 136, group 136A (25 Dec 2026): Druid Restoration, Empowered Touch to Natural Shapeshifter.
-- Paraphrased; no tooltip text.
-- 1. Empowered Touch (40814; 33879, 33880): the Flourish part was a percentage of Flourish's own share of bonus healing,
--    and Flourish has no share, so it gave nothing. A third effect now gives Flourish 10% and 20% of your bonus healing
--    (flat). Healing Touch and Nourish are unchanged. The CoA talent (1133879, 1133880) names no Flourish.
-- 2. Natural Perfection (40816; 33881 to 33883, CoA 1133881 to 1133883): a critical strike from a triggered spell gave no
--    buff. Every critical strike against you counts now. 000-reset puts the core's two rows back.
-- 3. Natural Shapeshifter (40538), Mystic Enchant 1316835: its aura ran out after 6 seconds and left Aquatic Form out. It
--    lasts while the enchant is worn and covers every druid form, as the talent does.
-- 4. Healing Touch (40166): the CoA ranks' tooltips get the server's share of bonus healing (client patch, texts only).
-- Already right, nothing here: Furor, Gift of the Earthmother, Improved Mark of the Wild, Improved Rejuvenation, Improved
-- Tranquility, Mark of the Wild.
-- Live at the next server start: 1, 2 and 3. Nothing needs the build; 4 needs the client patch.
-- Safe to run again: 000-reset removes the owned rows, and each insert deletes its own rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 33879),
('spell_dbc', 33880),
('spell_dbc', 1316835),
('spell_proc', -33881),
('spell_proc', -1133881);

-- 1 and 3: whole client rows with only the named change.
DELETE FROM `spell_dbc` WHERE `ID` IN (33879, 33880, 1316835);
INSERT INTO `spell_dbc` VALUES
(33879, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 9, 19, 9, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 24, 24, 24, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 33554432, 0, 32, 0, 0, 0, 0, 131072, 0, 0, 2251, 0, 0, 'Empowered Touch', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(33880, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 19, 39, 19, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 24, 24, 24, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 33554432, 0, 32, 0, 0, 0, 0, 131072, 0, 0, 2251, 0, 0, 'Empowered Touch', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(1316835, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 45, 45, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -31, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 3758096384, 122880, 0, 0, 0, 0, 0, 0, 0, 0, 0, 122, 0, 0, 'Natural Shapeshifter', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0);

-- 2: the core's rows (critical hits taken, damage only) with triggered spells let through (AttributesMask 2).
DELETE FROM `spell_proc` WHERE `SpellId` IN (-33881, -1133881);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-33881, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x2, 0x2, 0, 0, 0, 0, 0),
(-1133881, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x2, 0x2, 0, 0, 0, 0, 0);

-- Part B
-- Ability review batch 136, group 136B (25 Dec 2026): Naturalist, Nature's Focus, Nature's Rejuvenation, Rebirth, Regrowth,
-- Rejuvenation, Remove Curse, Revive, Swiftmend and Tranquil Spirit.
-- Live at the next server start (this file, plus file 003 and 000-reset):
-- 1. Regrowth: the direct heal of the CoA copies takes 32% of bonus healing, as their text says (30% before). The stock text
--    names no share and keeps 30%.
-- 2. Remove Curse: the stock druid spell also gave 4 seconds of curse immunity, which is what its glyph sells. The immunity now
--    comes from Glyph of Remove Curse only, and both glyphs answer every druid and mage Remove Curse (one never did, the other
--    only the mage spell).
-- 3. Swiftmend: Blooming Power and Rejuvenating Swiftness answer both copies. Everliving did nothing and now stacks on Nature
--    heals; Everliving of the CoA Swiftmend counts any heal, not a list of druid spells.
-- 4. Enchants that did nothing: Healing Garden (81403) adds 1 second to your Lifebloom, Rejuvenation and Regrowth, any rank and
--    copy (986195 as file 276 did for 281922); Natural Synergy (954038) stacks from shaman heals like 283325; Symbiotic Nature
--    (1180790) raises Regrowth beside your Rejuvenation and the other way round. Concentrated Remove Curse (90202) had its class
--    mask in the wrong column and names the four Remove Curse spells now.
-- 5. Blooming Power (272216, 1570130) gives Nature's Grace only if you know it, as both texts say.
-- 6. Druid tier 8 four-piece: its heal (64801) takes 22.5% of spell power and 4.5% of attack power, as its text says.
-- Needs the build: Flourishing Nature (1180150), the critical ticks of Natural Synergy, the right target for Symbiotic Nature's
-- direct heal, the end of the double bonus of the tier 8 heal, Nature's Rejuvenation (other classes' heals over time), the CoA Swiftmend that uses your own effect and keeps
-- it, Glyph of Swiftmend (both), what Everliving does to Swiftmend, and Glyph of Regrowth counting only your own Regrowth.
-- Until then a player with the second Glyph of Swiftmend (118033) gets nothing from it: file 003 no longer links it to 54824.
-- Naturalist, Nature's Focus, Rebirth, Rejuvenation, Revive and Tranquil Spirit were right.
-- Not tested in game: unverified.
-- Safe to run again: 000-reset removes every owned row first, and each insert deletes its own row.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 2782), ('spell_bonus_data', 1108936), ('spell_bonus_data', 1108938), ('spell_bonus_data', 1108939),
('spell_bonus_data', 1108940), ('spell_bonus_data', 1108941), ('spell_bonus_data', 1109750), ('spell_bonus_data', 1109856),
('spell_bonus_data', 1109857), ('spell_bonus_data', 1109858), ('spell_bonus_data', 1126980), ('spell_bonus_data', 1148442),
('spell_bonus_data', 1148443), ('spell_proc', 54824), ('spell_proc', 56364), ('spell_proc', 118306),
('spell_proc', 415012), ('core_script', 56364), ('core_script', 118306), ('core_script', 415012),
('spell_dbc', 986195), ('spell_proc', 81403), ('spell_proc', 954038), ('spell_proc', 1180150), ('spell_bonus_data', 64801),
('core_script', 81403), ('core_script', 954038);

DELETE FROM `spell_dbc` WHERE `ID` = 2782;
INSERT INTO `spell_dbc` VALUES
(2782, 0, 1, 0, 65536, 0, 1073741824, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 20, 20, 105, 0, 0, 0, 0, 0, 5, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 38, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 21, 21, 21, 0, 0, 0, 0, 0, 0, 0, 0, 23, 0, 0, 3000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 3138, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 186, 0, 236, 0, 0, 'Remove Curse', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 8, 133, 1500, 0, 7, 0, 4194304, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (1108936, 1108938, 1108939, 1108940, 1108941, 1109750,
    1109856, 1109857, 1109858, 1126980, 1148442, 1148443);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1108936, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1108938, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1108939, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1108940, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1108941, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1109750, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1109856, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1109857, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1109858, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1126980, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1148442, 0.32, 0.1878, 0, 0, 'Druid - Regrowth'),
(1148443, 0.32, 0.1878, 0, 0, 'Druid - Regrowth');

-- 54824: Swiftmend's class flag. The other three are filtered by their rules below.
DELETE FROM `spell_proc` WHERE `SpellId` IN (54824, 56364, 118306, 415012);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(54824, 0, 7, 0, 2, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0),
(56364, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(118306, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(415012, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (56364, 118306, 415012) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b136b_swiftmend', 'spell_wcme_b136b_glyph_of_swiftmend',
    'spell_wcme_b136b_everliving_window');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(56364, 'spell_ascension_mystic_enchant_proc'),
(118306, 'spell_ascension_mystic_enchant_proc'),
(415012, 'spell_ascension_mystic_enchant_proc'),
(18562, 'spell_wcme_b136b_swiftmend'),
(1118562, 'spell_wcme_b136b_swiftmend'),
(54824, 'spell_wcme_b136b_glyph_of_swiftmend'),
(1583698, 'spell_wcme_b136b_everliving_window');

DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 200 AND `effect` IN (0, 1) AND
    `enchant_spell` IN (56364, 118306, 272216, 277620, 415012, 1570130, 1583698);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(56364, 0, 200, 'cast', 0, '475 1100475 2782 1102782', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Glyph of Remove Curse'),
(118306, 0, 200, 'cast', 0, '475 1100475 2782 1102782', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Glyph of Remove Curse'),
(272216, 0, 200, 'cast', 0, '1118562', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Blooming Power: CoA Swiftmend'),
(272216, 1, 200, 'cast', 0, '1118562', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Blooming Power: CoA Swiftmend'),
(277620, 0, 200, 'cast', 0, '1118562', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Rejuvenating Swiftness: CoA Swiftmend'),
(1570130, 0, 200, 'cast', 0, '18562', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Blooming Power: stock Swiftmend'),
(1570130, 1, 200, 'cast', 0, '18562', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Blooming Power: stock Swiftmend'),
(415012, 0, 200, 'heal', 8, '', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Everliving: any Nature heal'),
(1583698, 0, 200, 'heal', 0, '', 100, 1000, '', '', '', '', '', 0, 0, 'WCME: Everliving: any heal');

-- Healing Garden's helper: add to the duration, all three aimed at the healed ally.
DELETE FROM `spell_dbc` WHERE `ID` = 986195;
INSERT INTO `spell_dbc` VALUES
(986195, 0, 0, 0, 384, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 177, 177, 177, 1, 1, 1, 0.0, 0.0, 0.0, 999, 999, 999, 0, 0, 0, 21, 21, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 33763, 774, 8936, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18965, 0, 0, 'Healing Garden Refresh', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 64801;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(64801, 0.225, 0, 0.045, 0, 'WCME: druid tier 8 four-piece heal (text: 22.5% SP, 4.5% AP)');

-- 1180150: Regrowth landing, its script checks the target. The other two are filtered by their rules.
DELETE FROM `spell_proc` WHERE `SpellId` IN (81403, 954038, 1180150);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(81403, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(954038, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(1180150, 0, 7, 64, 0, 0, 17408, 2, 2, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (81403, 954038) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b136b_flourishing_nature';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81403, 'spell_ascension_mystic_enchant_proc'),
(954038, 'spell_ascension_mystic_enchant_proc'),
(1180150, 'spell_wcme_b136b_flourishing_nature');

DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 200 AND `effect` = 0 AND `enchant_spell` IN (81403, 954038);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(81403, 0, 200, 'direct_heal', 0, CONCAT('1064 10622 10623 25422 25423 55458 55459 1101064 1110622 1110623 1125422 1125423 1155458 1155459 ',
    '8004 8008 8010 10466 10467 10468 25420 49275 49276 1108004 1108008 1108010 1110466 1110467 1110468 ',
    '1125420 1149275 1149276'), 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Healing Garden: Chain Heal and Lesser Healing Wave');
-- Natural Synergy: the shaman heals and the once per cast limit of its sibling 283325.
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`)
SELECT 954038, 0, 200, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`, '', '', '', '', '', 0, 0,
    'WCME: Natural Synergy: direct shaman heals' FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 283325 AND
    `effect` = 0 AND `rule` = 0;

-- Blooming Power: Nature's Grace only for those who know it (talent or enchant; 272216 also in Random mode). 000-reset puts the
-- core rows back.
UPDATE `coa_mystic_enchant_proc` SET `requires_aura` = '16880 61345 61346 1116880 1161345 1161346 916880 1361346'
    WHERE `enchant_spell` = 1570130 AND `effect` = 1 AND `rule` IN (0, 200);
UPDATE `coa_mystic_enchant_proc` SET `requires_aura` = '16880 61345 61346 1116880 1161345 1161346 916880 1361346 973827'
    WHERE `enchant_spell` = 272216 AND `effect` = 1 AND `rule` IN (0, 200);

-- Symbiotic Nature, 20% each way.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 1180790 AND `effect` = 0 AND `rule` IN (200, 201);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(1180790, 0, 200, 'healing', CONCAT('8936 8938 8939 8940 8941 9750 9856 9857 9858 26980 48442 48443 1108936 1108938 1108939 1108940 ',
    '1108941 1109750 1109856 1109857 1109858 1126980 1148442 1148443'), 0, 0, '', CONCAT('774 1058 1430 2090 2091 3627 8910 9839 9840 9841 25299 26981 26982 48440 48441 1100774 1101058 ',
    '1101430 1102090 1102091 1103627 1108910 1109839 1109840 1109841 1125299 1126981 1126982 1148440 ',
    '1148441'), '', 0, '', 0, 1,
    'WCME: Symbiotic Nature: Regrowth beside Rejuvenation'),
(1180790, 0, 201, 'healing', CONCAT('774 1058 1430 2090 2091 3627 8910 9839 9840 9841 25299 26981 26982 48440 48441 1100774 1101058 ',
    '1101430 1102090 1102091 1103627 1108910 1109839 1109840 1109841 1125299 1126981 1126982 1148440 ',
    '1148441'), 0, 0, '', CONCAT('8936 8938 8939 8940 8941 9750 9856 9857 9858 26980 48442 48443 1108936 1108938 1108939 1108940 ',
    '1108941 1109750 1109856 1109857 1109858 1126980 1148442 1148443'), '', 0, '', 0, 1,
    'WCME: Symbiotic Nature: Rejuvenation beside Regrowth');

-- Concentrated Remove Curse: the spells it names, druid and mage, both copies.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 994980 AND 994983;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(994980, 90202, 475), (994981, 90202, 1100475), (994982, 90202, 2782), (994983, 90202, 1102782);
