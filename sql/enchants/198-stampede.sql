-- Stampede (Wildcard ability 290060; pet audit group 6, 2 Dec 2026): binds the herd handler's ticker (290064) to the
-- core's own ticker script, as the core already does for the Reborn twin's ticker (1180064). With
-- patches/28-stampede.ps1 the handler (290063, creature 841091) runs 30 yards forward and the ticker casts the herd's
-- damage (290065) around it every 0.2 sec. On an older build the handler still stands still and nothing casts the
-- ticker, so the binding does nothing. Listed in wcme_owned as core_script, so 000-reset removes it.
-- Safe to run again. Not tested in game: unverified until a player report or an automated test.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 290064);
DELETE FROM `spell_script_names` WHERE `spell_id` = 290064 AND `ScriptName` = 'aura_ascension_summoned_effect_tick';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (290064, 'aura_ascension_summoned_effect_tick');
-- The hit cap (James, 2 Dec 2026: "Stampede capped at 8"): at most 8 hits per enemy from one herd, for the Wildcard hit
-- (290065) and the Reborn twin's (1180065). The script is in patches/28-stampede.ps1; 000-reset removes spell_wcme_ rows.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (290065, 1180065) AND `ScriptName` = 'spell_wcme_stampede_hit_cap';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (290065, 'spell_wcme_stampede_hit_cap'),
    (1180065, 'spell_wcme_stampede_hit_cap');
