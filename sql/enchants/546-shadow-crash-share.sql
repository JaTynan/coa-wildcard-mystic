-- Pure Shadow's Shadow Crash (977714): 75% less damage (27 Dec 2026, from the final balance pass). The spell had no row,
-- so the server used the 57.96% of spell power in its own data; now 14.49%. Its base damage is in
-- 496-balance-numbers.sql (client-patch/tuning_rows.py). Only the Legendary's crash: the core's (273455) is another one.
-- Data only, read when the server starts. Safe to run again: 000-reset removes the row first. Not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 977714);

DELETE FROM `spell_bonus_data` WHERE `entry` = 977714;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(977714, 0.1449, 0, 0, 0, 'WCME: Shadow Crash (Pure Shadow)');
