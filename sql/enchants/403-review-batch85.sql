-- Ability review batch 85 (22 Dec 2026), group A. Paraphrased; no tooltip text.
-- 1. Master Shapeshifter, the crossover Mystic Enchant (1348412): its text promises more than the talent's. In Moonkin
--    Form it names all spell damage, but the form buff it shares with the talent (48421) only raises Arcane and Nature;
--    in Cat Form it names all critical strikes, but the shared buff (48420) only raises weapon ones. Two hidden helpers
--    add the rest while the form buff is up: 4% more Holy, Fire, Frost and Shadow damage (1191340) and 4% spell crit
--    (1191341). The talent (40917; 48411, 48412) already matches its own text. Data only: live at the next start.
--    A spell of two schools (Sunfire, Astral Flare, Elemental Blast) matches both damage buffs: spell group 2190510 lets
--    only the higher one count, so it gets 4% once.
-- 2. Army of the Dead (41918; 42650): binding for the damage cut equal to Dodge plus Parry
--    (spell_wcme_b85a_army_of_the_dead, next build; before it, the flat 50% as now).
-- 3. Ambush Predator, the older Mystic Enchant of that name (984252; its buff 984253): only Shred's class flag could set it
--    off. Two rules: Shred always, Rake and Rip damage 10% (the text gives no number; the talent's chance), elemental
--    versions included. The buff ran its full time whatever you did; the next Ravage that hits now uses it up. Ravage's
--    30% cut against players while the buff is up comes with the build (spell_wcme_b85a_ravage_players).
-- Glacier Rot (41094), Improved Faerie Fire (40811), Rend and Tear (40920), Ambush Predator's talent (37722): code only,
-- patch 55.
-- Annihilation (41105), Hungering Cold (41981), Ravenous Dead (41052), Moonglow (40512): no change needed.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 1191340), ('spell_dbc', 1191341), ('aura_link', 1348412),
    ('spell_proc', 984252), ('spell_proc', 984253), ('core_script', 984252);

DELETE FROM `spell_dbc` WHERE `ID` IN (1191340, 1191341);
INSERT INTO `spell_dbc` VALUES
(1191340, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 79, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 54, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13458, 0, 2851, 0, 0, 'Master Shapeshifter', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1191341, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 57, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13458, 0, 2851, 0, 0, 'Master Shapeshifter', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0);

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 1348412;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1348412, '48421', 1191340, 'WCME: Master Shapeshifter enchant, Moonkin Form: the other magic schools'),
(1348412, '48420', 1191341, 'WCME: Master Shapeshifter enchant, Cat Form: spell crit');

