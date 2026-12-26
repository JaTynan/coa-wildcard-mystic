-- Nine enchants do what their text says (26 Dec 2026): rows for patches/I3-nine-scripted-enchants.ps1.
-- Razor Claws, Syndicate Sniper Shot, Loa's Assault, Paratrooper, Battle Fervor, Tidecaller, Consumed by Fire, Twilight
-- Paragon, Seething Flames; and Frost Bomb's 4 sec on players. Helper auras 1195003 to 1195008 come with their enchant.
-- Safe to run again. Tried on the test server, not tested in game. Needs the server build.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 985230), ('spell_dbc', 1195003), ('spell_dbc', 1195004), ('spell_dbc', 1195005),
    ('spell_dbc', 1195006), ('spell_dbc', 1195007), ('spell_dbc', 1195008), ('spell_proc', 84459), ('spell_proc',
    277553), ('spell_proc', 414080), ('spell_proc', 852449), ('spell_proc', 902146), ('spell_proc', 956445),
    ('spell_proc', 982890), ('spell_proc', 990109), ('spell_proc', 1195005), ('spell_proc', 1195006), ('spell_proc',
    1195008);

DELETE FROM `spell_dbc` WHERE `ID` IN
    (1195003, 1195004, 1195005, 1195006, 1195007, 1195008);
