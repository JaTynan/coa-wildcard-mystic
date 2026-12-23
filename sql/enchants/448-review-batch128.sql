-- Ability review batch 128 (24 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 128, group A (24 Dec 2026): Seeded Shield, Shields of Dominance, Shadowcrawl and Soul Void were
-- already right; Shadow Smash, Shaken, Shield of Wrath, Shrouded in Shrapnel, Skull Crusher and Spartan Smash are
-- completed here and in patch 55. Paraphrased; no tooltip text.
-- 1. Shadow Smash (286298, 286395 to 286399; Reborn 1590845) uses Colossus Smash modifiers, and so do Warbreaker and
--    Crashing Shadows. Enchants that list Colossus Smash one by one left them out: Onslaught (275913, Reborn 1575880),
--    Blades of Blood (285895), Raptor's Fury (284484) and Quick on Your Feet (284475) each get one more rule, 248.
-- 2. Shield of Wrath (281934; Epic 81406): the silence of Shield of the Templar no longer fires with it, as its text
--    says. The Reborn Epic (1581319) now grants Holy Shield (rank 4, the level 60 rank) when Avenger's Shield is used.
-- 3. Shrouded in Shrapnel, Epic (997122): it had no trigger at all. Colossus Smash damage now grants its armor (997482).
-- 4. Skull Crusher, Epic (81101): it had no trigger either. Slam damage now adds Crushed Skull (179, 1% more critical
--    strikes taken for each of 3 stacks) and takes 1 sec off Death Wish at most every 3 sec (second effect, 281353).
--    179 loses its own cut, which had no limit and knew one Death Wish only. 179 joins core spell group 1058, so it does
--    not add to other debuffs of this kind. Reborn Epic (1579706): every Slam counts, not only the Reborn ranks; its
--    cut (2414045, file 433) now reaches every Death Wish.
-- Live at the next start. With the build (patch 55; patch 78 for the worldforged enchants): Shadow Smash's 5% for all of
-- your Shadow and Physical damage (and the Reborn Colossus Smash's 15% for all of it), the Stagger half of both Shrouded in Shrapnel enchants, Shaken with every Fear,
-- Skull Crusher (281352) and Spartan Smash (274268) with every version of their abilities.
-- Safe to run again: 000-reset removes the owned rows, every WCME: rule, action and condition first; this file deletes
-- its own rows before inserting. No core row is replaced. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 179),
('spell_dbc', 81101),
('spell_dbc', 1581319),
('spell_proc', 81101),
('spell_proc', 997122),
('spell_proc', 1581319),
('core_script', 81101),
('core_script', 997122),
('spell_group', 179);

DELETE FROM `spell_dbc` WHERE `ID` IN (179, 81101, 1581319);
INSERT INTO `spell_dbc` VALUES
(179, 0, 0, 0, 2214592512, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 197, 0, 0, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21233, 0, 5848, 0, 0, 'Crushed Skull', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(81101, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 179, 281353, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5848, 24991, 0, 'Skull Crusher', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1581319, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -101, 0, -21, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 42, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 11, 0, 0, 0, 0, 20928, 0, 0.0, 0.0, 0.0, 16384, 0, 0, 0, 0, 0, 16384, 0, 0, 0, 0, 2172, 0, 0, 'Shield of Wrath', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_group` WHERE `id` = 1058 AND `spell_id` = 179;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES (1058, 179);

DELETE FROM `spell_proc` WHERE `SpellId` IN (81101, 997122, 1581319);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(81101, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(997122, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(1581319, 0, 10, 0x4000, 0, 0, 0x10100, 0, 1, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (81101, 997122) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81101, 'spell_ascension_mystic_enchant_proc'),
(997122, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 248 AND
    `enchant_spell` IN (81101, 275913, 284484, 285895, 997122, 1575880, 1579706);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(275913, 0, 248, 'cast', 0,
    '284476 284882 284883 284884 284885 284886 286298 286395 286396 286397 286398 286399 982207 982222 982223 982224 982225 982226 984147 1587448 1590845',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Onslaught: Shadow Smash and Warbreaker use Colossus Smash modifiers'),
(285895, 0, 248, 'cast', 0,
    '284476 284882 284883 284884 284885 284886 286298 286395 286396 286397 286398 286399 982207 982222 982223 982224 982225 982226 984147 1587448 1590845',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Blades of Blood: Shadow Smash and Warbreaker use Colossus Smash modifiers'),
(285895, 1, 248, 'cast', 0,
    '284476 284882 284883 284884 284885 284886 286298 286395 286396 286397 286398 286399 982207 982222 982223 982224 982225 982226 984147 1587448 1590845',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Blades of Blood: Shadow Smash and Warbreaker use Colossus Smash modifiers'),
(284484, 0, 248, 'direct_damage', 0,
    '284476 284882 284883 284884 284885 284886 286298 286395 286396 286397 286398 286399 982207 982222 982223 982224 982225 982226 984147 1587448 1590845',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Raptor''s Fury: Shadow Smash and Warbreaker use Colossus Smash modifiers'),
(1575880, 0, 248, 'cast', 0,
    '86361 93924 93925 93926 93927 93928 284476 284882 284883 284884 284885 284886 286298 286395 286396 286397 286398 286399 982207 982222 982223 982224 982225 982226 984147 1587448 1590845',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Onslaught (Reborn): every Colossus Smash'),
(997122, 0, 248, 'direct_damage', 0,
    '86361 93924 93925 93926 93927 93928 284476 284882 284883 284884 284885 284886 286298 286395 286396 286397 286398 286399 982207 982222 982223 982224 982225 982226 984147 1186361 1587448 1590845',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Shrouded in Shrapnel (Epic): Colossus Smash damage grants the armor'),
(81101, 0, 248, 'direct_damage', 0,
    '50782 50783 271905 275048 275052 275053 275054 275055 275056 275057 275058 277551 902139 902231 902232 902233 902234 902235 902236 902237 902238 903242 903243 903244 903245 903246 903247 954260 975096 978826 978992 978993 978994 978995 978996 978997 978998 984764 984765 984766 984767 984768 984769 984770 984771 1150782 1150783 1569424 1574554 1574555 1574556 1574557 1574558 1574559 1574560 1574561 1579334',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Skull Crusher (Epic): Slam damage adds Crushed Skull'),
(81101, 1, 248, 'direct_damage', 0,
    '50782 50783 271905 275048 275052 275053 275054 275055 275056 275057 275058 277551 902139 902231 902232 902233 902234 902235 902236 902237 902238 903242 903243 903244 903245 903246 903247 954260 975096 978826 978992 978993 978994 978995 978996 978997 978998 984764 984765 984766 984767 984768 984769 984770 984771 1150782 1150783 1569424 1574554 1574555 1574556 1574557 1574558 1574559 1574560 1574561 1579334',
    100, 3000, '', '', '', '', '', 0, 0, 'WCME: Skull Crusher (Epic): Slam damage cuts Death Wish, once per 3 sec'),
(1579706, 0, 248, 'cast', 0,
    '1464 1465 1466 8820 11604 11605 25241 25242 47474 47475 275048 275052 275053 275054 275055 275056 275057 275058 277550 902138 902215 902216 902217 902218 902219 902220 902221 902222 903100 903101 903102 903103 903104 903105 903106 903107 903108 903109 903110 903111 903112 903113 903114 903115 903116 903117 903118 903119 903120 903121 903122 903123 903124 903125 903126 903127 903128 903129 903130 903131 903132 903133 903134 903135 903136 903137 903138 903139 903140 903141 903142 903143 903144 903145 903146 903147 903148 903149 907906 907907 907908 907909 907910 907911 907912 907913 907914 907915 954023 978826 978992 978993 978994 978995 978996 978997 978998 984764 984765 984766 984767 984768 984769 984770 984771 1574554 1574555 1574556 1574557 1574558 1574559 1574560 1574561 1579333',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Skull Crusher (Reborn): every other Slam');

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 284475 AND `rule` = 248;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(284475, 248,
    '286298 286395 286396 286397 286398 286399 982207 982222 982223 982224 982225 982226 984147 1590845',
    0, '', '', 100, 0, 'cast_self', '284477', 0,
    'WCME: Quick on Your Feet: Shadow Smash and the other Colossus Smash versions');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 24 AND
    `SourceEntry` IN (53709, 53710, 53711, 1153709, 1153710, 1153711) AND `Comment` LIKE 'WCME:%';
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(24, 0, 53709, 0, 0, 1, 0, 281934, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 53709, 0, 0, 1, 0, 81406, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 53710, 0, 0, 1, 0, 281934, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 53710, 0, 0, 1, 0, 81406, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 53711, 0, 0, 1, 0, 281934, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 53711, 0, 0, 1, 0, 81406, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 1153709, 0, 0, 1, 0, 281934, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 1153709, 0, 0, 1, 0, 81406, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 1153710, 0, 0, 1, 0, 281934, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 1153710, 0, 0, 1, 0, 81406, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 1153711, 0, 0, 1, 0, 281934, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath'),
(24, 0, 1153711, 0, 0, 1, 0, 81406, 0, 0, 1, 0, 0, '', 'WCME: Shield of the Templar: no silence with Shield of Wrath');

-- Blades of Blood, the Epic (84449) and Reborn (1590568) enchants. Nothing set off the Epic; Charge, Colossus Smash and
-- the abilities with Colossus Smash's modifiers now give its buff (84450). The Reborn one knew the Reborn Charge only;
-- the stock Charge counts too. What the two buffs do for Whirlwind and Bladestorm is in patch 55: needs the build. Until
-- then the buffs show and do nothing (the Bladestorm binding names a script the old build does not have and ignores).
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 84449);
DELETE FROM `spell_proc` WHERE `SpellId` = 84449;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(84449, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 84449);
DELETE FROM `spell_script_names` WHERE `spell_id` = 84449 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_blades_of_blood_bladestorm';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(84449, 'spell_ascension_mystic_enchant_proc'),
(50622, 'spell_wcme_blades_of_blood_bladestorm'),
(1150622, 'spell_wcme_blades_of_blood_bladestorm');
DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 200 AND `enchant_spell` IN (84449, 1590568);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(84449, 0, 200, 'cast', 0,
    '100 6178 11578 1100100 1106178 1111578 86361 93924 93925 93926 93927 93928 1186361 284476 284882 284883 284884 284885 284886 286298 286395 286396 286397 286398 286399 982207 982222 982223 982224 982225 982226 984147 1587448 1590845',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Blades of Blood (Epic): Charge or Colossus Smash gives the buff'),
(1590568, 0, 200, 'cast', 0, '100 6178 11578', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Blades of Blood (Reborn): the stock Charge counts too');

-- Part B
-- Ability review batch 128, group B (24 Dec 2026): Spirit Frost to Surging Shadows. Paraphrased; no tooltip text.
-- 1. Spirit Frost (36467, 271323): the CoA Frostbolt, Frostfire Bolt and Ice Lance count, and so do the spells that use
--    Frostbolt's or Ice Lance's modifiers (Water Bolt, Hydricles, Ice Spear, Lesser Ice Lance).
-- 2. Spirited Penance (36665, 273924): it used the cast time modifier, which channels ignore. Now the channel itself is
--    25% longer and its bolts 17% closer, as the enchant 1572720 has it: 4 bolts in 2.5 sec.
-- 3. Splintered Chaos (36802, 275617): the CoA Conflagrate counts. Chaos Burn hits 4 more targets, not 5 (its own chain
--    count is 0 now); its damage over time does not jump again from every target, nor
--    with the Legendary Frozen Chaos (needs the build).
-- 4. Spot Weakness (37609, 285387): direct damage only sets it off; its buff no longer cuts Kill Shot's global cooldown
--    (not in its text) and each Kill Shot uses a charge. Epic (983730): its own effect instead of the twin link: hunter
--    melee and ranged abilities, one Kill Shot, shorter global cooldown, +30% Kill Shot damage under 35% health.
--    1589721: ranged attacks on targets above 20% health, once per 15 sec, one Kill Shot, 30% less damage above 20%.
-- 5. Spreading Plague (36405, 270358): the CoA Thrash in bear form counts; the Legendary Infected Blood (81400) and
--    Rabies (81401) spread too.
-- 6. Staggering Shout (37357, 283412): already right. Skill card copy (954509): roots snared enemies only.
-- 7. Starshatter (138236, 280620): the areas of the line overlap, and the second stun cut the first one short. An enemy
--    that is stunned by Starshatter is not stunned again. Same for the Starcaller copy (712461).
-- 8. Storm of Darkness (16589, 299006): the other Shadowfury copies (688500 to 688503) and Fire and Fury, which uses
--    Shadowfury's modifiers, count, once per target hit. The buff text named 3 sec, it is 4 (texts.py).
-- 9. Stupefied (37160, 281643): it does not stack with other slower casting effects. Epic (81259): did nothing; now it
--    works as the talent does.
-- 10. Surging Shadows (16596, 998830): right for the stock Lightning Overload; rank 3 of the Reborn one (1130679) needs
--    the build. The buff text named a wrong amount (texts.py).
-- Rows are live at the next start except where the build is named. Not tested in game: unverified.
-- Safe to run again: 000-reset removes the owned rows, the WCME: rules, bonuses and conditions, the core script bindings
-- and the two members of spell group 1096; this file deletes its own rows before inserting.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 273924),
('spell_dbc', 285621),
('spell_dbc', 285624),
('spell_dbc', 285625),
('spell_dbc', 285626),
('spell_dbc', 1590292),
('spell_dbc', 1590294),
('spell_dbc', 1590295),
('spell_dbc', 1590296),
('spell_dbc', 285389),
('spell_dbc', 1589722),
('spell_dbc', 270360),
('spell_dbc', 270361),
('spell_dbc', 81259),
('spell_proc', 285387),
('spell_proc', 285389),
('spell_proc', 983730),
('spell_proc', 983738),
('spell_proc', 1589721),
('spell_proc', 1589722),
('spell_proc', 81259),
('core_script', 81259),
('core_script', 1589721);

-- Spell rows (start from the effective row; only the named fields change)
DELETE FROM `spell_dbc` WHERE `ID` IN (273924, 285621, 285624, 285625, 285626, 1590292, 1590294, 1590295, 1590296, 285389, 1589722, 270360, 270361, 81259);
-- 2. Spirited Penance
INSERT INTO `spell_dbc` VALUES (273924, 0, 0, 0, 2147484096, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 0, 24, -18, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 4, 1, 19, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 8454144, 128, 0, 8454144, 128, 0, 0, 5704, 0, 0, 'Spirited Penance', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
-- 3. Chaos Burn
INSERT INTO `spell_dbc` VALUES (285621, 1225, 1, 0, 65536, 0, 1074266112, 0, 2048, 0, 33554432, 33554432, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 90, 0, 12000, 14, 0, 0, 0, 101, 0, 68, 60, 60, 0, 0, 0, 0, 0, 0, 4, 20.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 32, 2, 0, 1, 1, 1, 0.0, 5.5, 5.5, -1, 172, 172, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 3000, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 285619, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11240, 0, 63796, 63796, 0, 'Chaos Burn', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 5, 0, 131072, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.7139999866485596, 0.0, 0.7139999866485596, 0, 0);
-- 3. Chaos Burn
INSERT INTO `spell_dbc` VALUES (285624, 1225, 1, 0, 65536, 0, 1074266112, 0, 2048, 0, 33554432, 33554432, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 90, 0, 12000, 14, 0, 0, 0, 101, 0, 73, 70, 70, 8, 0, 0, 0, 0, 0, 4, 20.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 32, 2, 0, 1, 1, 0, 0.0, 5.5, 0.0, -1, 217, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 285629, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11240, 0, 63796, 63796, 0, 'Chaos Burn', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 5, 0, 131072, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.7139999866485596, 0.0, 0.0, 0, 0);
-- 3. Chaos Burn
INSERT INTO `spell_dbc` VALUES (285625, 1225, 1, 0, 65536, 0, 1074266112, 0, 2048, 0, 33554432, 33554432, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 90, 0, 12000, 14, 0, 0, 0, 101, 0, 78, 75, 75, 8, 0, 0, 0, 0, 0, 4, 20.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 32, 2, 0, 1, 1, 0, 0.0, 5.5, 0.0, -1, 233, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 285630, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11240, 0, 63796, 63796, 0, 'Chaos Burn', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 5, 0, 131072, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.7139999866485596, 0.0, 0.0, 0, 0);
-- 3. Chaos Burn
INSERT INTO `spell_dbc` VALUES (285626, 1225, 1, 0, 65536, 0, 1074266112, 0, 2048, 0, 33554432, 33554432, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 90, 0, 12000, 14, 0, 0, 0, 101, 0, 0, 80, 80, 8, 0, 0, 0, 0, 0, 4, 20.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 32, 2, 0, 1, 1, 0, 0.0, 5.5, 0.0, -1, 264, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 285631, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11240, 0, 63796, 63796, 0, 'Chaos Burn', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 5, 0, 131072, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.7139999866485596, 0.0, 0.0, 0, 0);
-- 3. Chaos Burn
INSERT INTO `spell_dbc` VALUES (1590292, 1225, 1, 0, 65536, 0, 1074266112, 0, 2048, 0, 33554432, 33554432, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 90, 0, 12000, 14, 0, 0, 0, 101, 0, 65, 60, 60, 0, 0, 0, 0, 0, 0, 4, 20.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 32, 2, 0, 1, 1, 1, 0.0, 5.5, 5.5, -1, 172, 172, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 3000, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1590293, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11240, 0, 63796, 63796, 0, 'Chaos Burn', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 5, 0, 131072, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.7139999866485596, 0.0, 0.7139999866485596, 0, 0);
-- 3. Chaos Burn
INSERT INTO `spell_dbc` VALUES (1590294, 1225, 1, 0, 65536, 0, 1074266112, 0, 2048, 0, 33554432, 33554432, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 90, 0, 12000, 14, 0, 0, 0, 101, 0, 0, 70, 70, 8, 0, 0, 0, 0, 0, 4, 20.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 32, 2, 0, 1, 1, 0, 0.0, 5.5, 0.0, -1, 217, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1590293, 34936, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11240, 0, 63796, 63796, 0, 'Chaos Burn', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 5, 0, 131072, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.7139999866485596, 0.0, 0.0, 0, 0);
-- 3. Chaos Burn
INSERT INTO `spell_dbc` VALUES (1590295, 1225, 1, 0, 65536, 0, 1074266112, 0, 2048, 0, 33554432, 33554432, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 90, 0, 12000, 14, 0, 0, 0, 101, 0, 0, 75, 75, 8, 0, 0, 0, 0, 0, 4, 20.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 32, 2, 0, 1, 1, 0, 0.0, 5.5, 0.0, -1, 233, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1590293, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11240, 0, 63796, 63796, 0, 'Chaos Burn', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 5, 0, 131072, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.7139999866485596, 0.0, 0.0, 0, 0);
-- 3. Chaos Burn
INSERT INTO `spell_dbc` VALUES (1590296, 1225, 1, 0, 65536, 0, 1074266112, 0, 2048, 0, 33554432, 33554432, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 90, 0, 12000, 14, 0, 0, 0, 101, 0, 0, 80, 80, 8, 0, 0, 0, 0, 0, 4, 20.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 32, 2, 0, 1, 1, 0, 0.0, 5.5, 0.0, -1, 264, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1590293, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11240, 0, 63796, 63796, 0, 'Chaos Burn', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 7, 133, 1500, 0, 5, 0, 131072, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 0, 0.7139999866485596, 0.0, 0.0, 0, 0);
-- 4. Spot Weakness
INSERT INTO `spell_dbc` VALUES (285389, 0, 0, 0, 536870928, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 3, 0, 0, 0, 85, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 262, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 52827, 0, 0, 'Spot Weakness', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
-- 4. Reborn
INSERT INTO `spell_dbc` VALUES (1589722, 0, 0, 0, 536870912, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, 29, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 262, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 8388608, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 52827, 0, 0, 'Spot Weakness', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
-- 5. Spreading Plague
INSERT INTO `spell_dbc` VALUES (270360, 0, 0, 0, 400, 136, 0, 262144, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 169, 169, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 14, 14, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 270355, 81400, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20591, 0, 0, 'Spread Infected Blood', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
-- 5. Spreading Plague
INSERT INTO `spell_dbc` VALUES (270361, 0, 0, 0, 400, 136, 0, 262144, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 169, 169, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 14, 14, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 270356, 81401, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20591, 0, 0, 'Spread Rabies', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
-- 9. Epic Stupefied
INSERT INTO `spell_dbc` VALUES (81259, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 281644, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 280, 0, 0, 'Stupefied', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 4 and 9. What sets the effects off and what uses up their charges
DELETE FROM `spell_proc` WHERE `SpellId` IN (285387, 285389, 983730, 983738, 1589721, 1589722, 81259);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(285387, 0, 0, 0, 0, 0, 65808, 1, 2, 0, 2, 0, 0, 15, 0, 0),
(285389, 0, 9, 0, 8388608, 0, 65808, 0, 1, 0, 0, 0, 0, 100, 0, 3),
(983730, 0, 9, 0, 0, 0, 272, 1, 2, 0, 2, 5, 0, 18, 0, 0),
(983738, 0, 9, 0, 8388608, 0, 65808, 0, 1, 0, 0, 0, 0, 100, 0, 1),
(1589721, 0, 0, 0, 0, 0, 320, 1, 2, 0, 2, 0, 0, 25, 0, 0),
(1589722, 0, 9, 0, 8388608, 0, 65808, 0, 1, 0, 0, 0, 0, 100, 0, 1),
(81259, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (81259, 1589721) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81259, 'spell_ascension_mystic_enchant_proc'),
(1589721, 'spell_ascension_mystic_enchant_proc');

-- Rules
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (81259, 270358, 271323, 275617, 299006, 1589721) AND
    `rule` = 200 AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(271323, 0, 200, 'cast', 0, '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 1138697 1142841 1142842 1144614 1144616 1144617 1144618 1130455 1130456 1130457 1142913 1142914 1142915 1142916 272028 272037 272038 272039 272040 272041 272042 272043 272044 272045 272046 272047 272048 272049 272050 272051 954360 954361 954362 954363 954364 954365 954366 954367 954368 954369 954370 954371 954372 954373 954374 954375 284854 284856 284857 284858 284859 284860 284861 284862 284863 284864 284865 284866 284867 284868 284869 284870 982726 982727 982728 982729 982730 982731 982732 982733 982734 982735 982736 982737 982738 982739 982740 982741 1588304 1588306 1588307 1588308 1588309 1588310 1588311 1588312 1588313 1588314 1588315 1588316 1588317 1588318 1588319 1588320 278577 984935 984970 984971 984972 984973 984974 984975 300444 978659 978988 978989 984426 984427 984428 984429 984430', 100, 0, '', '', 'stacks:271351=0', '', '', 0, 0, 'WCME: Spirit Frost: the other Frostbolts, Frostfire Bolts and Ice Lances'),
(271323, 1, 200, 'cast', 0, '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 1138697 1142841 1142842 1144614 1144616 1144617 1144618 1130455 1130456 1130457 1142913 1142914 1142915 1142916 272028 272037 272038 272039 272040 272041 272042 272043 272044 272045 272046 272047 272048 272049 272050 272051 954360 954361 954362 954363 954364 954365 954366 954367 954368 954369 954370 954371 954372 954373 954374 954375 284854 284856 284857 284858 284859 284860 284861 284862 284863 284864 284865 284866 284867 284868 284869 284870 982726 982727 982728 982729 982730 982731 982732 982733 982734 982735 982736 982737 982738 982739 982740 982741 1588304 1588306 1588307 1588308 1588309 1588310 1588311 1588312 1588313 1588314 1588315 1588316 1588317 1588318 1588319 1588320 278577 984935 984970 984971 984972 984973 984974 984975 300444 978659 978988 978989 984426 984427 984428 984429 984430', 100, 0, '271351', '', '', '271351', '', 0, 0, 'WCME: Spirit Frost: the other Frostbolts, Frostfire Bolts and Ice Lances'),
(275617, 0, 200, 'cast', 0, '1117962 1217962', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Splintered Chaos: CoA Conflagrate'),
(1589721, 0, 200, 'direct_damage', 0, '', 100, 15000, '', '', 'target_health>20', '', '', 0, 0, 'WCME: Spot Weakness (1589721): ranged attacks on targets above 20% health'),
(270358, 0, 200, 'damage', 0, '1100790 1100791 1100792 1100793 1100794 1100795', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Spreading Plague: CoA bear Thrash'),
(270358, 1, 200, 'damage', 0, '1100790 1100791 1100792 1100793 1100794 1100795', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Spreading Plague: CoA bear Thrash'),
(299006, 0, 200, 'direct_damage', 0, '688500 688501 688502 688503 285970 285973 285974 285975 285976 285977 997299 997300 997301 997302 997303 1590642 1590645 1590646 1590647 1590648 1590650 1590652 1590653 1590654 1590655', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Storm of Darkness: other Shadowfury copies and Fire and Fury'),
(81259, 0, 200, 'hit', 0, '72 1671 1672 29704 1100072 1101671 1101672 1129704 1400572', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Stupefied (81259): Shield Bash slows casting');

-- 4. Kill Shot damage
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` IN (983730, 1589721) AND `rule` = 200 AND
    `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(983730, 2, 200, 'damage', '53351 61005 61006 954968 954969 954970 954971 1153351 1161005 1161006 285069 285071 1588893 1588894 285388 285391 285392 285393 285394 285395 910660 910661 910662 910663 910664 910665 910666 910680 910681 910682 910683 910684 910685 910686 910700 910701 910702 910703 910704 910705 910706 910720 910721 910722 910723 910724 910725 910726 910740 910741 910742 910743 910744 910745 910746 910760 910761 910762 910763 910764 910765 910766', 0, 0, '', '', '', 0, 'target_health<35', 0, 1, 'WCME: Spot Weakness (983730): Kill Shot +30% under 35% health'),
(1589721, 0, 200, 'damage', '53351 61005 61006 954968 954969 954970 954971 1153351 1161005 1161006 285069 285071 1588893 1588894 285388 285391 285392 285393 285394 285395 910660 910661 910662 910663 910664 910665 910666 910680 910681 910682 910683 910684 910685 910686 910700 910701 910702 910703 910704 910705 910706 910720 910721 910722 910723 910724 910725 910726 910740 910741 910742 910743 910744 910745 910746 910760 910761 910762 910763 910764 910765 910766', 0, 0, '1589722', '', '', 0, 'target_health>20', -30, 1, 'WCME: Spot Weakness (1589721): the granted Kill Shot deals 30% less above 20% health');

-- 6 and 7. Who can be rooted and stunned
DELETE FROM `conditions` WHERE `SourceEntry` IN (954509, 280623, 712461) AND `Comment` LIKE 'WCME:%';
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 954509, 0, 0, 102, 0, 33, 0, 0, 0, 0, 0, '', 'WCME: Staggering Shout (skill card) roots snared enemies only'),
(17, 0, 280623, 0, 0, 1, 1, 280623, 0, 0, 1, 0, 0, '', 'WCME: Starshatter stuns an enemy once'),
(17, 0, 712461, 0, 0, 1, 1, 712461, 0, 0, 1, 0, 0, '', 'WCME: Starshatter (Starcaller) stuns an enemy once');

-- 9. Slower casting: the strongest effect counts (core group 1096; 000-reset removes these two)
DELETE FROM `spell_group` WHERE `id` = 1096 AND `spell_id` IN (81260, 281644);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(1096, 81260),
(1096, 281644);

-- Shredding Shot (Reborn 1588893) uses Kill Shot modifiers by its own text, but its row had no class flag (the stock
-- 285069 and both bleeds have it). It has Kill Shot's flag now, so everything that raises Kill Shot reaches it and it
-- uses up Spot Weakness. The whole client row with that one change. Enchants that work from a list of abilities (Kill
-- Shot by name, Hunter shots or Hunter abilities) left out both Shredding Shots: rule 249. Live at the next start.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1588893);
DELETE FROM `spell_dbc` WHERE `ID` = 1588893;
INSERT INTO `spell_dbc` VALUES
(1588893, 0, 0, 0, 2162706, 0, 1073872896, 0, 268697600, 0, 33554688, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 18, 10000, 0, 0, 0, 0, 0, 101, 0, 0, 20, 20, 0, 0, 0, 0, 0, 0, 114, 40.0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 262156, 0, 121, 64, 31, 1, 1, 1, 0.0, 0.0, 0.0, -1, 99, 69, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1588894, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 70305, 0, 63739, 0, 0, 'Shredding Shot', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 8, 133, 1500, 0, 9, 0, 8388608, 0, 0, 3, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0);
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 283565 AND `rule` = 249;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(283565, 249, '285069 1588893', 0, '', '', 100, 0, 'cast_self', '283566', 0,
    'WCME: A Quick Death: Shredding Shot uses Kill Shot modifiers');
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 272141 AND `rule` = 250;
DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 249 AND `enchant_spell` IN (272141, 275361, 276890, 278250, 284454,
    285068, 299926, 979019, 1181060, 1587364, 1588872, 1591684);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(275361, 0, 249, 'cast', 0, '285069 1588893', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Empowered Light: Shredding Shot counts'),
(276890, 0, 249, 'cast', 0, '285069 1588893', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Grove Ranger: Shredding Shot counts'),
(278250, 0, 249, 'cast', 0, '285069 1588893', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Rune-etched Bullets: Shredding Shot counts'),
(284454, 0, 249, 'damage', 0, '285069 1588893', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Fetch Me Their Bones!: Shredding Shot counts'),
(285068, 0, 249, 'critical_damage', 0, '285069 1588893', 100, 0, '', '63468', '', '', '', 0, 0,
    'WCME: Blood Hunting: Shredding Shot counts'),
(285068, 1, 249, 'critical_damage', 0, '285069 1588893', 100, 0, '', '63468', '', '', '983038 983039 983040', 0, 0,
    'WCME: Blood Hunting: Shredding Shot counts'),
(299926, 0, 249, 'damage', 0, '285069 1588893', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Consecrated Target: Shredding Shot counts'),
(979019, 0, 249, 'direct_damage', 0, '285069 1588893', 75.76, 0, '', '3674 3675 63668 63669 63670 63671 63672 284129 286172 286269 286387 286442 286443 286444 286445 286446 286447 979087 1590873', '', '', '', 0, 0,
    'WCME: Widowmaker: Shredding Shot counts'),
(1587364, 0, 249, 'damage', 0, '285069 1588893', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Fetch Me Their Bones! (Reborn): Shredding Shot counts'),
(1588872, 0, 249, 'critical_damage', 0, '285069 1588893', 100, 0, '', '63468', '', '', '983038 983039 983040', 0, 0,
    'WCME: Blood Hunting (Reborn): Shredding Shot counts'),
(1591684, 0, 249, 'direct_damage', 1, '285069 1588893', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Kindle for the Fire: Shredding Shot counts'),
(1181060, 0, 249, 'damage', 0, '285069 1588893', 100, 0, '', '1181061', '', '1181061', '1181062', 0, 0,
    'WCME: Marked Detonation: Shredding Shot counts'),
(272141, 0, 249, 'cast', 0, '285069 1588893', 100, 1000, '', '', 'target_not_player', '', '272139', 0, 0,
    'WCME: Engaging Shots: Shredding Shot counts'),
(272141, 0, 250, 'cast', 0, '285069 1588893', 100, 1000, '', '', 'target_player', '', '272144', 0, 0,
    'WCME: Engaging Shots: Shredding Shot counts');
