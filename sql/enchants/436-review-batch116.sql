-- Ability review batch 116 (23 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 116, group A (23 Dec 2026): ten General abilities and talents. Paraphrased; no tooltip text.
-- 1. Bomb Toss (138292, enchant 850179; 281270 to 281277): the bombs ignored your power. Each rank now adds 50% of spell
--    power and 30% of ranged attack power. Live at the next start with melee attack power; the switch to ranged attack
--    power and the full share for the low ranks need the build (patch 55).
-- 2. Bone Spear (37548, enchant 852393; 284890, 286428 to 286433): the hit took all of your spell power and no attack
--    power, the damage over time took none. Rank 1 now adds 7.5% of each to the hit and to every tick; ranks 2 to 7 add
--    15% to the hit and 6% to every tick. Live at the next start. Ignoring resistances needs the build.
-- 3. Bone Toss (37551, enchant 852395; 284920, 286422 to 286427): took all of your spell power and no attack power. Rank
--    1 now adds 20% of each, ranks 2 to 7 14% of each. Live at the next start. The core's threat row stays.
-- 4. Bright Lights (37438, 283993; Epic enchant 978708): the Epic enchant had no trigger at all, and Holy Fire's second
--    version (1114914 to 1148136) triggered neither copy. Both work now. The second version of Light's Grace (1131834)
--    carries the haste and Holy damage too, and one Holy Light uses it up as with 31834. Live at the next start.
-- 5. Buy Time (138250, enchant 850148; 280840): the stasis only stopped damage, and healing only from the caster. It now
--    stops everything, as Banish does. The 20% extra damage taken that the text never names is gone, and so is the limit
--    of 5 allies. Live at the next start. Allies in your raid outside your own party need the build.
-- With the build only (patch 55, no rows here): Bloody Business (36943) counts the elemental Mangles; Build: Oil-Spill
--    Pylon (138298) keeps its pylon standing and its Fire bonus counts for Fire auto attacks; Burning Desire (42136) no
--    longer raises Boomer's explosion; Calculated Ambush (42405) raises Syndicate Sniper Shot.
-- Breath of Neltharion (138202) already works.
-- Safe to run again: 000-reset removes owned rows, WCME: rules, wcme_spellaffect_dbc and the spell_wcme_ bindings first;
-- this file deletes its own rows before inserting. The core has no row under any of these keys. Not tested in game:
-- unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 281270),
('spell_bonus_data', 281271),
('spell_bonus_data', 281272),
('spell_bonus_data', 281273),
('spell_bonus_data', 281274),
('spell_bonus_data', 281275),
('spell_bonus_data', 281276),
('spell_bonus_data', 281277),
('spell_bonus_data', 284890),
('spell_bonus_data', 286428),
('spell_bonus_data', 286429),
('spell_bonus_data', 286430),
('spell_bonus_data', 286431),
('spell_bonus_data', 286432),
('spell_bonus_data', 286433),
('spell_bonus_data', 284920),
('spell_bonus_data', 286422),
('spell_bonus_data', 286423),
('spell_bonus_data', 286424),
('spell_bonus_data', 286425),
('spell_bonus_data', 286426),
('spell_bonus_data', 286427),
('spell_dbc', 280840),
('spell_dbc', 280841),
('spell_dbc', 280842),
('spell_dbc', 1131834),
('spell_proc', 978708),
('core_script', 978708);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (281270, 281271, 281272, 281273, 281274, 281275, 281276, 281277,
    284890, 286428, 286429, 286430, 286431, 286432, 286433,
    284920, 286422, 286423, 286424, 286425, 286426, 286427);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(281270, 0.5, 0, 0.3, 0, 'WCME: Bomb Toss rank 1'),
