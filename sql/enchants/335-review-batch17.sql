-- Ability review batch 17 (17 Dec 2026), group A. Paraphrased; no tooltip text. Flame Nova, Forbidden Powers,
-- Guardians of the Grove and Roots of The Forest are C++ (patch 55, review batch 17 group A); these rows only give it
-- data.
-- 1. Flame Nova (278040): the extra Fire Nova explosion (278042) takes its whole amount from the C++ (half of the
--    Fire Nova rank's base plus its spell power share), so its server row drops its own level scaling, random part and
--    spell power coefficient.
-- 2. Forbidden Powers (271998): Forbidden Technique's Shadow Dance (271999) gets aura script
--    spell_wcme_shadow_trickster_dance (back to your Shadow when it ends; with the talent the Shadow is absorbed and
--    you gain Shadow Power 271983). Shadow Power procs on ranged abilities that hit
--    (spell_wcme_forbidden_shadow_power): a Shadow Dagger (271987) and 3 sec off Forbidden Technique (271988; 1 sec
--    against players, 271989).
-- 3. Fury of the King (278660): the core rule stacks the buff (278661) only on the stock finishers; the Bronzebeard
--    copies of Rip, Ferocious Bite and Maim now count too (rule 1, Berserk either copy). The damage copy never happened
--    (the core rule casts a marker, 278659): the talent's server row moves that part to a dummy effect 2 that casts
--    278662 for the tick's damage (100%, 25% against players) from every physical Feral damage-over-time effect (Rip,
--    Rake, Lacerate, Pounce Bleed, every rank and copy), at 20% per Fury of the King stack (one rule per stack count
--    1-4 and one for 5, so exactly one rule matches a tick whatever the row order). The buff's 6 proc charges
--    (no proc flags, nothing uses them) are dropped so the stack count reads right.
-- 4. Guardians of the Grove (270495, Mystic Enchant 81467) with TIMBERRR (281462): new hidden server-side helper 1190088
--    (healing done -20%, no time limit) that the C++ puts on each Grove treant when you have TIMBERRR; no client row, it
--    is only ever on the treant. Guardians of the Grove and Roots of The Forest (282024, Mystic Enchant 81466) need no
--    other rows (C++ reads the auras directly).
-- No 000-reset edits: bindings are spell_wcme_ scripts, rules are WCME:, the other rows are listed in wcme_owned.
-- Safe to run again: 000-reset removes them first. Not tested in game: unverified. Until the build, Flame Nova and
-- Forbidden Powers stay as they were (no script); Fury of the King's data works without a build.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 278042), ('spell_proc', 271983), ('spell_dbc', 278660), ('spell_dbc', 278661),
('spell_dbc', 1190088);

