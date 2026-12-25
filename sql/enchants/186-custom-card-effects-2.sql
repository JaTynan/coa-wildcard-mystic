-- What the three Arcane custom Mystic Enchant cards do (the cards: file 184, client-patch/custom_cards.py). All three are
-- Ascension talents whose spell data only names the effect; the scripts are in patches/55-talent-fixes.ps1 ("Custom
-- Mystic Enchant cards, batch 2"), so this needs the build with them. Sources: our spell data (Spell.dbc) and each
-- tooltip. Not tested in game: unverified until tested.
--
-- Arcane Crusade 277880 (Legendary). Its own two effects (a placeholder and a stray paladin trigger) become Arcane
-- Missiles' faster channel: 44% shorter channel and 44% shorter time between missiles (the tooltip's "80% faster",
-- read as speed: 1 / 1.8), so the same missiles land sooner. Its class is Mage for that (26 Dec 2026): as Paladin the
-- same flag was Hammer of Justice, whose stun it shortened, and the missiles were no faster. The scripts add: Arcane Missiles 150% more damage (30%
-- against players) and a 12 sec cooldown; Arcane Barrage 100% more damage (30% against players) and a 35% chance per
-- cast to grant Missile Barrage if you know the talent; Arcane Explosion a second explosion and a Missile Barrage charge
-- if you know the talent.
-- Assumptions: "Sanctity of Battle now also affects Arcane Mage spells" is not required (the card works without the
-- paladin talent). The tooltip's Seal of Arcane Wrath line is in file 495. Synchronize keeps its own cooldown: the
-- scripts name Arcane Missiles only.
--
-- Arcanesworn 277850 (Epic). Crusader Strike and Divine Storm use up Missile Barrage to strike with Arcanesworn
-- (277851, 75% off-hand weapon damage as Arcane to up to 3 enemies) and take 10 sec off Avenging Wrath and 4 sec off
-- Divine Illumination. Its own proc effects had no proc rule, so nothing happened; the script does it, once per cast.
--
-- Arcane Divinity 275462 (Epic). While Divine Illumination is up, Arcane Blast, Arcane Missiles and Arcane Barrage deal
-- Divine damage: the hit becomes Holy and Arcane, and takes the Holy damage bonus when that is higher. Its spell is only
-- a placeholder, so the roll filter (SkipDudSpells) would leave the card out: wcme_enchant_override keeps it in.
-- Known limit: the hit's crit chance is the Holy one (the core uses the first school of a mixed hit for a player's spell
-- crit), so an Arcane-only crit bonus doesn't count while Divine Illumination is up.
--
-- Safe to run again: 000-reset removes everything here first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 277880);
DELETE FROM `spell_dbc` WHERE `ID` = 277880;
INSERT INTO `spell_dbc` VALUES
(277880, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 15, 15, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -45, -45, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 19, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2048, 0, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 27701, 0, 0, 'Arcane Crusade', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
INSERT INTO `wcme_enchant_override` (`enchant_spell`, `roll`, `comment`) VALUES
(275462, 1, 'Arcane Divinity: its spell is a placeholder; spell_wcme_arcane_divinity (patch 55) does the work');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_arcane_crusade_missiles', 'spell_wcme_arcane_crusade_channel',
    'spell_wcme_arcane_crusade_barrage', 'spell_wcme_arcane_crusade_explosion', 'spell_wcme_arcane_divinity', 'spell_wcme_arcanesworn');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
