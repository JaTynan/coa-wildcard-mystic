-- Fetch Me Their Bones! Hero enchant (979786): its +5 bonus reaches Kill Command's damage bonus only (James, 3 Dec
-- 2026: "fix these now as they are lost functionality"). The enchant promises Kill Command a further 5% per stack.
-- Its first effect adds 5 to every effect of the spells it names, but its class mask was empty, which the core reads as
-- every hunter spell: Arcane Shot, Steady Shot, aspects, Barbed Shot and the pet's abilities all took +5 too, while the
-- intended target got it only by accident. Our copy names Kill Command's family flag (word 2, 0x800), which only Kill
-- Command (34026, 1134026) and its damage bonus (34027, 1134027) carry: each stack of the bonus goes from 10% to 15%
-- (20% to 25% for CoA's). Everything else in the row is the client's. Data only; read at server start. Safe to run
-- again: 000-reset removes owned spell_dbc rows. Not tested in game. Attributes is written unsigned (2147484112, the same
-- bits as the client's signed -2147483184): the signed form failed on the live MySQL (ERROR 1264), 3-4 Dec patch nights.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 979786);
DELETE FROM `spell_dbc` WHERE `ID` IN (979786);
INSERT INTO `spell_dbc` VALUES
(979786, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 4, -1, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 107, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 979787, 0, 0.0, 0.0, 0.0, 0, 2048, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 2163, 0, 0, 'Fetch Me Their Bones!', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