DELETE FROM `spell_proc` WHERE `SpellId` IN (271983);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(271983, 0, 0, 0x0, 0x0, 0x0, 0x100, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (271999, 271983)
    AND `ScriptName` IN ('spell_wcme_shadow_trickster_dance', 'spell_wcme_forbidden_shadow_power');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(271999, 'spell_wcme_shadow_trickster_dance'),
(271983, 'spell_wcme_forbidden_shadow_power');

DELETE FROM `spell_dbc` WHERE `ID` IN (278042, 278660, 278661, 1190088);
INSERT INTO `spell_dbc` VALUES
(278042, 0, 0, 0, 65536, 136, 1073741824, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 80, 1, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 0, 0, 1, 0.0, 0.0, 0.0, -50, 0, -1, 0, 0, 0, 87, 0, 0, 16, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 14908, 0, 33, 0, 0, 'Fire Nova (Flame Nova)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 2147745792, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(278660, 0, 0, 0, 448, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 40, 40, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 6, 0, 0, 1, 0.0, 0.0, 0.0, -1, 0, -1, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 42, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 278661, 0, 278662, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 56309, 0, 0, 'Fury of the King', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(278661, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 29, 0, 0, 0, 0, 0, 6, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 4, 4, 19, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 79, 138, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 18, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42852, 0, 56309, 0, 0, 'Fury of the King', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190088, 0, 0, 0, 2147484096, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -21, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 136, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'TIMBERRR (Grove treant healing)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 278660 AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(278660, 0, 1, 'cast', 0, '1101079 1109492 1109493 1109752 1109894 1109896 1127008 1149799 1149800 1122568 1122827 1122828 1122829 1131018 1124248 1148576 1148577 1122570 1149802', 100, 0, '50334 1150334', '', '', '', '', 0, 0, 'WCME: Fury of the King: Bronzebeard copies of the finishers stack it under Berserk'),
(278660, 2, 0, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 100, 0, '', '', 'target_player stacks:278661>=5', '', '278662', 25, 0, 'WCME: Fury of the King: 100% at 5+ stacks, 25% of the tick vs players'),
(278660, 2, 1, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 80, 0, '', '', 'target_player stacks:278661=4', '', '278662', 25, 0, 'WCME: Fury of the King: 80% at 4 stacks, 25% of the tick vs players'),
(278660, 2, 2, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 60, 0, '', '', 'target_player stacks:278661=3', '', '278662', 25, 0, 'WCME: Fury of the King: 60% at 3 stacks, 25% of the tick vs players'),
(278660, 2, 3, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 40, 0, '', '', 'target_player stacks:278661=2', '', '278662', 25, 0, 'WCME: Fury of the King: 40% at 2 stacks, 25% of the tick vs players'),
(278660, 2, 4, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 20, 0, '', '', 'target_player stacks:278661=1', '', '278662', 25, 0, 'WCME: Fury of the King: 20% at 1 stack, 25% of the tick vs players'),
(278660, 2, 5, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 100, 0, '', '', 'target_not_player stacks:278661>=5', '', '278662', 100, 0, 'WCME: Fury of the King: 100% at 5+ stacks, 100% of the tick vs others'),
(278660, 2, 6, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 80, 0, '', '', 'target_not_player stacks:278661=4', '', '278662', 100, 0, 'WCME: Fury of the King: 80% at 4 stacks, 100% of the tick vs others'),
(278660, 2, 7, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 60, 0, '', '', 'target_not_player stacks:278661=3', '', '278662', 100, 0, 'WCME: Fury of the King: 60% at 3 stacks, 100% of the tick vs others'),
(278660, 2, 8, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 40, 0, '', '', 'target_not_player stacks:278661=2', '', '278662', 100, 0, 'WCME: Fury of the King: 40% at 2 stacks, 100% of the tick vs others'),
(278660, 2, 9, 'periodic_damage', 0, '1079 1080 1081 1822 1823 1824 1826 9007 9492 9493 9752 9824 9826 9894 9896 9904 24331 27003 27007 27008 27556 27638 33745 36332 48567 48568 48573 48574 49799 49800 49804 100331 182200 254120 300933 300934 300935 300936 300937 300938 300939 350039 355247 806670 806671 975312 1002198 1101079 1101822 1101823 1101824 1109007 1109492 1109493 1109752 1109824 1109826 1109894 1109896 1109904 1124331 1124332 1127003 1127007 1127008 1127556 1127638 1133745 1133746 1133747 1136332 1148567 1148568 1148573 1148574 1148580 1148581 1149799 1149800 1149804 1159881 1159882 1159883 1159884 1159885 1159886 1578756 1578758 1578759 1578762 1578764', 20, 0, '', '', 'target_not_player stacks:278661=1', '', '278662', 100, 0, 'WCME: Fury of the King: 20% at 1 stack, 100% of the tick vs others');

-- Ability review batch 17, group B (17 Dec 2026). Paraphrased; no tooltip text. Most of the behaviour is C++
-- (patch 55, review batch 17 group B); these rows bind and feed it. Instigator is data only.
-- 1. Hallucination (280805, also taught by the enchant 850218): bound to spell_wcme_hallucination, the Cultist copy's
--    threat wipe and 3 running copies for any Hero. Until the build the script name is unknown and the spell keeps
--    only its snare and root removal.
-- 2. Healing Seeds (273425, enchant copy 1572015): a proc row for Healing Touch heals that are not critical, read by
--    spell_wcme_healing_seeds, which plants Living Seed with your best known Living Seed rank's chance and percent.
--    Until the build the row only feeds an unknown script name (no effect).
-- 3. Instigator (977915): Mystic Enchant bonus rule: Ghostly Strike and Riposte (every damaging rank and copy) deal the
--    talent's 50% more damage to targets above 75% health. Read at server start, no build needed.
-- 4. Kingsbane (277580; the Epic enchant 984687 teaches 984683): spell power and attack power from the tooltips
--    (277580: 24% each on the hit; 277581: 12% each per tick, 7 ticks; 984683: 100% each on the hit; 984684: 18.8%
--    each per tick), and the cast puts its ramp aura (277582, 984685) on you. The ramp aura's proc row and script
--    (spell_wcme_kingsbane_ramp) add a stack on each Deadly, Instant or Wound Poison you apply to a target that has
--    your Kingsbane damage over time. Until the build the ramp aura sits on you and does nothing.
-- Icebound Ancestry (289275) needs no rows: the C++ converts it like its class twin.
-- No 000-reset edits: the bindings are spell_wcme_ scripts, the bonus rule is marked WCME:, the links are marked
-- WCME:, and the proc and coefficient rows are listed in wcme_owned.
-- Safe to run again: 000-reset removes all of them first. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 273425), ('spell_proc', 1572015), ('spell_proc', 277582), ('spell_proc', 984685),
('spell_bonus_data', 277580), ('spell_bonus_data', 277581), ('spell_bonus_data', 984683),
('spell_bonus_data', 984684);

DELETE FROM `spell_script_names` WHERE `spell_id` = 280805 AND `ScriptName` = 'spell_wcme_hallucination';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (273425, 1572015) AND `ScriptName` = 'spell_wcme_healing_seeds';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (277582, 984685) AND `ScriptName` = 'spell_wcme_kingsbane_ramp';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280805, 'spell_wcme_hallucination'),
(273425, 'spell_wcme_healing_seeds'),
(1572015, 'spell_wcme_healing_seeds'),
(277582, 'spell_wcme_kingsbane_ramp'),
(984685, 'spell_wcme_kingsbane_ramp');