(281271, 0.5, 0, 0.3, 0, 'WCME: Bomb Toss rank 2'),
(281272, 0.5, 0, 0.3, 0, 'WCME: Bomb Toss rank 3'),
(281273, 0.5, 0, 0.3, 0, 'WCME: Bomb Toss rank 4'),
(281274, 0.5, 0, 0.3, 0, 'WCME: Bomb Toss rank 5'),
(281275, 0.5, 0, 0.3, 0, 'WCME: Bomb Toss rank 6'),
(281276, 0.5, 0, 0.3, 0, 'WCME: Bomb Toss rank 7'),
(281277, 0.5, 0, 0.3, 0, 'WCME: Bomb Toss rank 8'),
(284890, 0.075, 0.075, 0.075, 0.075, 'WCME: Bone Spear rank 1'),
(286428, 0.15, 0.06, 0.15, 0.06, 'WCME: Bone Spear rank 2'),
(286429, 0.15, 0.06, 0.15, 0.06, 'WCME: Bone Spear rank 3'),
(286430, 0.15, 0.06, 0.15, 0.06, 'WCME: Bone Spear rank 4'),
(286431, 0.15, 0.06, 0.15, 0.06, 'WCME: Bone Spear rank 5'),
(286432, 0.15, 0.06, 0.15, 0.06, 'WCME: Bone Spear rank 6'),
(286433, 0.15, 0.06, 0.15, 0.06, 'WCME: Bone Spear rank 7'),
(284920, 0.2, 0, 0.2, 0, 'WCME: Bone Toss rank 1'),
(286422, 0.14, 0, 0.14, 0, 'WCME: Bone Toss rank 2'),
(286423, 0.14, 0, 0.14, 0, 'WCME: Bone Toss rank 3'),
(286424, 0.14, 0, 0.14, 0, 'WCME: Bone Toss rank 4'),
(286425, 0.14, 0, 0.14, 0, 'WCME: Bone Toss rank 5'),
(286426, 0.14, 0, 0.14, 0, 'WCME: Bone Toss rank 6'),
(286427, 0.14, 0, 0.14, 0, 'WCME: Bone Toss rank 7');

