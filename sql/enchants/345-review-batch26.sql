-- Ability review batch 26 (18 Dec 2026), group A: priority-2 rows. Paraphrased; no tooltip text. The scripts are C++
-- (patch 55, review batch 26 group A); these rows bind them and add the missing rules.
-- 1. Earth's Blessing (283671, Mystic Enchants 966061 and 1585333): the core's rule gave the ally the buff 283673 for
--    a direct heal on your Earth Shield target, but no Earth Shield charges came back. The three buffs (283673, 966063,
--    1585335) are bound to spell_wcme_b26a_earths_blessing, which gives your Earth Shield on that ally 2 charges back,
--    never above its maximum. The enchant copies 966061 and 1585333 had no proc row or rule: each gets a spell_proc row
--    like 283671's, the core's rule script and a rule (direct heal with Healing Wave or Healing Touch, every rank and
--    CoA copy, on a target with your Earth Shield), as their own text names those two heals. The talent's rule takes
--    any direct heal, which included Earth Shield's own heal (379, 1100379): each shield proc then gave back two
--    charges for the one it spent. 283671 is bound to spell_wcme_b26a_earths_blessing_source, which leaves that heal
--    out. The CoA Earth Shields (1100974 and ranks) match the target aura lists through the core's copy lookup.
-- 2. Edge of Fury (276397): Killing Spree (51690, 1151690) is bound to spell_wcme_b26a_edge_of_fury_spree, which takes
--    Edge of Fury (276391) away when the spree ends (the buff is for the next spree). Skipping the teleport and the CoA
--    strikes' damage bonus are C++ only. The Blind Revenge grant stays in file 007.
-- 3. Entropic Singularity (280790, 800430): both are bound to spell_wcme_b26a_entropic_singularity, which slows by 40%
--    at the zone's edge up to 80% at its centre. Mystic Enchant 850143 no longer also teaches the slow helper 280791
--    (file 008): the core already teaches 280790, which now works.
-- 4. Eternity (276362): the castable Align, Synchronize and Time-bind spells (276343, 276344, 276345, the CoA copies
--    1576837, 1576859, 1576880, 808000, 1122340, 1122342, 1122343 and Steward of Eternity's 986163, 986164, 986165)
--    are bound to spell_wcme_b26a_eternity: a cast that takes your energy from above 0 to 0 releases Temporal
--    Distortion into Eternity's healing wave 276354 (bound to spell_wcme_b26a_eternity_wave: 25% more per stack)
--    and Eternity 276347 (2 sec plus 0.6 sec per stack). Its mana pulse 276352 (spell_wcme_b26a_eternity_mana)
--    restores 5% of missing mana. Steward of Eternity's spells drain their energy in its hit-phase proc, before the
--    cast ends, so a holder of both still gets the talent's Eternity when they empty the bar.
-- Until the build with patch 55's batch 26 group A section, the binding names do not exist: the core logs them at
-- start; Earth's Blessing's enchant copies then give their buff but no charges, Killing Spree still teleports, the
-- slow stays at 40%, and Eternity is still given by the old hook. Safe to run again: 000-reset removes owned spell_proc
-- rows, core_script bindings, every spell_wcme_ binding, WCME: rules and the teach table first; this file deletes its
-- own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 966061), ('spell_proc', 1585333),
    ('core_script', 966061), ('core_script', 1585333);

