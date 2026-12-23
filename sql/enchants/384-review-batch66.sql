-- Ability review batch 66, group A (21 Dec 2026; CODE-NEW rows). The C++ is batch 66 group A at the end of
-- patches/55-talent-fixes.ps1.
--
-- Deflection (talent 40392; 13713, 13853, 13854): the rogue, warrior and paladin Deflection talents each say they do
-- not stack with the others, and nothing stopped them adding up. One same-effect group (2190318) now keeps only the
-- highest parry bonus. It lists each chain's first rank (13713, 16462, 20060, chained by Talent.dbc) and the ranks
-- the talent table leaves out of the chains (16465, 16466, 20063; 20064 has no effects). The rogue talent's Ghostly
-- Strike and Riposte damage and the paladin talent's Holy damage proc are other effects and stay whole. Data only:
-- no build; needs a server start. The five Deflection Mystic Enchants (919295, 1313854, 1316466, 1319298, 1320064)
-- joined it in review batch 159: a talent of one class and an enchant of another added up.
--
-- Throwing Specialization (CoA ranks 1105952, 1151679): their Deadly Throw interrupt now rolls its chance per combo
-- point. The binding needs the build; before it the interrupt keeps its flat 10% / 20% chance (the script is absent
-- and the rows below are skipped at startup).
--
-- Aggression and Cheat Death have no rows here: their changes are C++ only.
--
-- The spell group is not owned through wcme_owned: 000-reset needs its delete line (see the batch notes). The
-- binding uses a spell_wcme_ name, which 000-reset removes. No core row is changed. Safe to run again: this file
-- deletes its own rows before inserting. Not tested in game: unverified.

DELETE FROM `spell_group` WHERE `id` = 2190318;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190318, 13713),
(2190318, 16462),
(2190318, 16465),
(2190318, 16466),
(2190318, 20060),
(2190318, 20063),
(2190318, 919295),
(2190318, 1313854),
(2190318, 1316466),
(2190318, 1319298),
(2190318, 1320064);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2190318;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190318, 3, 'Deflection talents and Mystic Enchants: parry does not stack');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b66a_coa_throwing_interrupt';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1105952, 'spell_wcme_b66a_coa_throwing_interrupt'),
(1151679, 'spell_wcme_b66a_coa_throwing_interrupt');

