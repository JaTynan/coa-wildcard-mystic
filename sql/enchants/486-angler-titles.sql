-- The fish journal's titles (fishing spec piece 3). client-patch/angler_journal.py writes this
-- file; the client patch carries the same names. wcme_angler_title says which title a zone grants once
-- its 3 trophies are caught, and which a continent grants once all its zones are (zone 0 Eastern
-- Kingdoms, 1 Kalimdor, 2 both: the stock Salty), read by the build with patches/E6-angler-journal.ps1.
-- The titles reuse the client's 16 ReuseN rows and 22 Northrend and Outland raid titles, which keep
-- their bits in the server's own CharTitles.dbc; the one new row (the free bit 191) is in
-- chartitles_dbc. Safe to run again: 000-reset empties wcme_angler_title and removes that row first.
INSERT INTO `wcme_angler_title` (`zone`, `continent`, `title`) VALUES
(1, 0, 236),
(12, 0, 182),
(85, 0, 183),
(38, 0, 184),
(40, 0, 185),
(130, 0, 186),
(44, 0, 187),
(10, 0, 188),
(11, 0, 189),
(267, 0, 190),
(36, 0, 226),
(45, 0, 227),
(33, 0, 231),
(8, 0, 232),
(47, 0, 233),
(28, 0, 234),
(41, 0, 235),
(46, 0, 120),
(139, 0, 121),
(14, 0, 128),
(215, 0, 129),
(141, 0, 131),
(17, 0, 139),
(148, 0, 140),
(331, 0, 158),
(406, 0, 159),
(15, 0, 160),
(400, 0, 161),
(405, 0, 163),
(16, 0, 164),
(357, 0, 165),
(361, 0, 166),
(440, 0, 170),
(490, 0, 171),
(493, 0, 172),
(618, 0, 173),
(1377, 0, 174),
(0, 1, 175),
(1, 1, 176),
(2, 1, 83);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('chartitles_dbc', 236);
DELETE FROM `chartitles_dbc` WHERE `ID` = 236;
INSERT INTO `chartitles_dbc` VALUES (236, 0, '%s, Angler of Dun Morogh', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 16712190, '%s, Angler of Dun Morogh', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 16712190, 191);
