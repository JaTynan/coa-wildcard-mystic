-- The spell, healing and attack power shares of the final balance pass (James, 27 Dec 2026: "Build all eleven"):
-- Devil's Ignition 30% less, Shadow Mend 40% more, Potion Toss 80% more, Rocket Launcher
-- double, Shadow Missiles half as much again. Every one replaces a row of an earlier file (213 to 283), so without this
-- file those come back. The other numbers are in 496-balance-numbers.sql and
-- patches/I9-final-pass-changes.ps1. Safe to run again. Tried on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 274357), ('spell_bonus_data', 276996);
DELETE FROM `spell_bonus_data` WHERE `entry` IN
    (274357, 276996, 285228, 289146, 275817, 275819, 275820, 275821, 275822, 275823, 275824, 275825, 275826,
    275827, 275828, 275829, 275830);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(274357, 0.2788, 0, 0.1812, 0, 'WCME: Devil''s Ignition (all ranks)'),
(276996, 0.0897, 0, 0, 0, 'WCME: Shadow Mend heal'),
(285228, 0.2384, 0.0465, 0.0108, 0.108, 'Potion Toss: the text''s healing and attack power shares, every rank'),
(289146, 0.8, 0, 0.8, 0, 'WCME: Rocket Launcher hit'),
(275817, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275819, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275820, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275821, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275822, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275823, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275824, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275825, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275826, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275827, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275828, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275829, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile'),
(275830, 0.1815, 0, 0.1185, 0, 'WCME: Shadow Missiles missile');

-- Explosive Charges: Lava Sweep leaves one charge, on the enemy you aim at (patches/I9-final-pass-changes.ps1).
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_explosive_charges_one' AND `spell_id` = 274473;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(274473, 'spell_wcme_explosive_charges_one');
