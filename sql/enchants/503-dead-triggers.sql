-- Mystic Enchants whose trigger could never go off (test-server retest, 26 Dec 2026). Paraphrased.
-- The client data gives these enchants a trigger with no event and the server had no row for them, so nothing set them off:
-- Swift Justice (81027), Boomer (81114), Bear Attack (81126), Perforation (81215), Turning Tides (81218), Arrows of Frost
-- (81273), Arrows of Fire (81276), Wanding (81295), Blood Rain (84472), Ashen Overload (909017), Exhausting Leech (915286),
-- Eruption (954653), Mindburn (977859), Foul Play (979736), Shadow Strikes (979750), An Honest Mistake (979756), Zephyr
-- (979769), Restorative Shadows (980052) and Primal Tide (983520).
-- Where a talent of the same name works, the enchant uses the same rule with its own effect.
-- Also: Perforation's Garrote reaches 4 targets during Shadow Dance (helper 1194952), Shadow Strikes gives its bonus when
-- Nightfall is used up (helper 1194951), Foul Play's silence ends with Kidney Shot, Ashen Overload's longer duration counts
-- for its own two buffs only (it reached every Shaman effect), Boomer's explosion has the talent's share of spell power and
-- attack power, Unstable Void (977711) gets its own passive in place of another enchant's (no shorter
-- cast, 20% more critical strike chance while Backdraft is up; its 15 cancels Backdraft's 15% of file 496), and Thermal Void (983739) no
-- longer waits for an action row that does not exist.
-- The helpers of Perforation and Turning Tides set the time left instead of adding to it, on rank 1 only: they add now, on
-- every rank. Perforation's longer Garrote (never past its longest time) and Bear Attack (not with a pet) wait for the server build with
-- patch G8; until then the server leaves their rows out.
-- Data only; read at server start. Safe to run again. Replayed on the test server, not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 81027), ('spell_proc', 81114), ('spell_proc', 81126), ('spell_proc', 81215),
    ('spell_proc', 81218), ('spell_proc', 81273), ('spell_proc', 81274), ('spell_proc', 81276),
    ('spell_proc', 81277), ('spell_proc', 81295), ('spell_proc', 81296), ('spell_proc', 84472),
    ('spell_proc', 909017), ('spell_proc', 915286), ('spell_proc', 954653), ('spell_proc', 977859),
    ('spell_proc', 979736), ('spell_proc', 979750), ('spell_proc', 979756), ('spell_proc', 979769),
    ('spell_proc', 980054), ('spell_proc', 980055), ('spell_proc', 983520), ('spell_proc', 1194951),
    ('spell_dbc', 977698), ('spell_dbc', 1194951), ('spell_dbc', 1194952), ('spell_dbc', 986192),
    ('spell_dbc', 986194), ('aura_link', 81215);

