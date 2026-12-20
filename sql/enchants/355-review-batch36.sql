-- Ability review batch 36 (20 Dec 2026), group C: CODE-IDS rows. Paraphrased; no tooltip text. Green Salve, Spore,
-- Starcall and Shadowflame need the next server build (patch 55's batch 36 group C section); Guile of Elune and Lava
-- Rush are data only and work at once.
-- 1. Green Salve (Wildcard Hero ability 138253, ranks 280860-280868): spell_wcme_b36c_green_salve sends the closing
--    jump heal (280869) to the nearby party or raid member with the lowest health (not the salve's own target), and
--    spell_wcme_b36c_green_salve_seek keeps it to that one ally. The jump heal gets the spell power and attack power
--    shares its text gives (0.1 and 0.05); it had none.
-- 2. Spore (Wildcard Hero ability 138273, ranks 281090-281096): spell_wcme_b36c_spore drops the Mushroom zone (281098)
--    below the target 10 sec after the hit; spell_wcme_b36c_spore_mushroom skips the zone's Venomancer creature. The
--    hit gets its text's spell power and attack power shares (0.12 and 0.08) and the Mushroom's blast (281099) its
--    spell power share (0.2); none had any. The blast's own row (281099) keeps its growth cap at level 18 but has no
--    spell level, which lifts the low-level cut (x0.125) on its spell power share; the core's scaling curve then
--    gives about the text's damage at level 80.
-- 3. Starcall (Wildcard Hero ability 138320, 289250): spell_wcme_b36c_starcall adds half the Hero's block value to the
--    hit (assumed: half, as the Starcaller's own Starcall 801996 does; the text gives no number).
-- 4. Shadowflame (Warlock ability 41912): C++ only (patch 55), no rows here; ranks 3-7 leave their own damage
--    over time.
-- 5. Guile of Elune (talent 42411, ranks 965207 and 965209; Mystic Enchant 3553 teaches rank 1): rank 2 gets rank 1's
--    rule (rule 200, the same 156 Shred, Mangle, Rake, Claw, Rip and Ferocious Bite ids, criticals only), proc row
--    and binding, so it gives its own 3% buff (965210) on those criticals at the same 20% chance, not on any periodic
--    tick. The two ranks' buffs (965208, 965210) form spell group 2190013: one at a time, the stronger kept.
-- 6. Lava Rush (talent 42417, ranks 965261-965265; Mystic Enchant 3561 is rank 1): rank 1 also fires on the CoA Lava
--    Lash copies 1160103 and 1260103 (rule 200; the core's rule lists only 60103). Ranks 2-5 already fire on every
--    Lava Lash copy by class mask; their text gives no chance, so their client chances (21-24%) stay (the odd order
--    is a balance-pass note). Their text's 10% haste: ranks 2-5 are bound to spell_wcme_b36c_lava_rush_haste, which
--    passes their 10 to the shared buff 965260 (5% for rank 1). Until the build ranks 2-5 keep giving 5%.
-- Lead: 000-reset gains the spell group lines for 2190013 and 2190014 (spell_group and spell_group_stack_rules).
-- Until the build, Green Salve, Spore, Starcall and Shadowflame keep the old behaviour (the new script names are
-- unknown and logged); the coefficients, the 281099 row, rules, proc rows, bindings and the spell group work at once.
-- Safe to run again: 000-reset removes owned spell_bonus_data, spell_proc, spell_dbc and core_script rows, every
-- spell_wcme_ binding and every WCME: rule (and, once added, group 2190013); this file deletes its own rows before
-- inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 280869), ('spell_bonus_data', 281090),
    ('spell_bonus_data', 281099), ('spell_dbc', 281099), ('spell_proc', 965209), ('core_script', 965209);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (280869, 281090, 281099);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280869, 0.1, 0, 0.05, 0, 'Green Salve: jump heal, spell power and attack power'),
(281090, 0.12, 0, 0.08, 0, 'Spore: hit, spell power and attack power (all ranks; the damage over time has none)'),
(281099, 0.2, 0, 0, 0, 'Spore: Mushroom blast, spell power');

DELETE FROM `spell_dbc` WHERE `ID` = 281099;
INSERT INTO `spell_dbc` VALUES
(281099, 0, 0, 0, 0, 0, 0, 1342177280, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
0, 101, 0, 18, 10, 0, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
0, 2, 0, 0, 16, 1, 1, 4.0, 0.0, 0.0, 63, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0,
0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1000225, 0, 7676, 0, 0,
'Mushroom', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190,
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 35, 0, 256, 0, 0, 1, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 182, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (-280860, 280869, -281090, 281098, 289250) AND `ScriptName` IN
    ('spell_wcme_b36c_green_salve', 'spell_wcme_b36c_green_salve_seek', 'spell_wcme_b36c_spore',
    'spell_wcme_b36c_spore_mushroom', 'spell_wcme_b36c_starcall');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-280860, 'spell_wcme_b36c_green_salve'),
(280869, 'spell_wcme_b36c_green_salve_seek'),
(-281090, 'spell_wcme_b36c_spore'),
(281098, 'spell_wcme_b36c_spore_mushroom'),
(289250, 'spell_wcme_b36c_starcall');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND `enchant_spell` IN
    (965209, 965261);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(965209, 0, 200, 'critical_damage', 0,
    '1079 1080 1081 1082 1083 1084 1822 1823 1824 1826 3029 5201 5221 5222 6800 8992 9492 9493 9752 9829 '
    '9830 9849 9850 9894 9896 9904 22568 22827 22828 22829 24187 24248 24331 27000 27001 27002 27003 '
    '27008 27555 27556 27557 27638 31018 31289 33876 33884 33982 33983 36332 48565 48566 48569 48570 '
    '48571 48572 48573 48574 48576 48577 49799 49800 51772 80614 100331 182200 254120 300905 300906 '
    '300907 302027 302028 302029 302030 350039 355247 806670 806671 901761 901762 975312 992804 1002198 '
    '1101079 1101082 1101822 1101823 1101824 1103009 1103010 1103029 1105201 1105221 1106800 1108992 '
    '1109492 1109493 1109752 1109829 1109830 1109849 1109850 1109894 1109896 1109904 1116827 1116828 '
    '1116829 1116830 1116831 1116832 1122568 1122827 1122828 1122829 1124187 1124248 1124331 1124332 '
    '1127000 1127001 1127002 1127003 1127008 1127049 1127555 1127556 1127557 1127638 1131018 1131289 '
    '1133876 1133982 1133983 1136332 1148565 1148566 1148569 1148570 1148571 1148572 1148573 1148574 '
    '1148576 1148577 1149799 1149800 1151772 1152471 1152472 1159881 1159882 1159883 1159884 1159885 '
    '1159886 1233876',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Guile of Elune rank 2: rank 1''s rule (core rule 965207 0/0); no rule existed'),
(965261, 0, 200, 'cast', 0, '1160103 1260103',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Lava Rush rank 1: CoA Lava Lash copies (core rule 0/0 lists only 60103)');

DELETE FROM `spell_proc` WHERE `SpellId` IN (965209);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(965209, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 965209 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(965209, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (965262, 965263, 965264, 965265) AND
    `ScriptName` = 'spell_wcme_b36c_lava_rush_haste';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(965262, 'spell_wcme_b36c_lava_rush_haste'), (965263, 'spell_wcme_b36c_lava_rush_haste'),
(965264, 'spell_wcme_b36c_lava_rush_haste'), (965265, 'spell_wcme_b36c_lava_rush_haste');

DELETE FROM `spell_group` WHERE `id` = 2190013;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190013, 965208),
(2190013, 965210);

DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2190013;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190013, 4, 'Guile of Elune party buffs (both ranks): one at a time, the stronger kept');

-- Ability review batch 36 (20 Dec 2026), group D: priority-4 CODE-IDS rows. Paraphrased; no tooltip text. Enrage,
-- Heroic Fury and Vigilance are C++ only (patch 55's batch 36 group D section); part of Feral Swiftness needs it too.
-- 1. Enrage (5229, CoA 1105229): C++ only, no rows here. The armor cut in Bear and Dire Bear Form follows the text.
-- 2. Feral Swiftness (talent 17002 and 24866; CoA 1117002 and 1124866; Mystic Enchant 1324866): the stock script that
--    gives the dodge passive was bound to Bear and Dire Bear Form but not to Cat Form, and the form change took the
--    dodge away, so Cat Form had none after the first bear session. It is now bound to both Cat Forms (768 and the CoA
--    1100768). The CoA script (CoA ranks and the Mystic Enchant: Cat Form speed and dodge) was bound to the CoA forms
--    only; it is now bound to the stock forms (768, 5487, 9634) too, so every talent copy works in every form copy.
--    The four dodge passives (stock 24867, 24864; CoA 1124867, 1124864) form one group in which only the highest
--    counts, so a player who meets both scripts gets one dodge bonus, not two.
-- 3. Arcane Fortitude (talent 28574, 54658, 54659): its doubling in Mana-forged Barrier (701463) and the rank 3 item
--    armor bonus both live in the hidden passive 701464, which nothing applied. While a rank of the talent is held and
--    the stance is up, the passive is now granted (core aura link) and taken away when either ends; the core then
--    recalculates the talent's armor. The CoA ranks and the Mystic Enchant copy promise neither clause.
-- 4. Heroic Fury (60970): C++ only, no rows here. Also refreshes Siegebreaker.
-- 5. Vigilance (50720, CoA 1150720): C++ only, no rows here. Also refreshes the Hero Taunt and (stock copy) Growl.
-- Lead: 000-reset's core_script list gains 'spell_dru_feral_swiftness' and 'spell_ascension_reborn_feral_swiftness';
-- after that delete it puts back the core's own (5487, 'spell_dru_feral_swiftness'), (9634, 'spell_dru_feral_swiftness')
-- and (1100768, 'spell_ascension_reborn_feral_swiftness') with INSERT IGNORE; and it deletes spell group 2190014 and
-- its stack rule.
-- Until the build, Enrage, Heroic Fury and Vigilance keep the old behaviour, and the Feral Swiftness talent binding
-- still gives the dodge at login outside a form until the first form change; the bindings, group and aura link work at
-- once. Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 768), ('core_script', 1100768),
    ('core_script', 5487), ('core_script', 9634), ('aura_link', 28574), ('aura_link', 54658), ('aura_link', 54659);

DELETE FROM `spell_script_names` WHERE (`spell_id`, `ScriptName`) IN ((768, 'spell_dru_feral_swiftness'),
    (1100768, 'spell_dru_feral_swiftness'), (768, 'spell_ascension_reborn_feral_swiftness'),
    (5487, 'spell_ascension_reborn_feral_swiftness'), (9634, 'spell_ascension_reborn_feral_swiftness'));
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(768, 'spell_dru_feral_swiftness'),
(1100768, 'spell_dru_feral_swiftness'),
(768, 'spell_ascension_reborn_feral_swiftness'),
(5487, 'spell_ascension_reborn_feral_swiftness'),
(9634, 'spell_ascension_reborn_feral_swiftness');

DELETE FROM `spell_group` WHERE `id` = 2190014;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190014, 24867),
(2190014, 24864),
(2190014, 1124867),
(2190014, 1124864);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2190014;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190014, 4, 'Feral Swiftness dodge passives, stock and CoA: only the highest counts');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` IN (28574, 54658, 54659);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(28574, '701463', 701464, 'WCME: Arcane Fortitude rank 1: doubled in Mana-forged Barrier (701464 holds the doubling)'),
(54658, '701463', 701464, 'WCME: Arcane Fortitude rank 2: doubled in Mana-forged Barrier (701464 holds the doubling)'),
(54659, '701463', 701464, 'WCME: Arcane Fortitude rank 3: doubled, and item armor up, in Mana-forged Barrier (701464)');