-- Ability review batch 66 (21 Dec 2026), group B: CODE-NEW rows (Rogue and Shaman). Paraphrased; no tooltip text. The
-- scripts named here come with the next server build (patch 55's batch 66 group B section); until then their
-- bindings are only logged.
-- 1. Sinister Calling (talent 40749, 31216-31218): rank 3 (31218) gets a proc row on Hemorrhage's class bit (Rogue
--    flag 0x2000000, melee abilities, on hit) and spell_wcme_b66b_sinister_calling. After a restart its capstone combo
--    point (814189) comes only from Hemorrhage instead of every melee ability; with the build only when the target
--    already has a bleed. Ranks 1-2, the Gloomblade companion 31232 (file 151) and the CoA and Mystic Enchant copies
--    are data only and already work.
-- 2. Elemental Fury (talent 40470, 16089, 60184, 60185, 60187, 60188): new hidden helper 1190801 (Nature +x% and
--    other magic +y% damage, no end of its own, amounts set by the caster) and a binding on Clearcasting (16246, CoA
--    1116246). With the build ranks 1-4 give 180/185/190/195% spell crits as their text says (160/170/180/190
--    before), and while Clearcasting from Elemental Focus is up rank 5 adds the helper: Nature +6%, other magic +3%,
--    gone with Clearcasting. Before the build the helper is unused; rank 5 still adds only +3% through the
--    Clearcasting buff (lost while Elemental Oath is known). Only the highest crit damage talent counts (core group
--    2106089, already live).
-- 3. Reverberation (talent 40474, 16040, 16113, 16114): code only (binding). With the build Echoes of Earth (965977)
--    also raises Earth Shock's direct damage and never that of the Shock that granted it; a new one replaces the old.
--    The cooldown cut and the 33/66/100% proc row are already live (core rev_20261023_98).
-- 4. Dual Wield Specialization (Shaman talent 40733, 30816, 30818, 30819): code only (binding). With the build its
--    hit chance counts only while an off-hand weapon is equipped (checked every second). The off-hand proc part is
--    already live (core row and aura_hero_shaman_dual_wield_specialization); the CoA copies 1130816-1130819 already
--    do this through the core's own script.
-- 5. Frostbrand Weapon (ability 42049, 8033, 8038, 10456, 16355, 16356, 25500, 58794-58796): the imbue passives
--    965990-965998 get proc rows (melee hits, 8.8 a minute like the stock enchant) and
--    spell_wcme_b66b_frostbrand_passive. With the build a hit with the imbued weapon casts the rank's Frostbrand
--    Attack (Frost damage and the 50% slow for 8 sec): ranks 1-6 for the passive's damage, ranks 7-9 for the
--    attack's own damage, as each rank's text says. Before the build the procs do nothing (dummy effect). The CoA
--    ranks (1108033 chain) are combat enchants and already strike.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: 000-reset removes owned spell_dbc and spell_proc rows and every spell_wcme_ binding; this file deletes its
-- own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190801), ('spell_proc', 31218),
    ('spell_proc', 965990), ('spell_proc', 965991), ('spell_proc', 965992), ('spell_proc', 965993),
    ('spell_proc', 965994), ('spell_proc', 965995), ('spell_proc', 965996), ('spell_proc', 965997),
    ('spell_proc', 965998);

DELETE FROM `spell_dbc` WHERE `ID` = 1190801;
INSERT INTO `spell_dbc` VALUES
(1190801, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1,
1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 79, 79, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0,
118, 8, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 212, 0, 0, 'Elemental Fury', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0,
0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (31218, 965990, 965991, 965992, 965993, 965994, 965995, 965996, 965997,
    965998);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(31218, 0, 8, 0x2000000, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(965990, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 8.8, 0, 0, 0),
(965991, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 8.8, 0, 0, 0),
(965992, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 8.8, 0, 0, 0),
(965993, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 8.8, 0, 0, 0),
(965994, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 8.8, 0, 0, 0),
(965995, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 8.8, 0, 0, 0),
(965996, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 8.8, 0, 0, 0),
(965997, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 8.8, 0, 0, 0),
(965998, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 8.8, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b66b_sinister_calling',
    'spell_wcme_b66b_elemental_fury', 'spell_wcme_b66b_reverberation', 'spell_wcme_b66b_dual_wield_hit',
    'spell_wcme_b66b_frostbrand_passive');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(31218, 'spell_wcme_b66b_sinister_calling'),
(16246, 'spell_wcme_b66b_elemental_fury'), (1116246, 'spell_wcme_b66b_elemental_fury'),
(16040, 'spell_wcme_b66b_reverberation'), (16113, 'spell_wcme_b66b_reverberation'),
(16114, 'spell_wcme_b66b_reverberation'),
(30816, 'spell_wcme_b66b_dual_wield_hit'), (30818, 'spell_wcme_b66b_dual_wield_hit'),
(30819, 'spell_wcme_b66b_dual_wield_hit'),
(965990, 'spell_wcme_b66b_frostbrand_passive'), (965991, 'spell_wcme_b66b_frostbrand_passive'),
(965992, 'spell_wcme_b66b_frostbrand_passive'), (965993, 'spell_wcme_b66b_frostbrand_passive'),
(965994, 'spell_wcme_b66b_frostbrand_passive'), (965995, 'spell_wcme_b66b_frostbrand_passive'),
(965996, 'spell_wcme_b66b_frostbrand_passive'), (965997, 'spell_wcme_b66b_frostbrand_passive'),
(965998, 'spell_wcme_b66b_frostbrand_passive');
