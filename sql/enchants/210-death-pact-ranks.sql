-- Death Pact ranks 2 and 3 (48843, 48844) use the core's Death Pact script, as rank 1 (48743) does (James, 3 Dec 2026:
-- "the death knight talents should feed any pet"; DK pet audit of 3 Dec). Without it they had no pet check and no
-- target filter, so their instant kill could land on any friendly unit near the caster. With patches/38 the script
-- prefers your own undead and otherwise takes any pet of your own (players only). Data only. Before the build with
-- patches/38, ranks 2 and 3 sacrifice only your undead and probably do not heal you (the build lets the heal land on
-- the caster, as rank 1 does). The build needs this file: without it ranks 2 and 3 would have no target filter. Both
-- arrive from main together, and SQL is applied at every start, so this file is in place before any build with 38. Safe to run again: 000-reset removes the bindings
-- (listed in wcme_owned as core_script). Not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 48843), ('core_script', 48844);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (48843, 48844) AND `ScriptName` = 'spell_dk_death_pact';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (48843, 'spell_dk_death_pact'), (48844, 'spell_dk_death_pact');
