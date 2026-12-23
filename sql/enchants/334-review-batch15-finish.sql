-- Ability review batch 15 finish (17 Dec 2026). Paraphrased; no tooltip text. The behaviour is C++ (patch 55, "batch 15
-- finish" section). Until that build: Ancient of Lore slows you by the class copy's 30% instead of 50% (on you only),
-- and the Epic Desperation (81503) does nothing (its stand-in twin link is gone).
-- Ancient of Lore (281260): bound to the form script Ancient of War already uses; the 50% slow (281262) now sits on the
-- caster only and stays while either Wildcard Ancient form is up. File 263's aura link put the slow on every party
-- member the form's aura reached; that row is removed from 263, and deleted here too.
-- Desperation, Epic enchant (81503): its twin link to 1581832 (another effect) is removed from 003 and deleted here;
-- Bloodthirst's own bonus by missing health is the C++.
-- Build: Firepot Drone (289190): no rows; charges are C++ plus the client charge rows (client-patch/custom_spells.py).
-- Safe to run again: 000-reset removes core_script bindings and WCME: links first. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 281260);

DELETE FROM `spell_script_names` WHERE `spell_id` = 281260 AND `ScriptName` = 'aura_ascension_ancient_war';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(281260, 'aura_ascension_ancient_war');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 281260 AND `spell_effect` = 281262 AND `type` = 2;
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 81503 AND `spell_effect` = 1581832 AND `type` = 2;
