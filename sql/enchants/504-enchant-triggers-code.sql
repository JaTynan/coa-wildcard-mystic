-- Mystic Enchants whose trigger could never go off, second part: the ones patches/G8-enchant-triggers.ps1 serves
-- (test-server retest, 26 Dec 2026). Paraphrased. They need the server build with G8.
-- Contagious (81185), Shadow Arsenal (83674), Tooth and Nail (84451), Stay Frosty (414032), Heroic Entrance (949395),
-- Unfurling Time (977785), Infused Energy (979046), Repentant Reconciliation (979290), Dual Innervation (982395),
-- Spiderbite (982950), Feral Shadow Charge (983115), Raging Momentum (983650), Power of Omens (986266).
-- Arcane Displacement (977882) and the critical strikes of Swift Justice (81027) need no rows.
-- Choices: Unfurling Time's root counts a Slow you cast yourself, not the one Arcane Blast applies. The circle of Repentant
-- Reconciliation heals for the talent's shares, because its own text gives none. Raging Momentum counts Enrage. The pool of
-- Feral Shadow Charge takes 1 sec off Feral Charge at most twice a second, whatever the number of enemies in it.
-- Until that build the server leaves the rows with the new conditions out and says so in its log. patch_g8 always holds: it
-- keeps back the enchants that would be too strong without their scripts.
-- Data only; read at server start. Safe to run again. Replayed on the test server, not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 84451), ('spell_proc', 84452), ('spell_proc', 414032), ('spell_proc', 949395),
    ('spell_proc', 949396), ('spell_proc', 977785), ('spell_proc', 979045), ('spell_proc', 979046),
    ('spell_proc', 979290), ('spell_proc', 979292), ('spell_proc', 982395), ('spell_proc', 982950),
    ('spell_proc', 982963), ('spell_proc', 983115), ('spell_proc', 983650), ('spell_proc', 986266),
    ('spell_proc', 1194953), ('spell_dbc', 414051), ('spell_dbc', 1194953), ('spell_bonus_data', 979294);

