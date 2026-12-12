-- Rimebound Shadow's burst can critically strike (James, 12 Dec 2026, after his target dummy run showed it at 0% crit:
-- "Rimebound + VD covers all diseases"). Data half; the code half is patches/C7-dk-disease-crit.ps1 (Virulent Dominion
-- covers every disease).
--  1. Rimebound Shadow burst (288834): the spell had no damage class, and the core gives a spell with no damage class no
--     crit chance, so the burst never crit. Rebuilt row (a copy of our client spell data, name only) with the magic damage
--     class: it now crits with your spell crit for its school, for 150%, like other Shadowfrost spells. It still cannot
--     miss and still triggers no procs (its attributes are unchanged).
--  2. Unholy Blight, Reborn copy (1150536): flagged cannot-crit, unlike the stock spell (50536), so Virulent Dominion
--     (patch C7) could not make it crit. Rebuilt row without that flag; it crits only through Virulent Dominion, as 50536.
-- Safe to run again: 000-reset removes owned rows first. Not tested in game.

CREATE TEMPORARY TABLE `wcme_new_spell` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_spell` VALUES (288834), (1150536);
DELETE FROM `wcme_new_spell` WHERE `id` IN (SELECT `ID` FROM `spell_dbc`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_dbc', `id` FROM `wcme_new_spell`;
DROP TEMPORARY TABLE `wcme_new_spell`;
INSERT IGNORE INTO `spell_dbc` VALUES
(288834, 0, 3, 0, 262160, 0, 0, 327680, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 13, 24.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, 0, 6.0, 0.0, 0.0, 31, 0, 0, 0, 0, 0, 63, 0, 0, 16, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11615, 0, 83592, 0, 0, 'Rimebound Shadow', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 5, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 48, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1150536, 0, 0, 0, 0, 136, 1073741824, 262144, 256, 0, 536870912, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 55, 55, 1, 0, 0, 0, 0, 0, 6, 15.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 1000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11095, 0, 1494, 0, 0, 'Unholy Blight', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
