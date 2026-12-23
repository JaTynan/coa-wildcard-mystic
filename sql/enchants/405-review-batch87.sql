-- Ability review batch 87 (22 Dec 2026), group A. Paraphrased; no tooltip text.
-- 1. Bane of the Wicked (37386, 283584): each new stack of its debuff (283585) restarted the debuff's time, which its text
--    rules out. The script keeps the time that was left (spell_wcme_b87a_bane_of_the_wicked, next build; before it, as
--    now and one line about an unknown script in the server log).
-- 2. Beacon of Virtue (36992, 277680):
--    a. The heal copied to each beacon (277681) is a quarter of the original, but it also took the client's default 0.807
--       of spell power on every copy. A row with no coefficients leaves just the quarter. Live at the next start.
--    b. The two other versions, 979232 (taught by the Epic enchant 979237) and the Reborn 1277680, had no script at all.
--       They now share the first one's script and its hidden healing passive (277684). Until the next build they place
--       the first version's 10 sec beacon on the target and up to 4 allies near it, injured or not; the build gives
--       each its own beacon, picks injured allies and limits 1277680 to Holy Light and Flash of Light.
--    c. The enchants 852290 and 979237 no longer teach the hidden beacon buff next to the ability (file 008).
-- Bestial Assault (36552), Blessed by the Elune (36545), Blinding Dispersion (37360), Blood Shield (43101) and
-- Bloodletting (37437) are fixed in patch 55 only. Abjurer's Ward: Frost, Atonement, Biting Cold: no change here.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 277681);

DELETE FROM `spell_bonus_data` WHERE `entry` = 277681;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(277681, 0, 0, 0, 0, 'WCME: Beacon of Virtue: a quarter of the heal it copies, nothing on top');

DELETE FROM `wcme_spell_companion` WHERE `ability_spell` IN (979232, 1277680);
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(979232, 277684, 0, 'Beacon of Virtue (Epic enchant version): its beacon heals'),
(1277680, 277684, 0, 'Beacon of Virtue (Reborn): its beacon heals');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b87a_bane_of_the_wicked';
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_beacon_of_virtue' AND `spell_id` IN (979232, 1277680);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283585, 'spell_wcme_b87a_bane_of_the_wicked'),
(979232, 'spell_wcme_beacon_of_virtue'),
(1277680, 'spell_wcme_beacon_of_virtue');

-- Ability review batch 87 (22 Dec 2026), group B: wave 1 re-check. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 87 group B section); until then their bindings are only logged.
-- 1. By Fire Be Purged (37114, 281347; Mystic Enchant 81100): both now carry the purge themselves instead of borrowing
--    the copy 1579665, which also gave the talent a 10% Fire Nova critical chance its text does not promise. The enchant
--    keeps that 10% (its own text has it) and waits the 30 sec of its own text; the talent 20 sec. With the build one
--    Fire Nova purges every enemy it damages (spell_wcme_b87b_purging_nova); before it, one enemy, as today.
-- 2. Call Fungarians (37156, 281618; the copies 1580417 and 81249 use the same creature): the cloud (81413, 1580397)
--    adds its owner's spell and attack power (spell_wcme_b87b_cloud_of_rot). The melee half is code only (patch 55).
-- 3. Chaos Manifesting (37218, 282035; Mystic Enchant 81473): the Empowerment lasts the text's 8 sec (81474 Fire, 81476
--    Shadow) instead of the 10 sec of the copy both were linked to, and Pure Chaos Bolt grants it too.
-- 4. Darting Shadows (37389, 283609; Mystic Enchant 965346): Into Darkness (283896, 926889), which is a Vanish, counts
--    since review batch 153. Reborn Vanish (1101856 and ranks) sets it off too, and a
--    leftover effect that cut the cost of every Rogue ability by 20% is gone (no text mentions it). The enchant
--    never fired: it gets a proc row and a rule, and the 50% speed of its text (965347 gave 70%).
-- Cobra Combo (37458) and Cremation (37038) are code only. Coagulation (37363), Dancer in the Dark (37236), Corrupted
-- Blade (37136) and Deadly Combo (37417) already work.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 281347), ('spell_dbc', 81100), ('spell_dbc', 283609),
    ('spell_dbc', 965347), ('spell_proc', 281347), ('spell_proc', 81100), ('spell_proc', 282035), ('spell_proc', 81473),
    ('spell_proc', 965346), ('core_script', 282035), ('core_script', 81473), ('core_script', 965346);

DELETE FROM `spell_linked_spell` WHERE `type` = 2 AND `comment` LIKE 'WCME:%' AND
    ((`spell_trigger` IN (281347, 81100) AND `spell_effect` = 1579665) OR
     (`spell_trigger` IN (282035, 81473) AND `spell_effect` = 1581729));

DELETE FROM `spell_dbc` WHERE `ID` IN (281347, 81100, 283609, 965347);
INSERT INTO `spell_dbc` VALUES
(281347, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1579666, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64500, 24991, 0, 'By Fire Be Purged', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(81100, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, 9, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 1579666, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 262144, 0, 0, 0, 0, 0, 0, 24752, 24991, 0, 'By Fire Be Purged', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(283609, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 65536, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, 9, 3999, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 0, 283610, 0, 0.0, 0.0, 0.0, 0, 0, 0, 2048, 0, 0, 1024, 0, 0, 0, 0, 252, 0, 0, 'Darting Shadows', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(965347, 44, 0, 0, 65552, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 35, 3, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 49, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 31, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0, 252, 0, 0, 'Darting Shadows', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (281347, 81100, 282035, 81473, 965346);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281347, 0, 11, 0x0, 0x80040000, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 20000, 0),
(81100, 0, 11, 0x0, 0x80040000, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 30000, 0),
(282035, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(81473, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(965346, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND
    `enchant_spell` IN (282035, 81473, 283609, 965346);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(282035, 0, 200, 'cast', 0,
    '50796 50865 50866 59170 59171 59172 1150796 1159170 1159171 1159172 272774 272777 272778 272779 '
    '944811 944812 944813 944814 1571080 1571082 1571083 1571084',
    100, 0, '', '', '', '', '81474 81476', 0, 0, 'WCME: Chaos Manifesting: Chaos Bolt grants an 8 sec Empowerment'),
(81473, 0, 200, 'cast', 0,
    '50796 50865 50866 59170 59171 59172 1150796 1159170 1159171 1159172 272774 272777 272778 272779 '
    '944811 944812 944813 944814 1571080 1571082 1571083 1571084',
    100, 0, '', '', '', '', '81474 81476', 0, 0, 'WCME: Chaos Manifesting: Chaos Bolt grants an 8 sec Empowerment'),
(283609, 1, 200, 'cast', 0, '1101856 1101857 1126889 283896 926889', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Darting Shadows: the Reborn Vanish counts too'),
(965346, 1, 200, 'cast', 0, '1856 1857 26889 1101856 1101857 1126889 283896 926889', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Darting Shadows (enchant 3594): speed after Vanish');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (282035, 81473, 965346) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b87b_purging_nova', 'spell_wcme_b87b_cloud_of_rot');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(282035, 'spell_ascension_mystic_enchant_proc'),
(81473, 'spell_ascension_mystic_enchant_proc'),
(965346, 'spell_ascension_mystic_enchant_proc'),
(-8349, 'spell_wcme_b87b_purging_nova'),
(-1108349, 'spell_wcme_b87b_purging_nova'),
(81413, 'spell_wcme_b87b_cloud_of_rot'),
(1580397, 'spell_wcme_b87b_cloud_of_rot');
