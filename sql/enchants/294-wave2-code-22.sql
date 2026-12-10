-- Fix wave 2, code batch 22 (10 Dec 2026): the code parts that data batch 22 (files 292 and 293) left out. Switches on the script
-- in patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 22"; that section's other two parts need no rows:
--   Rocket Launcher (138310, damage spell 289146) and Snapseed (138333, 289330-289336): the attack power share of their file 292
--     rows reads ranged attack power, as their tooltips say.
--   Cold Blood (40421, 14177): its damage helper 530921 (file 293) gives 10% against players instead of 20%.
--   Ember Touch (138340, 289415-289423; the enchant 850212 teaches the same spells): each rank's heal adds half the caster's
--     Spirit, on top of file 292's 0.08 bonus healing. The Pyromancer class copy (800818 and its ranks) has its own Spirit
--     scaling in the core and is not bound.
--
-- Until that build the bindings below name a script the server does not have (it logs it and goes on). Safe to run again:
-- 000-reset removes every spell_wcme_ binding. Not tested in game: unverified.
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_w2c22_ember_touch';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(289415, 'spell_wcme_w2c22_ember_touch'),
(289416, 'spell_wcme_w2c22_ember_touch'),
(289417, 'spell_wcme_w2c22_ember_touch'),
(289418, 'spell_wcme_w2c22_ember_touch'),
(289419, 'spell_wcme_w2c22_ember_touch'),
(289420, 'spell_wcme_w2c22_ember_touch'),
(289421, 'spell_wcme_w2c22_ember_touch'),
(289422, 'spell_wcme_w2c22_ember_touch'),
(289423, 'spell_wcme_w2c22_ember_touch');
