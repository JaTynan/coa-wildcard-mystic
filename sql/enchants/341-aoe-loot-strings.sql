-- Area loot (mod-aoe-loot, 17 Dec, James): the module's chat lines. Without these rows the server prints "error" in
-- their place: the world database updater reads module SQL from the build's source folder, which this server does
-- not have. English only; the module falls back to English for every locale. Safe to run on every start. Needs the
-- build with the module (aoe-loot/README.md); before that the rows are unused.
DELETE FROM `module_string` WHERE `module` = 'mod-aoe-loot';
INSERT INTO `module_string` (`module`, `id`, `string`) VALUES
('mod-aoe-loot', 1, 'Area loot is on: opening one corpse loots the others nearby. Type .aoeloot off to turn it off.'),
('mod-aoe-loot', 2, '|cff4CFF00[Area loot]|r Items that did not fit your bags were mailed to you.'),
('mod-aoe-loot', 3, 'Area loot is on. Use .aoeloot on or .aoeloot off to change it.'),
('mod-aoe-loot', 4, 'Area loot: a quest item was mailed to you.'),
('mod-aoe-loot', 5, 'Area loot is already on for this character.'),
('mod-aoe-loot', 6, 'Area loot is on for this character. Type .aoeloot off to turn it off.'),
('mod-aoe-loot', 7, 'Area loot is already off for this character.'),
('mod-aoe-loot', 8, 'Area loot is off for this character. Type .aoeloot on to turn it back on.');
