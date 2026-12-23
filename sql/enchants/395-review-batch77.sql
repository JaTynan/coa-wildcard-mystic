-- Ability review batch 77, group B (21 Dec 2026; wave 1 re-check). Paraphrased; no tooltip text.
-- 1. Mocking Blow (ability 40054, 694): Ascension's stock version always deals its weapon damage, but the core's script
--    spell_warr_mocking_blow took the damage away on targets immune to taunts (most bosses), a rule only the CoA copy
--    (1100694) has in its text. The stock binding is removed; the CoA copy keeps the rule through its own row,
--    which the core ships (rev_20261010_10_custom_races_world.sql). Data only: live at the next start.
-- 2. Overpower (40199, 7384): no rows; the combo point and dodge state fix is code (patch 55, batch 77 group B) and
--    needs the build. Before it, Overpower itself works, but the end of its window wipes a Hero's combo points.
-- 3. Mace Specialization (40352), Mortal Strike (40362), Rend (40063): no change.
-- Removing this file: 000-reset puts the stock binding back.
-- Not tested in game: unverified.

DELETE FROM `spell_script_names` WHERE `spell_id` = 694 AND `ScriptName` = 'spell_warr_mocking_blow';