DELETE FROM `spell_proc` WHERE `SpellId` IN (966061, 1585333);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(966061, 0, 0, 0, 0, 0, 0x15550, 0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(1585333, 0, 0, 0, 0, 0, 0x15550, 0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (966061, 1585333) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(966061, 'spell_ascension_mystic_enchant_proc'),
(1585333, 'spell_ascension_mystic_enchant_proc');
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (966061, 1585333) AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `comment`) VALUES
(966061, 1, 200, 'direct_heal', 0,
    '331 332 547 913 939 959 8005 10395 10396 25357 25391 25396 49272 49273 1100331 1100332 1100547 1100913 '
    '1100939 1100959 1108005 1110395 1110396 1125357 1125391 1125396 1149272 1149273 5185 5186 5187 5188 5189 6778 '
    '8903 9758 9888 9889 25297 26978 26979 48377 48378 605185 1105185 1105186 1105187 1105188 1105189 1106778 '
    '1108903 1109758 1109888 1109889 1125297 1126978 1126979 1148377 1148378',
    100, 0, '', '974 975 32593 32594 49283 49284', '', '',
    'WCME: Earth''s Blessing (enchant 3632), Healing Wave or Healing Touch on your Earth Shield target'),
(1585333, 1, 200, 'direct_heal', 0,
    '331 332 547 913 939 959 8005 10395 10396 25357 25391 25396 49272 49273 1100331 1100332 1100547 1100913 '
    '1100939 1100959 1108005 1110395 1110396 1125357 1125391 1125396 1149272 1149273 5185 5186 5187 5188 5189 6778 '
    '8903 9758 9888 9889 25297 26978 26979 48377 48378 605185 1105185 1105186 1105187 1105188 1105189 1106778 '
    '1108903 1109758 1109888 1109889 1125297 1126978 1126979 1148377 1148378',
    100, 0, '', '974 975 32593 32594 49283 49284', '', '',
    'WCME: Earth''s Blessing (enchant 1235961), Healing Wave or Healing Touch on your Earth Shield target');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (283673, 966063, 1585335) AND
    `ScriptName` = 'spell_wcme_b26a_earths_blessing';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283673, 'spell_wcme_b26a_earths_blessing'),
(966063, 'spell_wcme_b26a_earths_blessing'),
(1585335, 'spell_wcme_b26a_earths_blessing');
DELETE FROM `spell_script_names` WHERE `spell_id` = 283671 AND `ScriptName` = 'spell_wcme_b26a_earths_blessing_source';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (283671, 'spell_wcme_b26a_earths_blessing_source');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (51690, 1151690) AND
    `ScriptName` = 'spell_wcme_b26a_edge_of_fury_spree';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(51690, 'spell_wcme_b26a_edge_of_fury_spree'),
(1151690, 'spell_wcme_b26a_edge_of_fury_spree');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (280790, 800430) AND
    `ScriptName` = 'spell_wcme_b26a_entropic_singularity';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280790, 'spell_wcme_b26a_entropic_singularity'),
(800430, 'spell_wcme_b26a_entropic_singularity');
DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 850143 AND `taught_spell` = 280791;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (276343, 276344, 276345, 1576837, 1576859, 1576880, 808000,
    1122340, 1122342, 1122343, 986163, 986164, 986165) AND `ScriptName` = 'spell_wcme_b26a_eternity';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(276343, 'spell_wcme_b26a_eternity'),
(276344, 'spell_wcme_b26a_eternity'),
(276345, 'spell_wcme_b26a_eternity'),
(1576837, 'spell_wcme_b26a_eternity'),
(1576859, 'spell_wcme_b26a_eternity'),
(1576880, 'spell_wcme_b26a_eternity'),
(808000, 'spell_wcme_b26a_eternity'),
(1122340, 'spell_wcme_b26a_eternity'),
(1122342, 'spell_wcme_b26a_eternity'),
(1122343, 'spell_wcme_b26a_eternity'),
(986163, 'spell_wcme_b26a_eternity'),
(986164, 'spell_wcme_b26a_eternity'),
(986165, 'spell_wcme_b26a_eternity');
DELETE FROM `spell_script_names` WHERE `spell_id` = 276354 AND `ScriptName` = 'spell_wcme_b26a_eternity_wave';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (276354, 'spell_wcme_b26a_eternity_wave');
DELETE FROM `spell_script_names` WHERE `spell_id` = 276352 AND `ScriptName` = 'spell_wcme_b26a_eternity_mana';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (276352, 'spell_wcme_b26a_eternity_mana');

