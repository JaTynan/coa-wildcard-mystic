-- Serpent Form model (James, 10 Dec 2026): every spell that grants Serpent Form shows the snake, not only the Mystic Enchant's form.
-- The snake comes from spell_wcme_serpent_shape (patch mystic-enchants-scripts: it sets the snake display when the form's shapeshift
-- effect, effect 0, is applied), which file 043 binds to 982401 only. The ability card 275656 and CoA's copy 1575377 have the same
-- shapeshift effect 0, so the same script is bound to them too; a spell can hold several script rows, so their existing
-- spell_wcme_w1a_serpent_form rows (files 213 and 224) stay. The Rare enchant 852250 only modifies the form (no shapeshift of its own).
-- Safe to run again: 000-reset removes every spell_wcme_ binding at each start. Not tested in game: unverified.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (275656, 1575377) AND `ScriptName` = 'spell_wcme_serpent_shape';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(275656, 'spell_wcme_serpent_shape'),
(1575377, 'spell_wcme_serpent_shape');
