-- Enchants that need scripts of their own, and single repairs (26 Dec 2026). Each of the first fourteen had abilities and
-- buffs in the client data that nothing on the server handed out: Knight of the Eclipse, Wind Rager, Thunder Slam, Thermal
-- Void, Dawn of the Second Day, Curse of Arugal, Ice Barrage, Ice Lash, Cryotherapist, Wave of Despair, Seed of Life, Flow
-- of Life, Ragefire Nova and Fire Watch. Their replacements come at the rank for your level (wcme_enchant_swap with rank
-- chains); helper auras 1194991-1195002 come and go with their enchant.
-- Single repairs: Elemental Lord's Shocks against players (990276-990278), Endless Flurry's own helper (1195002, so that
-- Blade Vortex keeps 5 sec), and the shares of spell power and attack power that Scattered Burst, Starburst and Seething
-- Flames state.
-- Needs patches/I1-scripted-enchants.ps1; without it most of the fourteen only give their replacement abilities.
-- Safe to run again. Replayed on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('aura_link', 978232), ('aura_link', 982806), ('core_script', 978955), ('core_script', 983985), ('core_script',
    984421), ('core_script', 1194991), ('core_script', 1194992), ('core_script', 1194995), ('core_script', 1194999),
    ('core_script', 1195000), ('core_script', 1589925), ('spell_bonus_data', 84758), ('spell_bonus_data', 283450),
    ('spell_bonus_data', 284223), ('spell_bonus_data', 878939), ('spell_bonus_data', 966753), ('spell_bonus_data',
    978617), ('spell_bonus_data', 978623), ('spell_bonus_data', 978826), ('spell_bonus_data', 978840),
    ('spell_bonus_data', 978946), ('spell_bonus_data', 978947), ('spell_bonus_data', 978956), ('spell_bonus_data',
    978959), ('spell_bonus_data', 978960), ('spell_bonus_data', 978961), ('spell_bonus_data', 978962),
    ('spell_bonus_data', 978963), ('spell_bonus_data', 978964), ('spell_bonus_data', 978965), ('spell_bonus_data',
    978966), ('spell_bonus_data', 978967), ('spell_bonus_data', 978968), ('spell_bonus_data', 978969),
    ('spell_bonus_data', 978992), ('spell_bonus_data', 978993), ('spell_bonus_data', 978994), ('spell_bonus_data',
    978995), ('spell_bonus_data', 978996), ('spell_bonus_data', 978997), ('spell_bonus_data', 978998),
    ('spell_bonus_data', 979913), ('spell_bonus_data', 979914), ('spell_bonus_data', 979915), ('spell_bonus_data',
    979916), ('spell_bonus_data', 979917), ('spell_bonus_data', 979918), ('spell_bonus_data', 979919),
    ('spell_bonus_data', 979927), ('spell_bonus_data', 979928), ('spell_bonus_data', 979929), ('spell_bonus_data',
    979930), ('spell_bonus_data', 979931), ('spell_bonus_data', 979932), ('spell_bonus_data', 979933),
    ('spell_bonus_data', 979934), ('spell_bonus_data', 979935), ('spell_bonus_data', 979936), ('spell_bonus_data',
    979937), ('spell_bonus_data', 979938), ('spell_bonus_data', 979939), ('spell_bonus_data', 979940),
    ('spell_bonus_data', 982812), ('spell_bonus_data', 983983), ('spell_bonus_data', 983984), ('spell_bonus_data',
    984073), ('spell_bonus_data', 984074), ('spell_bonus_data', 984075), ('spell_bonus_data', 984076),
    ('spell_bonus_data', 984083), ('spell_bonus_data', 984084), ('spell_bonus_data', 984085), ('spell_bonus_data',
    984086), ('spell_bonus_data', 984433), ('spell_bonus_data', 1586143), ('spell_bonus_data', 1586144),
    ('spell_bonus_data', 1586145), ('spell_bonus_data', 1586146), ('spell_bonus_data', 1586147),
    ('spell_bonus_data', 1586148), ('spell_bonus_data', 1586149), ('spell_dbc', 1194991), ('spell_dbc', 1194992),
    ('spell_dbc', 1194993), ('spell_dbc', 1194994), ('spell_dbc', 1194995), ('spell_dbc', 1194996), ('spell_dbc',
    1194997), ('spell_dbc', 1194998), ('spell_dbc', 1194999), ('spell_dbc', 1195000), ('spell_dbc', 1195001),
    ('spell_dbc', 1195002), ('spell_proc', 92753), ('spell_proc', 860105), ('spell_proc', 978621), ('spell_proc',
    978622), ('spell_proc', 978955), ('spell_proc', 979022), ('spell_proc', 982813), ('spell_proc', 983753),
    ('spell_proc', 983951), ('spell_proc', 983985), ('spell_proc', 984112), ('spell_proc', 984421), ('spell_proc',
    990180), ('spell_proc', 1194991), ('spell_proc', 1194992), ('spell_proc', 1194993), ('spell_proc', 1194995),
    ('spell_proc', 1194999), ('spell_proc', 1195000), ('spell_proc', 1195001), ('spell_ranks', 860103),
    ('spell_ranks', 978617), ('spell_ranks', 978618), ('spell_ranks', 978823), ('spell_ranks', 978826),
    ('spell_ranks', 978945), ('spell_ranks', 982851), ('spell_ranks', 983740), ('spell_ranks', 983982),
    ('spell_ranks', 990171), ('spell_ranks', 1586136);

DELETE FROM `spell_dbc` WHERE `ID` IN
    (1194991, 1194992, 1194993, 1194994, 1194995, 1194996, 1194997, 1194998, 1194999, 1195000, 1195001, 1195002);