-- Bright Lights
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (283993, 978708) AND `rule` = 230;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(283993, 1, 230, 'cast', 0,
    '1114914 1115261 1115262 1115263 1115264 1115265 1115266 1115267 1125384 1148134 1148135 1148136',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Bright Lights: the second version of Holy Fire'),
(978708, 1, 230, 'cast', 0,
    '14914 15261 15262 15263 15264 15265 15266 15267 25384 48134 48135 '
    '1114914 1115261 1115262 1115263 1115264 1115265 1115266 1115267 1125384 1148134 1148135 1148136',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Bright Lights (Epic): every Holy Fire');

DELETE FROM `spell_proc` WHERE `SpellId` = 978708;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(978708, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 978708 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b116a_buy_time_allies';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(978708, 'spell_ascension_mystic_enchant_proc'),
(280841, 'spell_wcme_b116a_buy_time_allies');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 982680 AND 982681;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(982680, 283993, 1131834),
(982681, 978708, 1131834);

-- Buy Time (the cast, the allies, the enemies) and the second version of Light's Grace
DELETE FROM `spell_dbc` WHERE `ID` IN (280840, 280841, 280842, 1131834);
INSERT INTO `spell_dbc` VALUES
(280840, 5133, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 180000, 180000, 0, 0, 0, 0, 0, 0, 0, 30, 30, 0, 0, 50, 0, 0, 0, 3, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 64, 64, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 87, 87, 0, 0, 0, 0, 14, 14, 0, 40, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 280841, 280842, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 802186, 0, 5771, 0, 0, 'Buy Time', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 30, 133, 1500, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(280841, 0, 0, 12, 2147483648, 4259840, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 5, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -101, -1, 0, 0, 12, 87, 87, 87, 34, 34, 34, 14, 14, 14, 39, 118, 12, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 805210, 0, 5771, 0, 0, 'Buy Time', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(280842, 0, 0, 18, 0, 4259840, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 5, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -101, -1, 0, 18, 18, 87, 87, 87, 16, 16, 16, 14, 14, 14, 39, 118, 12, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 805209, 0, 5771, 0, 0, 'Buy Time', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1131834, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 1, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -501, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 79, 65, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 10, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2141, 0, 0, 'Light''s Grace', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0);

-- Part B
-- Ability review batch 116, group B (23 Dec 2026): Carrion Swarm, Cataclysmic Sundering, Celestial Fury, Champion of the
-- Sun, Champion's Spear (checked, no change), Chaos Rush, Charged Tides, Chasing the Flames, Chosen of Elune, Circle of Fire.
-- Paraphrased; no tooltip text.
-- 1. Carrion Swarm (282993, 92575, 1583273 and their ranks): 12.9% of spell power and of attack power, as the text says; it
--    had none. Live at the next start. The low ranks keep their full share with the build (patch 55).
-- 2. Cataclysmic Sundering (277180): Burning Ground (277181) takes its share of spell and attack power each tick and its
--    base grows by 2.5 per level from level 0 (265 at level 60, was 193). Ground Slam leaves the patches too: its text
--    says it uses Sundering's modifiers. Live at the next start. Reborn copy (1578857): spell power for its patch (1578858)
--    now; with the build the cooldown cut, the instant Lava Burst and no stun on creatures. The buff (1578867) is now
--    used up by one Lava Burst.
-- 3. Celestial Fury (285537): its burst (285541) counted the 20% per stack twice, by the class modifier and by a script. The
--    script binding is taken off, 000-reset puts it back. 3 times the base at 10 stacks, was 9 times. Live at the next start.
-- 4. Champion of the Sun (280375): the extra Holy damage (280376) can no longer miss, be avoided or crit by itself, so it is
--    always 50% of the swing. Live at the next start.
-- 5. Chaos Rush (280350 to 280352): the longer range it gives counts for its own dash (280353) only. For half a second it
--    gave every spell 15 yards more radius. Live at the next start. The dash follows the way you run with the build.
-- 6. Charged Tides: 285240 works with Lightning Rod with the build. Epic 983500 had no trigger at all: rules, proc row and
--    binding added. The buffs of 983500 and 1589331 (983501, 1589333) are used up by the next heal, as 285242's is. 1589331 asks
--    for a monster as target and also counts the original Lightning Bolt and Chain Lightning. The spells that take the
--    place of Lightning Bolt and Chain Lightning count. The Spirit requirement of 983500 needs the build.
-- 7. Chasing the Flames (274465): every ability that uses Lava Lash's modifiers counts. Live at the next start. With the
--    build it cuts Immolation Trap and Explosive Trap only, all copies.
-- 8. Chosen of Elune: 278075 is right as it is. The Legendary (1398174) now does its own effect: Spirit becomes critical
--    strike rating in Solar and haste rating in Lunar Eclipse (2110048, 2110049), and its own spell (2110051) starts both
--    Eclipses and resets every Starsurge copy (helper 1193030). It no longer teaches its twin's spell (file 006).
-- 9. Circle of Fire (280390): the hit (280391) gets 31% of spell power and 15% of attack power, and an enemy that was hit is
--    left alone for 10 sec (280392) instead of being hit again every half second. Live at the next start.
-- Safe to run again: 000-reset removes the owned rows, WCME: rules, wcme_enchant_action, wcme_spellaffect_dbc and spell_wcme_
-- bindings first; this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('aura_link', 1398174),
('core_script', 983500),
('spell_bonus_data', 92575),
('spell_bonus_data', 93938),
('spell_bonus_data', 93939),
('spell_bonus_data', 93940),
('spell_bonus_data', 93941),
('spell_bonus_data', 93942),
('spell_bonus_data', 93943),
('spell_bonus_data', 93944),
('spell_bonus_data', 277181),
('spell_bonus_data', 280391),
('spell_bonus_data', 282993),
('spell_bonus_data', 286086),
('spell_bonus_data', 286087),
('spell_bonus_data', 286088),
('spell_bonus_data', 286089),
('spell_bonus_data', 286090),
('spell_bonus_data', 286091),
('spell_bonus_data', 286092),
('spell_bonus_data', 1578858),
('spell_bonus_data', 1583273),
('spell_dbc', 277181),
('spell_dbc', 280376),
('spell_dbc', 280391),
('spell_dbc', 1193030),
('spell_dbc', 2110051),
('spell_proc', 983500),
('spell_proc', 983501),
('spell_proc', 1578867),
('spell_proc', 1589333);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (282993, 286086, 286087, 286088, 286089, 286090, 286091, 286092, 92575, 93938, 93939, 93940, 93941, 93942,
    93943, 93944, 1583273, 277181, 1578858, 280391);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(282993, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(286086, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(286087, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(286088, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(286089, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(286090, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(286091, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(286092, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(92575, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(93938, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(93939, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(93940, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(93941, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(93942, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(93943, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(93944, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(1583273, 0.129, 0, 0.129, 0, 'WCME: Carrion Swarm'),
(277181, 0, 0.035, 0, 0.02275, 'WCME: Cataclysmic Sundering: Burning Ground'),
(1578858, 0, 0.0675, 0, 0, 'WCME: Cataclysmic Sundering (Reborn): Burning Ground'),
(280391, 0.31, 0, 0.15, 0, 'WCME: Circle of Fire');

DELETE FROM `spell_dbc` WHERE `ID` IN (277181, 280376, 280391, 1193030, 2110051);
INSERT INTO `spell_dbc` VALUES
(280376, 0, 1, 0, 2097152, 0, 536870912, 537133056, 256, 0, 536870912, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 69407, 0, 0, 'Champion of the Sun', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(277181, 0, 0, 0, 0, 136, 0, 1074266112, 0, 512, 0, 33554432, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 31, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 27, 27, 0, 1, 1, 1, 2.5, 0.0, 0.0, 114, 49, -1, 0, 0, 0, 28, 28, 0, 0, 0, 0, 7, 7, 0, 3, 271, 0, 1000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 268435456, 0, 0, 0, 0, 0, 22247, 0, 2129, 0, 50, 'Burning Ground', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 1073741824, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(280391, 0, 1, 0, 0, 136, 0, 0, 0, 0, 0, 58720256, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 280392, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 10, 10, 32, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 6, 183, 1, 1, 1, 2.5, 0.0, 0.0, 17, -1, 49, 0, 14, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 280392, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2020, 0, 63885, 0, 50, 'Circle of Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 10, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(2110051, 0, 0, 0, 327680, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 90000, 0, 0, 0, 0, 0, 101, 0, 0, 0, 40, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 64, 6, 165, 1, 1, 1, 0.0, 0.0, 0.0, -1, -51, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 11, 2304800, 0, 0, 1, 1193030, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 524288, 0, 0, 0, 22081, 0, 24660, 0, 50, 'Chosen of Elune', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1193030, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 64, 64, 197, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 48517, 48518, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 524288, 0, 0, 24660, 0, 50, 'Chosen of Elune Eclipses', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (983500, 983501, 1578867, 1589333);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(983500, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 100, 0, 0),
(983501, 0, 0, 0, 0, 0, 87312, 7, 4, 0, 8, 0, 0, 100, 0, 1),
(1578867, 0, 0, 0, 0, 0, 87312, 7, 4, 0, 8, 0, 0, 100, 0, 1),
(1589333, 0, 0, 0, 0, 0, 87312, 7, 4, 0, 8, 0, 0, 100, 0, 1);

-- 285541: the doubled bonus; 000-reset puts the core's binding back.
DELETE FROM `spell_script_names` WHERE `spell_id` = 285541 AND `ScriptName` = 'spell_wildcard_skillcard_damage';
DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_wcme\_b116b\_%'
    OR (`spell_id` = 983500 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280353, 'spell_wcme_b116b_chaos_rush'),
(274472, 'spell_wcme_b116b_fire_traps'),
(983500, 'spell_ascension_mystic_enchant_proc'),
(983500, 'spell_wcme_b116b_charged_tides'),
(271588, 'spell_wcme_b116b_sundering'),
(760121, 'spell_wcme_b116b_sundering'),
(760396, 'spell_wcme_b116b_sundering'),
(760397, 'spell_wcme_b116b_sundering'),
(760398, 'spell_wcme_b116b_sundering'),
(760399, 'spell_wcme_b116b_sundering'),
(992739, 'spell_wcme_b116b_sundering'),
(2110121, 'spell_wcme_b116b_sundering'),
(2760121, 'spell_wcme_b116b_sundering'),
(276115, 'spell_wcme_b116b_sundering'),
(276143, 'spell_wcme_b116b_sundering'),
(276144, 'spell_wcme_b116b_sundering'),
(276145, 'spell_wcme_b116b_sundering'),
(276146, 'spell_wcme_b116b_sundering'),
(984201, 'spell_wcme_b116b_sundering'),
(984456, 'spell_wcme_b116b_sundering'),
(984457, 'spell_wcme_b116b_sundering'),
(984458, 'spell_wcme_b116b_sundering'),
(984459, 'spell_wcme_b116b_sundering'),
(984982, 'spell_wcme_b116b_sundering'),
(1576475, 'spell_wcme_b116b_sundering');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 982980 AND 982982;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(982980, 280350, 280353),
(982981, 280351, 280353),
(982982, 280352, 280353);

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 1398174 AND `grant_spell` IN (2110048, 2110049);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1398174, '48517 48519 1148517', 2110048, 'WCME: Chosen of Elune: critical strike rating from Spirit in Solar Eclipse'),
(1398174, '48518 48520 1148518', 2110049, 'WCME: Chosen of Elune: haste rating from Spirit in Lunar Eclipse');

-- 1589331: the core's rule also worked on players; 000-reset puts the empty condition back.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_not_player' WHERE `enchant_spell` = 1589331 AND `effect` = 0 AND
    `rule` = 0;
DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` BETWEEN 250 AND 252 AND `comment` LIKE 'WCME:%' AND
    `enchant_spell` IN (274465, 983500, 1578857, 1589331);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`,
    `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`, `comment`) VALUES
(274465, 0, 250, 'damage', 0, CONCAT('271579 273561 276116 417699 417709 417710 417711 417712 417713 417714 417715 860103 860106 860107 ',
    '860108 860109 860110 860111 860112 907080 907100 907120 907862 907870 984193 984202 984232 984233 ',
    '984234 984235 984236 984237 984238 984983 1568910 1572175 1576497 1760202 1760204 1760212 1760213 ',
    '1760214 1760215 1760216 1760217 1760218 1760219 1760220 1760221 1760222 1760223 1760224 1760225 ',
    '2568910'),
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Chasing the Flames: abilities that use Lava Lash modifiers'),
(983500, 0, 250, 'cast', 0, CONCAT('403 421 492 493 529 548 915 930 943 2860 6041 10391 10392 10605 15207 15208 25439 25442 25448 25449 ',
    '49237 49238 49270 49271 57781 60009 71934 142490 254081 274732 274743 274744 274745 274746 274747 ',
    '274748 274749 274750 274751 274752 274753 274754 274755 274766 274769 274770 274771 274772 274773 ',
    '274774 274775 274776 274777 274778 274779 274780 274781 276711 276712 276713 276714 276715 276716 ',
    '276717 276718 276719 276720 276721 276722 276723 276724 278020 278022 278274 278275 278276 278277 ',
    '278278 278279 278280 278281 278282 285672 285675 285676 285677 285678 285679 285680 285681 285682 ',
    '285683 285684 285685 285686 285687 369841 760123 760124 760125 760126 760127 760128 760129 760130 ',
    '760242 908922 908923 908924 908925 908926 908927 908928 908929 908930 908931 908932 908933 908934 ',
    '908935 909024 909025 909026 909027 909028 909029 909030 909031 978665 983450 983451 983452 983453 ',
    '983454 983455 983456 983457 983458 983459 983460 983461 983462 983463 992940 997083 997085 997086 ',
    '997087 997088 997089 997090 997091 997092 997093 997094 997095 997096 997097 1100403 1100421 1100422 ',
    '1100529 1100548 1100915 1100930 1100943 1102860 1106041 1110391 1110392 1110605 1115207 1115208 ',
    '1125439 1125442 1125448 1125449 1149237 1149238 1149270 1149271 1157781 1160009 1171934 1400921 ',
    '1401430 1415708 1574059 1574061 1574062 1574063 1574064 1574065 1574066 1574067 1574068 1574069 ',
    '1574070 1574071 1574072 1574073 2110123 2110124 2110125 2110126 2110127 2110128 2110129 2110130 ',
    '2110131 9931085'),
    100, 0, '', '', 'stacks:978234<1 stacks:1574312<1', '', '983502', 0, 0, 'WCME: Charged Tides: a stack for each Lightning Bolt or Chain Lightning'),
(983500, 0, 251, 'damage', 0, CONCAT('45284 45286 45287 45288 45289 45290 45291 45292 45293 45294 45295 45296 49239 49240 445284 445286 ',
    '445287 445288 445289 445290 445291 445292 445293 445294 445295 445296 449239 449240 980068 980069 ',
    '980070 980071 980072 980073 980074 980075 980076 980077 980078 980079 980080 980081 1145284 1145286 ',
    '1145287 1145288 1145289 1145290 1145291 1145292 1145293 1145294 1145295 1145296 1149239 1149240'),
    100, 0, '', '', 'stacks:978234<1 stacks:1574312<1', '', '983502', 0, 0, 'WCME: Charged Tides: one more for a Lightning Overload'),
(983500, 0, 252, 'damage', 0, CONCAT('45297 45298 45299 45300 45301 45302 45310 49268 49269 278023 278287 278288 278289 278290 278291 ',
    '278292 278293 278294 278295 760222 760223 760224 760225 760226 760227 760228 760229 760248 909032 ',
    '909033 909034 909035 909036 909037 909038 909039 1145297 1145298 1145299 1145300 1145301 1145302 ',
    '1145303 1149268 1149269 1760174 1760175 1760176 1760177 1760178 1760179 1760180 1760181 1760182'),
    100, 50, '', '', 'stacks:978234<1 stacks:1574312<1', '', '983502', 0, 0, 'WCME: Charged Tides: one more for a chained Lightning Overload'),
(1589331, 0, 250, 'cast', 0, CONCAT('403 421 492 493 529 548 915 930 943 2860 6041 10391 10392 10605 15207 15208 25439 25442 25448 25449 ',
    '49237 49238 49270 49271 57781 60009 71934 142490 254081 274732 274743 274744 274745 274746 274747 ',
    '274748 274749 274750 274751 274752 274753 274754 274755 274766 274769 274770 274771 274772 274773 ',
    '274774 274775 274776 274777 274778 274779 274780 274781 276711 276712 276713 276714 276715 276716 ',
    '276717 276718 276719 276720 276721 276722 276723 276724 278020 278022 278274 278275 278276 278277 ',
    '278278 278279 278280 278281 278282 285672 285675 285676 285677 285678 285679 285680 285681 285682 ',
    '285683 285684 285685 285686 285687 369841 760123 760124 760125 760126 760127 760128 760129 760130 ',
    '760242 908922 908923 908924 908925 908926 908927 908928 908929 908930 908931 908932 908933 908934 ',
    '908935 909024 909025 909026 909027 909028 909029 909030 909031 978665 983450 983451 983452 983453 ',
    '983454 983455 983456 983457 983458 983459 983460 983461 983462 983463 992940 997083 997085 997086 ',
    '997087 997088 997089 997090 997091 997092 997093 997094 997095 997096 997097 1100403 1100421 1100422 ',
    '1100529 1100548 1100915 1100930 1100943 1102860 1106041 1110391 1110392 1110605 1115207 1115208 ',
    '1125439 1125442 1125448 1125449 1149237 1149238 1149270 1149271 1157781 1160009 1171934 1400921 ',
    '1401430 1415708 1574059 1574061 1574062 1574063 1574064 1574065 1574066 1574067 1574068 1574069 ',
    '1574070 1574071 1574072 1574073 2110123 2110124 2110125 2110126 2110127 2110128 2110129 2110130 ',
    '2110131 9931085'),
    100, 0, '', '', 'target_not_player', '', '', 0, 0, 'WCME: Charged Tides (Reborn): every Lightning Bolt and Chain Lightning'),
(1578857, 0, 250, 'cast', 0, '276115 276143 276144 276145 276146 984201 984456 984457 984458 984459 984982 1576475',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Cataclysmic Sundering: Ground Slam uses Sundering modifiers'),
(1578857, 1, 250, 'cast', 0, '276115 276143 276144 276145 276146 984201 984456 984457 984458 984459 984982 1576475',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Cataclysmic Sundering: Ground Slam uses Sundering modifiers'),
(1578857, 2, 250, 'cast', 0, '276115 276143 276144 276145 276146 984201 984456 984457 984458 984459 984982 1576475',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Cataclysmic Sundering: Ground Slam uses Sundering modifiers');

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 277180 AND `rule` = 250;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`,
    `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(277180, 250, '276115 276143 276144 276145 276146 984201 984456 984457 984458 984459 984982 1576475', 0, '', '', 100, 0,
    'cast_self', '277182 277183 277184', 0, 'WCME: Cataclysmic Sundering: Ground Slam uses Sundering modifiers');