INSERT INTO `spell_dbc` VALUES
(1195003, 0, 0, 0, 0, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 0, 0, 0, 0.0, 0.0, 0.0, 2000, 25, 100, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 4, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 8, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 2048, 0, 0, 0, 0, 0, 2048, 0, 0, 6022, 0, 0, 'Razor Claws', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195004, 0, 0, 0, 0, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, -33, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Razor Claws', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195005, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Tidecaller', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195006, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Twilight Paragon', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195007, 0, 0, 0, 0, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1000, 100, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 107, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 1048576, 64, 0, 1048576, 64, 0, 0, 0, 0, 0, 6022, 0, 0, 'Paragon of Darkness', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195008, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Seething Flames', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN
    (990109, 982890, 852449, 277553, 902146, 956445, 84459, 1195005, 414080, 1195006, 1195008);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(990109, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x5, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(982890, 0, 0, 0x0, 0x0, 0x0, 0x100, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 8000, 0),
(852449, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(277553, 0, 9, 0x0, 0x0, 0x1000000, 0x1110, 0x7, 0x4, 0x0, 0x8, 0, 0, 100, 0, 1),
(902146, 0, 4, 0x200000, 0x0, 0x0, 0x10, 0x7, 0x4, 0x0, 0x8, 0, 0, 100, 0, 1),
(956445, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x3, 0x0, 0x2, 0, 0, 100, 0, 0),
(84459, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(1195005, 0, 0, 0x0, 0x0, 0x0, 0x44400, 0x7, 0x3, 0x0, 0x2, 0, 0, 100, 0, 0),
(414080, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x7, 0x3, 0x0, 0x2, 0, 0, 100, 0, 0),
(1195006, 0, 0, 0x0, 0x0, 0x0, 0x50000, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(1195008, 0, 0, 0x0, 0x0, 0x0, 0x250100, 0x7, 0x3, 0x0, 0x2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_razor_claws_wounds' AND `spell_id` IN
    (990109);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(990109, 'spell_wcme_razor_claws_wounds');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_sniper_training_gained' AND `spell_id` IN
    (64418, 64419, 64420, 1164418, 1164419, 1164420);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(64418, 'spell_wcme_sniper_training_gained'),
(64419, 'spell_wcme_sniper_training_gained'),
(64420, 'spell_wcme_sniper_training_gained'),
(1164418, 'spell_wcme_sniper_training_gained'),
(1164419, 'spell_wcme_sniper_training_gained'),
(1164420, 'spell_wcme_sniper_training_gained');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_syndicate_sniper' AND `spell_id` IN
    (982890);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(982890, 'spell_wcme_syndicate_sniper');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_syndicate_sniper_hit' AND `spell_id` IN
    (1588673, 1588674, 1588675, 1588676, 1588677, 1588678, 1588679, 1588680, 1588681, 1588682);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1588673, 'spell_wcme_syndicate_sniper_hit'),
(1588674, 'spell_wcme_syndicate_sniper_hit'),
(1588675, 'spell_wcme_syndicate_sniper_hit'),
(1588676, 'spell_wcme_syndicate_sniper_hit'),
(1588677, 'spell_wcme_syndicate_sniper_hit'),
(1588678, 'spell_wcme_syndicate_sniper_hit'),
(1588679, 'spell_wcme_syndicate_sniper_hit'),
(1588680, 'spell_wcme_syndicate_sniper_hit'),
(1588681, 'spell_wcme_syndicate_sniper_hit'),
(1588682, 'spell_wcme_syndicate_sniper_hit');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_loas_assault' AND `spell_id` IN
    (852449);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(852449, 'spell_wcme_loas_assault');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_paratrooper' AND `spell_id` IN
    (956445);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(956445, 'spell_wcme_paratrooper');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_orbital_arrows' AND `spell_id` IN
    (997027);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(997027, 'spell_wcme_orbital_arrows');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_battle_fervor' AND `spell_id` IN
    (84459);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(84459, 'spell_wcme_battle_fervor');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_crushing_impact' AND `spell_id` IN
    (983855);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983855, 'spell_wcme_crushing_impact');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_tidecaller' AND `spell_id` IN
    (1195005);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1195005, 'spell_wcme_tidecaller');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_consumed_by_fire' AND `spell_id` IN
    (414080);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(414080, 'spell_wcme_consumed_by_fire');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_consumed_by_fire_potency' AND `spell_id` IN
    (47383, 54274, 54276, 54277, 71162, 71165, 276083, 901085, 984094, 1147383, 1154274, 1154276, 1154277, 1171162,
    1171165, 1247383, 1254274, 1254276, 1254277, 1271162, 1271165, 1576331, 1576332, 1576333, 1576360, 1576362);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(47383, 'spell_wcme_consumed_by_fire_potency'),
(54274, 'spell_wcme_consumed_by_fire_potency'),
(54276, 'spell_wcme_consumed_by_fire_potency'),
(54277, 'spell_wcme_consumed_by_fire_potency'),
(71162, 'spell_wcme_consumed_by_fire_potency'),
(71165, 'spell_wcme_consumed_by_fire_potency'),
(276083, 'spell_wcme_consumed_by_fire_potency'),
(901085, 'spell_wcme_consumed_by_fire_potency'),
(984094, 'spell_wcme_consumed_by_fire_potency'),
(1147383, 'spell_wcme_consumed_by_fire_potency'),
(1154274, 'spell_wcme_consumed_by_fire_potency'),
(1154276, 'spell_wcme_consumed_by_fire_potency'),
(1154277, 'spell_wcme_consumed_by_fire_potency'),
(1171162, 'spell_wcme_consumed_by_fire_potency'),
(1171165, 'spell_wcme_consumed_by_fire_potency'),
(1247383, 'spell_wcme_consumed_by_fire_potency'),
(1254274, 'spell_wcme_consumed_by_fire_potency'),
(1254276, 'spell_wcme_consumed_by_fire_potency'),
(1254277, 'spell_wcme_consumed_by_fire_potency'),
(1271162, 'spell_wcme_consumed_by_fire_potency'),
(1271165, 'spell_wcme_consumed_by_fire_potency'),
(1576331, 'spell_wcme_consumed_by_fire_potency'),
(1576332, 'spell_wcme_consumed_by_fire_potency'),
(1576333, 'spell_wcme_consumed_by_fire_potency'),
(1576360, 'spell_wcme_consumed_by_fire_potency'),
(1576362, 'spell_wcme_consumed_by_fire_potency');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_dark_paragon' AND `spell_id` IN
    (1195006);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1195006, 'spell_wcme_dark_paragon');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_dark_paragon_torment' AND `spell_id` IN
    (1572532);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1572532, 'spell_wcme_dark_paragon_torment');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_dark_paragon_backlash' AND `spell_id` IN
    (32409, 1132409);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(32409, 'spell_wcme_dark_paragon_backlash'),
(1132409, 'spell_wcme_dark_paragon_backlash');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_frost_bomb_on_player' AND `spell_id` IN
    (1569556, 1569560, 1569561, 1569562, 1569563, 1569564, 1569565);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1569556, 'spell_wcme_frost_bomb_on_player'),
(1569560, 'spell_wcme_frost_bomb_on_player'),
(1569561, 'spell_wcme_frost_bomb_on_player'),
(1569562, 'spell_wcme_frost_bomb_on_player'),
(1569563, 'spell_wcme_frost_bomb_on_player'),
(1569564, 'spell_wcme_frost_bomb_on_player'),
(1569565, 'spell_wcme_frost_bomb_on_player');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_chimeric_fire' AND `spell_id` IN
    (1195008);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1195008, 'spell_wcme_chimeric_fire');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_seething_arcane_shot' AND `spell_id` IN
    (3044, 14281, 14282, 14283, 14284, 14285, 14286, 14287, 27019, 34829, 35401, 36293, 36609, 36623, 38807, 49044,
    49045, 51742, 982140, 982184, 1103044, 1114281, 1114282, 1114283, 1114284, 1114285, 1114286, 1114287, 1127019,
    1134829, 1135401, 1136293, 1136609, 1136623, 1138807, 1149044, 1149045, 1151742);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(3044, 'spell_wcme_seething_arcane_shot'),