DELETE FROM `spell_proc` WHERE `SpellId` IN (273425, 1572015, 277582, 984685);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(273425, 0, 0, 0x0, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x1, 0x0, 0x0, 0, 100, 0, 0),
(1572015, 0, 0, 0x0, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x1, 0x0, 0x0, 0, 100, 0, 0),
(277582, 0, 0, 0x0, 0x0, 0x0, 0x11000, 0x5, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(984685, 0, 0, 0x0, 0x0, 0x0, 0x11000, 0x5, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (277580, 277581, 984683, 984684);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(277580, 0.24, 0, 0.24, 0, 'WCME: Kingsbane hit, 24% spell power and attack power'),
(277581, 0, 0.12, 0, 0.12, 'WCME: Kingsbane damage over time, 12% spell power and attack power per tick'),
(984683, 1, 0, 1, 0, 'WCME: Kingsbane (Epic enchant copy) hit, 100% spell power and attack power'),
(984684, 0, 0.188, 0, 0.188, 'WCME: Kingsbane (Epic enchant copy) damage over time, 18.8% per tick');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (277580, 984683) AND `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(277580, 277582, 0, 'WCME: Kingsbane cast gives the ramp aura (poison applications add ramp stacks)'),
(984683, 984685, 0, 'WCME: Kingsbane (Epic enchant copy) cast gives the ramp aura');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 977915 AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(977915, 0, 0, 'damage', '14278 31022 1114278 1214278 1464278 14251 34097 34099 41392 254323 1114251 1134097 1134099 1141392 1214251 1464251',
    0, 0, '', '', '', 0, 'target_health>75', 0, 1, 'WCME: Instigator: Ghostly Strike and Riposte +50% on targets above 75% health');
