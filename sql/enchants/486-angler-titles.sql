-- The fish journal's titles (fishing spec piece 3). client-patch/angler_journal.py writes this
-- file; the client patch carries the same names. wcme_angler_title says which title a zone grants once
-- its 3 trophies are caught, and which a continent grants once all its zones are (zone 0 Eastern
-- Kingdoms, 1 Kalimdor, 2 both: the stock Salty), read by the build with patches/E6-angler-journal.ps1.
-- The titles reuse the client's 16 ReuseN rows and 22 Northrend and Outland raid titles, which keep
-- their bits in the server's own CharTitles.dbc; the one new row (the free bit 191) is in
-- chartitles_dbc. Safe to run again: 000-reset empties wcme_angler_title and removes that row first.
INSERT INTO `wcme_angler_title` (`zone`, `continent`, `title`, `name`) VALUES
(1, 0, 236, '%s, Angler of Dun Morogh'),
(12, 0, 182, '%s, Angler of Elwynn'),
(85, 0, 183, '%s, Angler of Tirisfal'),
(38, 0, 184, '%s, Angler of Loch Modan'),
(40, 0, 185, '%s, Angler of Westfall'),
(130, 0, 186, '%s, Angler of Silverpine'),
(44, 0, 187, '%s, Angler of Redridge'),
(10, 0, 188, '%s, Angler of Duskwood'),
(11, 0, 189, '%s, Angler of the Wetlands'),
(267, 0, 190, '%s, Angler of Hillsbrad'),
(36, 0, 226, '%s, Angler of Alterac'),
(45, 0, 227, '%s, Angler of Arathi'),
(33, 0, 231, '%s, Angler of Stranglethorn'),
(8, 0, 232, '%s, Angler of the Swamp of Sorrows'),
(47, 0, 233, '%s, Angler of the Hinterlands'),
(28, 0, 234, '%s, Angler of the Western Plaguelands'),
(41, 0, 235, '%s, Angler of Deadwind'),
(46, 0, 120, '%s, Angler of the Burning Steppes'),
(139, 0, 121, '%s, Angler of the Eastern Plaguelands'),
(14, 0, 128, '%s, Angler of Durotar'),
(215, 0, 129, '%s, Angler of Mulgore'),
(141, 0, 131, '%s, Angler of Teldrassil'),
(17, 0, 139, '%s, Angler of the Barrens'),
(148, 0, 140, '%s, Angler of Darkshore'),
(331, 0, 158, '%s, Angler of Ashenvale'),
(406, 0, 159, '%s, Angler of Stonetalon'),
(15, 0, 160, '%s, Angler of Dustwallow'),
(400, 0, 161, '%s, Angler of the Needles'),
(405, 0, 163, '%s, Angler of Desolace'),
(16, 0, 164, '%s, Angler of Azshara'),
(357, 0, 165, '%s, Angler of Feralas'),
(361, 0, 166, '%s, Angler of Felwood'),
(440, 0, 170, '%s, Angler of Tanaris'),
(490, 0, 171, '%s, Angler of Un''Goro'),
(493, 0, 172, '%s, Angler of Moonglade'),
(618, 0, 173, '%s, Angler of Winterspring'),
(1377, 0, 174, '%s, Angler of Silithus'),
(0, 1, 175, '%s, Master Angler of the Eastern Kingdoms'),
(1, 1, 176, '%s, Master Angler of Kalimdor'),
(2, 1, 83, 'Salty %s');
-- Stock achievements still name the reused raid titles; a login would grant an angler title from one.
UPDATE `achievement_reward` SET `TitleA` = 0 WHERE `TitleA` IN
    (120, 121, 128, 129, 131, 139, 140, 158, 159, 160, 161, 163, 164, 165, 166, 170, 171, 172, 173, 174, 175, 176);
UPDATE `achievement_reward` SET `TitleH` = 0 WHERE `TitleH` IN
    (120, 121, 128, 129, 131, 139, 140, 158, 159, 160, 161, 163, 164, 165, 166, 170, 171, 172, 173, 174, 175, 176);
DELETE FROM `achievement_reward` WHERE `TitleA` = 0 AND `TitleH` = 0 AND `ItemID` = 0 AND `Sender` = 0 AND `MailTemplateID` = 0;
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('chartitles_dbc', 236);
DELETE FROM `chartitles_dbc` WHERE `ID` = 236;
INSERT INTO `chartitles_dbc` VALUES (236, 0, '%s, Angler of Dun Morogh', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 16712190, '%s, Angler of Dun Morogh', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 16712190, 191);