(14281, 'spell_wcme_seething_arcane_shot'),
(14282, 'spell_wcme_seething_arcane_shot'),
(14283, 'spell_wcme_seething_arcane_shot'),
(14284, 'spell_wcme_seething_arcane_shot'),
(14285, 'spell_wcme_seething_arcane_shot'),
(14286, 'spell_wcme_seething_arcane_shot'),
(14287, 'spell_wcme_seething_arcane_shot'),
(27019, 'spell_wcme_seething_arcane_shot'),
(34829, 'spell_wcme_seething_arcane_shot'),
(35401, 'spell_wcme_seething_arcane_shot'),
(36293, 'spell_wcme_seething_arcane_shot'),
(36609, 'spell_wcme_seething_arcane_shot'),
(36623, 'spell_wcme_seething_arcane_shot'),
(38807, 'spell_wcme_seething_arcane_shot'),
(49044, 'spell_wcme_seething_arcane_shot'),
(49045, 'spell_wcme_seething_arcane_shot'),
(51742, 'spell_wcme_seething_arcane_shot'),
(982140, 'spell_wcme_seething_arcane_shot'),
(982184, 'spell_wcme_seething_arcane_shot'),
(1103044, 'spell_wcme_seething_arcane_shot'),
(1114281, 'spell_wcme_seething_arcane_shot'),
(1114282, 'spell_wcme_seething_arcane_shot'),
(1114283, 'spell_wcme_seething_arcane_shot'),
(1114284, 'spell_wcme_seething_arcane_shot'),
(1114285, 'spell_wcme_seething_arcane_shot'),
(1114286, 'spell_wcme_seething_arcane_shot'),
(1114287, 'spell_wcme_seething_arcane_shot'),
(1127019, 'spell_wcme_seething_arcane_shot'),
(1134829, 'spell_wcme_seething_arcane_shot'),
(1135401, 'spell_wcme_seething_arcane_shot'),
(1136293, 'spell_wcme_seething_arcane_shot'),
(1136609, 'spell_wcme_seething_arcane_shot'),
(1136623, 'spell_wcme_seething_arcane_shot'),
(1138807, 'spell_wcme_seething_arcane_shot'),
(1149044, 'spell_wcme_seething_arcane_shot'),
(1149045, 'spell_wcme_seething_arcane_shot'),
(1151742, 'spell_wcme_seething_arcane_shot');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_chimeric_fire_shot' AND `spell_id` IN
    (53209, 1153209, 1253209);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(53209, 'spell_wcme_chimeric_fire_shot'),
(1153209, 'spell_wcme_chimeric_fire_shot'),
(1253209, 'spell_wcme_chimeric_fire_shot');

DELETE FROM `wcme_against_bonus` WHERE `spell` IN
    (277553, 414084);
INSERT INTO `wcme_against_bonus` (`spell`, `effect`, `spells`, `used_up_ms`, `comment`) VALUES
(277553, 1, '', 0, 'Echo of Windreaver, players'),
(414084, 1, '', 0, 'Gul''dan''s Chosen, Soul Fire against players');

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_effect` IN
    (1195003, 1195004, 990115, 990109, 1195005, 1195006, 1195007, 1195008);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(977817, 1195003, 2, 'WCME: Razor Claws: Tiger''s Fury doubled and 2 sec longer, a quarter of attack power for Claw'),
(977817, 1195004, 2, 'WCME: Razor Claws: Bloodthirst''s global cooldown 33% shorter'),
(977817, 990115, 2, 'WCME: Razor Claws: Bloody Claws'),
(977817, 990109, 2, 'WCME: Razor Claws: Traumatic Wounds'),
(954074, 1195005, 2, 'WCME: Tidecaller: Healing Rain, Rejuvenation and heals over time'),
(1572527, 1195006, 2, 'WCME: Twilight Paragon: Shadow Word: Death and Paragon of Darkness'),
(1572531, 1195007, 2, 'WCME: Paragon of Darkness: Mind Flay and Mind Sear get a tick more and no pushback'),
(84515, 1195008, 2, 'WCME: Seething Flames: Flame Shot and Chimeric Fire');

DELETE FROM `spell_bonus_data` WHERE `entry` = 985230;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(985230, 0, 0, 0.3, 0, 'WCME: Flame Shot (its own text)');

-- Battle Fervor carries out its own text now, so the link to its twin (file 004) goes.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 84459 AND `spell_effect` = 270704 AND `type` = 2;

DELETE FROM `wcme_enchant_swap` WHERE `enchant_spell` IN (84459);
INSERT INTO `wcme_enchant_swap` (`enchant_spell`, `original`, `replacement`, `comment`) VALUES
(84459, 0, 983854, 'Battle Fervor: teaches Battle Charge, at your rank');
