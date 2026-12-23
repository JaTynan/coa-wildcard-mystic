-- Hand of Gul'dan's Wild Imps (card 41964 and Mystic Enchant 1398206), 23 Dec 2026. Paraphrased; no tooltip text.
-- Each imp's Firebolt (413110; 1413110 for the enchant) added 71.4% of the caster's full spell power. That share is made
-- for a warlock pet's own Firebolt (3110), whose spell power is only about 15% of its master's; the imps read the
-- caster's own spell power instead. They now add 10.7% (71.4% of 15%), as a normal pet does. The bolt's flat damage, the
-- meteor and the talents that raise Firebolt are unchanged. James chose the cut on 23 Dec. Live at the next start.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting. The core has no
-- row for either spell. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 413110), ('spell_bonus_data', 1413110);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (413110, 1413110);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(413110, 0.107, 0, 0, 0, 'WCME: Wild Imp Firebolt (0.714 of a pet''s 15% share)'),
(1413110, 0.107, 0, 0, 0, 'WCME: Wild Imp Firebolt, Hand of Gul''dan enchant (0.714 of a pet''s 15% share)');
