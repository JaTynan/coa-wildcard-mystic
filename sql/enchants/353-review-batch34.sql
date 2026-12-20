-- Ability review batch 34 (20 Dec 2026), group C: priority-3 CODE-IDS rows. Paraphrased; no tooltip text. Parts of 1,
-- 2 and 4, and all of 5, need the next server build (patch 55's batch 34 group C section); the rest works at once.
-- 1. Conduit (talent 278408 and its ranks 278597-278606; Mystic Enchant 852310 teaches it): the core's duration script
--    now finds every rank (patch 55), so each Lightning Shield charge eaten adds a second on every rank, not only
--    rank 4. The zone's damage (278407 and its ranks) gets the spell power and attack power shares its text gives
--    (0.24 and 0.165); it had none, so only the base damage ran. Mystic Enchant 852310 teaches rank 1 (278408, the
--    core's own teach) and no longer also the bare damage pulse 278407: that row is gone from file 008 itself (no
--    delete here; 000-reset clears every teach row before 008 runs).
-- 2. Charged Thunder (talent 283374, Mystic Enchant 1692971): Stormstrike's ranks 2-8 (17373-17379) and the CoA
--    Stormstrike 1117364 trigger it too (rule 200, copy of the core's rule, which lists only 17364). Its helper 283375
--    is bound to spell_wcme_b34c_charged_thunder_refill, which refills the Lightning Shield (any copy) to its full
--    charges instead of adding 99 with no cap.
-- 3. Avatar of Lightning (talent 283696, Mystic Enchant 1693394; shaman-only Mystic Enchant 1585399; Epic 977712):
--    the full duration cut on the talent and on 1585399 had no class mask and no target list, so it reached every
--    shaman spell with a duration. It now reaches Elemental Mastery only (16166 and the CoA 1116166), as the Epic's own
--    client rows already do. The Epic and 1585399 had no proc data and no script, so they did nothing: they now fire
--    on an Elemental Mastery cast like the talent (same core script aura_wildcard_avatar_lightning), which strips
--    Elemental Mastery's instant cast and mana cut and gives the cast-while-moving buff for Lightning Bolt and Chain
--    Lightning. The cooldown half already reached only Elemental Mastery (class mask, or the Epic's client rows).
-- 4. Poison Bomb Combo (talent 284168, Mystic Enchant 1692985): Poison Nova (285202 and its ranks) and the CoA
--    Eviscerate, Envenom and Crimson Tempest count too (rule 200, copy of the core's rule). The bomb's strike (284166)
--    now deals its text's base plus 15 per level, 0.3 of attack power and 0.195 of spell power (it had 2 per level over
--    20 and no share); each Counter stack still adds 100% (client SpellAffect rows), up to 3. Poison Bomb (284169)
--    strikes only while its thrower holds Poison Bomb Combo (a conditions row on its effect 2: only enemies of a
--    thrower with 284168 are struck); every Poison Bomb struck before, though its own text promises no strike.
--    The Epic Poison Bomb 979114 and the CoA Poison Bomb 1586625 count as Poison Bomb too: their owned rows gain
--    284169's strike effect (284166, same condition), the talent's Counter buff 284170 gains a third effect that cuts
--    979114's cooldown by 4 sec, and 284170 also casts 1586605 (the CoA copy's own 4 sec cut on 1586625).
--    The rogue-only Mystic Enchant 1586604 (enchant 1235750; its own text: Eviscerate, Envenom and Crimson Tempest cut
--    the CoA Poison Bomb 1586625's cooldown by 4 sec) had no rule, no proc data and no script: it now has all three
--    (rule 200, every stock and CoA rank of the three finishers).
-- 5. Flame Throwing (11100, 12353, 812352): C++ only (patch 55), no rows here.
-- Lead: 000-reset's core_script list gains 'aura_wildcard_avatar_lightning'.
-- Until the build, Conduit's other ranks, the refill and Flame Throwing keep the old behaviour (the new script names
-- are unknown and logged); the coefficients, rules, target lists, proc rows, conditions and bindings work at once.
-- Safe to run again: 000-reset removes owned spell_bonus_data, spell_proc, spell_dbc and core_script rows, every
-- spell_wcme_ binding, every WCME: rule, linked spell and condition and every wcme_spellaffect_dbc row; this file
-- deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 278407), ('spell_bonus_data', 284166),
    ('spell_dbc', 284166), ('spell_proc', 977712), ('spell_proc', 1585399), ('spell_proc', 1586604),
    ('core_script', 977712), ('core_script', 1585399), ('core_script', 1586604);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (278407, 284166);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(278407, 0.24, 0, 0.165, 0, 'Conduit: zone damage per second, spell power and attack power (all ranks)'),
(284166, 0.195, 0, 0.3, 0, 'Poison Bomb Combo: Poison Bomb strike, spell power and attack power');


DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND `enchant_spell` IN
    (283374, 284168, 1586604);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(283374, 0, 200, 'cast', 0, '17373 17374 17375 17376 17377 17378 17379 1117364',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Charged Thunder: Stormstrike ranks 2-8 and CoA Stormstrike (core rule 0/0 lists only 17364)'),
(284168, 0, 200, 'cast', 0,
    '285202 285204 285205 285206 285209 285210 285211 285212 285215 285216 1102098 1106760 1106761 '
    '1106762 1108623 1108624 1111299 1111300 1126865 1131016 1148667 1148668 1132645 1132646 1132684 '
    '1157992 1157993 2304809 2304883 2304884 2304885 2304886 2304887 2304888 2304889',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Poison Bomb Combo: Poison Nova and the CoA finishers (core rule 0/0 lacks them)'),
(1586604, 0, 200, 'cast', 0,
    '2098 6760 6761 6762 8623 8624 11299 11300 26865 31016 48667 48668 1102098 1106760 1106761 1106762 '
    '1108623 1108624 1111299 1111300 1126865 1131016 1148667 1148668 32645 32660 32661 32684 57992 57993 '
    '1132645 1132646 1132684 1157992 1157993 954809 954883 954884 954885 954886 954887 954888 954889 '
    '2304809 2304883 2304884 2304885 2304886 2304887 2304888 2304889',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Poison Bomb Combo (enchant 1235750): Eviscerate, Envenom and Crimson Tempest');

DELETE FROM `spell_proc` WHERE `SpellId` IN (977712, 1585399, 1586604);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(977712, 0, 11, 0x20, 0x0, 0x0, 0x15550, 0x0, 0x4, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1585399, 0, 11, 0x20, 0x0, 0x0, 0x15550, 0x0, 0x4, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1586604, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (977712, 1585399) AND
    `ScriptName` = 'aura_wildcard_avatar_lightning';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(977712, 'aura_wildcard_avatar_lightning'),
(1585399, 'aura_wildcard_avatar_lightning');

DELETE FROM `spell_script_names` WHERE `spell_id` = 1586604 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1586604, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `spell_id` = 283375 AND `ScriptName` = 'spell_wcme_b34c_charged_thunder_refill';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283375, 'spell_wcme_b34c_charged_thunder_refill');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (962400, 962401, 962402, 962403);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(962400, 283696, 16166),
(962401, 283696, 1116166),
(962402, 1585399, 16166),
(962403, 1585399, 1116166);

DELETE FROM `spell_dbc` WHERE `ID` = 284166;
INSERT INTO `spell_dbc` VALUES
(284166, 0, 0, 0, 0, 0, 131072, 67108864, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 11, 1, 1, 15.0, 0.0, 0.0, 3, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12344, 0, 50, 'Poison Bomb Combo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 1, 0, 0, 0.10000000149011612, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 284170), ('spell_dbc', 979114),
    ('spell_dbc', 1586625);
DELETE FROM `spell_dbc` WHERE `ID` IN (284170, 979114, 1586625);
INSERT INTO `spell_dbc` VALUES
(284170, 0, 0, 0, 0, 0, 0, 67305472, 128, 0, 64, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 20, 20, 29, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 165, 6, 165, 1, 1, 1, 0.0, 0.0, 0.0, -4001, 99, -4001, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 284169, 0, 979114, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12344, 0, 0, 'Poison Bomb Combo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(979114, 0, 0, 0, 16, 0, 0, 0, 0, 0, 33554432, 33554432, 0, 0, 159, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 18000, 18000, 0, 0, 0, 0, 100, 0, 80, 1, 0, 32, 3, 40, 0, 0, 0, 11, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 27, 32, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 16, 28, 28, 0, 0, 16, 14, 14, 14, 0, 23, 0, 0, 2000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 979115, 284166, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42787, 0, 12344, 0, 0, 'Poison Bomb', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1000, 0, 8, 0, 0, 0, 0, 0, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0.0, 0.0, 0.0, 0, 928),
(1586625, 0, 0, 0, 16, 0, 0, 0, 0, 0, 33554432, 33554432, 0, 0, 159, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 15000, 0, 0, 0, 0, 0, 100, 0, 0, 1, 1, 1, 3, 40, 0, 0, 0, 11, 18.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 27, 32, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 16, 28, 28, 0, 0, 16, 14, 14, 14, 0, 23, 0, 0, 2000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1586626, 284166, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42787, 0, 12344, 0, 0, 'Poison Bomb', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1000, 0, 8, 0, 0, 0, 0, 0, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 928);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 284170 AND `spell_effect` = 1586605 AND `type` = 0;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(284170, 1586605, 0, 'WCME: Poison Bomb Combo: the CoA Poison Bomb 1586625 loses 4 sec too');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 4 AND
    `SourceEntry` IN (284169, 979114, 1586625) AND `Comment` LIKE 'WCME:%';
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
  `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
  `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 4, 284169, 0, 0, 1, 1, 284168, 0, 0, 0, 0, 0, '', 'WCME: Poison Bomb strikes only with Poison Bomb Combo'),
(13, 4, 979114, 0, 0, 1, 1, 284168, 0, 0, 0, 0, 0, '', 'WCME: Poison Bomb (Epic) strikes only with Poison Bomb Combo'),
(13, 4, 1586625, 0, 0, 1, 1, 284168, 0, 0, 0, 0, 0, '', 'WCME: Poison Bomb (CoA) strikes only with Poison Bomb Combo');

-- Ability review batch 34 (20 Dec 2026), group D: priority-3 CODE-IDS rows. Paraphrased; no tooltip text. Parts 4
-- and 5 need the next server build (patch 55's batch 34 group D section); the rest works at once.
-- 1. Inducing Trauma (talent 281528, Mystic Enchant 1693085): each of its three effects had a core rule listing every
--    Backstab, Mutilate and Ambush id, so one hit cast all three Rend helpers (281529-281531, 2 sec each), and a
--    Mutilate counted up to three times (its cast 1329 and both hits): 6 to 18 sec instead of 2. Its proc row now
--    turns off effects 1 and 2 and has a 0.5 sec cooldown, so each Backstab, Mutilate or Ambush adds 2 sec once. The
--    CoA Rend copies (1100772 and ranks) already counted: the core's aura test falls back to id + 1100000.
--    Its Epic copy 81212 (Mystic Enchant 580, its own text: the same three abilities refresh Rend) had no proc data,
--    rule or binding: a rule 200 on its effect 0 (same abilities, Rend on the target) and a proc row make it refresh
--    Rend (986190). Its effect 1 (a hidden 15 sec cooldown marker, 9931081) is not in its text and gets no rule.
--    Assumed: the Epic has no internal cooldown (its text names none).
-- 2. Death or Glory (talent 282315, Mystic Enchant 1692949): the CoA Last Stand copies (1112975, 1212975, 1462975)
--    give the buff too (the core rule names 12975 only), and the buff (282316) now also casts the talent's own
--    Death or Glory dispel (282317: up to 100 harmful Magic effects on you). Its Epic copy 84455 (Mystic Enchant 717,
--    its own text: dispel, 10% for 10 sec, Last Stand lasts half as long) had no proc data, rule or binding: rule 200
--    rows on its effects 0 and 2 (every Last Stand copy) give its buff (84456) and the dispel (84458). Its half
--    duration already reached the stock Last Stand buff (12976); the CoA buff 1112976 (cast by CoA Last Stand 1112975)
--    is moved into the warrior family with 12976's class flag, as the stock buff has, so it is halved as well.
--    1582630 (Mystic Enchant 1235718) has no class or realm: no player can get it.
-- 3. Hydra's Venom (chains 285897, 997243 and 1590575; Mystic Enchant 852424 teaches 285897, Mystic Enchant 997242
--    teaches 1590575 through file 006): bound to the core's Rend script (spell_warr_rend), which adds the weapon and
--    attack power part to each tick. Only Rend's own chains had it, so these did their base tick only.
-- 4. Corrupting Shadows (talent 283090, Mystic Enchant 1692943): no rows. Patch 55 makes the Corruption it applies the
--    caster's own version (the CoA chain 1100172 for a caster who knows it); the stock one stacked beside the caster's
--    CoA Corruption on the same target. Corrupted Shiv (285943) shares that code and gets the same fix.
-- 5. Mana Feed (talent 30326 and rank 2 830326): the pet's regeneration (830327, 830328) is bound to
--    spell_wcme_b34d_mana_feed_regen: 3% (6% at rank 2) of the pet's missing mana every 5 sec, not of its maximum.
--    The Life Tap and Drain Mana share already works for both ranks and the CoA copy 1130326.
-- Lead: 000-reset gains the core's 281528 proc row (restored with the core's values) and 'spell_warr_rend' in its
-- core_script list.
-- Safe to run again: 000-reset removes owned spell_proc, spell_dbc and core_script rows, every spell_wcme_ binding,
-- every WCME: rule and linked spell first; this file deletes its own rows before inserting. Not tested in game:
-- unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 281528), ('spell_proc', 81212),
    ('spell_proc', 84455);
DELETE FROM `spell_proc` WHERE `SpellId` IN (281528, 81212, 84455);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281528, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 6, 0, 0, 500, 0),
(81212, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(84455, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', 81212), ('core_script', 84455);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (81212, 84455) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81212, 'spell_ascension_mystic_enchant_proc'),
(84455, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND `enchant_spell` IN
    (81212, 282315, 84455);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(81212, 0, 200, 'hit', 0,
    '53 1329 2589 2590 2591 5374 8676 8721 8724 8725 11267 11268 11269 11279 11280 11281 24337 25300 26863 27441 '
    '27576 34411 34412 34413 34414 34415 34416 34417 34418 34419 39669 41390 48656 48657 48661 48662 48663 48664 '
    '48665 48666 48689 48690 48691 64557 144659 150790 302012 302013 302014 302016 302017 302018 302020 302021 '
    '302022 372010 378141 500277 800092 888676 982195 993003 993085 1100053 1101329 1102589 1102590 1102591 1105374 '
    '1108676 1108721 1108724 1108725 1111267 1111268 1111269 1111279 1111280 1111281 1124337 1125300 1126863 '
    '1127441 1127576 1134411 1134412 1134413 1134414 1134415 1134416 1134417 1134418 1134419 1139669 1141390 '
    '1148656 1148657 1148661 1148662 1148663 1148664 1148665 1148666 1148677 1148678 1148679 1148689 1148690 '
    '1148691 1201329 1205374 1227576 1400553 1403089 1403090 1403091 1409221 10002590 10008721',
    100, 0, '', '772 6546 6547 6548 11572 11573 11574 25208 46845 47465', '', '', '', 0, 0,
    'WCME: Inducing Trauma (Epic): Backstab, Mutilate and Ambush refresh Rend'),
(282315, 0, 200, 'cast', 0, '1112975 1212975 1462975', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Death or Glory: CoA Last Stand copies (core rule 0/0 lists only stock Last Stand)'),
(84455, 0, 200, 'cast', 0, '12975 1112975 1212975 1462975', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Death or Glory (Epic): Last Stand gives the 10% buff'),
(84455, 2, 200, 'cast', 0, '12975 1112975 1212975 1462975', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Death or Glory (Epic): Last Stand dispels harmful Magic');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 282316 AND `spell_effect` = 282317 AND `type` = 0;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(282316, 282317, 0, 'WCME: Death or Glory: the buff also dispels harmful Magic');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1112976);
DELETE FROM `spell_dbc` WHERE `ID` = 1112976;
INSERT INTO `spell_dbc` VALUES
(1112976, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 18, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 34, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2758, 0, 177, 0, 50, 'Last Stand', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 256, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', -285897), ('core_script', -997243),
    ('core_script', -1590575);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (-285897, -997243, -1590575) AND `ScriptName` = 'spell_warr_rend';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-285897, 'spell_warr_rend'),
(-997243, 'spell_warr_rend'),
(-1590575, 'spell_warr_rend');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (830327, 830328) AND
    `ScriptName` = 'spell_wcme_b34d_mana_feed_regen';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(830327, 'spell_wcme_b34d_mana_feed_regen'),
(830328, 'spell_wcme_b34d_mana_feed_regen');
