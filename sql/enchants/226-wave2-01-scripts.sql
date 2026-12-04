-- Fix wave 2, batch 01 (4 Dec 2026): switches on the scripts in patches/55-talent-fixes.ps1, section "Fix wave 2,
-- batch 01". Each script's comment there says what it does; in short:
--   Madness of the Old Gods 272960: every Tentacle of the Old Gods summon spell (572302, 272951, 284809, 965446,
--     992728, 1588181 and the CoA Void Herald's 1571328) gives the holder Madness of the Old Gods (272952).
--   Electrified Grasp 273059 (CoA 1571514): Stormbringer's Lightning Blast (273057, CoA 1571492) lays its slowing
--     ground only for a holder of Electrified Grasp.
--   Goldrinn's Guile 275743 (CoA 1575540): the finisher roll; its General buff 275755: Vampiric Touch's 75% more.
--   Goremaw's Bite 277924: the finisher roll; its buff 277923: the Shadow lash and the 5 combo points on the target.
--   Swashbuckling Duelist 276668, 276667 (CoA 1577694, 1577714): Sinister Strike while Swashbuckling gives the buff;
--     the buffs 997054 (CoA 1577715): the next Mongoose Bite while Swashbuckling uses it.
-- I Have The High Ground, Duck Hunting and Spectre are a hook class in the same section and need no rows.
--
-- Needs the build with this version of patches/55-talent-fixes.ps1. Until it is installed the names are unknown and
-- only logged, so these spells behave as before. Safe to run again: 000-reset removes every spell_wcme_ binding.
-- Not tested in game: unverified.
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_madness_old_gods_summon',
    'spell_wcme_electrified_grasp_gate', 'spell_wcme_goldrinns_guile_talent', 'spell_wcme_goldrinns_guile_buff',
    'spell_wcme_goremaws_bite_talent', 'spell_wcme_goremaws_bite_buff', 'spell_wcme_swashbuckling_duelist',
    'spell_wcme_swashbuckling_duelist_buff');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(572302, 'spell_wcme_madness_old_gods_summon'), (272951, 'spell_wcme_madness_old_gods_summon'),
(284809, 'spell_wcme_madness_old_gods_summon'), (965446, 'spell_wcme_madness_old_gods_summon'),
(992728, 'spell_wcme_madness_old_gods_summon'), (1588181, 'spell_wcme_madness_old_gods_summon'),
(1571328, 'spell_wcme_madness_old_gods_summon'),
(273057, 'spell_wcme_electrified_grasp_gate'), (1571492, 'spell_wcme_electrified_grasp_gate'),
(275743, 'spell_wcme_goldrinns_guile_talent'), (1575540, 'spell_wcme_goldrinns_guile_talent'),
(275755, 'spell_wcme_goldrinns_guile_buff'),
(277924, 'spell_wcme_goremaws_bite_talent'),
(277923, 'spell_wcme_goremaws_bite_buff'),
(276668, 'spell_wcme_swashbuckling_duelist'), (276667, 'spell_wcme_swashbuckling_duelist'),
(1577694, 'spell_wcme_swashbuckling_duelist'), (1577714, 'spell_wcme_swashbuckling_duelist'),
(997054, 'spell_wcme_swashbuckling_duelist_buff'), (1577715, 'spell_wcme_swashbuckling_duelist_buff');
