-- Serpent Form copies (3 Dec 2026, PR hero-stat-paths): binds the fix wave 1 A aura script spell_wcme_w1a_serpent_form
-- (patch 55) to CoA's copy 1575377 and to the Mystic Enchant's form 982401, as file 213 binds it to 275656. All three
-- are the same cat-form shapeshift in the client data (effect 0 shapeshift into cat form, effect 1 a 0% speed place
-- holder, effect 2 a periodic dummy), and the script hooks effect 0. It makes the server work attack power out again
-- when the form starts and ends; the player hook in the same section gives the form's 25% of Agility once (and the
-- Hero Cat Form hook stands aside for all three). 982401 keeps its own spell_wcme_serpent_shape row (file 043): a spell
-- may have several script rows.
--
-- Needs the build that contains this version of patch 55. Until then the server logs the script name as unknown for
-- these two rows and nothing changes. Not tested in game.
--
-- Safe to run again: 000-reset removes every spell_wcme_ binding first, and the DELETE below removes only these rows.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (1575377, 982401) AND `ScriptName` = 'spell_wcme_w1a_serpent_form';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1575377, 'spell_wcme_w1a_serpent_form'),
(982401, 'spell_wcme_w1a_serpent_form');
