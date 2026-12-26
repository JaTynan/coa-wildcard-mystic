-- Enchant triggers that never went off, or went off on everything (27 Dec 2026). Most rows work with the nightly data;
-- the ones named in patches/I4-triggers-that-fit.ps1 need the server build. The crossover copies of nine talents take
-- the trigger row of the talent they copy. Safe to run again. Tried on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('core_script', 84535), ('core_script', 977725), ('core_script', 979164), ('core_script', 982968),
    ('core_script', 990016), ('core_script', 1180780), ('core_script', 1186362), ('core_script', 1312867),
    ('core_script', 1313048), ('core_script', 1314071), ('spell_bonus_data', 990017), ('spell_bonus_data', 1117940),
    ('spell_dbc', 284333), ('spell_dbc', 854149), ('spell_dbc', 979741), ('spell_dbc', 1162610), ('spell_dbc',
    1586965), ('spell_proc', 84535), ('spell_proc', 854149), ('spell_proc', 977725), ('spell_proc', 977727),
    ('spell_proc', 979164), ('spell_proc', 982968), ('spell_proc', 982969), ('spell_proc', 982970), ('spell_proc',
    983220), ('spell_proc', 990016), ('spell_proc', 1158914), ('spell_proc', 1180780), ('spell_proc', 1186362),
    ('spell_proc', 1312358), ('spell_proc', 1312867), ('spell_proc', 1313002), ('spell_proc', 1313048),
    ('spell_proc', 1314071), ('spell_proc', 1316492), ('spell_proc', 1326016), ('spell_proc', 1334954),
    ('spell_proc', 1361346), ('spell_proc', 1585123), ('spell_proc', 1587114), ('spell_proc', 1587115);

DELETE FROM `spell_proc` WHERE `SpellId` IN
    (1334954, 1313002, 1326016, 1316492, 1312867, 1313048, 1312358, 1361346, 1314071, 1585123, 1587114, 1587115,
    977727, 84535, 982968, 982969, 982970, 1180780, 1158914, 977725, 983220, 979164, 854149, 990016, 1186362);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1334954, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(1313002, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0, 15, 0, 0, 0),