DELETE FROM `spell_dbc` WHERE `ID` IN (414051, 1194953);
INSERT INTO `spell_dbc` VALUES
(414051, 0, 0, 0, 262528, 0, 0, 67108864, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 27381, 0, 0, 'Stay Frosty', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194953, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 983116, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Unstable Void', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN
    (84451, 84452, 414032, 949395, 949396, 977785, 979045, 979046, 979290, 979292, 982395, 982950, 982963, 983115,
    983650, 986266, 1194953);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(84451, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 0, 0, 0, 0, 0, 0),
(84452, 0, 4, 0, 32768, 0, 87376, 0, 4, 0, 0, 0, 0, 100, 0, 1),
(414032, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(949395, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(949396, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 100, 0, 1),
(977785, 0, 0, 0, 0, 0, 65552, 0, 3, 0, 0, 0, 0, 0, 0, 0),
(979045, 0, 8, 646054414, 548667663, 3489726468, 69904, 0, 4, 0, 0, 0, 0, 100, 0, 1),
(979046, 0, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(979290, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(979292, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(982395, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(982950, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(982963, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(983115, 0, 0, 0, 0, 0, 87380, 0, 3, 0, 0, 0, 0, 100, 0, 0),
(983650, 0, 0, 0, 0, 0, 87376, 0, 4, 0, 0, 0, 0, 100, 0, 0),
(986266, 0, 0, 0, 0, 0, 87376, 0, 1, 0, 0, 0, 0, 100, 0, 0),
(1194953, 0, 0, 0, 0, 0, 262144, 1, 2, 0, 2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_wcme\_g8\_%' OR `spell_id` IN
    (84451, 414032, 949395, 949396, 977785, 979290, 979292, 982395, 982950, 982963, 983115, 983650, 986266,
    1194953);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(689, 'spell_wcme_g8_spiders_kiss'),
(699, 'spell_wcme_g8_spiders_kiss'),
(709, 'spell_wcme_g8_spiders_kiss'),
(7651, 'spell_wcme_g8_spiders_kiss'),
(11699, 'spell_wcme_g8_spiders_kiss'),
(11700, 'spell_wcme_g8_spiders_kiss'),
(27219, 'spell_wcme_g8_spiders_kiss'),
(27220, 'spell_wcme_g8_spiders_kiss'),
(30412, 'spell_wcme_g8_spiders_kiss'),
(47857, 'spell_wcme_g8_spiders_kiss'),
(84451, 'spell_ascension_mystic_enchant_proc'),
(115009, 'spell_wcme_g8_spiders_kiss'),
(115010, 'spell_wcme_g8_spiders_kiss'),
(365399, 'spell_wcme_g8_spiders_kiss'),
(414032, 'spell_ascension_mystic_enchant_proc'),
(414032, 'spell_wcme_b90b_stay_frosty'),
(949395, 'spell_ascension_mystic_enchant_proc'),
(949396, 'spell_ascension_mystic_enchant_proc'),
(977785, 'spell_ascension_mystic_enchant_proc'),
(979290, 'spell_ascension_mystic_enchant_proc'),
(979292, 'spell_ascension_mystic_enchant_proc'),
(979294, 'spell_wcme_g8_reconciliation_circle'),
(982395, 'spell_ascension_mystic_enchant_proc'),
(982950, 'spell_ascension_mystic_enchant_proc'),
(982963, 'spell_ascension_mystic_enchant_proc'),
(983064, 'spell_wcme_g8_spiders_kiss'),
(983115, 'spell_ascension_mystic_enchant_proc'),
(983115, 'spell_wcme_g8_feral_shadow_charge'),
(983650, 'aura_wildcard_raging_momentum'),
(986266, 'spell_ascension_mystic_enchant_proc'),
(986266, 'spell_wcme_g8_power_of_omens'),
(1100689, 'spell_wcme_g8_spiders_kiss'),
(1100699, 'spell_wcme_g8_spiders_kiss'),
(1100709, 'spell_wcme_g8_spiders_kiss'),
(1107651, 'spell_wcme_g8_spiders_kiss'),
(1111699, 'spell_wcme_g8_spiders_kiss'),
(1111700, 'spell_wcme_g8_spiders_kiss'),
(1127219, 'spell_wcme_g8_spiders_kiss'),
(1127220, 'spell_wcme_g8_spiders_kiss'),
(1130412, 'spell_wcme_g8_spiders_kiss'),
(1147857, 'spell_wcme_g8_spiders_kiss'),
(1194953, 'spell_wcme_enchant_action'),
(1401189, 'spell_wcme_g8_spiders_kiss');

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN
    (84451, 414032, 949395, 949396, 977785, 979290, 979292, 982395, 982950, 982963, 983115, 986266);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(949395, 0, 0, 'cast', 0, '53625 86358 686358 753625 1153625 1186358', 100, 0,
    '', '', 'out_of_combat', '', '', 0, 0,
    'WCME: Heroic Entrance: Heroic Leap out of combat'),
(949396, 0, 0, 'hit', 0, '86359 686359 1186359', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Heroic Entrance: critical strike chance when the leap hits'),
(949396, 1, 0, 'hit', 0, '86359 686359 1186359', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Heroic Entrance: stun when the leap hits'),
(982395, 0, 0, 'cast', 0, '29166 829166 1129166', 100, 0,
    '', '', 'target_other', '', '', 0, 0,
    'WCME: Dual Innervation: Innervate on somebody else'),
(977785, 0, 0, 'cast', 0, '31589 1131589 1231589 1585637', 100, 0,
    '', '31589 1131589 1231589 1585637', 'within<=15', '', '283778', 0, 0,
    'WCME: Unfurling Time: Slow on a target in 15 yards with your Slow roots it'),
(977785, 1, 0, 'hit', 0, CONCAT(
    '30451 30577 30578 30579 30580 35927 38881 42894 42896 42897 56969 65791 67997 67998 67999 99193 ',
    '975272 992893 1130451 1130452 1130453 1130454 1135927 1138881 1142894 1142896 1142897 1156969 ',
    '1165791 1167997 1167998 1167999 2100746 2100747 2100748 2100749'), 100, 8000,
    '', '', '', '', '', 0, 0,
    'WCME: Unfurling Time: Arcane Blast applies Slow'),
(84451, 0, 0, 'cast', 0, '', 100, 0,
    '', '', 'melee_ability', '', '', 0, 0,
    'WCME: Tooth and Nail: a stack for each melee ability'),
(982950, 0, 0, 'direct_damage', 0, '', 100, 0,
    '', '', 'melee_ability patch_g8', '', '', 0, 0,
    'WCME: Spiderbite: a stack for each melee ability'),
(982963, 0, 0, 'direct_damage', 0, '', 100, 0,
    '', '', 'critical melee_ability patch_g8', '', '', 0, 0,
    'WCME: Spiderbite: one more stack for a critical strike'),
(414032, 2, 0, 'cast', 126, '', 100, 0,
    '', '', 'patch_g8', '', '', 0, 0,
    'WCME: Stay Frosty: every damaging spell'),
(979290, 0, 0, 'critical_heal', 0, CONCAT(
    '25903 25913 25914 25917 27175 33074 48820 48821 1125903 1125913 1125914 1127175 1133074 1148820 ',
    '1148821 61295 61299 61300 61301 61310 254132 300910 300911 300912 300913 300914 1161295 1161299 ',
    '1161300 1161301 1261295'), 100, 0,
    '', '', 'patch_g8', '', '', 0, 0,
    'WCME: Repentant Reconciliation: Holy Shock and Riptide critical heals'),
(979290, 1, 0, 'critical_heal', 0, CONCAT(
    '61295 61299 61300 61301 61310 254132 300910 300911 300912 300913 300914 1161295 1161299 1161300 ',
    '1161301 1261295'), 100, 0,
    '', '', 'patch_g8', '', '', 0, 0,
    'WCME: Repentant Reconciliation: the second stack for Riptide'),
(983115, 0, 0, 'auto_attack', 0, '', 100, 0,
    '', '', 'patch_g8', '', '', 0, 0,
    'WCME: Feral Shadow Charge: the auto attack after a Feral Charge'),
(986266, 1, 0, 'cast', 0, '', 100, 0,
    '', '', 'patch_g8', '', '', 0, 0,
    'WCME: Power of Omens: an ability that uses up Clearcasting'),
(979292, 0, 0, 'heal', 0, CONCAT(
    '47666 47667 47750 47763 52983 52984 52985 52998 52999 53000 285634 302004 302005 302006 302007 ',
    '302008 302009 302010 302011 983925 983926 997033 1147666 1147750 1152983 1152984 1152985 1152998 ',
    '1152999 1153000 1590305 1590306 1590308 1590309 1590310 1590311 1590312 1590313 1590314'), 100, 0,
    '979293', '', '', '', '', 0, 0,
    'WCME: Repentant Reconciliation: Penance heals'),
(979292, 0, 1, 'damage', 0, CONCAT(
    '47666 47667 47750 47763 52983 52984 52985 52998 52999 53000 285634 302004 302005 302006 302007 ',
    '302008 302009 302010 302011 983925 983926 997033 1147666 1147750 1152983 1152984 1152985 1152998 ',
    '1152999 1153000 1590305 1590306 1590308 1590309 1590310 1590311 1590312 1590313 1590314'), 100, 0,
    '979293', '', '', '', '', 0, 0,
    'WCME: Repentant Reconciliation: Penance damage');

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 1194953;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(1194953, 0, '983116', 0, '', '', 100, 500, 'reduce_cooldown', '16979 49376 1116979 1149376 1216979 1249376 1316979 1349376', 1000,
    'Feral Shadow Charge: damage from the pool takes 1 sec off Feral Charge');

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (979290, 982950, 983115);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(979290, 979292, 2, 'WCME: Repentant Reconciliation: listener for Penance'),
(982950, 982963, 2, 'WCME: Spiderbite: listener for critical strikes'),
(983115, 1194953, 2, 'WCME: Feral Shadow Charge: listener for damage from the pool');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` IN (250, 251) AND `enchant_spell` IN
    (81185, 83674, 84452, 979045, 982962);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(84452, 0, 250, 'damage', '', 0, 1, '', '', '', 0,
    'target_monster', 0, 0.6667,
    'WCME: Tooth and Nail: 30 percent a stack on Shockwave against monsters, with the second effect'),
(84452, 1, 250, 'damage', '', 0, 1, '', '', '', 0,
    '', 0, 1,
    'WCME: Tooth and Nail: 10 percent a stack on Shockwave for everyone'),
(979045, 0, 250, 'damage', '', 0, 1, '', '', '', 0,
    'target_monster', 0, 0.6667,
    'WCME: Infused Energy: 15 percent a stack against monsters, with the third effect'),
(979045, 2, 250, 'damage', '', 0, 1, '', '', '', 0,
    '', 0, 1,
    'WCME: Infused Energy: 5 percent a stack for everyone'),
(982962, 2, 250, 'damage', '', 0, 1, '', '', '', 0,
    '', 0, 1,
    'WCME: Spiderbite: Drain Life deals 5 percent more for each stack'),
(81185, 0, 250, 'damage', CONCAT(
    '2944 19276 19277 19278 19279 19280 25467 48299 48300 50445 53388 54088 55078 55095 61951 61952 ',
    '61953 61954 61955 61956 61957 61958 61959 61960 61961 118828 276431 276443 276444 276445 276446 ',
    '276447 276448 276449 280500 280501 280502 280503 280504 280505 284505 284745 287860 287861 ',
    '287862 287863 287864 287865 287866 287867 287868 365397 983121 983122 983123 983124 983125 ',
    '983126 983127 983128 983129 990017 990021 990290 990291 990292 990293 990294 990295 991294 ',
    '992856 992858 1102944 1119276 1119277 1119278 1119279 1119280 1125467 1148299 1148300 1150445 ',
    '1153388 1154088 1155078 1155095 1255095 1577100 1588028 1589063 1589065 1589066 1589067 1589068 ',
    '1589069 1589070 1589071 1589072'), 0, 0, '', '', '', 0,
    'within<=10', 10, 1,
    'WCME: Contagious: damage over time from diseases within 10 yards'),
(83674, 0, 250, 'damage', '', 32, 0, '', CONCAT(
    '3674 3675 63668 63669 63670 63671 63672 1103674 1163668 1163669 1163670 1163671 1163672 1203674'), '', 0,
    '', 10, 1,
    'WCME: Shadow Arsenal: Shadow damage on a target with your Black Arrow'),
(83674, 0, 251, 'damage', '', 32, 0, '', '760187 2110187', '', 0,
    CONCAT(
    'target_lacks:3674|3675|63668|63669|63670|63671|63672|1103674|1163668|1163669|1163670|',
    '1163671|1163672|1203674'), 5, 1,
    'WCME: Shadow Arsenal: Shadow damage on a target with your Gloomblade');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ModifierSpellID` = 979293;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(1010710, 979293, 979294);

DELETE FROM `spell_bonus_data` WHERE `entry` = 979294;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979294, 0.06435, 0, 0.13, 0, 'WCME: Circle of Healing (Repentant Reconciliation), shares of the talent''s circle');

-- Heroic Entrance: its damage bonus used a modifier kind the core ignores.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 949395 AND `rule` = 250;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(949395, 2, 250, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 20, 1,
    'WCME: Heroic Entrance: Heroic Leap deals 100 percent more to monsters, with the effect for all'),
(949395, 1, 250, 'damage', '', 0, 1, '', '', '', 0, '', 0, 1,
    'WCME: Heroic Entrance: Heroic Leap deals 80 percent more to everyone');
