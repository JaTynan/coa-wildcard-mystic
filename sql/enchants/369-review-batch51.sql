-- Ability review batch 51 (20 Dec 2026), group Q: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 51 group Q section); until then their bindings are only logged.
-- 1. Pulverize (ability 37750, 291033; Mystic Enchant 4774 teaches it): with the build it can only be used on a target
--    with at least 3 stacks of your Lacerate or Thrash, adds 25% of attack power and 35% of spell power to its hit,
--    then uses up those bleeds and grants Enrage for 6 sec (291034 casts 5229).
-- 2. Punisher (talent 37421, 283883 and Mystic Enchant 1693052): the core's two Riposte rules now split by target:
--    Unrelenting Assault (283884) only against players and their pets (lead call), the cast interrupt (955071) only
--    against others, each still once per 20 sec. The Mystic Enchant 3745 copy (977894) had no proc row or rule and
--    never fired: its Riposte hits now give players (and their pets) Unrelenting Assault (977895) once per 20 sec,
--    while you know the final rank of Unrelenting Assault (46860) or play Random mode. Works without the build.
-- 3. Pyroshot (talent 37460, 284161 and Mystic Enchant 1693257; Mystic Enchant 3827, 979109): the Fiery Shrapnel buffs
--    (284162 with 4 charges, the enchant copy's 979110) get proc rows on Aimed Shot, Chimera Shot and Kill Shot hits
--    that fire nothing by themselves. With the build each such hit (Aimed Shot only for 979110) sets off your Living
--    Bomb on the target without removing it, 284162 spends a charge, and 979110 adds its Fire damage (979108), which
--    takes Mortal Shots' crit damage bonus. The enchant copy had no rule: every Pyroblast copy (the stock ranks and the
--    CoA chains) now grants 979110 (rule 200). A second rule 200 lets the CoA Pyroblast copies grant the talent's buff
--    too; the core rule (rule 0, matched first) keeps the stock ranks, so no cast grants it twice.
-- 4. Radiance (ability 138293, 281280; Mystic Enchant 1725361 teaches it): with the build the pulse (281281) heals for
--    20% of healing power plus 10% of attack power and damages for 40% of spell power plus 15% of attack power.
-- 5. Razzashi Talon (ability 36821, 275861 and ranks; Mystic Enchant 4587 teaches it): with the build each strike deals
--    5% more per bleed of yours on the target, at most 50%, and loses Mutilate's bonus against poisoned targets.
-- Lead: 000-reset must put the core's Punisher rules back: conditions '' on enchant_spell 283883, effects 0 and 2,
-- rule 0. The binding of 979109 and 977894 to the core's spell_ascension_mystic_enchant_proc is listed in wcme_owned as
-- core_script (000-reset's list names that script). The rules' comments start WCME:; the spell_proc rows are listed in
-- wcme_owned (the core has none for these ids). Until the build: the new bindings are only logged, the shrapnel buffs
-- do nothing (as before, but no longer used up by melee hits), Pyroblast grants the enchant copy's buff, which does
-- nothing yet. Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 977894), ('spell_proc', 979109),
    ('spell_proc', 284162), ('spell_proc', 979110), ('core_script', 977894), ('core_script', 979109);

UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_player' WHERE `enchant_spell` = 283883 AND `effect` = 0 AND
    `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_not_player' WHERE `enchant_spell` = 283883 AND
    `effect` = 2 AND `rule` = 0;

DELETE FROM `spell_proc` WHERE `SpellId` IN (977894, 979109, 284162, 979110);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(977894, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(979109, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 0, 0, 0),
(284162, 0, 9, 0x20000, 0x800000, 0x1, 0x100, 0x1, 0x2, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(979110, 0, 9, 0x20000, 0x0, 0x0, 0x100, 0x1, 0x2, 0x0, 0x0, 0x1, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (977894, 979109, 284161)
    AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(977894, 0, 200, 'hit', 0,
    '14251 34097 34099 41392 41393 1114251 1134097 1134099 1141392 1141393 1214251 1398240 1464251', 100,
    20000, '46860 973827', '', 'target_player', '', '', 0, 0,
    'WCME: Punisher (enchant 3745): Riposte gives players Unrelenting Assault, needs its final rank'),
(979109, 0, 200, 'cast', 0, '11366 12505 12522 12523 12524 12525 12526 18809 27132 33938 42890 42891 31263 1111366 1112505 1112522 1112523 1112524 1112525 1112526 1118809 1127132 1133938 1142890 1142891 1461366 1462505 1462522 1462523 1462524 1462525 1462526 1468809 1477132 1483938 1492890 1492891',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Pyroshot (enchant 3827): every Pyroblast copy grants Fiery Shrapnel'),
(284161, 0, 200, 'cast', 0, '31263 1111366 1112505 1112522 1112523 1112524 1112525 1112526 1118809 1127132 1133938 1142890 1142891 1461366 1462505 1462522 1462523 1462524 1462525 1462526 1468809 1477132 1483938 1492890 1492891',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Pyroshot: the CoA Pyroblast copies grant Fiery Shrapnel too');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (977894, 979109) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b51q_pulverize', 'spell_wcme_b51q_fiery_shrapnel',
    'spell_wcme_b51q_radiance', 'spell_wcme_b51q_razzashi_talon');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(977894, 'spell_ascension_mystic_enchant_proc'), (979109, 'spell_ascension_mystic_enchant_proc'),
(291033, 'spell_wcme_b51q_pulverize'),
(284162, 'spell_wcme_b51q_fiery_shrapnel'), (979110, 'spell_wcme_b51q_fiery_shrapnel'),
(281281, 'spell_wcme_b51q_radiance'),
(275868, 'spell_wcme_b51q_razzashi_talon'), (275854, 'spell_wcme_b51q_razzashi_talon'),
(275856, 'spell_wcme_b51q_razzashi_talon'), (275851, 'spell_wcme_b51q_razzashi_talon'),
(275875, 'spell_wcme_b51q_razzashi_talon'), (275877, 'spell_wcme_b51q_razzashi_talon'),
(275879, 'spell_wcme_b51q_razzashi_talon'), (275881, 'spell_wcme_b51q_razzashi_talon'),
(275883, 'spell_wcme_b51q_razzashi_talon'), (275869, 'spell_wcme_b51q_razzashi_talon'),
(275853, 'spell_wcme_b51q_razzashi_talon'), (275855, 'spell_wcme_b51q_razzashi_talon'),
(275850, 'spell_wcme_b51q_razzashi_talon'), (275876, 'spell_wcme_b51q_razzashi_talon'),
(275878, 'spell_wcme_b51q_razzashi_talon'), (275880, 'spell_wcme_b51q_razzashi_talon'),
(275882, 'spell_wcme_b51q_razzashi_talon'), (275884, 'spell_wcme_b51q_razzashi_talon');

-- Ability review batch 51 (20 Dec 2026), group R: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 51 group R section); until then their bindings are only logged and
-- the new proc rows do nothing a player can notice, except the idle Roaring Pyre (item 4).
-- 1. Relentless Laceration (talent 37215, 282019; Mystic Enchants 1693130 and 658): no rows. With the build Lacerate's
--    bleed is sped up by melee haste instead of spell haste (the extra stacks already worked). The change covers every
--    periodic haste aura set to melee haste, so Inevitable Vengeance (277745, talent 36997 and Mystic Enchant 1693428)
--    speeds the Seal of Vengeance and Seal of Corruption damage over time by melee haste too (lead call).
-- 2. Righteous Radiance (talent 37734, 270326; Mystic Enchant 1692860): the core rule already adds 1 sec to Holy Fire
--    on direct Fire damage. With the build each direct damage Fire spell or ability you use adds a stack of the buff
--    (270308, more direct damage on the next Holy Fire per stack, up to 5); the fifth stack also lets that Holy Fire
--    jump to 5 more enemies (270331) and makes each of its hits apply your Ignite talent's burn (every hit, lead call).
--    The next Holy Fire uses the stacks up (270308's new proc row); the short mark (270332) carries the Ignite part to
--    the hits. Both rows match Holy Fire's class flag, as the buffs' modifiers do, so every Holy Fire copy and Glacial
--    Light (Mystic Enchant 4250's transform) spend and ignite the same way.
-- 3. Rising Winds (talent 36741, 274819; Mystic Enchant 1692721): Windfury Attack now deals the talent's effect 1
--    percent (50%) more to monsters (bonus rule 200, live at once). Rule 200 lets every other Stormstrike copy start
--    the short wait (274815) too; the core rule covers the first rank. Using Whirlwind during the wait grants Rising
--    Winds (274816) and ends the wait (274815's new proc row, one charge). With the build only Whirlwind counts, and
--    the next Windfury Weapon proc while Rising Winds is up uses it and starts no cooldown.
-- 4. Roaring Pyre (ability 138215, 280590; Mystic Enchant 1725311 teaches it): the pyre it summons (280591) did not
--    exist; it is made as a copy of the CoA pyre (50359) that does nothing by itself (NullCreatureAI), only if the
--    world data does not already have it. With the build the pyre takes your faction and level and burns its aura
--    (280593): allies near it are healed every 2 sec for the base amount plus 6% of your healing power and 50% of your
--    Spirit, and their Spirit is raised by 10%. Before the build the pyre appears but does nothing for its 20 sec
--    (no heal, no Spirit; accepted by the lead: today nothing appears at all).
-- 5. Rock Barrier (ability 137887, 280295; Mystic Enchant 1725334 teaches it): Geode (280296) takes 10% of spell power
--    and 10% of attack power. With the build the armor adds twice your Stamina.
-- Every row added here is listed in wcme_owned (the core has none for these ids); the creature is made only if the
-- world data does not have it. No core row is changed. Safe to run again: this file deletes its own rows before
-- inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 270308), ('spell_proc', 270332),
    ('spell_proc', 274815), ('spell_bonus_data', 280296);

DELETE FROM `spell_proc` WHERE `SpellId` IN (270308, 270332, 274815);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(270308, 0, 6, 0x100000, 0x0, 0x0, 0x10000, 0x7, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(270332, 0, 6, 0x100000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(274815, 0, 4, 0x0, 0x4, 0x0, 0x10, 0x7, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 1);

DELETE FROM `spell_bonus_data` WHERE `entry` = 280296;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280296, 0.1, 0, 0.1, 0, 'Rock Barrier: Geode, the text''s spell and attack power share');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 274819 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(274819, 0, 200, 'cast', 0, '17373 17374 17375 17376 17377 17378 17379 1117364 997755 688204 688205 688206 688207', 100,
    0, '', '', '', '', '', 0, 0, 'WCME: Rising Winds: every Stormstrike copy starts the wait for Whirlwind');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 274819 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(274819, 1, 200, 'damage', '25504 33750 1125504 1133750', 0, 0, '', '', '', 0, 'target_monster', 0, 1,
    'WCME: Rising Winds, Windfury Attack deals the talent''s effect 1 percent more to monsters');

CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_creature` VALUES (280591);
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;
DROP TEMPORARY TABLE `wcme_new_creature`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template` SELECT * FROM `creature_template` WHERE `entry` = 50359;
UPDATE `wcme_tmp_creature_template` SET `entry` = 280591, `name` = 'Roaring Pyre', `AIName` = 'NullCreatureAI',
    `ScriptName` = '';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_model`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_model` SELECT * FROM `creature_template_model` WHERE `CreatureID` = 50359;
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 280591;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_model`;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b51r_radiance_grant',
    'spell_wcme_b51r_radiance_spend', 'spell_wcme_b51r_radiance_ignite', 'spell_wcme_b51r_rising_winds_whirlwind',
    'spell_wcme_b51r_rising_winds_windfury', 'spell_wcme_b51r_roaring_pyre', 'spell_wcme_b51r_pyre_heal',
    'spell_wcme_b51r_rock_barrier');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(270326, 'spell_wcme_b51r_radiance_grant'), (270308, 'spell_wcme_b51r_radiance_spend'),
(270332, 'spell_wcme_b51r_radiance_ignite'), (274815, 'spell_wcme_b51r_rising_winds_whirlwind'),
(33757, 'spell_wcme_b51r_rising_winds_windfury'), (1133757, 'spell_wcme_b51r_rising_winds_windfury'),
(1133758, 'spell_wcme_b51r_rising_winds_windfury'), (280590, 'spell_wcme_b51r_roaring_pyre'),
(280593, 'spell_wcme_b51r_pyre_heal'), (280295, 'spell_wcme_b51r_rock_barrier');
