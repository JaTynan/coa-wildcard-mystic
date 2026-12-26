-- Attack and spell power shares that the text promises and the server lacked or had in another size (27 Dec 2026).
-- Each was checked in the scripts first, and fought on a test server. Every rank has a row.
-- Too strong before: Disease Cloud (each tick took 100% of spell power, the text says 8% of attack and spell power) and
-- Earthpulse Agony (its script adds the shares, and the core added 20% of spell power on top: its row is now empty).
-- Other shares than the text: Megafrost, Devour Mind, Frostflame Shock. Devour Mind's are doubled since (James, 27 Dec:
-- 20% of spell power and 13% of attack power a tick, with its base numbers in file 496).
-- No share at all: Blood and Guts, Bloody Maelstrom, Timed Charge, Phoenix Egg.
-- patches/J3-missing-power-shares.ps1 holds Big Game Shot (a weapon attack, which this table does not reach) and makes
-- the phoenix of Phoenix Egg heal with its owner's healing power.
-- Phoenix Egg's phoenix also carries its healing aura from the start: its pet AI cast the aura only in some fights.
-- Safe to run again. Tried on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 982532), ('spell_bonus_data', 983198), ('spell_bonus_data', 983199), ('spell_bonus_data',
    983200), ('spell_bonus_data', 983201), ('spell_bonus_data', 983202), ('spell_bonus_data', 983203),
    ('spell_bonus_data', 983204), ('spell_bonus_data', 983205), ('spell_bonus_data', 273886), ('spell_bonus_data',
    280584), ('spell_bonus_data', 954637), ('spell_bonus_data', 284255), ('spell_bonus_data', 1588225),
    ('spell_bonus_data', 1588226), ('spell_bonus_data', 1588227), ('spell_bonus_data', 1588228), ('spell_bonus_data',
    1588229), ('spell_bonus_data', 1588230), ('spell_bonus_data', 1589063), ('spell_bonus_data', 1589065),
    ('spell_bonus_data', 1589066), ('spell_bonus_data', 1589067), ('spell_bonus_data', 1589068), ('spell_bonus_data',
    1589069), ('spell_bonus_data', 1589070), ('spell_bonus_data', 1589071), ('spell_bonus_data', 1589072),
    ('spell_bonus_data', 990171), ('spell_bonus_data', 990172), ('spell_bonus_data', 990173), ('spell_bonus_data',
    990174), ('spell_bonus_data', 990175), ('spell_bonus_data', 990176), ('spell_bonus_data', 990177),
    ('spell_bonus_data', 990178), ('spell_bonus_data', 990179), ('spell_bonus_data', 902129);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (982532, 983198, 983199, 983200, 983201, 983202, 983203, 983204,
    983205, 273886, 280584, 954637, 284255, 1588225, 1588226, 1588227, 1588228, 1588229, 1588230, 1589063, 1589065,
    1589066, 1589067, 1589068, 1589069, 1589070, 1589071, 1589072, 990171, 990172, 990173, 990174, 990175, 990176,
    990177, 990178, 990179, 902129);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(982532, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud'),
(983198, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud'),
(983199, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud'),
(983200, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud'),
(983201, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud'),
(983202, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud'),
(983203, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud'),
(983204, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud'),
(983205, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud'),
(273886, 0.65, 0, 0.65, 0, 'WCME: Blood and Guts'),
(280584, 0.15, 0, 0, 0, 'WCME: Phoenix Egg'),
(954637, 0.16, 0, 0.104, 0, 'WCME: Timed Charge'),
(284255, 0.5, 0, 0.5, 0, 'WCME: Bloody Maelstrom'),
(1588225, 0.03, 0, 0, 0, 'WCME: Megafrost'),
(1588226, 0.03, 0, 0, 0, 'WCME: Megafrost'),
(1588227, 0.03, 0, 0, 0, 'WCME: Megafrost'),
(1588228, 0.03, 0, 0, 0, 'WCME: Megafrost'),
(1588229, 0.03, 0, 0, 0, 'WCME: Megafrost'),
(1588230, 0.03, 0, 0, 0, 'WCME: Megafrost'),
(1589063, 0, 0.2, 0, 0.13, 'WCME: Devour Mind'),
(1589065, 0, 0.2, 0, 0.13, 'WCME: Devour Mind'),
(1589066, 0, 0.2, 0, 0.13, 'WCME: Devour Mind'),
(1589067, 0, 0.2, 0, 0.13, 'WCME: Devour Mind'),
(1589068, 0, 0.2, 0, 0.13, 'WCME: Devour Mind'),
(1589069, 0, 0.2, 0, 0.13, 'WCME: Devour Mind'),
(1589070, 0, 0.2, 0, 0.13, 'WCME: Devour Mind'),
(1589071, 0, 0.2, 0, 0.13, 'WCME: Devour Mind'),
(1589072, 0, 0.2, 0, 0.13, 'WCME: Devour Mind'),
(990171, 0.165, 0.1, 0.159, 0.07, 'WCME: Frostflame Shock'),
(990172, 0.165, 0.1, 0.159, 0.07, 'WCME: Frostflame Shock'),
(990173, 0.165, 0.1, 0.159, 0.07, 'WCME: Frostflame Shock'),
(990174, 0.165, 0.1, 0.159, 0.07, 'WCME: Frostflame Shock'),
(990175, 0.165, 0.1, 0.159, 0.07, 'WCME: Frostflame Shock'),
(990176, 0.165, 0.1, 0.159, 0.07, 'WCME: Frostflame Shock'),
(990177, 0.165, 0.1, 0.159, 0.07, 'WCME: Frostflame Shock'),
(990178, 0.165, 0.1, 0.159, 0.07, 'WCME: Frostflame Shock'),
(990179, 0.165, 0.1, 0.159, 0.07, 'WCME: Frostflame Shock'),
(902129, 0, 0, 0, 0, 'WCME: Earthpulse Agony: its script adds the shares');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('creature_template', 280581);
DELETE FROM `creature_template_spell` WHERE `CreatureID` = 280581;
DELETE FROM `creature_template_addon` WHERE `entry` = 280581;
INSERT INTO `creature_template_addon` (`entry`, `auras`) VALUES (280581, '280583');
