-- Ability review batch 105 (22 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- 1. Lightning Overload (40729; 30675, 30678, 30679): the free copy (45284, 45297) took half of the damage dealt and
--    then added spell power of its own. The code (patch 55) makes it exactly half the damage, with one roll for each
--    cast, on its main target, and three times the chance on a critical hit; until the build nothing changes there. The
--    Mystic Enchant (930675) raised the chance by 15% of itself, which is 3 points only at rank 3. It gives 3 points at
--    every rank now. Live at the next start.
-- 2. Tether Elemental (42032): the second copy that the Mystic Enchant 1398162 teaches (1441606) skipped the level,
--    class and pet checks of the first (91606). It has the same script now. Live at the next start.
-- 3. Elemental Blast (42030): the copy that the Mystic Enchant 1398213 teaches (2304807 and its ranks 2304891 to
--    2304895) never gave the critical strike or haste buff. It has the talent's script now. Live at the next start.
-- 4. Flame Ascendance (41282): in the form from the Mystic Enchant 1398169 (2110000) Chain Lightning never became Lava
--    Beam. The new script does it with the build (patch 55); its Lava Beam (2110123 and ranks) gets its spell power
--    here.
-- Earthen Power and Lava Lash are code only (patch 55). Fire Nova, Storm, Earth and Fire, Static Shock and Lava Burst:
-- no change.
-- Safe to run again: 000-reset removes owned rows first and puts the core's rows back; this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 930675),
('spell_bonus_data', 2110123),
('core_script', 1441606),
('core_script', 2304807),
('core_script', 2304891),
('core_script', 2304892),
('core_script', 2304893),
('core_script', 2304894),
('core_script', 2304895);

DELETE FROM `spell_dbc` WHERE `ID` = 930675;
INSERT INTO `spell_dbc` VALUES
(930675, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 8388608, 576, 0, 0, 0, 0, 0, 0, 0, 2018, 0, 0, 'Lightning Overload', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 2110123;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(2110123, 0.65665, 0, 0, 0, 'WCME: Lava Beam (Mystic Enchant Flame Ascendance)');

DELETE FROM `spell_script_names` WHERE (`spell_id` = 1441606 AND `ScriptName` = 'spell_hun_tame_beast') OR
    (`spell_id` IN (2304807, 2304891, 2304892, 2304893, 2304894, 2304895) AND
    `ScriptName` = 'spell_ascension_wildcard_elemental_blast') OR
    (`spell_id` = 2110000 AND `ScriptName` = 'spell_wcme_b105a_flame_ascendance_form');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1441606, 'spell_hun_tame_beast'),
(2304807, 'spell_ascension_wildcard_elemental_blast'),
(2304891, 'spell_ascension_wildcard_elemental_blast'),
(2304892, 'spell_ascension_wildcard_elemental_blast'),
(2304893, 'spell_ascension_wildcard_elemental_blast'),
(2304894, 'spell_ascension_wildcard_elemental_blast'),
(2304895, 'spell_ascension_wildcard_elemental_blast'),
(2110000, 'spell_wcme_b105a_flame_ascendance_form');

-- Part B
-- Ability review batch 105 group B (22 Dec 2026), Shaman (Restoration). Paraphrased; no tooltip text.
-- 1. Earth Shield (40738, 974 and ranks): it could heal every 3.5 sec; now every 3 sec, as its text says. The extra healing
--    when a monster hits, and its glyph counting once instead of twice, are code. Live with the next build (patch 55).
-- 2. Healing Rain (42023): the Mystic Enchant (1398222) also taught 2304833, the hidden heal of one tick, castable for free.
--    That is gone. Its own Healing Rain (2304861) lasts its full 12 sec at rank 1 and gains from spell power. Live at the
--    next start. Mana with each tick, the burst from Riptide (1954860) and healing for the party and raid only come with
--    the build (patch 55).
-- 3. Improved Water Shield (40477): the Mystic Enchant (1316198) did nothing; it has a proc row and the talent's script now.
--    Live at the next start; Chain Heal's chance goes from 30% to 40% with the build. The talent (16180, 16196, 16198) counts
--    every Nature heal with the build (patch 55); its core row stays as it is.
-- 4. Nature's Guardian (40739, 30881 to 30884, buff 31616): the haste was for spells only, now also for attacks; damage
--    over time no longer sets it off; the heal grows with healing power; the sure critical hit is used up by one Nature
--    spell. Live at the next start. The right base heal and health check come with the build (patch 55).
-- 5. Restorative Totems (40480): the Mystic Enchant 916187 was linked to 1316206 and gave far more than its text; the
--    link is gone. 1316206 now raises the whole heal of Healing Stream Totem, not only its small base. Live at the next
--    start. The talent and 916187 add up with the build (patch 55); until then only one of them counts.
-- 6. Improved Earth Shield (40946, 851561): the last rank raised only the base heal, now the whole heal like the other two.
--    Live at the next start. The Tidal Waves part is code (patch 55).
-- Blessing of the Eternals is code only (patch 55). Ancestral Awakening, Reincarnation and Riptide: no change.
-- Safe to run again: 000-reset removes owned rows first and puts the core's rows back; this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 31616),
('spell_dbc', 30881),
('spell_dbc', 30883),
('spell_dbc', 30884),
('spell_dbc', 851561),
('spell_dbc', 1316206),
('spell_dbc', 1954860),
('spell_dbc', 2304834),
('spell_proc', -974),
('spell_proc', -30881),
('spell_proc', 31616),
('spell_proc', 1316198),
('spell_bonus_data', 31616),
('spell_bonus_data', 1954860),
('spell_bonus_data', 2304833),
('core_script', 1316198),
('core_script', 1954860);

DELETE FROM `spell_dbc` WHERE `ID` IN (31616, 30881, 30883, 30884, 851561, 1316206, 1954860, 2304834);
INSERT INTO `spell_dbc` VALUES
(31616, 0, 0, 0, 151257088, 1024, 536870916, 1140850688, 256, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 80, 40, 40, 9, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 44, 1, 0, 27.100000381469727, 0.0, 0.0, 300, 99, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 71, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21865, 0, 2013, 0, 0, 'Nature''s Guardian', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(30881, 0, 0, 0, 464, 0, 0, 67108864, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 664232, 33, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 193, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2013, 0, 0, 'Nature''s Guardian', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(30883, 0, 0, 0, 464, 0, 0, 67108864, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 664232, 66, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 193, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2013, 0, 0, 'Nature''s Guardian', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(30884, 0, 0, 0, 464, 0, 0, 67108864, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 664232, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, 29, 2, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 42, 4, 193, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 31616, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2013, 0, 0, 'Nature''s Guardian', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(851561, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 0, 0.0, 0.0, 0.0, 2, 14, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 108, 42, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 3, 0, 0, 0, 0, 851562, 0.0, 0.0, 0.0, 0, 1024, 0, 0, 1024, 0, 0, 0, 0, 0, 0, 2015, 0, 0, 'Improved Earth Shield', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(1316206, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 45, 45, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 19, 44, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 8, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 16384, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 338, 0, 0, 'Restorative Totems', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(1954860, 0, 0, 0, 0, 0, 0, 65792, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 14, 1, 1, 0.0, 0.0, 0.0, 400, -1, -1, 0, 0, 0, 31, 0, 0, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 54861, 0, 2011, 0, 0, 'Rainburst', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(2304834, 0, 0, 0, 384, 32, 0, 0, 0, 512, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 29, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, -1, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 23, 0, 0, 2000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22005, 0, 1, 0, 0, 'Healing Rain Periodic', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (-974, -30881, 31616, 1316198);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-974, 0, 0, 0, 0, 0, 0, 1, 0, 0, 2, 0, 0, 0, 3000, 0),
(-30881, 0, 0, 0, 0, 0, 139944, 1, 0, 0, 2, 0, 0, 0, 30000, 0),
(31616, 8, 0, 0, 0, 0, 87040, 0, 1, 0, 8, 0, 0, 100, 0, 1),
(1316198, 0, 11, 448, 0, 16, 16384, 2, 2, 2, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (31616, 1954860, 2304833);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(31616, 0.4286, 0, 0, 0, 'WCME: Nature''s Guardian heal (instant heal share, assumed)'),
(1954860, 0.14, 0, 0, 0, 'WCME: Rainburst'),
(2304833, 0.13, 0, 0, 0, 'WCME: Healing Rain of the Mystic Enchant, each tick');

DELETE FROM `spell_script_names` WHERE (`spell_id` = 1316198 AND `ScriptName` = 'spell_sha_imp_water_shield') OR
    (`spell_id` = 1954860 AND `ScriptName` = 'spell_ascension_summoned_effect_ally_area') OR
    (`spell_id` = -61295 AND `ScriptName` = 'spell_wcme_b105b_rainburst');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1316198, 'spell_sha_imp_water_shield'),
(1954860, 'spell_ascension_summoned_effect_ally_area'),
(-61295, 'spell_wcme_b105b_rainburst');

-- The hidden tick heal is not taught any more, and the 15% enchant is not linked to the crossover talent.
DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 1398222 AND `taught_spell` = 2304833;
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 916187 AND `spell_effect` = 1316206 AND `type` = 2;

-- Its spell is only a marker that the core reads, so the check for enchants that do nothing would drop it from the rolls.
DELETE FROM `wcme_enchant_override` WHERE `enchant_spell` = 916187;
INSERT INTO `wcme_enchant_override` (`enchant_spell`, `roll`, `comment`) VALUES
(916187, 1, 'Restorative Totems: a marker that the core reads for Healing Stream Totem (Unit::SpellPctHealingModsDone)');