-- Ability review batch 26 (18 Dec 2026), group B: priority-2 rows. Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 26 group B); these rows bind it and give it data.
-- 1. Flare Breaker (907560-907568, also taught by Mystic Enchant 852091): every rank is bound to
--    spell_wcme_b26b_flare_breaker, which cuts its weapon percentage to 80% while a two-handed weapon is in the main
--    hand (the flat damage per Sunder Armor stack stays whole). Sunder Armor, the per-stack damage and the Fire part of
--    the school were already live.
-- 2. Frost Reserve (talent 282123 and its Mystic Enchant 1693141; Mystic Enchants 683 (81522) and 1235888
--    (1582104)): the C++ adds the held copy's percent per Water Shield charge to direct Frost damage (the best copy
--    only: 3, or 2 for 81522) and spends a charge per damaging hit. 81522 no longer links 282123 (file 003): its own
--    text gives 2% and no elemental parts, and the link gave it 3% and both. Summon Water Elemental
--    (31687, CoA 1131687) is bound to spell_wcme_b26b_frost_reserve_summon, which gives the highest Water Shield rank
--    the player knows (none if they know none); the core's own rule, which gave rank 1 to everyone and only on 31687,
--    gets chance 0. The elemental's Waterbolt (31707, 72898, 1131707, 1172898) is bound to
--    spell_wcme_b26b_frost_reserve_water_bolt, which puts 2 charges (282122) back on the owner's Water Shield, up to
--    its maximum.
-- 3. Frozen Flesh (talent 282218 and its Mystic Enchant 1693150; Epic 1582381 from Mystic Enchant 1235897): Deep
--    Freeze and Howling Blast already put the mark 282219 on the target (core rule; the Epic puts 1582382 with Deep
--    Freeze). Both marks now proc on direct Fire spell damage taken (proc rows, no charges: the C++ counts) and are
--    bound to spell_wcme_b26b_frozen_flesh: the marking player's Fire hits deal Thawed Flesh (282221, 0.2 of spell
--    power and 0.2 of attack power) and give Fire and Ice (282222), three times; the Epic's deal Shattered Flesh
--    (1582384, 0.4 of spell power), twice. A new rule gives the Epic's holder Brain Freeze (57761) when Deep Freeze
--    deals damage.
-- 4. Grasp of Darkness (272954, ranks 272971-272976; Mystic Enchant 852218): every rank is bound to
--    spell_wcme_b26b_grasp_of_darkness, which keeps one stack of Forbidden Power (272963) per controlled Tentacle of
--    the Old Gods on the caster while it channels; its client modifiers already name the tick chain (SpellAffect.dbc).
--    272963's second modifier becomes a percent (it was a flat +15 damage, the tooltip says percent). The ticks
--    (272958, 272965-272970) take 0.5 of spell power and 0.3 of attack power, as the tooltip's formula has it.
--    Mystic Enchant 852218 no longer also teaches the bare tick 272958 (file 008): the core already teaches 272954,
--    which now works (taught-spell doubles option 1).
-- Gravebound Assault (288983) needs nothing here: files 237 and 238 already cover it.
-- Until the build with patch 55's batch 26 group B section, the binding names do not exist: the core logs them at
-- start; Frost Reserve then gives no Water Shield on summon (the core rule is off here) and no bonus, Frozen Flesh's
-- marks do nothing on Fire hits, Grasp of Darkness gives no Forbidden Power and its ticks keep the level penalty on
-- their new spell power share, Flare Breaker keeps its full weapon percentage with a two-hander. The Brain Freeze rule,
-- the coefficients and the 272963 row work at once.
-- 000-reset puts the core's 282123 effect 1 rule 0 chance back. Safe to run again: 000-reset removes owned spell_proc,
-- spell_bonus_data and spell_dbc rows, every spell_wcme_ binding, WCME: rules and the teach table first; this file
-- deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 282219), ('spell_proc', 1582382),
    ('spell_bonus_data', 282221), ('spell_bonus_data', 1582384), ('spell_dbc', 272963), ('spell_bonus_data', 272958),
    ('spell_bonus_data', 272965), ('spell_bonus_data', 272966), ('spell_bonus_data', 272967),
    ('spell_bonus_data', 272968), ('spell_bonus_data', 272969), ('spell_bonus_data', 272970);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (907560, 907561, 907562, 907563, 907564, 907565, 907566, 907567,
    907568) AND `ScriptName` = 'spell_wcme_b26b_flare_breaker';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(907560, 'spell_wcme_b26b_flare_breaker'),
(907561, 'spell_wcme_b26b_flare_breaker'),
(907562, 'spell_wcme_b26b_flare_breaker'),
(907563, 'spell_wcme_b26b_flare_breaker'),
(907564, 'spell_wcme_b26b_flare_breaker'),
(907565, 'spell_wcme_b26b_flare_breaker'),
(907566, 'spell_wcme_b26b_flare_breaker'),
(907567, 'spell_wcme_b26b_flare_breaker'),
(907568, 'spell_wcme_b26b_flare_breaker');

