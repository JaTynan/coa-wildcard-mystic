-- Gutripper and Storm Archer raised after the check of all 107 whole builds (27 Dec 2026, James: "Build all four").
-- The other two numbers, Backdraft and Compound Flurry, are in 496-balance-numbers.sql (client-patch/tuning_rows.py).
-- 1. Disembowel (273872 to 273883 and every copy): 150% more damage. The rule lists its own enchant_spell, so it is the
--    ability's own bonus and needs no enchant. The script's share of attack and spell power rises with it.
-- 2. Enhanced Marksmanship (37231, 277863): the chance goes from 20% to 40%, and the same roll also gives helper
--    1195022, hidden, 4 sec: Lava Burst, Chain Lightning and Lightning Bolt, with their Lightning Overload
--    copies and the abilities that use their modifiers (Energy Bolt, Fulmination, Glacial Burst, Storm Surge), deal
--    200% more damage to monsters, not to players. Each effect of the talent has its own rules, so effect 1 gets a copy
--    of all the rules of effect 0. This file must run after them.
-- Data only, read when the server starts. Safe to run again: 000-reset removes the rows first. Fought on the test
-- server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 277863), ('spell_dbc', 1195022);

DELETE FROM `spell_dbc` WHERE `ID` IN (277863, 1195022);
INSERT INTO `spell_dbc` VALUES
(277863, 0, 0, 0, 2147484096, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 320, 40, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 53817, 1195022, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3156, 0, 0, 'Enhanced Marksmanship', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1065350000.0, 1065350000.0, 1065350000.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195022, 0, 0, 0, 2147484112, 1024, 4, 393216, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 35, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Enhanced Marksmanship', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 277863 AND `effect` = 1;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`)
SELECT `enchant_spell`, 1, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`, `requires_aura`,
    `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    'WCME: Enhanced Marksmanship: the same shots give the 4 sec damage buff'
FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 277863 AND `effect` = 0;

DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` = 250 AND `enchant_spell` IN (273872, 277863);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(273872, 0, 250, 'damage', CONCAT(
    '273872 273873 273874 273875 273876 273877 273878 273879 273880 273881 273882 273883 273887 947470 947471 ',
    '947472 947473 947474 947475 947476 947477 947478 947479 947480 947481 990240 1572620 1572621 1572622 1572623 ',
    '1572624 1572625 1572626 1572627 1572628 1572629 1572630 1572631 1572638'), 0, 0, '', '', '', 0, '', 150, 1, 'WCME: Disembowel: 150% more damage'),
(277863, 0, 250, 'damage', CONCAT(
    '403 421 487 492 493 529 548 915 930 943 2860 6041 10391 10392 10605 15207 15208 25439 25442 25448 25449 ',
    '45284 45286 45287 45288 45289 45290 45291 45292 45293 45294 45295 45296 45297 45298 45299 45300 45301 45302 ',
    '45310 49237 49238 49239 49240 49268 49269 49270 49271 51505 51559 54843 57781 59199 60009 60043 71934 142490 ',
    '274732 274743 274744 274745 274746 274747 274748 274749 274750 274751 274752 274753 274754 274755 278020 ',
    '278022 278023 278145 278146 278147 278148 278149 278150 278151 278274 278275 278276 278277 278278 278279 ',
    '278280 278281 278282 278287 278288 278289 278290 278291 278292 278293 278294 278295 286335 286338 286339 ',
    '369841 445284 445286 445287 445288 445289 445290 445291 445292 445293 445294 445295 445296 449239 449240 ',
    '908922 908923 908924 908925 908926 908927 908928 908929 908930 908931 908932 908933 908934 908935 909023 ',
    '909024 909025 909026 909027 909028 909029 909030 909031 909032 909033 909034 909035 909036 909037 909038 ',
    '909039 954954 954955 954956 954957 978665 982179 983450 983451 983452 983453 983454 983455 983456 983457 ',
    '983458 983459 983460 983461 983462 983463 992690 1100403 1100421 1100422 1100529 1100548 1100915 1100930 ',
    '1100943 1102860 1106041 1110391 1110392 1110605 1115207 1115208 1125439 1125442 1125448 1125449 1137661 ',
    '1145284 1145286 1145287 1145288 1145289 1145290 1145291 1145292 1145293 1145294 1145295 1145296 1145297 ',
    '1145298 1145299 1145300 1145301 1145302 1145303 1149237 1149238 1149239 1149240 1149268 1149269 1149270 ',
    '1149271 1151505 1154843 1157781 1159199 1160009 1160043 1171934 1400921 1401430 1415708 1574059 1574061 ',
    '1574062 1574063 1574064 1574065 1574066 1574067 1574068 1574069 1574070 1574071 1574072 1574073 1590858 ',
    '1590861'), 0, 0, '1195022', '', '', 0, 'target_monster', 200, 1,
    'WCME: Enhanced Marksmanship: 200% more damage to monsters for 4 sec');
