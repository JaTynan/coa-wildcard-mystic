-- Cauterizing Fire gains 60% of your healing power (27 Dec 2026, from the final balance pass): every rank of the
-- ability's first heal, and of the version that the Legendary Cauterizing Flames (86460) puts in Fireball's place. The
-- spells had no row and carry no share of their own, so healing power did nothing. The healing over time and the damage
-- stay as they are. The core has no rows for these spells, so there is nothing for 000-reset to put back.
-- Data only, read when the server starts. Safe to run again. Tried on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 86464), ('spell_bonus_data', 86486), ('spell_bonus_data', 86491),
    ('spell_bonus_data', 86496), ('spell_bonus_data', 86501), ('spell_bonus_data', 86510),
    ('spell_bonus_data', 86513), ('spell_bonus_data', 86517), ('spell_bonus_data', 86521),
    ('spell_bonus_data', 86524), ('spell_bonus_data', 86527), ('spell_bonus_data', 86530),
    ('spell_bonus_data', 86533), ('spell_bonus_data', 86536), ('spell_bonus_data', 86539),
    ('spell_bonus_data', 86542), ('spell_bonus_data', 271212), ('spell_bonus_data', 271235),
    ('spell_bonus_data', 271237), ('spell_bonus_data', 271239), ('spell_bonus_data', 271241),
    ('spell_bonus_data', 271243), ('spell_bonus_data', 271245), ('spell_bonus_data', 271247),
    ('spell_bonus_data', 271249), ('spell_bonus_data', 271251), ('spell_bonus_data', 271253),
    ('spell_bonus_data', 271255), ('spell_bonus_data', 271257), ('spell_bonus_data', 271259),
    ('spell_bonus_data', 271261), ('spell_bonus_data', 271263);

DELETE FROM `spell_bonus_data` WHERE `entry` IN
    (86464, 86486, 86491, 86496, 86501, 86510, 86513, 86517, 86521, 86524, 86527, 86530, 86533, 86536, 86539, 86542,
    271212, 271235, 271237, 271239, 271241, 271243, 271245, 271247, 271249, 271251, 271253, 271255, 271257, 271259,
    271261, 271263);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(86464, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86486, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86491, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86496, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86501, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86510, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86513, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86517, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86521, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86524, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86527, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86530, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86533, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86536, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86539, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(86542, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271212, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271235, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271237, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271239, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271241, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271243, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271245, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271247, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271249, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271251, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271253, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271255, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271257, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271259, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271261, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal'),
(271263, 0.6, 0, 0, 0, 'WCME: Cauterizing Fire heal');
