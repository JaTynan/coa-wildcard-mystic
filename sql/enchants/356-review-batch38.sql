-- Ability review batch 38 (20 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. All five need the
-- next server build (patch 55's batch 38 group A section) for their main fix; the rows below bind its scripts.
-- 1. Hypnosis (Druid ability 42037, 955072; second copy 2305072): C++ only, no rows here. The sleep lasts at most
--    6 sec on players (8 sec for 2305072, as its own text says).
-- 2. Mass Entanglement (Druid ability 41967, 954507): the root now cannot miss (its own row, 954507, gains the
--    always-hit flag; the rest of the row is the client's). spell_wcme_b38a_mass_entanglement_vines slows each
--    rooted enemy whose root breaks early (damage, dispel or removal; not when it runs out) with Crippling Vines
--    (954499). The 6 sec player limit is C++ only. The second copy (2304507) promises none of this and is unchanged.
-- 3. Improved Moonfire (Druid talent 40509; rank 3 is 816823): rank 3 now grants its capstone companion 816824
--    (aura link), whose proc row and spell_wcme_b38a_improved_moonfire turn a direct Arcane critical hit on a
--    target with the caster's Moonfire into one extra tick of that Moonfire, at most once every 1.5 sec. Assumed:
--    the extra damage is one Moonfire tick (the companion's own text), and only rank 3 has the capstone (ranks 1
--    and 2 show it greyed out). The CoA ranks and the Mystic Enchant copies promise no capstone.
-- 4. Absolute Hellfire (talent 37537, 284789; Mystic Enchant 1693287 teaches the same spell): its proc row now
--    fires on Fire spell damage (direct or periodic, triggered included) and spell_wcme_b38a_absolute_hellfire
--    keeps only Flamestrike and Meteor (any copy, by name: they mark the target with 284790 for 3 sec) and Rain
--    of Fire hits on a target the caster marked (they add 284788's Fire damage). 284788 gets its text's spell
--    power and attack power shares (0.05 and 0.0325); it had none. It already carries the Rain of Fire class
--    mask, so Rain of Fire modifiers apply.
-- 5. Absolute Zero (285148, 983166, 1589093; Mystic Enchants 852404, 983165 and 1591127 teach or grant them): the
--    tick spells (285149, 983169, 1589094) are bound to spell_wcme_b38a_absolute_zero, which holds their stun
--    until the target has the full 5 stacks of that copy's slow, then stuns and clears the stacks.
-- Lead: no 000-reset change. Every binding is spell_wcme_, the link is WCME:, and the spell_dbc, spell_proc and
-- spell_bonus_data rows are listed in wcme_owned.
-- Until the build, the bindings name unknown scripts (logged), the always-hit flag and the aura link work at once,
-- 816824 has nothing to do, and Absolute Hellfire's proc row marks targets hit by any Fire spell with a mark that
-- does nothing. Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 954507), ('spell_proc', 816824),
    ('spell_proc', 284789), ('spell_bonus_data', 284788);

DELETE FROM `spell_dbc` WHERE `ID` = 954507;
INSERT INTO `spell_dbc` VALUES
(954507, 0, 1, 7, 0, 0, 1073741824, 262144, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1,
35000, 0, 15, 4718592, 0, 664232, 100, 0, 0, 18, 18, 31, 0, 0, 0, 0, 0, 212, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 6, 6, 6, 16, 16, 16, 14, 29,
29, 26, 23, 23, 0, 3000, 3000, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 954643, 283457, 0.0, 0.0, 0.0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 38, 0, 20, 0, 0, 'Mass Entanglement', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, 7, 133, 1500, 0, 7, 0, 0, 1073741824, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0,
0.0, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 816823 AND `spell_effect` = 816824 AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(816823, 816824, 2, 'WCME: Improved Moonfire rank 3 applies its capstone companion (extra Moonfire tick)');

DELETE FROM `spell_proc` WHERE `SpellId` IN (816824, 284789);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(816824, 64, 0, 0x0, 0x0, 0x0, 0x10110, 0x1, 0x2, 0x2, 0x2, 0x0, 0, 100, 1500, 0),
(284789, 4, 0, 0x0, 0x0, 0x0, 0x50000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 284788;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(284788, 0.05, 0, 0.0325, 0, 'Absolute Hellfire: Rain of Fire extra hit, spell power and attack power');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (954507, 816824, 284789, 285149, 983169, 1589094) AND
    `ScriptName` IN ('spell_wcme_b38a_mass_entanglement_vines', 'spell_wcme_b38a_improved_moonfire',
    'spell_wcme_b38a_absolute_hellfire', 'spell_wcme_b38a_absolute_zero');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(954507, 'spell_wcme_b38a_mass_entanglement_vines'),
(816824, 'spell_wcme_b38a_improved_moonfire'),
(284789, 'spell_wcme_b38a_absolute_hellfire'),
(285149, 'spell_wcme_b38a_absolute_zero'),
(983169, 'spell_wcme_b38a_absolute_zero'),
(1589094, 'spell_wcme_b38a_absolute_zero');

-- Ability review batch 38 (20 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 38 group B section) for its main clause.
-- 1. Air Strike (Wildcard Hero ability 138337, 289365; Mystic Enchant 4906 teaches it): C++ only, no rows here. The
--    blast (289366) always crits (wcme_b38b_spell_hooks). The blast at the end of the marked time is data the core
--    already runs: the zone's single tick and its expiry happen in the same update, tick first.
-- 2. Aligned with Time (talent 36871: 276367, Mystic Enchant 1692916; CoA copy 1576988, Mystic Enchant 1235689): the
--    talent's 15% was written into a value of the Time-bind bond that only damage reads. spell_wcme_b38b_aligned_with_time
--    on Align (276343, CoA 1576837, Steward of Eternity's 986163) raises Align's heal on an ally who carries your bond
--    (276344, 1576859, Steward's 986164) or Time-bound (276360) by the talent's value (15%), whichever talent copy and
--    Time-bind copy a Hero holds.
-- 3. Arcane Vanguard (talent 16592, 299030; Mystic Enchant 4843): C++ only, no rows here. Charge or Intercept on your
--    Arcane Breach target removes the mark, cuts 5 sec from Blink's cooldown and casts your highest Arcane Explosion
--    0.75 sec later (wcme_b38b_spell_hooks). The mark is placed by the core's existing rule.
-- 4. Arrows of Fire and Arrows of Frost (281674 and 281667, Mystic Enchants 4646 and 4645; CoA copies 1580583 and
--    1580560, Mystic Enchants 1235239 and 1235238): proc rows make each damaging ranged hit (Auto Shot and wand
--    shots too) fire the arrow (Fire 281676 or 1580584, Frost 281669 or 1580562); the rows keep the third effect, which
--    would cast the spell that strips both arrows, from firing. spell_wcme_b38b_arrows charges 2% of maximum mana per
--    arrow and fires none without it; triggered ranged hits (Volley and Explosive Shot ticks, Air Strike) fire none. Spell group 2190017: casting one arrow removes the other (all four copies). The
--    arrows get the spell power and attack power shares their text gives (Fire 0.012 and 0.0078 per tick, Frost 0.05
--    and 0.05); they had none, so the core's default spell share applied. The stock arrows' growth per level follows
--    their text (Fire 0.4, Frost 0.5, as the CoA copies already have; client data 0.35 and 0.4).
-- Lead: 000-reset gains the spell group lines for 2190017 (spell_group and spell_group_stack_rules).
-- Until the build the arrows fire without charging mana (and on triggered ranged hits) and Align gets no bonus; the
-- group, proc rows and coefficients work at once. Safe to run again: 000-reset removes owned spell_proc, spell_bonus_data and
-- spell_dbc rows, every spell_wcme_ binding and every wcme_spellaffect_dbc row (and, once added, group 2190017); this
-- file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 281674), ('spell_proc', 281667),
    ('spell_proc', 1580583), ('spell_proc', 1580560), ('spell_bonus_data', 281676), ('spell_bonus_data', 1580584),
    ('spell_bonus_data', 281669), ('spell_bonus_data', 1580562), ('spell_dbc', 281676), ('spell_dbc', 281669);

DELETE FROM `spell_proc` WHERE `SpellId` IN (281674, 281667, 1580583, 1580560);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281674, 0, 0, 0x0, 0x0, 0x0, 0x140, 0x1, 0x2, 0x0, 0x0, 0x4, 0, 100, 0, 0),
(281667, 0, 0, 0x0, 0x0, 0x0, 0x140, 0x1, 0x2, 0x0, 0x0, 0x4, 0, 100, 0, 0),
(1580583, 0, 0, 0x0, 0x0, 0x0, 0x140, 0x1, 0x2, 0x0, 0x0, 0x6, 0, 100, 0, 0),
(1580560, 0, 0, 0x0, 0x0, 0x0, 0x140, 0x1, 0x2, 0x0, 0x0, 0x6, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (281676, 1580584, 281669, 1580562);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(281676, 0, 0.012, 0, 0.0078, 'Arrows of Fire: burn, spell power and attack power per tick'),
(1580584, 0, 0.012, 0, 0.0078, 'Arrows of Fire (CoA): burn, spell power and attack power per tick'),
(281669, 0.05, 0, 0.05, 0, 'Arrows of Frost: hit, spell power and attack power'),
(1580562, 0.05, 0, 0.05, 0, 'Arrows of Frost (CoA): hit, spell power and attack power');

DELETE FROM `spell_dbc` WHERE `ID` IN (281676, 281669);
INSERT INTO `spell_dbc` VALUES
(281676, 0, 0, 0, 159449088, 32, 16385, 1342505088, 128, 520, 4096, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 28, 0, 0, 0, 0, 0, 5, 40.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.4, 0.0, 0.0, 3, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 1000,
0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 525552,
0, 5893, 0, 0, 'Arrows of Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0,
0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(281669, 0, 1, 0, 159383552, 1056, 16385, 268763136, 128, 8, 4096, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 1, 1, 35, 0, 0, 0, 0, 0, 5, 40.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, -1, 0, 0, 6, 2, 0, 1, 1, 1, 0.0, 0.5, 0.0, -7, 4, -1, 11, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 33, 0, 0, 0, 0,
0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 525553, 0,
8312, 0, 0, 'Arrows of Frost', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 1,
0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (276343, 1576837, 986163, 281674, 281667, 1580583, 1580560) AND
    `ScriptName` IN ('spell_wcme_b38b_aligned_with_time', 'spell_wcme_b38b_arrows');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(276343, 'spell_wcme_b38b_aligned_with_time'),
(1576837, 'spell_wcme_b38b_aligned_with_time'),
(986163, 'spell_wcme_b38b_aligned_with_time'),
(281674, 'spell_wcme_b38b_arrows'),
(281667, 'spell_wcme_b38b_arrows'),
(1580583, 'spell_wcme_b38b_arrows'),
(1580560, 'spell_wcme_b38b_arrows');


DELETE FROM `spell_group` WHERE `id` = 2190017;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190017, 281674),
(2190017, 281667),
(2190017, 1580583),
(2190017, 1580560);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2190017;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190017, 1, 'Arrows of Fire and Arrows of Frost, stock and CoA: one at a time, the newest kept');