-- One 4% per spell, also when it has two schools.
DELETE FROM `spell_group` WHERE `id` = 2190510;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES (2190510, 48421), (2190510, 1191340);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2190510;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190510, 3, 'WCME: Master Shapeshifter enchant, Moonkin Form: two-school spells take the bonus once');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 984252;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(984252, 0, 200, 'damage', 0,
    '5221 5222 6800 8992 9829 9830 27001 27002 48571 48572 1105221 1106800 1108992 1109829 1109830 1127001 1127002 '
    '1148571 1148572 904240 904241 904242 904243 904244 904245 904246 904247 904248 904249 904260 904261 '
    '904262 904263 904264 904265 904266 904267 904268 904269 904280 904281 904282 904283 904284 904285 904286 '
    '904287 904288 904289 904300 904301 904302 904303 904304 904305 904306 904307 904308 904309 904320 904321 '
    '904322 904323 904324 904325 904326 904327 904328 904329 904340 904341 904342 904343 904344 904345 904346 '
    '904347 904348 904349',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Ambush Predator: Shred, elemental ones included'),
(984252, 0, 201, 'damage', 0,
    '1822 1823 1824 9904 27003 48573 48574 1101822 1101823 1101824 1109904 1127003 1148573 1148574 904120 '
    '904121 904122 904123 904124 904125 904126 904127 904140 904141 904142 904143 904144 904145 904146 904147 '
    '904160 904161 904162 904163 904164 904165 904166 904167 904180 904181 904182 904183 904184 904185 904186 '
    '904187 904200 904201 904202 904203 904204 904205 904206 904207 904220 904221 904222 904223 904224 904225 '
    '904226 904227 1079 9492 9493 9752 9894 9896 27008 49799 49800 1101079 1109492 1109493 1109752 1109894 '
    '1109896 1127008 1149799 1149800 904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 '
    '904010 904020 904021 904022 904023 904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 '
    '904043 904044 904045 904046 904047 904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 '
    '904067 904068 904069 904070 904080 904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 '
    '904100 904101 904102 904103 904104 904105 904106 904107 904108 904109 904110 275658 275660 275676 275677 '
    '275684 275685 275686 275687 275688 275689 275690 275691 997746 997747 997748 997749 997750 997751 997752 '
    '997753 997754 997763 275662 275699 275700 275701 275702 275703 275704 275706 997765 997766 997767 997768 '
    '997769 997770 997771',
    10, 0, '', '', '', '', '', 0, 0, 'WCME: Ambush Predator: Rake and Rip damage, elemental ones included');

-- 984252: the rules above decide. 984253: one use, spent by a Ravage (family flag 0x10000) that hits.
DELETE FROM `spell_proc` WHERE `SpellId` IN (984252, 984253);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(984252, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(984253, 0, 7, 0x10000, 0x0, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1);

DELETE FROM `spell_script_names` WHERE `spell_id` = 984252 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(984252, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b85a_army_of_the_dead',
    'spell_wcme_b85a_ravage_players');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(42650, 'spell_wcme_b85a_army_of_the_dead'),
(-6785, 'spell_wcme_b85a_ravage_players'),
(-1106785, 'spell_wcme_b85a_ravage_players');

-- Ability review batch 85 (22 Dec 2026), group B: wave re-check. Paraphrased; no tooltip text.
-- 1. Jadefire Corruption (ability 37652, 285710 ranks; the copy Corruption turns into with its Mystic Enchant 997102,
--    997103 ranks): it is Corruption as Fire damage and scales as Corruption does, but only rank 1 had a spell power
--    share. Ranks 2 to 10 now take the same share per tick as Corruption's own ranks 2 to 10 in the core (0.2).
-- 2. Knifestorm (ability 37681, 285915 ranks): each hit now takes the spell power and attack power shares its text gives
--    (0.08379 of each); before it took 0.129 of spell power and no attack power. The channel (and the Mystic Enchant
--    997260's copy, 997261 ranks) also put a hidden, empty mark on every enemy in the area at the start, and the core
--    ends a channel when nobody carries such a mark any more: once those enemies were dead the storm stopped early,
--    with others still in it. The mark now sits on the caster, so the storm runs its full time.
-- 3. Med Pack (ability 138336, 289355 ranks): the heal had no spell power share; each tick now takes the text's 0.1.
--    With the next build lower ranks keep the whole share (no low rank penalty; the same for Knifestorm's hits).
-- 4. Panache (ability 36931, 277021 ranks): code only (next build), no rows here.
-- 5. Divine Prophet (talent 36793, 275432): ranks 1 and 2 of Arcane Missiles hit with their own hidden spells (7268, 7271;
--    12000016 and its like for the other chains' rank 1), which the core's rule leaves out, so they never gave the buff.
--    An extra rule adds them. The same gap is closed for the other rules on Arcane Missiles damage: Arcane Reloading
--    (274588), Arugal's Tainted Arcanum (275795), Arcane Arrows (284901), Power Overwhelming (1585102). Lunar Synergy and
--    Mystical Pursuit already have theirs (files 346, 367). No core row changes. Data only: live at the next start.
-- Dawning Light (37470), Elune's Fury (37293), Flameburst (37292), Indomitable (37244) and
-- Moonwell (138206): no change.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 285915), ('spell_dbc', 285918), ('spell_dbc', 285919), ('spell_dbc', 285920),
    ('spell_dbc', 285921), ('spell_dbc', 997261), ('spell_dbc', 997262), ('spell_dbc', 997263),
    ('spell_dbc', 997264), ('spell_dbc', 997265),
    ('spell_bonus_data', 285713), ('spell_bonus_data', 285714), ('spell_bonus_data', 285715),
    ('spell_bonus_data', 285716), ('spell_bonus_data', 285717), ('spell_bonus_data', 285718),
    ('spell_bonus_data', 285719), ('spell_bonus_data', 285720), ('spell_bonus_data', 285721),
    ('spell_bonus_data', 997104), ('spell_bonus_data', 997105), ('spell_bonus_data', 997106),
    ('spell_bonus_data', 997107), ('spell_bonus_data', 997108), ('spell_bonus_data', 997109),
    ('spell_bonus_data', 997110), ('spell_bonus_data', 997111), ('spell_bonus_data', 997112),
    ('spell_bonus_data', 285916), ('spell_bonus_data', 285922), ('spell_bonus_data', 285923),
    ('spell_bonus_data', 285924), ('spell_bonus_data', 285925), ('spell_bonus_data', 289355),
    ('spell_bonus_data', 289356), ('spell_bonus_data', 289357), ('spell_bonus_data', 289358),
    ('spell_bonus_data', 289359);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (
    285713, 285714, 285715, 285716, 285717, 285718, 285719, 285720, 285721, 997104, 997105, 997106, 997107,
    997108, 997109, 997110, 997111, 997112, 285916, 285922, 285923, 285924, 285925, 289355, 289356, 289357,
    289358, 289359);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(285713, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 2 (as Corruption)'),
(285714, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 3 (as Corruption)'),
(285715, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 4 (as Corruption)'),
(285716, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 5 (as Corruption)'),
(285717, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 6 (as Corruption)'),
(285718, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 7 (as Corruption)'),
(285719, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 8 (as Corruption)'),
(285720, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 9 (as Corruption)'),
(285721, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 10 (as Corruption)'),
(997104, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 2 (as Corruption)'),
(997105, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 3 (as Corruption)'),
(997106, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 4 (as Corruption)'),
(997107, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 5 (as Corruption)'),
(997108, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 6 (as Corruption)'),
(997109, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 7 (as Corruption)'),
(997110, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 8 (as Corruption)'),
(997111, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 9 (as Corruption)'),
(997112, 0, 0.2, 0, 0, 'WCME: Jadefire Corruption rank 10 (as Corruption)'),
(285916, 0.08379, 0, 0.08379, 0, 'WCME: Knifestorm hit rank 1 (text: 8.379% SP and AP)'),
(285922, 0.08379, 0, 0.08379, 0, 'WCME: Knifestorm hit rank 2 (text: 8.379% SP and AP)'),
(285923, 0.08379, 0, 0.08379, 0, 'WCME: Knifestorm hit rank 3 (text: 8.379% SP and AP)'),
(285924, 0.08379, 0, 0.08379, 0, 'WCME: Knifestorm hit rank 4 (text: 8.379% SP and AP)'),
(285925, 0.08379, 0, 0.08379, 0, 'WCME: Knifestorm hit rank 5 (text: 8.379% SP and AP)'),
(289355, 0, 0.1, 0, 0, 'WCME: Med Pack rank 1, per tick (text: 10% SP)'),
(289356, 0, 0.1, 0, 0, 'WCME: Med Pack rank 2, per tick (text: 10% SP)'),
(289357, 0, 0.1, 0, 0, 'WCME: Med Pack rank 3, per tick (text: 10% SP)'),
(289358, 0, 0.1, 0, 0, 'WCME: Med Pack rank 4, per tick (text: 10% SP)'),
(289359, 0, 0.1, 0, 0, 'WCME: Med Pack rank 5, per tick (text: 10% SP)');

DELETE FROM `spell_dbc` WHERE `ID` IN (
    285915, 285918, 285919, 285920, 285921, 997261, 997262, 997263, 997264, 997265);
INSERT INTO `spell_dbc` VALUES
(285915, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 46, 40, 40, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 285917, 285916, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(285918, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 56, 50, 50, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 285917, 285922, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(285919, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 66, 60, 60, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 285917, 285923, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(285920, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 76, 70, 70, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 285917, 285924, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(285921, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 86, 80, 80, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 285917, 285925, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(997261, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 46, 40, 40, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 92535, 92492, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(997262, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 56, 50, 50, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 92535, 92493, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(997263, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 66, 60, 60, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 92535, 92494, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(997264, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 76, 70, 70, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 92535, 92495, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(997265, 571, 0, 0, 65536, 17548, 4718593, 1441792, 0, 134225920, 33562624, 0, 1073741824, 0, 2, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 31756, 0, 101, 0, 86, 80, 80, 1, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 23, 23, 0, 50, 1000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 92535, 92496, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20476, 0, 64089, 0, 0, 'Knifestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 81, 133, 1500, 0, 7, 4194304, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND ((`enchant_spell` = 274588 AND `rule` = 201) OR
    (`enchant_spell` IN (275432, 275795, 284901, 1585102) AND `rule` = 200));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(274588, 0, 201, 'damage', 0, '7268 7271 12000016 12000038 12000060 12000082 12000104', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Arcane Reloading: the low Arcane Missiles ranks count too'),
(275432, 0, 200, 'damage', 0, '7268 7271 12000016 12000038 12000060 12000082 12000104', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Divine Prophet: the low Arcane Missiles ranks count too'),
(275795, 0, 200, 'damage', 0, '7268 7271 12000016 12000038 12000060 12000082 12000104', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Arugal''s Tainted Arcanum: the low Arcane Missiles ranks count too'),
(284901, 1, 200, 'damage', 0, '7268 7271 12000016 12000038 12000060 12000082 12000104', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Arcane Arrows: the low Arcane Missiles ranks count too'),
(1585102, 0, 200, 'damage', 0, '7268 7271 12000016 12000038 12000060 12000082 12000104', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Power Overwhelming: the low Arcane Missiles ranks count too');