UPDATE `coa_mystic_enchant_proc` SET `chance` = 0 WHERE `enchant_spell` = 282123 AND `effect` = 1 AND `rule` = 0;
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 81522 AND `spell_effect` = 282123 AND `type` = 2;
DELETE FROM `spell_script_names` WHERE (`spell_id` IN (31687, 1131687) AND
    `ScriptName` = 'spell_wcme_b26b_frost_reserve_summon') OR (`spell_id` IN (31707, 72898, 1131707, 1172898) AND
    `ScriptName` = 'spell_wcme_b26b_frost_reserve_water_bolt');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(31687, 'spell_wcme_b26b_frost_reserve_summon'),
(1131687, 'spell_wcme_b26b_frost_reserve_summon'),
(31707, 'spell_wcme_b26b_frost_reserve_water_bolt'),
(72898, 'spell_wcme_b26b_frost_reserve_water_bolt'),
(1131707, 'spell_wcme_b26b_frost_reserve_water_bolt'),
(1172898, 'spell_wcme_b26b_frost_reserve_water_bolt');

DELETE FROM `spell_proc` WHERE `SpellId` IN (282219, 1582382);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(282219, 0x4, 0, 0x0, 0x0, 0x0, 0x22220, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1582382, 0x4, 0, 0x0, 0x0, 0x0, 0x22220, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (282219, 1582382) AND
    `ScriptName` = 'spell_wcme_b26b_frozen_flesh';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(282219, 'spell_wcme_b26b_frozen_flesh'),
(1582382, 'spell_wcme_b26b_frozen_flesh');
DELETE FROM `spell_bonus_data` WHERE `entry` IN (282221, 1582384);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(282221, 0.2, 0, 0.2, 0, 'Frozen Flesh: Thawed Flesh, 0.2 spell power and 0.2 attack power'),
(1582384, 0.4, 0, 0, 0, 'Frozen Flesh (Epic): Shattered Flesh, 0.4 spell power');
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 1582381 AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1582381, 0, 200, 'direct_damage', 0,
    '44572 44665 44666 44667 44668 58534 71757 71790 71791 71792 71793 844572 992797 1144572 1155572 1155573 1158534 '
    '1171757 1171758 1244572',
    100, 0, '', '', '', '', '57761', 0, 0, 'WCME: Frozen Flesh (Epic), Deep Freeze damage gives Brain Freeze');

DELETE FROM `spell_dbc` WHERE `ID` = 272963;
INSERT INTO `spell_dbc` VALUES
(272963, 0, 0, 0, 0, 0, 0, 0, 0, 1024, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0,
    100, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
    0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 14, 14, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 108, 0, 0, 0, 0, 0.0,
    0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4924, 0,
    0, 'Forbidden Power', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
    '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '',
    '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0,
    0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (272958, 272965, 272966, 272967, 272968, 272969, 272970);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(272958, 0.5, 0, 0.3, 0, 'Grasp of Darkness rank 1 tick: 0.5 spell power and 0.3 attack power'),
(272965, 0.5, 0, 0.3, 0, 'Grasp of Darkness rank 2 tick: 0.5 spell power and 0.3 attack power'),
(272966, 0.5, 0, 0.3, 0, 'Grasp of Darkness rank 3 tick: 0.5 spell power and 0.3 attack power'),
(272967, 0.5, 0, 0.3, 0, 'Grasp of Darkness rank 4 tick: 0.5 spell power and 0.3 attack power'),
(272968, 0.5, 0, 0.3, 0, 'Grasp of Darkness rank 5 tick: 0.5 spell power and 0.3 attack power'),
(272969, 0.5, 0, 0.3, 0, 'Grasp of Darkness rank 6 tick: 0.5 spell power and 0.3 attack power'),
(272970, 0.5, 0, 0.3, 0, 'Grasp of Darkness rank 7 tick: 0.5 spell power and 0.3 attack power');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (272954, 272971, 272972, 272973, 272974, 272975, 272976) AND
    `ScriptName` = 'spell_wcme_b26b_grasp_of_darkness';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(272954, 'spell_wcme_b26b_grasp_of_darkness'),
(272971, 'spell_wcme_b26b_grasp_of_darkness'),
(272972, 'spell_wcme_b26b_grasp_of_darkness'),
(272973, 'spell_wcme_b26b_grasp_of_darkness'),
(272974, 'spell_wcme_b26b_grasp_of_darkness'),
(272975, 'spell_wcme_b26b_grasp_of_darkness'),
(272976, 'spell_wcme_b26b_grasp_of_darkness');
DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 852218 AND `taught_spell` = 272958;