(1326016, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 3, 0, 0, 0),
(1316492, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x2, 0x0, 0, 0, 0, 0, 0),
(1312867, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(1313048, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0),
(1312358, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(1361346, 0, 0, 0x0, 0x0, 0x0, 0x15400, 0x3, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(1314071, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x18, 0x0, 0, 0, 0, 1000, 0),
(1585123, 0, 10, 0x0, 0x40000, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(1587114, 0, 6, 0x0, 0x0, 0x20000, 0x15550, 0x7, 0x1, 0x0, 0x0, 0, 0, 0, 0, 0),
(1587115, 0, 6, 0x100080, 0x0, 0x0, 0x11000, 0x7, 0x1, 0x0, 0x0, 0, 0, 0, 0, 5),
(977727, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0, 0, 0, 1000, 0),
(84535, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x7, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(982968, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(982969, 0, 11, 0x80000003, 0x2000, 0x20000000, 0x222a0, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 1),
(982970, 0, 3, 0x2e0, 0x100000, 0x2000020, 0x222a0, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 1),
(1180780, 0, 0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0x0, 0x2, 0, 0, 100, 0, 0),
(1158914, 0, 9, 0x0, 0x10000000, 0x0, 0x51110, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(977725, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x7, 0x1, 0x0, 0x2, 0, 0, 100, 0, 0),
(983220, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x7, 0x1, 0x0, 0x0, 0, 0, 0, 0, 0),
(979164, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x7, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(854149, 0, 6, 0x200, 0x0, 0x0, 0x4000, 0x7, 0x1, 0x0, 0x8, 0, 0, 100, 0, 1),
(990016, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x7, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(1186362, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x7, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_warr_deep_wounds_aura' AND `spell_id` IN
    (1312867);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1312867, 'spell_warr_deep_wounds_aura');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_rog_setup' AND `spell_id` IN
    (1314071);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1314071, 'spell_rog_setup');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_gen_proc_from_direct_damage' AND `spell_id` IN
    (1313048);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1313048, 'spell_gen_proc_from_direct_damage');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_centered_chastise' AND `spell_id` IN
    (1180051);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1180051, 'spell_wcme_centered_chastise');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_centered_jump' AND `spell_id` IN
    (1587116);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1587116, 'spell_wcme_centered_jump');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_ascension_mystic_enchant_proc' AND `spell_id` IN
    (84535, 982968, 1180780, 977725, 979164, 990016, 1186362);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(84535, 'spell_ascension_mystic_enchant_proc'),
(982968, 'spell_ascension_mystic_enchant_proc'),
(1180780, 'spell_ascension_mystic_enchant_proc'),
(977725, 'spell_ascension_mystic_enchant_proc'),
(979164, 'spell_ascension_mystic_enchant_proc'),
(990016, 'spell_ascension_mystic_enchant_proc'),
(1186362, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_lunar_spirits_moonfire' AND `spell_id` IN
    (84536);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(84536, 'spell_wcme_lunar_spirits_moonfire');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_savage_barricade' AND `spell_id` IN
    (62600, 277401, 277402, 1162600);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(62600, 'spell_wcme_savage_barricade'),
(277401, 'spell_wcme_savage_barricade'),
(277402, 'spell_wcme_savage_barricade'),
(1162600, 'spell_wcme_savage_barricade');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_twilight_reaper_bolt' AND `spell_id` IN
    (686, 695, 705, 1088, 1106, 7641, 11659, 11660, 11661, 25307, 27209, 47808, 47809, 365401, 760284, 800480,
    1100686, 1100695, 1100705, 1101088, 1101106, 1107641, 1111659, 1111660, 1111661, 1125307, 1127209, 1147808,
    1147809, 1401606, 9930993);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(686, 'spell_wcme_twilight_reaper_bolt'),
(695, 'spell_wcme_twilight_reaper_bolt'),
(705, 'spell_wcme_twilight_reaper_bolt'),
(1088, 'spell_wcme_twilight_reaper_bolt'),
(1106, 'spell_wcme_twilight_reaper_bolt'),
(7641, 'spell_wcme_twilight_reaper_bolt'),
(11659, 'spell_wcme_twilight_reaper_bolt'),
(11660, 'spell_wcme_twilight_reaper_bolt'),
(11661, 'spell_wcme_twilight_reaper_bolt'),
(25307, 'spell_wcme_twilight_reaper_bolt'),
(27209, 'spell_wcme_twilight_reaper_bolt'),
(47808, 'spell_wcme_twilight_reaper_bolt'),
(47809, 'spell_wcme_twilight_reaper_bolt'),
(365401, 'spell_wcme_twilight_reaper_bolt'),
(760284, 'spell_wcme_twilight_reaper_bolt'),
(800480, 'spell_wcme_twilight_reaper_bolt'),
(1100686, 'spell_wcme_twilight_reaper_bolt'),
(1100695, 'spell_wcme_twilight_reaper_bolt'),
(1100705, 'spell_wcme_twilight_reaper_bolt'),
(1101088, 'spell_wcme_twilight_reaper_bolt'),
(1101106, 'spell_wcme_twilight_reaper_bolt'),
(1107641, 'spell_wcme_twilight_reaper_bolt'),
(1111659, 'spell_wcme_twilight_reaper_bolt'),
(1111660, 'spell_wcme_twilight_reaper_bolt'),
(1111661, 'spell_wcme_twilight_reaper_bolt'),
(1125307, 'spell_wcme_twilight_reaper_bolt'),
(1127209, 'spell_wcme_twilight_reaper_bolt'),
(1147808, 'spell_wcme_twilight_reaper_bolt'),
(1147809, 'spell_wcme_twilight_reaper_bolt'),
(1401606, 'spell_wcme_twilight_reaper_bolt'),
(9930993, 'spell_wcme_twilight_reaper_bolt');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_frenzied_swipe_throat' AND `spell_id` IN
    (34952, 34953, 1134952, 1134953, 1234952, 1234953);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(34952, 'spell_wcme_frenzied_swipe_throat'),
(34953, 'spell_wcme_frenzied_swipe_throat'),
(1134952, 'spell_wcme_frenzied_swipe_throat'),
(1134953, 'spell_wcme_frenzied_swipe_throat'),
(1234952, 'spell_wcme_frenzied_swipe_throat'),
(1234953, 'spell_wcme_frenzied_swipe_throat');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_frenzied_swipe_command' AND `spell_id` IN
    (58914, 1158914);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(58914, 'spell_wcme_frenzied_swipe_command'),
(1158914, 'spell_wcme_frenzied_swipe_command');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_controlled_typhoon' AND `spell_id` IN
    (53227, 61387, 61388, 61390, 61391, 61412, 661391, 820006, 1153227, 1161387, 1161388, 1161390, 1161391, 1261391);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(53227, 'spell_wcme_controlled_typhoon'),
(61387, 'spell_wcme_controlled_typhoon'),
(61388, 'spell_wcme_controlled_typhoon'),
(61390, 'spell_wcme_controlled_typhoon'),
(61391, 'spell_wcme_controlled_typhoon'),
(61412, 'spell_wcme_controlled_typhoon'),
(661391, 'spell_wcme_controlled_typhoon'),
(820006, 'spell_wcme_controlled_typhoon'),
(1153227, 'spell_wcme_controlled_typhoon'),
(1161387, 'spell_wcme_controlled_typhoon'),
(1161388, 'spell_wcme_controlled_typhoon'),
(1161390, 'spell_wcme_controlled_typhoon'),
(1161391, 'spell_wcme_controlled_typhoon'),
(1261391, 'spell_wcme_controlled_typhoon');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_enchant_action' AND `spell_id` IN
    (983220);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983220, 'spell_wcme_enchant_action');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN
    (1180780, 1186362, 84535, 977725, 979164, 982968, 990016);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(84535, 0, 0, 'direct_damage', 0, CONCAT(
    '7268 7269 7270 7271 8418 8419 10273 10274 25346 27076 31751 38700 38703 42844 42845 275461 607268 954312 ',
    '993035 1107268 1107269 1107270 1108418 1108419 1110273 1110274 1125346 1127076 1131751 1138700 1138703 ',
    '1142844 1142845 12000016 12000017 12000018 12000019 12000020 12000021 12000022 12000023 12000024 ',
    '12000025 12000026 12000038 12000039 12000040 12000041 12000042 12000043 12000044 12000045 12000046 ',
    '12000047 12000048 12000060 12000061 12000062 12000063 12000064 12000065 12000066 12000067 12000068 ',
    '12000069 12000070 12000082 12000083 12000084 12000085 12000086 12000087 12000088 12000089 12000090 ',
    '12000091 12000092 12000104 12000105 12000106 12000107 12000108 12000109 12000110 12000111 12000112 ',
    '12000113 12000114'), 100, 0,
    '', CONCAT(
    '8921 8924 8925 8926 8927 8928 8929 9833 9834 9835 20690 21669 26987 26988 48462 48463 75329 254124 ',
    '888921 888922 888923 888924 888925 888926 888927 888928 888929 888930 888931 888932 888933 888934 ',
    '1108921 1108924 1108925 1108926 1108927 1108928 1108929 1109833 1109834 1109835 1120690 1121669 1126987 ',
    '1126988 1148462 1148463 1175329 1409427'), '', '',
    '84536', 0, 0, 'WCME: Lunar Spirits: Arcane Missiles on a target with your Moonfire puts Moonfire on three more'),
(84535, 0, 1, 'periodic_damage', 0, CONCAT(
    '8921 8924 8925 8926 8927 8928 8929 9833 9834 9835 20690 21669 26987 26988 48462 48463 75329 254124 ',
    '888921 888922 888923 888924 888925 888926 888927 888928 888929 888930 888931 888932 888933 888934 ',
    '1108921 1108924 1108925 1108926 1108927 1108928 1108929 1109833 1109834 1109835 1120690 1121669 1126987 ',
    '1126988 1148462 1148463 1175329 1409427'), 10, 0,
    '', '', '', '',
    '979784', 0, 0, 'WCME: Lunar Spirits: Moonfire ticks ready Arcane Explosion'),
(982968, 0, 0, 'damage', 0, CONCAT(
    '284614 284928 954525 954576 954577 954578 954579 954580 954581 983442 1588471 1954525 1954576 1954577 ',
    '1954578 1954579 1954580 1954581 2304576 2304577 2304578 2304579 2304580 2304581'), 100, 0,
    '', '', '', '',
    '982969', 0, 0, 'WCME: Water Geyser: each tick of Earthquake'),
(982968, 1, 0, 'damage', 0, CONCAT(
    '284614 284928 954525 954576 954577 954578 954579 954580 954581 983442 1588471 1954525 1954576 1954577 ',
    '1954578 1954579 1954580 1954581 2304576 2304577 2304578 2304579 2304580 2304581'), 100, 0,
    '', '', '', '',
    '982970', 0, 0, 'WCME: Water Geyser: each tick of Earthquake'),
(1180780, 0, 0, 'kill', 0, '', 100, 0,
    '', '', '', '',
    '17941', 0, 0, 'WCME: Twilight Reaper: a kill worth experience or honor gives Shadow Trance'),
(977725, 0, 0, 'cast', 0, '50516 50525 53223 53225 53226 61384 820005 850526 1150516 1153223 1153225 1153226 1161384 1250516', 100, 0,
    '', '', '', '',
    '977726', 0, 0, 'WCME: Controlled Typhoon sends you back'),
(979164, 1, 0, 'critical_damage', 0, CONCAT(
    '20473 20485 20929 20930 25902 25911 25912 25915 27174 27176 32771 33072 33073 36340 38921 48822 48823 ',
    '48824 48825 1120473 1120929 1120930 1125902 1125911 1125912 1127174 1127176 1132771 1133072 1133073 ',
    '1136340 1138921 1148822 1148823 1148824 1148825 1220473'), 100, 0,
    '53576 53569 953576 1153576 1153569 1253576 1253569', '', '', '',
    '854149', 0, 0, 'WCME: Dawning Light: when Infusion of Light goes off'),
(979164, 1, 1, 'critical_heal', 0, '25903 25913 25914 25917 27175 33074 48820 48821 1125903 1125913 1125914 1127175 1133074 1148820 1148821', 100, 0,
    '53576 53569 953576 1153576 1153569 1253576 1253569', '', '', '',
    '854149', 0, 0, 'WCME: Dawning Light: when Infusion of Light goes off'),
(990016, 0, 0, 'direct_damage', 0, CONCAT(
    '5176 5177 5178 5179 5180 6780 8905 9912 26984 26985 48459 48461 820001 820002 992909 1105176 1105177 ',
    '1105178 1105179 1105180 1106780 1108905 1109912 1126984 1126985 1148459 1148461'), 100, 0,
    '', '48181 48189 48190 59161 59163 59164 1148181 1159161 1159163 1159164 1248181', '', '',
    '990017', 0, 0, 'WCME: Wrath of the Plague: Wrath on a target with your Haunt'),
(1186362, 1, 0, 'direct_damage', 0, '1186361', 100, 0,
    '', '', '', '',
    '1107386', 0, 0, 'WCME: Colossus Smash applies two Sunder Armor'),
(1186362, 2, 0, 'direct_damage', 0, '1186361', 100, 0,
    '', '', '', '',
    '1107386', 0, 0, 'WCME: Colossus Smash applies two Sunder Armor');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN
    (979164, 990016) AND `rule` BETWEEN 0 AND 0;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(979164, 0, 0, 'healing', '25903 25913 25914 25917 27175 33074 48820 48821 1125903 1125913 1125914 1127175 1133074 1148820 1148821', 0, 0, '', '', '', 0, 'target_health<35 target_lacks:979164',
    35, 1, 'WCME: Dawning Light: Holy Shock on targets below 35% health'),
(990016, 2, 0, 'damage', '', 32, 0, '57851', '5570 5571 24974 24975 24976 24977 27013 48468 1105570 1124974 1124975 1124976 1124977 1127013 1148468 1205570', '', 0, '',
    6, 1, 'WCME: Wrath of the Plague: Celestial Bane, Shadow damage on targets with your Insect Swarm');

DELETE FROM `spell_bonus_data` WHERE `entry` = 1117940;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1117940, 0, 0, 0, 0, 'WCME: Twilight Reaper: the heal is a share of the damage');

DELETE FROM `spell_bonus_data` WHERE `entry` = 990017;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(990017, 0, 0.025, 0, 0.01625, 'WCME: Wrath of the Plague (half the shares of its Uncommon version 284745; James, 27 Dec)');

-- The client's rows with the named columns changed (strings blanked but the name).
DELETE FROM `spell_dbc` WHERE `ID` IN
    (979741, 284333, 1586965, 1162610, 854149);
INSERT INTO `spell_dbc` VALUES
(979741, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5302, 0, 0, 'The Bad Shepherd', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(284333, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 6, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5302, 0, 0, 'The Bad Shepherd', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1586965, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 6, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5302, 0, 0, 'The Bad Shepherd', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1162610, 0, 0, 0, 336, 0, 0, 0, 524288, 0, 33554432, 0, 144, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 40, 40, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 24, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 146, 0, 0, 'Savage Barricade', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(854149, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, 49, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 313, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 512, 0, 0, 512, 0, 0, 0, 0, 0, 61862, 0, 27410, 0, 1, 'Dawning Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (983220);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`,
    `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(983220, 0, '983221', 0, '', '', 100, 0, 'reset_cooldown', '86384 954611 982526 1954444 1954611 2304611 13977912', 0, 'Dark Domination readies Hand of Gul''dan'),
(983220, 1, '86384 954611 982526 1954444 1954611 2304611 13977912', 0, '', '', 100, 0, 'reduce_cooldown', '983221', 10000, 'Hand of Gul''dan takes 10 sec off Dark Domination');
