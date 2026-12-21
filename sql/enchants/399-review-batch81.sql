-- Ability review batch 81 (21 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Victory Rush (40270, 34428; the Reborn copy 1134428 inherits the row): the text gives 45% of attack power plus 45%
--    of spell power. The core works both shares out in code, but the spell also kept the client's default full spell power
--    coefficient with no row to stop it, and the core applied it twice (once to each share): about 245% of spell power
--    in all. A row with no coefficients leaves just the two 45% shares. Data only: live at the next start.
-- 2. Defensive Stance (42069, 71): the core adds a hidden aura (57339) to its passive, as stock does for threat. In this
--    client data that aura also raises damage taken by 25%, meant for damage from players, but the core counted it
--    for all damage, so the stance's 10% cut came out as 12.5% more damage taken. No text of the stance mentions it: the
--    effect is removed. Bear Form shares the aura and is rid of it too. Data only: live at the next start.
--    Dire Bear Form's own 15% more damage taken from players stays: fix wave 1's damage hook in patch 55 does it.
-- 3. Whirlwind (40103, 1680; Reborn 1101680): the off-hand strike (44949, 1101681) hits the enemies the main hand hits,
--    not its own random pick of up to six (spell_wcme_b81a_whirlwind_offhand, next build; before it, as now).
-- Bloodrage (40141), Disarm (40049): no change here.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 34428), ('spell_dbc', 57339);

DELETE FROM `spell_bonus_data` WHERE `entry` = 34428;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(34428, 0, 0, 0, 0, 'WCME: Victory Rush: both shares are in the core script');

DELETE FROM `spell_dbc` WHERE `ID` = 57339;
INSERT INTO `spell_dbc` VALUES
(57339, 0, 0, 0, 2147745984, 0, 0, 1048576, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 9, -26, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 322, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 276, 0, 50, 'Tank Class Passive Threat', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b81a_whirlwind_offhand';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(44949, 'spell_wcme_b81a_whirlwind_offhand'),
(1101681, 'spell_wcme_b81a_whirlwind_offhand');
