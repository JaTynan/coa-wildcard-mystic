-- Fix wave 2, code batch 03 (6 Dec 2026): switches on the scripts in patches/55-talent-fixes.ps1, section "Fix wave 2,
-- code batch 03". Each script's comment there says what it does; in short:
--   Twilight Eruption: the helper 998843 (fired by Lava Burst damage, rule in file 239) extends every rank and copy of
--     your own Vampiric Touch and Unstable Affliction on the target; the helper's own effects no longer run.
--   Felblade: every Chaos Bolt (stock ranks, CoA ranks and the other player copies) and every Fel Cleave (General ranks,
--     CoA ranks, 1576305) finishes the cooldown of each Felblade copy you have.
--   Demonic Influence 272728: when it gives the pet its buff (only in Metamorphosis, file 239), your Wild Imps get it too.
-- Sharpened Blade is a hook class in the same section and needs no rows.
--
-- Needs the build with this version of patches/55-talent-fixes.ps1. Until it is installed the names are unknown and
-- only logged, so these spells behave as file 239-241 left them. Safe to run again: 000-reset removes every spell_wcme_
-- binding. Not tested in game: unverified.
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_twilight_eruption_extend', 'spell_wcme_felblade_reset',
    'spell_wcme_demonic_influence_imps');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(998843, 'spell_wcme_twilight_eruption_extend'),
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
(272728, 'spell_wcme_demonic_influence_imps');