DELETE FROM `spell_dbc` WHERE `ID` IN (977698, 986192, 986194, 1194951, 1194952);
INSERT INTO `spell_dbc` VALUES
(977698, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 14, 14, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 107, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 3, 12, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 2147483648, 0, 0, 2147483648, 554713597, 134711256, 770, 0, 0, 6022, 0, 0, 'Unstable Void - Passive', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194951, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 954103, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Unstable Void', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194952, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 3, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Unstable Void', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(986192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 177, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 999, -1, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 703, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18965, 0, 0, 'Perforation Refresh', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(986194, 0, 0, 0, 536871296, 1192, 4, 458752, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 177, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 3999, 3999, 0, 0, 0, 0, 22, 22, 0, 30, 30, 0, 12, 12, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 61295, 1161295, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18965, 0, 0, 'Turning Tides Refresh', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN
    (81027, 81114, 81126, 81215, 81218, 81273, 81274, 81276, 81277, 81295, 81296, 84472, 909017, 915286, 954653,
    977859, 979736, 979750, 979756, 979769, 980054, 980055, 983520, 1194951);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(81027, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(81114, 4, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 0, 8000, 0),
(81126, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 30000, 0),
(81215, 0, 0, 0, 0, 0, 262144, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(81218, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(81273, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(81274, 0, 0, 0, 0, 0, 320, 1, 2, 2, 16, 0, 0, 100, 0, 0),
(81276, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(81277, 0, 0, 0, 0, 0, 256, 1, 2, 2, 16, 0, 0, 100, 0, 0),
(81295, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(81296, 0, 0, 0, 0, 0, 87040, 7, 1, 0, 0, 0, 0, 100, 0, 1),
(84472, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(909017, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(915286, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(954653, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(977859, 0, 0, 0, 0, 0, 65552, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(979736, 0, 8, 2097152, 0, 0, 16, 7, 2, 0, 0, 0, 0, 100, 0, 0),
(979750, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(979756, 0, 0, 0, 0, 0, 69904, 7, 2, 4, 2, 0, 0, 100, 0, 0),
(979769, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(980054, 0, 5, 1, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(980055, 0, 6, 8192, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(983520, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(1194951, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_ascension_mystic_enchant_proc' AND `spell_id` IN
    (81027, 81126, 81215, 81218, 81273, 81276, 81295, 84472, 909017, 915286, 954653, 977859, 979750, 979769,
    983520, 1194951);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81027, 'spell_ascension_mystic_enchant_proc'),
(81126, 'spell_ascension_mystic_enchant_proc'),
(81215, 'spell_ascension_mystic_enchant_proc'),
(81218, 'spell_ascension_mystic_enchant_proc'),
(81273, 'spell_ascension_mystic_enchant_proc'),
(81276, 'spell_ascension_mystic_enchant_proc'),
(81295, 'spell_ascension_mystic_enchant_proc'),
(84472, 'spell_ascension_mystic_enchant_proc'),
(909017, 'spell_ascension_mystic_enchant_proc'),
(915286, 'spell_ascension_mystic_enchant_proc'),
(954653, 'spell_ascension_mystic_enchant_proc'),
(977859, 'spell_ascension_mystic_enchant_proc'),
(979750, 'spell_ascension_mystic_enchant_proc'),
(979769, 'spell_ascension_mystic_enchant_proc'),
(983520, 'spell_ascension_mystic_enchant_proc'),
(1194951, 'spell_ascension_mystic_enchant_proc');
DELETE FROM `spell_script_names` WHERE `spell_id` = 983739 AND `ScriptName` = 'spell_wcme_enchant_action';

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN
    (81027, 81126, 81215, 81218, 81273, 81276, 81295, 84472, 909017, 915286, 954653, 977859, 979750, 979769,
    983520, 1194951);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(81273, 0, 0, 'direct_damage', 16, '', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Arrows of Frost: a stack for each hit with a Frost attack'),
(81276, 0, 0, 'direct_damage', 4, '', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Arrows of Fire: a stack for each hit with a Fire attack'),
(84472, 0, 0, 'hit', 0, CONCAT(
    '17364 17373 17374 17375 17376 17377 17378 17379 32175 32539 32540 32541 32542 32543 32544 32545 ',
    '254097 254098 254754 255923 277110 355290 901604 901605 965436 965695 997755 1117364 1132175 ',
    '1132176 1217364 1232175 1232176 1578592 1578593 1578594'), 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Blood Rain: Stormstrike marks the target for Warrior bleeds'),
(84472, 1, 0, 'hit', 0, CONCAT(
    '17364 17373 17374 17375 17376 17377 17378 17379 32175 32539 32540 32541 32542 32543 32544 32545 ',
    '254097 254098 254754 255923 277110 355290 901604 901605 965436 965695 997755 1117364 1132175 ',
    '1132176 1217364 1232175 1232176 1578592 1578593 1578594'), 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Blood Rain: Stormstrike marks the target for Rogue bleeds'),
(84472, 2, 0, 'hit', 0, CONCAT(
    '17364 17373 17374 17375 17376 17377 17378 17379 32175 32539 32540 32541 32542 32543 32544 32545 ',
    '254097 254098 254754 255923 277110 355290 901604 901605 965436 965695 997755 1117364 1132175 ',
    '1132176 1217364 1232175 1232176 1578592 1578593 1578594'), 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Blood Rain: Stormstrike marks the target for Druid bleeds'),
(81295, 0, 0, 'damage', 0, '5019', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Wanding: a stack for each wand hit'),
(979769, 0, 0, 'damage', 0, '28 25504 33750 285755 1125504 1133750', 100, 0,
    '', '', 'stacks:414003<10', '', '', 0, 0,
    'WCME: Zephyr: a stack for each Windfury hit'),
(979769, 1, 0, 'damage', 0, '28 25504 33750 285755 1125504 1133750', 100, 0,
    '', '', 'stacks:414003>=10', '414003', '', 0, 0,
    'WCME: Zephyr: at 10 stacks a Windfury hit strikes twice more'),
(915286, 0, 0, 'hit', 0, CONCAT(
    '686 695 705 1088 1106 7641 11659 11660 11661 25307 27209 47808 47809 365401 760284 800480 ',
    '1100686 1100695 1100705 1101088 1101106 1107641 1111659 1111660 1111661 1125307 1127209 1147808 ',
    '1147809 1401606 2572044 9930993'), 100, 5000,
    '', '', '', '', '', 0, 0,
    'WCME: Exhausting Leech: Shadow Bolt slows'),
(81126, 0, 0, 'cast', 0, '', 100, 0,
    '', '', 'no_pet', '', '', 0, 0,
    'WCME: Bear Attack: not while you have a pet'),
(81218, 0, 0, 'hit', 0, '53227 61387 61388 61390 61391 1153227 1161387 1161388 1161390 1161391', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Turning Tides: 4 sec more Riptide for each enemy hit by Typhoon'),
(977859, 0, 0, 'damage', 0, CONCAT(
    '17877 17888 18867 18868 18869 18870 18871 27263 30546 47826 47827 286006 286007 286008 286009 ',
    '286010 286013 286015 286018 286019 1117877 1118867 1118868 1118869 1118870 1118871 1127263 ',
    '1130546 1147826 1147827 1217877 1467877 1468867 1468868 1468869 1468870 1468871 1477263 1480546 ',
    '1497826 1497827'), 100, 0,
    '15308 1115308', '', '', '', '', 0, 0,
    'WCME: Mindburn: Shadowburn triggers Darkness'),
(983520, 0, 0, 'cast', 0, CONCAT(
    '61295 61299 61300 61301 61310 254132 300910 300911 300912 300913 300914 1161295 1161299 1161300 ',
    '1161301 1261295'), 100, 0,
    '', '', 'stacks:983521<3', '', '', 0, 0,
    'WCME: Primal Tide: counts Riptide casts'),
(983520, 1, 0, 'cast', 0, CONCAT(
    '61295 61299 61300 61301 61310 254132 300910 300911 300912 300913 300914 1161295 1161299 1161300 ',
    '1161301 1261295'), 100, 0,
    '', '', 'stacks:983521>=3', '983521', '', 0, 0,
    'WCME: Primal Tide: the fourth Riptide'),
(81215, 0, 0, 'periodic_damage', 0, CONCAT(
    '772 6546 6547 6548 11572 11573 11574 11575 25208 46845 47465 80629 92716 234785 254126 365391 ',
    '462136 535782 1100772 1106546 1106547 1106548 1111572 1111573 1111574 1125208 1146845 1147465 ',
    '1407046 1407048 10092716'), 100, 0,
    '', CONCAT(
    '703 8631 8632 8633 11289 11290 26839 26884 29433 48675 48676 982178 1100703 1108631 1108632 ',
    '1108633 1111289 1111290 1126839 1126884 1137066 1148675 1148676 1580246'), 'patch_g8', '', '', 0, 0,
    'WCME: Perforation: Rend adds 1 sec to Garrote'),
(81027, 0, 0, 'cast', 0, CONCAT(
    '585 591 598 984 1004 2061 6060 9472 9473 9474 10915 10916 10917 10933 10934 25233 25235 25363 ',
    '25364 48070 48071 48122 48123 1100585 1100591 1100598 1100984 1101004 1102061 1106060 1109472 ',
    '1109473 1109474 1110915 1110916 1110917 1110933 1110934 1125233 1125235 1125363 1125364 1148070 ',
    '1148071 1148122 1148123'), 100, 0,
    '33151', '', '', '', '', 0, 0,
    'WCME: Swift Justice: Smite or Flash Heal uses up Surge of Light'),
(954653, 0, 0, 'direct_damage', 4, '', 100, 10000,
    '', CONCAT(
    '32686 46240 92700 254296 254544 284613 284927 450010 450019 520696 954524 954570 954571 954572 ',
    '954573 954574 954575 983441 1588470 1954524 1954570 1954571 1954572 1954573 1954574 1954575 ',
    '2100656 2100657 2100658 2107503 2107504 2107505 2107506 2136168 2136169 2136170 2136171 2140245 ',
    '2140246 2140247 2140248 2304570 2304571 2304572 2304573 2304574 2304575 13977910'), 'cast_time', '', '', 0, 0,
    'WCME: Eruption: Fire spells with a cast time on a target in your Earthquake'),
(979750, 0, 0, 'damage', 0, '', 100, 5000,
    '18094 18095 1118094 1118095', '', 'melee_ability', '', '', 0, 0,
    'WCME: Shadow Strikes: melee abilities can trigger Nightfall'),
(1194951, 0, 0, 'cast', 0, CONCAT(
    '686 695 705 1088 1106 7641 11659 11660 11661 25307 27209 47808 47809 365401 760284 800480 ',
    '1100686 1100695 1100705 1101088 1101106 1107641 1111659 1111660 1111661 1125307 1127209 1147808 ',
    '1147809 1401606 2572044 9930993 27243 27251 27252 27253 27285 27292 27293 27294 32863 32865 ',
    '36123 38252 39367 43991 44141 47831 47832 47833 47834 47835 47836 70388 1127243 1127285 1132863 ',
    '1132865 1136123 1138252 1139367 1143991 1144141 1147831 1147832 1147833 1147834 1147835 1147836 ',
    '1170388'), 100, 0,
    '17941 1117941', '', '', '', '', 0, 0,
    'WCME: Shadow Strikes: using up Nightfall'),
(909017, 0, 0, 'cast', 0, '17962 1117962 1217962', 100, 0,
    '', '', 'target_not_player', '', '', 0, 0,
    'WCME: Ashen Overload: Conflagrate, against monsters'),
(909017, 1, 0, 'cast', 0, '17962 1117962 1217962', 100, 0,
    '', '', 'target_player', '', '', 0, 0,
    'WCME: Ashen Overload: Conflagrate, against players');

DELETE FROM `spell_linked_spell` WHERE (`spell_trigger` = 977711 AND `spell_effect` = 1585375) OR
    (`comment` LIKE 'WCME:%' AND `spell_trigger` IN (977711, 979750, 980052, -408, -8643, -1100408, -1108643));
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(977711, 977698, 2, 'WCME: Unstable Void: Backdraft gives critical strike chance, not a shorter cast'),
(979750, 1194951, 2, 'WCME: Shadow Strikes: listener for Nightfall being used up'),
(980052, 980054, 2, 'WCME: Restorative Shadows: listener for Shadow Bolt'),
(980052, 980055, 2, 'WCME: Restorative Shadows: listener for Mind Blast'),
(-408, -965663, 0, 'WCME: Foul Play: the silence ends with Kidney Shot'),
(-8643, -965663, 0, 'WCME: Foul Play: the silence ends with Kidney Shot'),
(-1100408, -965663, 0, 'WCME: Foul Play: the silence ends with Kidney Shot'),
(-1108643, -965663, 0, 'WCME: Foul Play: the silence ends with Kidney Shot');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 81215;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(81215, '51713 1151713 1251713 271999 1569654', 1194952, 'WCME: Perforation: Garrote reaches 4 targets during Shadow Dance');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ModifierSpellID` IN (909017, 1194952);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(1010657, 909017, 909018), (1010658, 909017, 909021), (1010659, 1194952, 703), (1010660, 1194952, 8631),
(1010661, 1194952, 8632), (1010662, 1194952, 8633), (1010663, 1194952, 11289), (1010664, 1194952, 11290),
(1010665, 1194952, 26839), (1010666, 1194952, 26884), (1010667, 1194952, 29433), (1010668, 1194952, 48675),
(1010669, 1194952, 48676), (1010670, 1194952, 982178), (1010671, 1194952, 1100703),
(1010672, 1194952, 1108631), (1010673, 1194952, 1108632), (1010674, 1194952, 1108633),
(1010675, 1194952, 1111289), (1010676, 1194952, 1111290), (1010677, 1194952, 1126839),
(1010678, 1194952, 1126884), (1010679, 1194952, 1137066), (1010680, 1194952, 1148675),
(1010681, 1194952, 1148676), (1010682, 1194952, 1580246);

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 977698 AND `rule` = 250;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(977698, 2, 250, 'crit', '', 0, 1, '54277 1154277', '', '', 0, '', 20, 1,
    'WCME: Unstable Void: the spells Backdraft works on crit 20 percent more while it is up');

DELETE FROM `spell_bonus_data` WHERE `entry` = 81115;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(81115, 0.0812, 0, 0.125, 0, 'WCME: Boomer explosion (as the talent: 8.12% spell power, 12.5% attack power)');

-- Mindburn: its damage bonus used a modifier kind the core ignores.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 977859 AND `rule` = 250;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(977859, 1, 250, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 15, 1,
    'WCME: Mindburn: Shadowburn deals 25 percent more to monsters, with the effect for all'),
(977859, 2, 250, 'damage', '', 0, 1, '', '', '', 0, '', 0, 1,
    'WCME: Mindburn: Shadowburn deals 10 percent more to everyone');
