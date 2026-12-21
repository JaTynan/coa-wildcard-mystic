-- Ability review batch 79, group B. The C++ is batch 79 group B at the end of patches/55-talent-fixes.ps1.
-- Paraphrased; no tooltip text.
--
-- 1. Furious Attacks (talent 40874; 46910, 46911): the core's proc rows have no spell phase, so only white hits could
--    apply the healing debuff. They now also count damaging melee abilities, at the same procs per minute (5.5 and
--    7.5), as the text and the client's proc flags say. Live after a restart. The Reborn copies say normal attacks
--    only: they have core rows of their own and stay as they are.
-- 2. Improved Berserker Stance (talent 40708; 29761): with the build, spell_wcme_b79b_raging_blow_copies lets Raging
--    Lunge (286391, 980708-980713) and the enchant-taught Raging Blow (2304837) add 1 sec to Recklessness too. The
--    core's script does it for Raging Blow 954836 only. Before the build these rows do nothing.
-- Enraged Regeneration, Fervor and Improved Cleave: no rows.
-- The proc rows replace core rows: 000-reset puts the core's rows back with the core's own values. Safe to run again:
-- this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 46910), ('spell_proc', 46911);

DELETE FROM `spell_proc` WHERE `SpellId` IN (46910, 46911);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(46910, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0x0, 5.5, 0, 0, 0),
(46911, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0x0, 7.5, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b79b_raging_blow_copies';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(286391, 'spell_wcme_b79b_raging_blow_copies'),
(980708, 'spell_wcme_b79b_raging_blow_copies'),
(980709, 'spell_wcme_b79b_raging_blow_copies'),
(980710, 'spell_wcme_b79b_raging_blow_copies'),
(980711, 'spell_wcme_b79b_raging_blow_copies'),
(980712, 'spell_wcme_b79b_raging_blow_copies'),
(980713, 'spell_wcme_b79b_raging_blow_copies'),
(2304837, 'spell_wcme_b79b_raging_blow_copies');
