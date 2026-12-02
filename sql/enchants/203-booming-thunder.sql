-- Booming Thunder (Legendary Mystic Enchant 1570759; player report via James, 2 Dec 2026, "Stone Shard not working"
-- with it): Lightning Bolt and Chain Lightning hits stack a buff (1570760) that makes your next Earth Shock hit harder
-- and crit more. The buff had no charges, so the shock never used it up: it just ran its 15 sec while every shock in
-- that time got the bonus. Our copy gives it one charge, as the other Booming Thunder's buff (965306) has, so the next
-- Earth Shock (or Stone Shard, which shares Earth Shock's class flag) takes the bonus and ends the buff. Otherwise the
-- copy is the client's row unchanged (strings blanked but the name). The lightning strike at 8 or more stacks is in
-- patches/32-booming-thunder.ps1 (needs that build). Data only; read at server start. Safe to run again; 000-reset
-- removes spell_dbc rows listed in wcme_owned first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1570760);
DELETE FROM `spell_dbc` WHERE `ID` = 1570760;
INSERT INTO `spell_dbc` VALUES
(1570760, 0, 1, 0, 0, 0, 1073741824, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 7, 7, 7, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 107, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 7, 15, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1048576, 0, 0, 1048576, 0, 0, 1048576, 0, 0, 0, 0, 687, 0, 0, 'Booming Thunder', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0);
-- The Epic Booming Thunder (talent card 272585, buff 272586: +25% damage per stack on your next Earth Shock) stacks to 5,
-- not 25 (James, 2 Dec 2026: "should be 5 stacks max not 25"). Our copy of 272586 changes only the stack limit
-- (CumulativeAura) from the client's row; client-patch/racials.py makes the same change on the client.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 272586);
DELETE FROM `spell_dbc` WHERE `ID` = 272586;
INSERT INTO `spell_dbc` VALUES
(272586, 0, 1, 0, 0, 0, 1073741824, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 24, 4, 2, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 38, 7, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1048576, 0, 0, 1048576, 0, 0, 1048576, 0, 0, 0, 0, 687, 0, 0, 'Booming Thunder', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0);
