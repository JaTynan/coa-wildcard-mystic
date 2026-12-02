-- Death Pact ranks 2 and 3 (48843, 48844) use the core's Death Pact script, as rank 1 (48743) does (James, 3 Dec 2026:
-- "the death knight talents should feed any pet"; DK pet audit of 3 Dec). Without it they had no pet check and no
-- target filter, so their instant kill could land on any friendly unit near the caster. With patches/38 the script
-- accepts any of your own pets or your own undead. Data only; the binding needs the build with patches/38 to accept
-- non-undead pets, and works as stock (undead only) before it. Safe to run again: 000-reset removes the bindings
-- (listed in wcme_owned as core_script). Not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 48843), ('core_script', 48844);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (48843, 48844) AND `ScriptName` = 'spell_dk_death_pact';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (48843, 'spell_dk_death_pact'), (48844, 'spell_dk_death_pact');