-- spell_wcme_arcane_crusade_missiles
(7268, 'spell_wcme_arcane_crusade_missiles'),
(7269, 'spell_wcme_arcane_crusade_missiles'),
(7270, 'spell_wcme_arcane_crusade_missiles'),
(7271, 'spell_wcme_arcane_crusade_missiles'),
(8418, 'spell_wcme_arcane_crusade_missiles'),
(8419, 'spell_wcme_arcane_crusade_missiles'),
(10273, 'spell_wcme_arcane_crusade_missiles'),
(10274, 'spell_wcme_arcane_crusade_missiles'),
(25346, 'spell_wcme_arcane_crusade_missiles'),
(27076, 'spell_wcme_arcane_crusade_missiles'),
(38700, 'spell_wcme_arcane_crusade_missiles'),
(38703, 'spell_wcme_arcane_crusade_missiles'),
(42844, 'spell_wcme_arcane_crusade_missiles'),
(42845, 'spell_wcme_arcane_crusade_missiles'),
(1107268, 'spell_wcme_arcane_crusade_missiles'),
(1107269, 'spell_wcme_arcane_crusade_missiles'),
(1107270, 'spell_wcme_arcane_crusade_missiles'),
(1108418, 'spell_wcme_arcane_crusade_missiles'),
(1108419, 'spell_wcme_arcane_crusade_missiles'),
(1110273, 'spell_wcme_arcane_crusade_missiles'),
(1110274, 'spell_wcme_arcane_crusade_missiles'),
(1125346, 'spell_wcme_arcane_crusade_missiles'),
(1127076, 'spell_wcme_arcane_crusade_missiles'),
(1138700, 'spell_wcme_arcane_crusade_missiles'),
(1138703, 'spell_wcme_arcane_crusade_missiles'),
(1142844, 'spell_wcme_arcane_crusade_missiles'),
(1142845, 'spell_wcme_arcane_crusade_missiles'),
-- spell_wcme_arcane_crusade_channel
(5143, 'spell_wcme_arcane_crusade_channel'),
(5144, 'spell_wcme_arcane_crusade_channel'),
(5145, 'spell_wcme_arcane_crusade_channel'),
(5146, 'spell_wcme_arcane_crusade_channel'),
(8416, 'spell_wcme_arcane_crusade_channel'),
(8417, 'spell_wcme_arcane_crusade_channel'),
(10211, 'spell_wcme_arcane_crusade_channel'),
(10212, 'spell_wcme_arcane_crusade_channel'),
(25345, 'spell_wcme_arcane_crusade_channel'),
(27075, 'spell_wcme_arcane_crusade_channel'),
(38699, 'spell_wcme_arcane_crusade_channel'),
(38704, 'spell_wcme_arcane_crusade_channel'),
(42843, 'spell_wcme_arcane_crusade_channel'),
(42846, 'spell_wcme_arcane_crusade_channel'),
(1105143, 'spell_wcme_arcane_crusade_channel'),
(1105144, 'spell_wcme_arcane_crusade_channel'),
(1105145, 'spell_wcme_arcane_crusade_channel'),
(1108416, 'spell_wcme_arcane_crusade_channel'),
(1108417, 'spell_wcme_arcane_crusade_channel'),
(1110211, 'spell_wcme_arcane_crusade_channel'),
(1110212, 'spell_wcme_arcane_crusade_channel'),
(1125345, 'spell_wcme_arcane_crusade_channel'),
(1127075, 'spell_wcme_arcane_crusade_channel'),
(1138699, 'spell_wcme_arcane_crusade_channel'),
(1138704, 'spell_wcme_arcane_crusade_channel'),
(1142843, 'spell_wcme_arcane_crusade_channel'),
(1142846, 'spell_wcme_arcane_crusade_channel'),
-- spell_wcme_arcane_crusade_barrage
(44425, 'spell_wcme_arcane_crusade_barrage'),
(44495, 'spell_wcme_arcane_crusade_barrage'),
(44496, 'spell_wcme_arcane_crusade_barrage'),
(44780, 'spell_wcme_arcane_crusade_barrage'),
(44781, 'spell_wcme_arcane_crusade_barrage'),
(965472, 'spell_wcme_arcane_crusade_barrage'),
(992894, 'spell_wcme_arcane_crusade_barrage'),
(992956, 'spell_wcme_arcane_crusade_barrage'),
(1144425, 'spell_wcme_arcane_crusade_barrage'),
(1144780, 'spell_wcme_arcane_crusade_barrage'),
(1144781, 'spell_wcme_arcane_crusade_barrage'),
(1244425, 'spell_wcme_arcane_crusade_barrage'),
(1513425, 'spell_wcme_arcane_crusade_barrage'),
-- spell_wcme_arcane_crusade_explosion
(1449, 'spell_wcme_arcane_crusade_explosion'),
(8437, 'spell_wcme_arcane_crusade_explosion'),
(8438, 'spell_wcme_arcane_crusade_explosion'),
(8439, 'spell_wcme_arcane_crusade_explosion'),
(10201, 'spell_wcme_arcane_crusade_explosion'),
(10202, 'spell_wcme_arcane_crusade_explosion'),
(27080, 'spell_wcme_arcane_crusade_explosion'),
(27082, 'spell_wcme_arcane_crusade_explosion'),
(42920, 'spell_wcme_arcane_crusade_explosion'),
(42921, 'spell_wcme_arcane_crusade_explosion'),
(1101449, 'spell_wcme_arcane_crusade_explosion'),
(1108437, 'spell_wcme_arcane_crusade_explosion'),
(1108438, 'spell_wcme_arcane_crusade_explosion'),
(1108439, 'spell_wcme_arcane_crusade_explosion'),
(1110201, 'spell_wcme_arcane_crusade_explosion'),
(1110202, 'spell_wcme_arcane_crusade_explosion'),
(1127080, 'spell_wcme_arcane_crusade_explosion'),
(1127082, 'spell_wcme_arcane_crusade_explosion'),
(1142920, 'spell_wcme_arcane_crusade_explosion'),
(1142921, 'spell_wcme_arcane_crusade_explosion'),
-- spell_wcme_arcane_divinity
(30451, 'spell_wcme_arcane_divinity'),
(30577, 'spell_wcme_arcane_divinity'),
(30578, 'spell_wcme_arcane_divinity'),
(30579, 'spell_wcme_arcane_divinity'),
(30580, 'spell_wcme_arcane_divinity'),
(42894, 'spell_wcme_arcane_divinity'),
(42896, 'spell_wcme_arcane_divinity'),
(42897, 'spell_wcme_arcane_divinity'),
(99193, 'spell_wcme_arcane_divinity'),
(1130451, 'spell_wcme_arcane_divinity'),
(1130452, 'spell_wcme_arcane_divinity'),
(1130453, 'spell_wcme_arcane_divinity'),
(1130454, 'spell_wcme_arcane_divinity'),
(1142894, 'spell_wcme_arcane_divinity'),
(1142896, 'spell_wcme_arcane_divinity'),
(1142897, 'spell_wcme_arcane_divinity'),
(7268, 'spell_wcme_arcane_divinity'),
(7269, 'spell_wcme_arcane_divinity'),
(7270, 'spell_wcme_arcane_divinity'),
(7271, 'spell_wcme_arcane_divinity'),
(8418, 'spell_wcme_arcane_divinity'),
(8419, 'spell_wcme_arcane_divinity'),
(10273, 'spell_wcme_arcane_divinity'),
(10274, 'spell_wcme_arcane_divinity'),
(25346, 'spell_wcme_arcane_divinity'),
(27076, 'spell_wcme_arcane_divinity'),
(38700, 'spell_wcme_arcane_divinity'),
(38703, 'spell_wcme_arcane_divinity'),
(42844, 'spell_wcme_arcane_divinity'),
(42845, 'spell_wcme_arcane_divinity'),
(1107268, 'spell_wcme_arcane_divinity'),
(1107269, 'spell_wcme_arcane_divinity'),
(1107270, 'spell_wcme_arcane_divinity'),
(1108418, 'spell_wcme_arcane_divinity'),
(1108419, 'spell_wcme_arcane_divinity'),
(1110273, 'spell_wcme_arcane_divinity'),
(1110274, 'spell_wcme_arcane_divinity'),
(1125346, 'spell_wcme_arcane_divinity'),
(1127076, 'spell_wcme_arcane_divinity'),
(1138700, 'spell_wcme_arcane_divinity'),
(1138703, 'spell_wcme_arcane_divinity'),
(1142844, 'spell_wcme_arcane_divinity'),
(1142845, 'spell_wcme_arcane_divinity'),
(44425, 'spell_wcme_arcane_divinity'),
(44495, 'spell_wcme_arcane_divinity'),
(44496, 'spell_wcme_arcane_divinity'),
(44780, 'spell_wcme_arcane_divinity'),
(44781, 'spell_wcme_arcane_divinity'),
(965472, 'spell_wcme_arcane_divinity'),
(992894, 'spell_wcme_arcane_divinity'),
(992956, 'spell_wcme_arcane_divinity'),
(1144425, 'spell_wcme_arcane_divinity'),
(1144780, 'spell_wcme_arcane_divinity'),
(1144781, 'spell_wcme_arcane_divinity'),
(1244425, 'spell_wcme_arcane_divinity'),
(1513425, 'spell_wcme_arcane_divinity'),
-- spell_wcme_arcanesworn
(35395, 'spell_wcme_arcanesworn'),
(975170, 'spell_wcme_arcanesworn'),
(992303, 'spell_wcme_arcanesworn'),
(1135395, 'spell_wcme_arcanesworn'),
(1135402, 'spell_wcme_arcanesworn'),
(1135403, 'spell_wcme_arcanesworn'),
(1135404, 'spell_wcme_arcanesworn'),
(1135405, 'spell_wcme_arcanesworn'),
(1135406, 'spell_wcme_arcanesworn'),
(1235395, 'spell_wcme_arcanesworn'),
(1435895, 'spell_wcme_arcanesworn'),
(53385, 'spell_wcme_arcanesworn'),
(54762, 'spell_wcme_arcanesworn'),
(54763, 'spell_wcme_arcanesworn'),
(54764, 'spell_wcme_arcanesworn'),
(54765, 'spell_wcme_arcanesworn'),
(54766, 'spell_wcme_arcanesworn'),
(54767, 'spell_wcme_arcanesworn'),
(984326, 'spell_wcme_arcanesworn'),
(992304, 'spell_wcme_arcanesworn'),
(1153385, 'spell_wcme_arcanesworn'),
(1253385, 'spell_wcme_arcanesworn'),
(1453885, 'spell_wcme_arcanesworn');
