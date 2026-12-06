-- Fix wave 2, code batch 03 (6 Dec 2026): switches on the scripts in patches/55-talent-fixes.ps1, section "Fix wave 2,
-- code batch 03". Each script's comment there says what it does; in short:
--   Twilight Eruption (998840): its own data and its helper's (998843) stay as shipped. Its Mind Blast and Haunt proc (the
--     core's rule) cuts Lava Burst's cooldown (998844) instead of casting the helper; a script on every Lava Burst a player
--     can learn extends your own Vampiric Touch and Unstable Affliction on the target by the helper's 1 sec.
--   Felblade: every Chaos Bolt (stock ranks, CoA ranks and the other player copies) and every Fel Cleave (General ranks,
--     CoA ranks, 1576305) finishes the cooldown of each Felblade copy you have.
--   Demonic Influence 272728 and the Mystic Enchant's 1570974: when it gives the pet its buff (only in Metamorphosis, file
--     239 and the rule below), your other demons (summoned demons and Wild Imps) get it too. The enchant gets the same
--     Metamorphosis rule as the talent and the core's rule script (James, 7 Dec).
-- Sharpened Blade is a hook class in the same section and needs no rows.
--
-- Needs the build with this version of patches/55-talent-fixes.ps1. Until it is installed the names are unknown and
-- only logged, so these spells behave as file 239-241 left them, except Twilight Eruption: on the old build it behaves
-- as shipped (Mind Blast and Haunt set your rank 1 Vampiric Touch to 1 sec, no Lava Burst cut). Merge this together with
-- its build, so both go live the same patch night. Safe to run again: 000-reset removes every spell_wcme_ binding. Not
-- tested in game: unverified.
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_twilight_eruption_cut', 'spell_wcme_twilight_eruption_extend',
    'spell_wcme_felblade_reset', 'spell_wcme_demonic_influence_imps');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(998840, 'spell_wcme_twilight_eruption_cut'),
(51505, 'spell_wcme_twilight_eruption_extend'), (51559, 'spell_wcme_twilight_eruption_extend'),
(60043, 'spell_wcme_twilight_eruption_extend'), (954954, 'spell_wcme_twilight_eruption_extend'),
(954955, 'spell_wcme_twilight_eruption_extend'), (954956, 'spell_wcme_twilight_eruption_extend'),
(954957, 'spell_wcme_twilight_eruption_extend'), (1151505, 'spell_wcme_twilight_eruption_extend'),
(1160043, 'spell_wcme_twilight_eruption_extend'),
(50796, 'spell_wcme_felblade_reset'), (50865, 'spell_wcme_felblade_reset'), (50866, 'spell_wcme_felblade_reset'),
(59170, 'spell_wcme_felblade_reset'), (59171, 'spell_wcme_felblade_reset'), (59172, 'spell_wcme_felblade_reset'),
(802057, 'spell_wcme_felblade_reset'), (991941, 'spell_wcme_felblade_reset'), (992781, 'spell_wcme_felblade_reset'),
(1150796, 'spell_wcme_felblade_reset'), (1159170, 'spell_wcme_felblade_reset'), (1159171, 'spell_wcme_felblade_reset'),
(1159172, 'spell_wcme_felblade_reset'), (1250796, 'spell_wcme_felblade_reset'), (2572042, 'spell_wcme_felblade_reset'),
(276066, 'spell_wcme_felblade_reset'), (276084, 'spell_wcme_felblade_reset'), (276085, 'spell_wcme_felblade_reset'),
(276086, 'spell_wcme_felblade_reset'), (276087, 'spell_wcme_felblade_reset'), (276088, 'spell_wcme_felblade_reset'),
(276089, 'spell_wcme_felblade_reset'), (984167, 'spell_wcme_felblade_reset'), (984572, 'spell_wcme_felblade_reset'),
(984573, 'spell_wcme_felblade_reset'), (984574, 'spell_wcme_felblade_reset'), (984575, 'spell_wcme_felblade_reset'),
(984576, 'spell_wcme_felblade_reset'), (984577, 'spell_wcme_felblade_reset'), (984578, 'spell_wcme_felblade_reset'),
(1576305, 'spell_wcme_felblade_reset'),
(272728, 'spell_wcme_demonic_influence_imps'),
(1570974, 'spell_wcme_demonic_influence_imps');
-- The Mystic Enchant Demonic Influence (1570974): the talent's Metamorphosis rule (file 239) and the core's rule script.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 1570974);
DELETE FROM `spell_script_names` WHERE `spell_id` = 1570974 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (1570974, 'spell_ascension_mystic_enchant_proc');
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 1570974;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) SELECT 1570974, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`, `requires_aura`,
    `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    'WCME: Demonic Influence (Mystic Enchant): only while in Metamorphosis'
    FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 272728 AND `rule` = 200;
