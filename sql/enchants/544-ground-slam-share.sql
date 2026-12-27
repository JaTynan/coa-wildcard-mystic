-- Ground Slam (984201 and its ranks), which the Legendary Son of Gruul (984200) gives in place of Sundering: its text
-- promises 209.475% of attack and spell power on top of its base damage, and the server gave none. It hit for about
-- half of what Sundering does, so the Legendary made a build weaker (27 Dec 2026). Every rank has a row. Compound Shot's
-- share is code (patches/J9-compound-shot-share.ps1). Data only, live from the next patch night. Safe to run again.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 984201),
('spell_bonus_data', 984456),
('spell_bonus_data', 984457),
('spell_bonus_data', 984458),
('spell_bonus_data', 984459);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (984201, 984456, 984457, 984458, 984459);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984201, 2.09475, 0, 2.09475, 0, 'WCME: Ground Slam (Son of Gruul)'),
(984456, 2.09475, 0, 2.09475, 0, 'WCME: Ground Slam (Son of Gruul)'),
(984457, 2.09475, 0, 2.09475, 0, 'WCME: Ground Slam (Son of Gruul)'),
(984458, 2.09475, 0, 2.09475, 0, 'WCME: Ground Slam (Son of Gruul)'),
(984459, 2.09475, 0, 2.09475, 0, 'WCME: Ground Slam (Son of Gruul)');
