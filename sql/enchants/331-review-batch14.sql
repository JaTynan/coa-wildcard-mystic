-- Ability review batch 14 (17 Dec 2026; priority-1 code rows: the Execution and thirst copies). Paraphrased; no
-- tooltip text. The amounts are C++ (patch 55, review batch 14).
-- 1. Burning, Frozen, Storming, Shadowy, Righteous and Arcane Execution (chains 913060, 913070, 913080, 913090, 913100,
--    913110): Execute copies that no script ran, so they spent rage and did nothing. Bound to Execute's script, which
--    patch 55 makes cast each chain's own damage spell (913474-913479) at 65%; until the build they hit as plain Execute.
-- 2. Flamethirst, Hailthirst, Stormthirst, Duskthirst, Dawnthirst and Manathirst (910300-910400, one spell each):
--    Bloodthirst copies with no script, so they hit for their attack power percent as a flat number and never set up
--    the healing hits. Bound to Bloodthirst's script; the bleed bonus comes with the build.
-- Safe to run again: 000-reset removes core_script bindings first. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', -913060), ('core_script', -913070), ('core_script', -913080), ('core_script', -913090),
('core_script', -913100), ('core_script', -913110),
('core_script', 910300), ('core_script', 910320), ('core_script', 910340), ('core_script', 910360),
('core_script', 910380), ('core_script', 910400);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (-913060, -913070, -913080, -913090, -913100, -913110)
    AND `ScriptName` = 'spell_warr_execute';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-913060, 'spell_warr_execute'),
(-913070, 'spell_warr_execute'),
(-913080, 'spell_warr_execute'),
(-913090, 'spell_warr_execute'),
(-913100, 'spell_warr_execute'),
(-913110, 'spell_warr_execute');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (910300, 910320, 910340, 910360, 910380, 910400)
    AND `ScriptName` = 'spell_warr_bloodthirst';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(910300, 'spell_warr_bloodthirst'),
(910320, 'spell_warr_bloodthirst'),
(910340, 'spell_warr_bloodthirst'),
(910360, 'spell_warr_bloodthirst'),
(910380, 'spell_warr_bloodthirst'),
(910400, 'spell_warr_bloodthirst');