INSERT INTO `spell_dbc` VALUES
(1194991, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 4, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Knight of the Eclipse', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194992, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 4, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Wind Rager', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194993, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Wind Rager', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194994, 0, 0, 0, 0, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, -8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 79, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Titan''s Grip', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194995, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 4, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Thunder Slam', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194996, 0, 0, 0, 0, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 286, 316, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 33587200, 1024, 0, 33587200, 1024, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Worgen Form', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194997, 0, 0, 0, 0, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 0, 0, 0, 0.0, 0.0, 0.0, -100, -100, 40, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 10, 14, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 268435456, 0, 0, 268435456, 0, 0, 268435456, 0, 0, 0, 0, 6022, 0, 0, 'Frostflame Shock!', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194998, 0, 0, 0, 0, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 100, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Ice Lash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194999, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 4, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Cryotherapist', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195000, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 4, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Fire Watch', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195001, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Fire Watch', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1195002, 0, 0, 0, 0, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 165, 165, 0, 0, 0, 0, 0.0, 0.0, 0.0, -2000, -2000, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 13877, 1113877, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Endless Flurry', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN
    (1194991, 979022, 978621, 978622, 1194992, 983985, 1194993, 1194995, 984112, 983753, 983951, 982813, 984421,
    990180, 860105, 1194999, 92753, 1195000, 1195001, 978955);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1194991, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(979022, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x4, 0x0, 0x8, 0, 0, 100, 0, 1),
(978621, 0, 7, 0x1, 0x0, 0x80000, 0x10000, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 1),
(978622, 0, 7, 0x4, 0x0, 0x80000, 0x10000, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 1),
(1194992, 0, 0, 0x0, 0x0, 0x0, 0x4510, 0x7, 0x3, 0x0, 0x2, 0, 0, 100, 0, 0),
(983985, 0, 0, 0x0, 0x0, 0x0, 0x110, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(1194993, 0, 11, 0x0, 0x10, 0x0, 0x10, 0x1, 0x2, 0x2, 0x2, 0, 0, 100, 0, 0),
(1194995, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x3, 0x0, 0x2, 0, 0, 100, 0, 0),
(984112, 0, 0, 0x0, 0x0, 0x0, 0x222a8, 0x1, 0x2, 0x0, 0x12, 0, 0, 100, 0, 0),
(983753, 16, 0, 0x0, 0x0, 0x0, 0x15550, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(983951, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(982813, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(984421, 0, 0, 0x0, 0x0, 0x0, 0x10110, 0x7, 0x2, 0x0, 0x2, 0, 0, 100, 0, 3),
(990180, 0, 11, 0x10000000, 0x0, 0x0, 0x10000, 0x7, 0x4, 0x0, 0x2, 0, 0, 100, 0, 1),
(860105, 0, 11, 0x0, 0x0, 0x4, 0x10, 0x7, 0x4, 0x0, 0x2, 0, 0, 100, 0, 1),
(1194999, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x3, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(92753, 0, 6, 0x1a00, 0x0, 0x0, 0x15550, 0x7, 0x4, 0x0, 0x2, 0, 0, 100, 0, 0),
(1195000, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(1195001, 0, 0, 0x0, 0x0, 0x0, 0x15554, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(978955, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_ascension_mystic_enchant_proc' AND `spell_id` IN
    (1194991, 1194992, 983985, 1194995, 984421, 1194999, 1195000, 978955, 1589925);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1194991, 'spell_ascension_mystic_enchant_proc'),
(1194992, 'spell_ascension_mystic_enchant_proc'),
(983985, 'spell_ascension_mystic_enchant_proc'),
(1194995, 'spell_ascension_mystic_enchant_proc'),
(984421, 'spell_ascension_mystic_enchant_proc'),
(1194999, 'spell_ascension_mystic_enchant_proc'),
(1195000, 'spell_ascension_mystic_enchant_proc'),
(978955, 'spell_ascension_mystic_enchant_proc'),
(1589925, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_knight_solar_strike' AND `spell_id` IN
    (978618, 978970, 978971, 978972, 978973, 978975, 978976, 978977, 978978, 978979, 978980, 978981, 300175);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(978618, 'spell_wcme_knight_solar_strike'),
(978970, 'spell_wcme_knight_solar_strike'),
(978971, 'spell_wcme_knight_solar_strike'),
(978972, 'spell_wcme_knight_solar_strike'),
(978973, 'spell_wcme_knight_solar_strike'),
(978975, 'spell_wcme_knight_solar_strike'),
(978976, 'spell_wcme_knight_solar_strike'),
(978977, 'spell_wcme_knight_solar_strike'),
(978978, 'spell_wcme_knight_solar_strike'),
(978979, 'spell_wcme_knight_solar_strike'),
(978980, 'spell_wcme_knight_solar_strike'),
(978981, 'spell_wcme_knight_solar_strike'),
(300175, 'spell_wcme_knight_solar_strike');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_knightfall_star' AND `spell_id` IN
    (50288, 50393, 50394, 53191, 53194, 53195);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(50288, 'spell_wcme_knightfall_star'),
(50393, 'spell_wcme_knightfall_star'),
(50394, 'spell_wcme_knightfall_star'),
(53191, 'spell_wcme_knightfall_star'),
(53194, 'spell_wcme_knightfall_star'),
(53195, 'spell_wcme_knightfall_star');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_rising_winds' AND `spell_id` IN
    (978938);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(978938, 'spell_wcme_rising_winds');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_doom_winds' AND `spell_id` IN
    (983974);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983974, 'spell_wcme_doom_winds');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_uses_buff' AND `spell_id` IN
    (983982, 984046, 984047, 984048, 984049, 978826, 978992, 978993, 978994, 978995, 978996, 978997, 978998, 978823,
    979073, 979074, 979075, 979076, 979077, 979078, 979079, 983740, 983741, 983742, 983744, 983745, 983746, 983747,
    983952);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983982, 'spell_wcme_uses_buff'),
(984046, 'spell_wcme_uses_buff'),
(984047, 'spell_wcme_uses_buff'),
(984048, 'spell_wcme_uses_buff'),
(984049, 'spell_wcme_uses_buff'),
(978826, 'spell_wcme_uses_buff'),
(978992, 'spell_wcme_uses_buff'),
(978993, 'spell_wcme_uses_buff'),
(978994, 'spell_wcme_uses_buff'),
(978995, 'spell_wcme_uses_buff'),
(978996, 'spell_wcme_uses_buff'),
(978997, 'spell_wcme_uses_buff'),
(978998, 'spell_wcme_uses_buff'),
(978823, 'spell_wcme_uses_buff'),
(979073, 'spell_wcme_uses_buff'),
(979074, 'spell_wcme_uses_buff'),
(979075, 'spell_wcme_uses_buff'),
(979076, 'spell_wcme_uses_buff'),
(979077, 'spell_wcme_uses_buff'),
(979078, 'spell_wcme_uses_buff'),
(979079, 'spell_wcme_uses_buff'),
(983740, 'spell_wcme_uses_buff'),
(983741, 'spell_wcme_uses_buff'),
(983742, 'spell_wcme_uses_buff'),
(983744, 'spell_wcme_uses_buff'),
(983745, 'spell_wcme_uses_buff'),
(983746, 'spell_wcme_uses_buff'),
(983747, 'spell_wcme_uses_buff'),
(983952, 'spell_wcme_uses_buff');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_enchant_action' AND `spell_id` IN
    (1194993, 983753, 982813, 1195001);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1194993, 'spell_wcme_enchant_action'),
(983753, 'spell_wcme_enchant_action'),
(982813, 'spell_wcme_enchant_action'),
(1195001, 'spell_wcme_enchant_action');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_storm_blade' AND `spell_id` IN
    (978822, 983955);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(978822, 'spell_wcme_storm_blade'),
(983955, 'spell_wcme_storm_blade');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_second_sunrise_gain' AND `spell_id` IN
    (53672, 54149, 1153672, 1154149, 1253672, 1254149);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(53672, 'spell_wcme_second_sunrise_gain'),
(54149, 'spell_wcme_second_sunrise_gain'),
(1153672, 'spell_wcme_second_sunrise_gain'),
(1154149, 'spell_wcme_second_sunrise_gain'),
(1253672, 'spell_wcme_second_sunrise_gain'),
(1254149, 'spell_wcme_second_sunrise_gain');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_second_sunrise' AND `spell_id` IN
    (983951);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983951, 'spell_wcme_second_sunrise');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b59a_light_of_dawn' AND `spell_id` IN
    (983952);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983952, 'spell_wcme_b59a_light_of_dawn');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_goldrinns_focus' AND `spell_id` IN
    (982810);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(982810, 'spell_wcme_goldrinns_focus');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_frostflame_ready' AND `spell_id` IN
    (57761, 1157761, 1257761);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(57761, 'spell_wcme_frostflame_ready'),
(1157761, 'spell_wcme_frostflame_ready'),
(1257761, 'spell_wcme_frostflame_ready');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_fifth_icicle' AND `spell_id` IN
    (985158);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(985158, 'spell_wcme_fifth_icicle');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_frostflame_used' AND `spell_id` IN
    (990180);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(990180, 'spell_wcme_frostflame_used');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_ice_lash_strike' AND `spell_id` IN
    (860103, 860106, 860107, 860108, 860109, 860110, 860111, 860112);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(860103, 'spell_wcme_ice_lash_strike'),
(860106, 'spell_wcme_ice_lash_strike'),
(860107, 'spell_wcme_ice_lash_strike'),
(860108, 'spell_wcme_ice_lash_strike'),
(860109, 'spell_wcme_ice_lash_strike'),
(860110, 'spell_wcme_ice_lash_strike'),
(860111, 'spell_wcme_ice_lash_strike'),
(860112, 'spell_wcme_ice_lash_strike');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_ice_crash' AND `spell_id` IN
    (860105);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(860105, 'spell_wcme_ice_crash');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_spirit_frost' AND `spell_id` IN
    (92753);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(92753, 'spell_wcme_spirit_frost');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_icy_penance_end' AND `spell_id` IN
    (92754, 92755, 92756, 92757);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(92754, 'spell_wcme_icy_penance_end'),
(92755, 'spell_wcme_icy_penance_end'),
(92756, 'spell_wcme_icy_penance_end'),
(92757, 'spell_wcme_icy_penance_end');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_frozen_light' AND `spell_id` IN
    (92758, 92759, 92760, 92761);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(92758, 'spell_wcme_frozen_light'),
(92759, 'spell_wcme_frozen_light'),
(92760, 'spell_wcme_frozen_light'),
(92761, 'spell_wcme_frozen_light');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_wave_of_despair' AND `spell_id` IN
    (901047);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(901047, 'spell_wcme_wave_of_despair');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_bloom' AND `spell_id` IN
    (965939);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(965939, 'spell_wcme_bloom');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_bloom_heal' AND `spell_id` IN
    (966753);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(966753, 'spell_wcme_bloom_heal');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_flow_of_life' AND `spell_id` IN
    (1586143, 1586144, 1586145, 1586146, 1586147, 1586148, 1586149);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1586143, 'spell_wcme_flow_of_life'),
(1586144, 'spell_wcme_flow_of_life'),
(1586145, 'spell_wcme_flow_of_life'),
(1586146, 'spell_wcme_flow_of_life'),
(1586147, 'spell_wcme_flow_of_life'),
(1586148, 'spell_wcme_flow_of_life'),
(1586149, 'spell_wcme_flow_of_life');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_explosive_charge' AND `spell_id` IN
    (978956);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(978956, 'spell_wcme_explosive_charge');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_explosive_charge_splash' AND `spell_id` IN
    (274478);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(274478, 'spell_wcme_explosive_charge_splash');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_fingers_not_from_frost_blast' AND `spell_id` IN
    (44543, 44545, 1144543, 1144545, 1244543, 1244545);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(44543, 'spell_wcme_fingers_not_from_frost_blast'),
(44545, 'spell_wcme_fingers_not_from_frost_blast'),
(1144543, 'spell_wcme_fingers_not_from_frost_blast'),
(1144545, 'spell_wcme_fingers_not_from_frost_blast'),
(1244543, 'spell_wcme_fingers_not_from_frost_blast'),
(1244545, 'spell_wcme_fingers_not_from_frost_blast');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN
    (1194991, 1194992, 1194995, 1194999, 1195000, 1589925, 978955, 983985, 984421);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1194991, 0, 0, 'direct_damage', 0, '978617 978959 978960 978961 978962 978963 978964 978965 978966 978967 978968 978969 300176', 100, 0,
    '', '', '', '',
    '979022', 0, 0, 'WCME: Knight of the Eclipse: Eclipse Strike speeds up the next Wrath, Starfire or Starsurge'),
(1194991, 1, 0, 'direct_damage', 0, '978617 978959 978960 978961 978962 978963 978964 978965 978966 978967 978968 978969 300176', 100, 0,
    '48517 1148517', '', '', '',
    '978621', 0, 0, 'WCME: Knight of the Eclipse: Solar Knight during Eclipse (Solar)'),
(1194991, 1, 1, 'direct_damage', 0, '978617 978959 978960 978961 978962 978963 978964 978965 978966 978967 978968 978969 300176', 100, 0,
    '48518 1148518', '', '', '',
    '978622', 0, 0, 'WCME: Knight of the Eclipse: Lunar Knight during Eclipse (Lunar)'),
(1194992, 0, 0, 'cast', 0, '1680 254149 254150 982154 1101680 1101681 1144949 1150622 1250622', 100, 0,
    '', '', '', '',
    '978938', 0, 0, 'WCME: Wind Rager: Whirlwind gives two Rising Winds'),
(1194992, 1, 0, 'cast', 0, '1680 254149 254150 982154 1101680 1101681 1144949 1150622 1250622', 100, 0,
    '', '', '', '',
    '978938', 0, 0, 'WCME: Wind Rager: Whirlwind gives two Rising Winds'),
(1194992, 2, 0, 'direct_damage', 0, CONCAT(
    '978946 979927 979928 979929 979930 979931 979932 979933 978947 979934 979935 979936 979937 979938 979939 ',
    '979940 983983 984073 984074 984075 984076 983984 984083 984084 984085 984086'), 100, 0,
    '', '', '', '',
    '978938', 0, 0, 'WCME: Wind Rager: each hit of Wind Strike and Hurricane Strike gives one'),
(983985, 0, 0, 'direct_damage', 1, '', 10, 0,
    '', '', '', '',
    '', 0, 0, 'WCME: Wind Rager: direct Physical damage has a chance to give Calm Before the Storm'),
(1194995, 0, 0, 'cast', 0, CONCAT(
    '403 421 487 492 493 529 548 915 930 943 2860 6041 10391 10392 10605 15207 15208 25439 25442 25448 25449 ',
    '49237 49238 49270 49271 54843 57781 59199 60009 71934 142490 369841 982179 983450 983451 983452 983453 ',
    '983454 983455 983456 983457 983458 983459 983460 983461 983462 983463 992690 1100403 1100421 1100422 ',
    '1100529 1100548 1100915 1100930 1100943 1102860 1106041 1110391 1110392 1110605 1115207 1115208 1125439 ',
    '1125442 1125448 1125449 1137661 1145284 1145286 1145287 1145288 1145289 1145290 1145291 1145292 1145293 ',
    '1145294 1145295 1145296 1145297 1145298 1145299 1145300 1145301 1145302 1145303 1149237 1149238 1149239 ',
    '1149240 1149268 1149269 1149270 1149271 1154843 1157781 1159199 1160009 1171934 1400921 1401430 1415708 ',
    '9931083 9931085'), 100, 0,
    '', '', '', '',
    '978822', 0, 0, 'WCME: Thunder Slam: Lightning Bolt and Chain Lightning give Storm Blade'),
(1194995, 1, 0, 'direct_damage', 0, '978840 979913 979914 979915 979916 979917 979918 979919', 100, 0,
    '', '', '', '',
    '983771', 0, 0, 'WCME: Thunder Slam: Lightning Blade strengthens the next ones'),
(984421, 0, 0, 'hit', 0, CONCAT(
    '1079 1080 1081 9492 9493 9752 9894 9896 22568 22570 22827 22828 22829 24248 27008 27557 31018 48576 ',
    '48577 49799 49800 49802 300905 300906 300907 901762 1101079 1109492 1109493 1109752 1109894 1109896 ',
    '1122568 1122570 1122827 1122828 1122829 1124248 1127008 1127557 1131018 1148576 1148577 1149799 1149800 ',
    '1149802'), 100, 0,
    '', '', '', '',
    '', 0, 0, 'WCME: Curse of Arugal: the next three finishing moves deal extra Shadow damage'),
(1194999, 0, 0, 'direct_damage', 0, CONCAT(
    '116 205 837 7322 8406 8407 8408 10179 10180 10181 13439 25304 27071 27072 30455 30483 30484 38697 42841 ',
    '42842 42913 42914 43571 80230 93042 100364 152249 300908 300909 379600 801245 801247 967701 975270 ',
    '975271 978524 984997 985540 992916 997453 1002015 1007118 1100116 1100205 1100837 1107322 1108406 ',
    '1108407 1108408 1110179 1110180 1110181 1113439 1125304 1127071 1127072 1130455 1130456 1130457 1138697 ',
    '1142841 1142842 1142913 1142914 1142915 1142916 1143571 1410681 10010180'), 100, 0,
    '', '', '', '',
    '92753', 0, 0, 'WCME: Cryotherapist: Frostbolt and Ice Lance give Spirit Frost'),
(1194999, 1, 0, 'direct_heal', 0, CONCAT(
    '596 620 635 639 647 996 1026 1042 2050 2052 2053 2054 2055 2060 2061 3472 6063 6064 9472 9473 9474 10328 ',
    '10329 10915 10916 10917 10960 10961 10963 10964 10965 17137 17138 17843 19750 19939 19940 19941 19942 ',
    '19943 22009 25210 25213 25233 25235 25292 25308 25314 25316 25903 25913 25914 25917 27135 27136 27137 ',
    '27175 27608 28809 29170 29564 30604 32546 32596 32597 32598 33074 34119 34861 34862 34863 34864 34865 ',
    '34866 35096 38580 38588 41378 42420 43431 43575 48062 48063 48070 48071 48072 48088 48089 48119 48120 ',
    '48781 48782 48784 48785 48820 48821 49306 49348 56331 56539 56919 57775 58053 60003 61965 62334 62442 ',
    '63760 71931 143095 144124 145885 145887 148132 148133 151542 159912 267001 277663 370446 371475 375483 ',
    '375484 378893 387263 454500 454501 500198 801637 817137 834861 908961 992312 992932 1100596 1100635 ',
    '1100639 1100647 1100996 1101026 1101042 1102050 1102052 1102053 1102054 1102055 1102060 1102061 1103472 ',
    '1106063 1106064 1109472 1109473 1109474 1110328 1110329 1110915 1110916 1110917 1110960 1110961 1110963 ',
    '1110964 1110965 1117137 1117138 1117843 1119750 1119939 1119940 1119941 1119942 1119943 1122009 1125210 ',
    '1125213 1125233 1125235 1125292 1125308 1125314 1125316 1125903 1125913 1125914 1127135 1127136 1127137 ',
    '1127175 1127608 1128809 1129170 1129564 1130604 1132546 1133074 1134119 1134861 1134863 1134864 1134865 ',
    '1134866 1135096 1138580 1138588 1141378 1142420 1143431 1143516 1143575 1148062 1148063 1148070 1148071 ',
    '1148072 1148088 1148089 1148119 1148120 1148781 1148782 1148784 1148785 1148820 1148821 1149306 1149348 ',
    '1156331 1156539 1156919 1157775 1158053 1160003 1161965 1162334 1162442 1163760 1171931 1234861 1402552 ',
    '1402553 1402554 1402555 1403972 1406563 1406564 1409973 1411417 1427635 10002055 10006063 10006064 ',
    '10009473 10017843'), 100, 0,
    '', '', '', '',
    '300024', 0, 0, 'WCME: Cryotherapist: direct Holy heals leave Lesser Frozen Light'),
(1194999, 2, 0, 'direct_heal', 0, CONCAT(
    '596 620 635 639 647 996 1026 1042 2050 2052 2053 2054 2055 2060 2061 3472 6063 6064 9472 9473 9474 10328 ',
    '10329 10915 10916 10917 10960 10961 10963 10964 10965 17137 17138 17843 19750 19939 19940 19941 19942 ',
    '19943 22009 25210 25213 25233 25235 25292 25308 25314 25316 25903 25913 25914 25917 27135 27136 27137 ',
    '27175 27608 28809 29170 29564 30604 32546 32596 32597 32598 33074 34119 34861 34862 34863 34864 34865 ',
    '34866 35096 38580 38588 41378 42420 43431 43575 48062 48063 48070 48071 48072 48088 48089 48119 48120 ',
    '48781 48782 48784 48785 48820 48821 49306 49348 56331 56539 56919 57775 58053 60003 61965 62334 62442 ',
    '63760 71931 143095 144124 145885 145887 148132 148133 151542 159912 267001 277663 370446 371475 375483 ',
    '375484 378893 387263 454500 454501 500198 801637 817137 834861 908961 992312 992932 1100596 1100635 ',
    '1100639 1100647 1100996 1101026 1101042 1102050 1102052 1102053 1102054 1102055 1102060 1102061 1103472 ',
    '1106063 1106064 1109472 1109473 1109474 1110328 1110329 1110915 1110916 1110917 1110960 1110961 1110963 ',
    '1110964 1110965 1117137 1117138 1117843 1119750 1119939 1119940 1119941 1119942 1119943 1122009 1125210 ',
    '1125213 1125233 1125235 1125292 1125308 1125314 1125316 1125903 1125913 1125914 1127135 1127136 1127137 ',
    '1127175 1127608 1128809 1129170 1129564 1130604 1132546 1133074 1134119 1134861 1134863 1134864 1134865 ',
    '1134866 1135096 1138580 1138588 1141378 1142420 1143431 1143516 1143575 1148062 1148063 1148070 1148071 ',
    '1148072 1148088 1148089 1148119 1148120 1148781 1148782 1148784 1148785 1148820 1148821 1149306 1149348 ',
    '1156331 1156539 1156919 1157775 1158053 1160003 1161965 1162334 1162442 1163760 1171931 1234861 1402552 ',
    '1402553 1402554 1402555 1403972 1406563 1406564 1409973 1411417 1427635 10002055 10006063 10006064 ',
    '10009473 10017843'), 100, 0,
    '', '', '', '',
    '92768', 0, 0, 'WCME: Cryotherapist: direct Holy heals give Fingers of Light'),
(1195000, 0, 0, 'direct_damage', 0, CONCAT(
    '32175 32539 32540 32541 32542 32543 32544 32545 60103 254098 255923 901605 1132175 1132176 1160103 ',
    '1232175 1232176 1260103 1578593 1578594'), 100, 200,
    '', '', '', '',
    '978613', 0, 0, 'WCME: Fire Watch: Stormstrike and Lava Lash give Exploding Storm'),
(1195000, 1, 0, 'direct_damage', 0, CONCAT(
    '32175 32539 32540 32541 32542 32543 32544 32545 60103 254098 255923 901605 1132175 1132176 1160103 ',
    '1232175 1232176 1260103 1578593 1578594'), 100, 200,
    '', '', '', '',
    '446101', 0, 0, 'WCME: Fire Watch: its half for Explosive Trap'),
(978955, 0, 0, 'direct_damage', 0, '60103 1160103 1260103', 100, 1000,
    '', '', '', '',
    '978956', 0, 0, 'WCME: Explosive Charges: Lava Lash leaves an Explosive Charge'),
(1589925, 0, 246, 'auto_attack', 0, '', 100, 1000,
    '', '', '', '',
    '1195002', 0, 0, 'WCME: Endless Flurry: 2 sec off Blade Flurry, once a second');

DELETE FROM `wcme_against_bonus` WHERE `spell` IN
    (978621, 978622, 978938, 978939, 979024, 990276, 990277, 990278);
INSERT INTO `wcme_against_bonus` (`spell`, `effect`, `spells`, `used_up_ms`, `comment`) VALUES
(978621, 1, '', 2000, 'Solar Knight, monsters'),
(978621, 2, '', 2000, 'Solar Knight, players'),
(978622, 1, '', 2000, 'Lunar Knight, monsters'),
(978622, 2, '', 2000, 'Lunar Knight, players'),
(979024, 0, '', 0, 'Astral Attunement, monsters'),
(979024, 1, '', 0, 'Astral Attunement, players'),
(978938, 1, '', 0, 'Rising Winds, monsters'),
(978938, 2, '', 0, 'Rising Winds, players'),
(978939, 1, '', 0, 'Rampant Tornado, players'),
(978939, 2, '', 0, 'Rampant Tornado, monsters'),
(990276, 0, '', 0, 'Elemental Lord, the next Earth Shock, players'),
(990277, 0, '', 0, 'Elemental Lord, the next Frost Shock, players'),
(990278, 0, '', 0, 'Elemental Lord, the next Flame Shock, players');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN
    (965294) AND `rule` BETWEEN 0 AND 0;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(965294, 0, 0, 'damage', CONCAT(
    '1570530 355511 760014 760016 760019 760020 760021 760022 760023 760024 760025 760026 760027 760028 ',
    '760029 760030 760031 760032 2110014 2110016 2110019 2110020 2110021 2110022 2110023 2110024 2110025 ',
    '2110026 2110027 2110028 2110029 2110030 2110031 2110032'), 0, 0, '990180', '', '', 0, '',
    30, 1, 'WCME: Ice Barrage: Icicles and Frozen Orb deal more while Frostflame Shock! is up');

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_effect` IN
    (1194991, 1194992, 983985, 1194993, 1194995, 978821, 1194996, 1194997, 1194999, 1195000, 1195001, 990276,
    990277, 990278);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(978226, 1194991, 2, 'WCME: Knight of the Eclipse: Eclipse Strike gives its buffs'),
(978232, 1194992, 2, 'WCME: Wind Rager: Rising Winds from its strikes and Whirlwind'),
(978232, 983985, 2, 'WCME: Wind Rager: chance for Calm Before the Storm'),
(978232, 1194993, 2, 'WCME: Wind Rager: critical Wind Strikes bring Whirlwind back sooner'),
(978236, 1194995, 2, 'WCME: Thunder Slam: Storm Blade and Veins of Lightning'),
(978236, 978821, 2, 'WCME: Thunder Slam: Thunder Clap grows more with spell power'),
(982807, 1194996, 2, 'WCME: Worgen Form: Shadow Word: Pain, Devouring Plague and Vampiric Touch crit and gain from haste'),
(990180, 1194997, 2, 'WCME: Frostflame Shock!: instant, free and 40% stronger'),
(86576, 1194999, 2, 'WCME: Cryotherapist: Spirit Frost, Lesser Frozen Light and Fingers of Light'),
(978220, 1195000, 2, 'WCME: Fire Watch: Exploding Storm from Stormstrike and Lava Lash'),
(978220, 1195001, 2, 'WCME: Fire Watch: Flametongue Weapon brings the fire traps back sooner'),
(990201, 990276, 2, 'WCME: Elemental Lord: the next Earth Shock against players'),
(990202, 990277, 2, 'WCME: Elemental Lord: the next Frost Shock against players'),
(990203, 990278, 2, 'WCME: Elemental Lord: the next Flame Shock against players');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978617;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978617, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978959;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978959, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978960;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978960, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978961;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978961, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978962;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978962, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978963;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978963, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978964;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978964, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978965;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978965, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978966;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978966, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978967;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978967, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978968;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978968, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978969;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978969, 0.1, 0, 0, 0, 'WCME: Eclipse Strike (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978623;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978623, 0, 0.13, 0, 0, 'WCME: Solar Burn: scales as Moonfire');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978946;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978946, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979927;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979927, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979928;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979928, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979929;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979929, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979930;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979930, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979931;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979931, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979932;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979932, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979933;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979933, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978947;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978947, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979934;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979934, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979935;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979935, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979936;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979936, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979937;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979937, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979938;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979938, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979939;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979939, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979940;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979940, 0, 0, 0.15, 0, 'WCME: Wind Strike: 0.15 of attack power, was 0.54 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 983983;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(983983, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 984073;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984073, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 984074;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984074, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 984075;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984075, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 984076;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984076, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 983984;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(983984, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 984083;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984083, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 984084;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984084, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 984085;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984085, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 984086;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984086, 0.25, 0, 0.25, 0, 'WCME: Hurricane Strike: 0.25 of attack and spell power, was 0.9 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 878939;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(878939, 0.01125, 0, 0.0125, 0, 'WCME: Rampant Tornado: a tenth of attack power over eight hits, was a fifth (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978826;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978826, 0.138, 0, 0.138, 0, 'WCME: Thunder Slam (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978992;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978992, 0.138, 0, 0.138, 0, 'WCME: Thunder Slam (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978993;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978993, 0.138, 0, 0.138, 0, 'WCME: Thunder Slam (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978994;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978994, 0.138, 0, 0.138, 0, 'WCME: Thunder Slam (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978995;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978995, 0.138, 0, 0.138, 0, 'WCME: Thunder Slam (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978996;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978996, 0.138, 0, 0.138, 0, 'WCME: Thunder Slam (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978997;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978997, 0.138, 0, 0.138, 0, 'WCME: Thunder Slam (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978998;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978998, 0.138, 0, 0.138, 0, 'WCME: Thunder Slam (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978840;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978840, 0.13, 0, 0.13, 0, 'WCME: Lightning Blade (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979913;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979913, 0.13, 0, 0.13, 0, 'WCME: Lightning Blade (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979914;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979914, 0.13, 0, 0.13, 0, 'WCME: Lightning Blade (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979915;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979915, 0.13, 0, 0.13, 0, 'WCME: Lightning Blade (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979916;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979916, 0.13, 0, 0.13, 0, 'WCME: Lightning Blade (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979917;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979917, 0.13, 0, 0.13, 0, 'WCME: Lightning Blade (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979918;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979918, 0.13, 0, 0.13, 0, 'WCME: Lightning Blade (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 979919;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(979919, 0.13, 0, 0.13, 0, 'WCME: Lightning Blade (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 982812;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(982812, 0, 0.0165, 0, 0.0165, 'WCME: Arugal''s Gift: 0.0165 a tick, was 0.066 (James, 26 Dec)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 984433;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984433, 0.3, 0, 0.3, 0, 'WCME: Shadowfang (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 966753;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(966753, 0.2, 0, 0.09, 0, 'WCME: Bloom (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 1586143;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1586143, 0.282, 0, 0, 0, 'WCME: Flow of Life (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 1586144;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1586144, 0.282, 0, 0, 0, 'WCME: Flow of Life (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 1586145;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1586145, 0.282, 0, 0, 0, 'WCME: Flow of Life (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 1586146;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1586146, 0.282, 0, 0, 0, 'WCME: Flow of Life (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 1586147;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1586147, 0.282, 0, 0, 0, 'WCME: Flow of Life (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 1586148;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1586148, 0.282, 0, 0, 0, 'WCME: Flow of Life (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 1586149;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1586149, 0.282, 0, 0, 0, 'WCME: Flow of Life (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 978956;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(978956, 0, 0.36, 0, 0.36, 'WCME: Explosive Charge, as its splash');

DELETE FROM `spell_bonus_data` WHERE `entry` = 283450;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(283450, 0.15, 0, 0.15, 0, 'WCME: Scattered Burst (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 284223;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(284223, 0.10272, 0, 0.066768, 0, 'WCME: Starburst (its own text)');

DELETE FROM `spell_bonus_data` WHERE `entry` = 84758;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(84758, 0.0285, 0, 0.0285, 0, 'WCME: Seething Flames (its own text)');

-- Their work is in swaps and scripts the scroll filter does not see, so it is told to keep them.
DELETE FROM `wcme_enchant_override` WHERE `enchant_spell` IN (982850, 983739, 983950);
INSERT INTO `wcme_enchant_override` (`enchant_spell`, `roll`, `comment`) VALUES
(982850, 1, 'Ragefire Nova'),
(983739, 1, 'Thermal Void'),
(983950, 1, 'Dawn of the Second Day');

DELETE FROM `wcme_enchant_swap` WHERE `enchant_spell` IN (1586133, 86576, 901048, 965294, 977764, 978226, 978232, 982806, 982850, 983739);
INSERT INTO `wcme_enchant_swap` (`enchant_spell`, `original`, `replacement`, `comment`) VALUES
(978226, 1752, 978617, 'Knight of the Eclipse: Sinister Strike becomes its Eclipse Strike, at your rank'),
(978226, 2098, 978618, 'Knight of the Eclipse: Eviscerate becomes its Solar Strike, at your rank'),
(978226, 48505, 979023, 'Knight of the Eclipse: Starfall becomes Knightfall'),
(978232, 17364, 978945, 'Wind Rager: Stormstrike becomes Wind Strike, at your rank'),
(978232, 16914, 983982, 'Wind Rager: Hurricane becomes Hurricane Strike, at your rank'),
(983739, 8056, 983740, 'Thermal Void: Frost Shock becomes Frost Blast, at your rank'),
(982806, 768, 982807, 'Curse of Arugal: Cat Form becomes Worgen Form'),
(982806, 5217, 982811, 'Curse of Arugal: Tiger''s Fury becomes Goldrinn''s Fury'),
(965294, 8050, 990171, 'Ice Barrage: Flame Shock becomes Frostflame Shock, at your rank'),
(977764, 60103, 860103, 'Ice Lash: Lava Lash becomes Ice Lash, at your rank'),
(86576, 0, 92752, 'Cryotherapist: teaches Frozen Light'),
(901048, 27243, 901054, 'Wave of Despair: Seed of Corruption becomes Wave of Despair'),
(982850, 1535, 982851, 'Ragefire Nova: Fire Nova becomes Ragefire Nova, at your rank'),
(1586133, 740, 1586136, 'Flow of Life: Tranquility becomes Flow of Life, at your rank');

DELETE FROM `spell_ranks` WHERE `first_spell_id` IN
    (978617, 978618, 978945, 983982, 983740, 978826, 978823, 990171, 860103, 982851, 1586136);
INSERT INTO `spell_ranks` (`first_spell_id`, `spell_id`, `rank`) VALUES
    (978617, 978617, 1), (978617, 978959, 2), (978617, 978960, 3), (978617, 978961, 4), (978617, 978962, 5),
    (978617, 978963, 6), (978617, 978964, 7), (978617, 978965, 8), (978617, 978966, 9), (978617, 978967, 10),
    (978617, 978968, 11), (978617, 978969, 12), (978618, 978618, 1), (978618, 978970, 2), (978618, 978971, 3),
    (978618, 978972, 4), (978618, 978973, 5), (978618, 978975, 6), (978618, 978976, 7), (978618, 978977, 8),
    (978618, 978978, 9), (978618, 978979, 10), (978618, 978980, 11), (978618, 978981, 12), (978945, 978945, 1),
    (978945, 979920, 2), (978945, 979921, 3), (978945, 979922, 4), (978945, 979923, 5), (978945, 979924, 6),
    (978945, 979925, 7), (978945, 979926, 8), (983982, 983982, 1), (983982, 984046, 2), (983982, 984047, 3),
    (983982, 984048, 4), (983982, 984049, 5), (983740, 983740, 1), (983740, 983741, 2), (983740, 983742, 3),
    (983740, 983744, 4), (983740, 983745, 5), (983740, 983746, 6), (983740, 983747, 7), (978826, 978826, 1),
    (978826, 978992, 2), (978826, 978993, 3), (978826, 978994, 4), (978826, 978995, 5), (978826, 978996, 6),
    (978826, 978997, 7), (978826, 978998, 8), (978823, 978823, 1), (978823, 979073, 2), (978823, 979074, 3),
    (978823, 979075, 4), (978823, 979076, 5), (978823, 979077, 6), (978823, 979078, 7), (978823, 979079, 8),
    (990171, 990171, 1), (990171, 990172, 2), (990171, 990173, 3), (990171, 990174, 4), (990171, 990175, 5),
    (990171, 990176, 6), (990171, 990177, 7), (990171, 990178, 8), (990171, 990179, 9), (860103, 860103, 1),
    (860103, 860106, 2), (860103, 860107, 3), (860103, 860108, 4), (860103, 860109, 5), (860103, 860110, 6),
    (860103, 860111, 7), (860103, 860112, 8), (982851, 982851, 1), (982851, 982852, 2), (982851, 982853, 3),
    (982851, 982854, 4), (982851, 982855, 5), (982851, 982856, 6), (982851, 982857, 7), (982851, 982858, 8),
    (982851, 982859, 9), (1586136, 1586136, 1), (1586136, 1586137, 2), (1586136, 1586138, 3), (1586136, 1586139, 4),
    (1586136, 1586140, 5), (1586136, 1586141, 6), (1586136, 1586142, 7);

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (1194993, 1195001, 982813, 983753);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `action`, `action_spells`, `amount`, `comment`) VALUES
(1194993, 0, CONCAT(
        '978946 979927 979928 979929 979930 979931 979932 979933 978947 979934 979935 979936 979937 979938 ',
        '979939 979940'), 0, '', '', 'reduce_cooldown',
    '1680 254149 254150 982154 1101680 1101681 1144949 1150622 1250622', 4000, 'WCME: Wind Rager: critical Wind Strikes cut Whirlwind by 4 sec'),
(983753, 0, '', 16, '', '', 'reduce_cooldown',
    CONCAT(
        '11426 11427 13031 13032 13033 27134 33405 43038 43039 892273 1111426 1113031 1113032 1113033 1127134 ',
        '1133405 1143038 1143039 1187675 1211426 9666672'), 1000, 'WCME: Clad in Frost: Frost spells bring Ice Barrier back sooner'),
(982813, 0, CONCAT(
        '15407 16568 17165 17311 17312 17313 17314 18807 22919 25387 26143 28310 29570 32417 35507 37276 ',
        '37330 38243 40842 42396 43512 48155 48156 52586 57941 58381 59367 59974 60472 81388 85220 281900 ',
        '351020 815407 984536 992851 1007016 1115407 1116568 1117165 1117311 1117312 1117313 1117314 1118807 ',
        '1122919 1123953 1125387 1126044 1126143 1128310 1129570 1132417 1135507 1137276 1137330 1137621 ',
        '1138243 1140842 1142396 1143512 1148155 1148156 1152586 1157941 1158381 1159367 1159974 1160472 ',
        '1215407 1258381 1367311 1367312 1367313 1367314 1368807 1375387 1398155 1398156 1408381 1465407 ',
        '1467311 1467312 1467313 1467314 1468807 1475387 1498155 1498156 1508381 1581166 1581167 1581168 ',
        '1581169 1581170 1581171 1581172 1581173 1581174 1581175 1581185 1581214'), 0, '', '', 'reduce_cooldown',
    '982811', 2000, 'WCME: Worgen Instinct: Mind Flay hits bring Goldrinn''s Fury back sooner'),
(982813, 1, CONCAT(
        '32000 36447 48045 49821 53022 53023 80178 350091 536275 954944 954945 954946 954947 954948 954949 ',
        '954950 954951 954952 954953 975257 975258 1132000 1136447 1148045 1148046 1148047 1148048 1148049 ',
        '1148050 1148051 1149821 1153022'), 0, '', '', 'reduce_cooldown',
    '982811', 1000, 'WCME: Worgen Instinct: Mind Sear hits bring Goldrinn''s Fury back sooner'),
(1195001, 0, '10444 1110444', 0, '', '', 'reduce_cooldown',
    CONCAT(
        '13795 13797 13813 14298 14299 14300 14301 14302 14303 14304 14305 14316 14317 22910 27023 27024 ',
        '27025 47784 49053 49054 49055 49056 49066 49067 52606 277446 634221 634222 982168 982169 1113795 ',
        '1113797 1113813 1114298 1114299 1114300 1114301 1114302 1114303 1114304 1114305 1114316 1114317 ',
        '1122910 1127023 1127024 1127025 1147784 1149053 1149054 1149055 1149056 1149066 1149067 1152606 ',
        '1578939'), 2000, 'WCME: Fire Watch: Flametongue Weapon cuts Immolation and Explosive Trap by 2 sec');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `comment` LIKE 'WCME:%' AND `grant_spell` IN (1194994, 982813);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(978232, '49152', 1194994, 'WCME: Wind Rager: Titan''s Grip costs 8% more damage'),
(982806, '16949 1116949 1216949', 982813, 'WCME: Curse of Arugal: Worgen Instinct with the last rank of Feral Instinct');

DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` IN (965937, 978220);
INSERT INTO `wcme_enchant_teach` (`enchant_spell`, `taught_spell`, `comment`) VALUES
(965937, 965939, 'Seed of Life: teaches Bloom'),
(978220, 978955, 'Fire Watch: teaches Explosive Charges');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 1010829 AND 1010849;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
    (1010829, 978613, 13797), (1010830, 978613, 14298), (1010831, 978613, 14299), (1010832, 978613, 14300),
    (1010833, 978613, 14301), (1010834, 978613, 27024), (1010835, 978613, 49053), (1010836, 978613, 49054),
    (1010837, 978613, 51740), (1010838, 978613, 277446), (1010839, 978613, 634222), (1010840, 978613, 1113797),
    (1010841, 978613, 1114298), (1010842, 978613, 1114299), (1010843, 978613, 1114300), (1010844, 978613, 1114301),
    (1010845, 978613, 1127024), (1010846, 978613, 1149053), (1010847, 978613, 1149054), (1010848, 978613, 1151740),
    (1010849, 978613, 1578939);

-- These two are not their twins: the links of file 003 go.
DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND (`spell_trigger`, `spell_effect`) IN
    ((978226, 274526), (978232, 274814));
