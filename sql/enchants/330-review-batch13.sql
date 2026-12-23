-- Ability review batch 13 (17 Dec 2026; priority-1 code rows: the Mangle and Spree copies). Paraphrased; no tooltip
-- text. The Mangle copies are C++ only (patch 55, review batch 13: the core's entry-spell table).
-- 1. Flare, Storm, Void, Dawn and Aether Spree (913450, 913456, 913459, 913462, 913465): copies of Frost Spree (913453,
--    bound by the core) that no script ran, so the cast did nothing. Bound to the core's Frost Spree script. Patch 55
--    makes that script strike with each copy's own Blitz (the next id); until the build, every copy strikes with Frost
--    Blitz.
-- Safe to run again: 000-reset removes core_script bindings first. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 913450), ('core_script', 913456), ('core_script', 913459), ('core_script', 913462), ('core_script', 913465);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (913450, 913456, 913459, 913462, 913465)
    AND `ScriptName` = 'spell_ascension_wildcard_frost_spree';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(913450, 'spell_ascension_wildcard_frost_spree'),
(913456, 'spell_ascension_wildcard_frost_spree'),
(913459, 'spell_ascension_wildcard_frost_spree'),
(913462, 'spell_ascension_wildcard_frost_spree'),
(913465, 'spell_ascension_wildcard_frost_spree');
