-- Ability review batch 47 (20 Dec 2026), group I: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 47 group I section).
-- 1. Elemental Assassin (talent 36730, 274673; Mystic Enchant 1692715): the core's rule already grants the buff
--    (274679, up to 2 stacks) from Backstab and Ambush damage and its data already raises the next Shock's direct
--    damage. The proc row below makes the Shock it empowers use the buff up (one charge, spent on the hit). With the
--    build, against players that Shock deals 80% more per stack in place of 130% (wcme_b47i_unit_hooks), and the
--    Legendary copy (978229, Mystic Enchant 3791) adds 80% when its empowered Shock strikes a player.
-- 2. Elemental Daggers (talent 36732, 274681; Mystic Enchant 1692716): Earth Shock (and Stone Shard, which counts as
--    Earth Shock), Flame Shock and Frost Shock each grant their own dagger (274687, 274688, 274689; rules 200-202, the
--    talent no longer fires on every attack). The proc row listens at the Shock's hit, where the core checks the
--    talent's dagger requirement against the main-hand weapon (at the cast it finds no weapon and never fires). Each
--    dagger makes Backstab and Ambush deal 30% more, 40% against monsters (bonus rules 200 and 201 per dagger; the
--    data's own modifiers are of a kind the core ignores). With the build, a Backstab or Ambush hit with all three
--    daggers deals 40% of its damage again as Elemental damage (274670, no spell power of its own) and uses the three
--    daggers up.
-- 3. Elemental Fusion (talent 36945, 277175; Mystic Enchant 1693400): the core's rule now also lists the CoA Earth,
--    Flame and Frost Shock ranks; it and the Stone Shard rule (file 204) keep their shared 10 sec cooldown. The buff's
--    extra damage against monsters (277178 effect 1, 5% per stack) is bonus rule 200. With the build each Shock (Stone
--    Shard as Earth Shock) adds a stack at most once every 10 sec on its own timer: spell_wcme_b47i_elemental_fusion
--    grants the stack itself and keeps Shocks away from the rules, so the shared cooldown only applies until then.
-- 4. Energized Judgement (talent 37596, 285289): Energized Judgements (285291) makes Judgements deal 25% more, 100%
--    against monsters (bonus rules 200 and 201; the data's modifiers are of a kind the core ignores), only while you
--    are below 40 energy (condition energy<40). With the build the buff is granted only below 40 energy
--    (spell_wcme_b47i_energized_judgement). The energy condition comes with the build: until then the server skips
--    both rows (one "unknown condition" line each in the error log at start) and the buff stays as it is today.
-- 5. Holy Surge (talent 37348, 283366): Holy Shock damage (every rank, stock and CoA) grants Surge of Light (33151) at
--    most once every 6 sec (rule 200 and the proc row; the talent had neither) and deals 100% more to monsters (bonus
--    rule 200). The Legendary Holy Surge (954190, Mystic Enchant 4269) had no rule either: Holy Shock damage now grants
--    Surge of Light at most once every 10 sec.
-- 000-reset puts back the core's rule for 277175, which this file changes in place:
--    UPDATE coa_mystic_enchant_proc SET spells = '8042 8044 8045 8046 8050 8052 8053 8056 8058 10412 10413 10414 10447
--    10448 10472 10473 25454 25457 25464 29228 49230 49231 49232 49233 49235 49236', cooldown_ms = 10000,
--    trigger_spells = '' WHERE enchant_spell = 277175 AND effect = 0 AND rule = 0. The bindings of 274681, 283366 and
--    954190 to spell_ascension_mystic_enchant_proc are listed in wcme_owned as core_script; the rules' comments start
--    WCME:; the spell_proc and spell_bonus_data rows are owned. Safe to run again: this file deletes its own rows
--    before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 274679), ('spell_proc', 274681),
    ('spell_proc', 274687), ('spell_proc', 283366), ('spell_proc', 954190), ('spell_bonus_data', 274670),
    ('core_script', 274681), ('core_script', 283366), ('core_script', 954190);

DELETE FROM `spell_proc` WHERE `SpellId` IN (274679, 274681, 274687, 283366, 954190);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(274679, 0, 11, 0x90100000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x8, 0x0, 0, 100, 0, 1),
(274681, 0, 11, 0x90100000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(274687, 0, 8, 0x204, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(283366, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(954190, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 274670;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(274670, 0, 0, 0, 0, 'Elemental Daggers: burst, a share of the Backstab or Ambush hit only');

UPDATE `coa_mystic_enchant_proc` SET `spells` =
    '8042 8044 8045 8046 8050 8052 8053 8056 8058 10412 10413 10414 10447 10448 10472 10473 25454 25457 25464 '
    '29228 49230 49231 49232 49233 49235 49236 1108042 1108044 1108045 1108046 1110412 1110413 1110414 '
    '1125454 1149230 1149231 1108050 1108052 1108053 1110447 1110448 1125457 1129228 1149232 1149233 1108056 '
    '1108058 1110472 1110473 1125464 1149235 1149236'
    WHERE `enchant_spell` = 277175 AND `effect` = 0 AND `rule` = 0;

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND
    ((`enchant_spell` = 274681 AND `rule` IN (200, 201, 202)) OR
    (`enchant_spell` IN (283366, 954190) AND `rule` = 200));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(274681, 0, 200, 'hit', 0,
    '8042 8044 8045 8046 10412 10413 10414 25454 49230 49231 1108042 1108044 1108045 1108046 1110412 1110413 '
    '1110414 1125454 1149230 1149231 285085 285087 285088 285089 285090 285091 285092 285093 285094 285095 '
    '983049 983050 983051 983052 983053 983054 983055 983056 983057 983058 1588938 1588940 1588941 1588942 '
    '1588943 1588944 1588945 1588946 1588947 1588948',
    100, 0, '', '', '', '', '274687', 0, 0,
    'WCME: Elemental Daggers: Earth Shock (and Stone Shard) grants the Earth dagger'),
(274681, 0, 201, 'hit', 0,
    '8050 8052 8053 10447 10448 25457 29228 49232 49233 1108050 1108052 1108053 1110447 1110448 1125457 '
    '1129228 1149232 1149233',
    100, 0, '', '', '', '', '274688', 0, 0,
    'WCME: Elemental Daggers: Flame Shock grants the Fire dagger'),
(274681, 0, 202, 'hit', 0,
    '8056 8058 10472 10473 25464 49235 49236 1108056 1108058 1110472 1110473 1125464 1149235 1149236',
    100, 0, '', '', '', '', '274689', 0, 0,
    'WCME: Elemental Daggers: Frost Shock grants the Ice dagger'),
(283366, 0, 200, 'damage', 0,
    '25912 25915 25911 25902 27176 33073 48822 48823 1125912 1125911 1125902 1127176 1133073 1148822 1148823 '
    '93725',
    100, 6000, '', '', '', '', '33151', 0, 0,
    'WCME: Holy Surge: Holy Shock damage grants Surge of Light, once per 6 sec'),
(954190, 0, 200, 'damage', 0,
    '25912 25915 25911 25902 27176 33073 48822 48823 1125912 1125911 1125902 1127176 1133073 1148822 1148823 '
    '93725',
    100, 10000, '', '', '', '', '33151', 0, 0,
    'WCME: Holy Surge (Legendary): Holy Shock damage grants Surge of Light, once per 10 sec');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (274681, 283366, 954190) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(274681, 'spell_ascension_mystic_enchant_proc'),
(283366, 'spell_ascension_mystic_enchant_proc'),
(954190, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (274687, 277175, 285289) AND `ScriptName` IN
    ('spell_wcme_b47i_dagger_burst', 'spell_wcme_b47i_elemental_fusion', 'spell_wcme_b47i_energized_judgement');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(274687, 'spell_wcme_b47i_dagger_burst'),
(277175, 'spell_wcme_b47i_elemental_fusion'),
(285289, 'spell_wcme_b47i_energized_judgement');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%' AND
    ((`enchant_spell` IN (274687, 274688, 274689, 285291) AND `rule` IN (200, 201)) OR
    (`enchant_spell` IN (277178, 283366) AND `rule` = 200));
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(274687, 1, 200, 'damage',
    '53 2589 2590 2591 8721 11279 11280 11281 25300 26863 48656 48657 1100053 1102589 1102590 1102591 1108721 '
    '1111279 1111280 1111281 1125300 1126863 1148656 1148657 8676 8724 8725 11267 11268 11269 27441 48689 '
    '48690 48691 1108676 1108724 1108725 1111267 1111268 1111269 1127441 1148689 1148690 1148691',
    0, 0, '', '', '', 0, '', 0, 1,
    'WCME: Elemental Dagger (Earth): Backstab and Ambush deal its effect 1 percent more (30)'),
(274687, 0, 201, 'damage',
    '53 2589 2590 2591 8721 11279 11280 11281 25300 26863 48656 48657 1100053 1102589 1102590 1102591 1108721 '
    '1111279 1111280 1111281 1125300 1126863 1148656 1148657 8676 8724 8725 11267 11268 11269 27441 48689 '
    '48690 48691 1108676 1108724 1108725 1111267 1111268 1111269 1127441 1148689 1148690 1148691',
    0, 0, '', '', '', 0, 'target_monster', 0, 0.25,
    'WCME: Elemental Dagger (Earth): a quarter of its effect 0 more on monsters (40 in all)'),
(274688, 1, 200, 'damage',
    '53 2589 2590 2591 8721 11279 11280 11281 25300 26863 48656 48657 1100053 1102589 1102590 1102591 1108721 '
    '1111279 1111280 1111281 1125300 1126863 1148656 1148657 8676 8724 8725 11267 11268 11269 27441 48689 '
    '48690 48691 1108676 1108724 1108725 1111267 1111268 1111269 1127441 1148689 1148690 1148691',
    0, 0, '', '', '', 0, '', 0, 1,
    'WCME: Elemental Dagger (Fire): Backstab and Ambush deal its effect 1 percent more (30)'),
(274688, 0, 201, 'damage',
    '53 2589 2590 2591 8721 11279 11280 11281 25300 26863 48656 48657 1100053 1102589 1102590 1102591 1108721 '
    '1111279 1111280 1111281 1125300 1126863 1148656 1148657 8676 8724 8725 11267 11268 11269 27441 48689 '
    '48690 48691 1108676 1108724 1108725 1111267 1111268 1111269 1127441 1148689 1148690 1148691',
    0, 0, '', '', '', 0, 'target_monster', 0, 0.25,
    'WCME: Elemental Dagger (Fire): a quarter of its effect 0 more on monsters (40 in all)'),
(274689, 1, 200, 'damage',
    '53 2589 2590 2591 8721 11279 11280 11281 25300 26863 48656 48657 1100053 1102589 1102590 1102591 1108721 '
    '1111279 1111280 1111281 1125300 1126863 1148656 1148657 8676 8724 8725 11267 11268 11269 27441 48689 '
    '48690 48691 1108676 1108724 1108725 1111267 1111268 1111269 1127441 1148689 1148690 1148691',
    0, 0, '', '', '', 0, '', 0, 1,
    'WCME: Elemental Dagger (Ice): Backstab and Ambush deal its effect 1 percent more (30)'),
(274689, 0, 201, 'damage',
    '53 2589 2590 2591 8721 11279 11280 11281 25300 26863 48656 48657 1100053 1102589 1102590 1102591 1108721 '
    '1111279 1111280 1111281 1125300 1126863 1148656 1148657 8676 8724 8725 11267 11268 11269 27441 48689 '
    '48690 48691 1108676 1108724 1108725 1111267 1111268 1111269 1127441 1148689 1148690 1148691',
    0, 0, '', '', '', 0, 'target_monster', 0, 0.25,
    'WCME: Elemental Dagger (Ice): a quarter of its effect 0 more on monsters (40 in all)'),
(277178, 1, 200, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 0, 1,
    'WCME: Elemental Fusion: Stormstrike and Lava Lash deal its effect 1 percent more to monsters (5 per stack)'),
(285291, 1, 200, 'damage', '', 0, 1, '', '', '', 0, 'energy<40', 0, 1,
    'WCME: Energized Judgements: below 40 energy, Judgements deal its effect 1 percent more (25)'),
(285291, 0, 201, 'damage', '', 0, 1, '', '', '', 0, 'target_monster energy<40', 0, 0.75,
    'WCME: Energized Judgements: below 40 energy, three quarters of its effect 0 more on monsters (100 in all)'),
(283366, 1, 200, 'damage',
    '25912 25915 25911 25902 27176 33073 48822 48823 1125912 1125911 1125902 1127176 1133073 1148822 1148823 '
    '93725', 0, 0, '', '', '', 0, 'target_monster', 0, 1,
    'WCME: Holy Surge: Holy Shock deals its effect 1 percent more to monsters (100)');

-- Ability review batch 47 (20 Dec 2026), group J: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 47 group J section).
-- 1. Holy Radiance (talent 36601, 272988 and Mystic Enchant 1692614; Mystic Enchant 3612, 965473): the two copies
--    had no proc row and nothing cast their heal. Their rows below listen to Greater Heal and Flash Heal heals (every
--    rank, stock and CoA, by family flags). With the build, each such heal heals every ally within 40 yards that
--    carries your Renew for 30% (Greater Heal) or 40% (Flash Heal) of it (965473: 25% and 40%), and with 965473 a
--    Penance heal on an ally ends your Renew there and heals at once for its remaining ticks (assumed: the "extra
--    amount" is what the Renew had left). The Renew cost cut of 965473 is its own data and already works; the third
--    copy (Mystic Enchant 1235417, 1571400) is already done by the core's spell_ascension_mystic_holy_radiance.
-- 2. Howling Blood (talent 37468, 284207; Mystic Enchant 1692986): its Cold Blood cooldown cut now comes only from
--    Frost Strike, Howling Blast and Icy Touch damage (the client row fired on any melee ability and never on spells),
--    once per cast (0.5 sec proc cooldown, so a Howling Blast on many targets counts once). With the build, the cut
--    also reaches the CoA Cold Blood (1114177), and using up Cold Blood (14177 or 1114177) takes 40 sec off Deathchill
--    (49796, 1149796).
-- 3. Illuminated Judgement (talent 37435, 283971 and Mystic Enchant 1693241; Mystic Enchant 3763, 977964): the
--    empowered Judgement buffs (283972, 977965) now have one charge, used by the Judgement spell whose cast they slow,
--    after its damage. Their damage against monsters and players, which the core ignores, is in the bonus rows below:
--    283972 gives 100% against monsters and 30% against players; 977965 keeps its own +100% and is cut to +30% against
--    players. With the build, gaining Infusion of Light (every rank, stock and CoA) grants the copy's buff.
-- 4. Inner Hunt (talent 36968, 277505): the next Mongoose Bite or Counterattack (277510) now deals 60% more to monsters
--    and 25% more to players (bonus rows; the client's own operations for this are ignored by the core). The core's
--    rule, proc rows and armor and cooldown parts already work. Data only.
-- 5. Knight of the Eclipse (talent 36717, 274526 and Mystic Enchant 1692706; Mystic Enchant 3788, 978226, uses it
--    through 003): the buff (274522) now has one charge, used by the next Wrath, Starfire or Starsurge it speeds up
--    (all its stacks go with it), and those spells deal 20% more per stack to monsters (bonus row). Data only.
-- Lead: no core rows are replaced (none of these ids has a core spell_proc row); the bonus rows' comments start WCME:.
--    Until the build: the proc rows, charges and bonus rows work at once (Howling Blood cuts the stock Cold Blood from
--    the three spells only); Holy Radiance heals nothing yet, Penance leaves Renew, Deathchill is not cut and
--    Infusion of Light grants no Illuminated Judgement buff (unknown script names are only logged). Safe to run again:
--    this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 272988), ('spell_proc', 965473),
    ('spell_proc', 284207), ('spell_proc', 283972), ('spell_proc', 977965), ('spell_proc', 274522);

DELETE FROM `spell_proc` WHERE `SpellId` IN (272988, 965473, 284207, 283972, 977965, 274522);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272988, 0, 6, 0x1800, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(965473, 0, 6, 0x1800, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(284207, 0, 15, 0x2, 0x6, 0x0, 0x10010, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 500, 0),
(283972, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x4, 0x0, 0x8, 0x0, 0, 100, 0, 1),
(977965, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x4, 0x0, 0x8, 0x0, 0, 100, 0, 1),
(274522, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x4, 0x0, 0x8, 0x0, 0, 100, 0, 1);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (272988, 965473, 47757, 47762, 301994, 301995, 301996, 301997,
    52986, 52987, 52988, 1147757, 1152986, 1152987, 1152988, 284207, 14177, 1114177, 53672, 54149, 1153672, 1154149)
    AND `ScriptName` IN ('spell_wcme_b47j_holy_radiance', 'spell_wcme_b47j_radiant_penance', 'spell_wcme_b47j_howling_blood',
    'spell_wcme_b47j_cold_blood_spent', 'spell_wcme_b47j_illuminated_infusion');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(272988, 'spell_wcme_b47j_holy_radiance'),
(965473, 'spell_wcme_b47j_holy_radiance'),
(47757, 'spell_wcme_b47j_radiant_penance'),
(47762, 'spell_wcme_b47j_radiant_penance'),
(301994, 'spell_wcme_b47j_radiant_penance'),
(301995, 'spell_wcme_b47j_radiant_penance'),
(301996, 'spell_wcme_b47j_radiant_penance'),
(301997, 'spell_wcme_b47j_radiant_penance'),
(52986, 'spell_wcme_b47j_radiant_penance'),
(52987, 'spell_wcme_b47j_radiant_penance'),
(52988, 'spell_wcme_b47j_radiant_penance'),
(1147757, 'spell_wcme_b47j_radiant_penance'),
(1152986, 'spell_wcme_b47j_radiant_penance'),
(1152987, 'spell_wcme_b47j_radiant_penance'),
(1152988, 'spell_wcme_b47j_radiant_penance'),
(284207, 'spell_wcme_b47j_howling_blood'),
(14177, 'spell_wcme_b47j_cold_blood_spent'),
(1114177, 'spell_wcme_b47j_cold_blood_spent'),
(53672, 'spell_wcme_b47j_illuminated_infusion'),
(54149, 'spell_wcme_b47j_illuminated_infusion'),
(1153672, 'spell_wcme_b47j_illuminated_infusion'),
(1154149, 'spell_wcme_b47j_illuminated_infusion');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (283972, 977965, 277510,
    274522) AND `rule` IN (200, 201);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(283972, 2, 200, 'damage', '', 0, 1, '', '', '', 0, '', 0, 1,
    'WCME: Illuminated Judgement, the next Judgement deals the buff''s effect 2 percent more'),
(283972, 1, 201, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 70, 1,
    'WCME: Illuminated Judgement, 70 more on monsters (100 in all, the buff''s effect 1)'),
(977965, 2, 200, 'damage', '', 0, 1, '', '', '', 0, '', 0, 1,
    'WCME: Illuminated Judgement (enchant 977964), the buff''s effect 2 (minus 35) on its +100% Judgement'),
(977965, 2, 201, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 35, 1,
    'WCME: Illuminated Judgement (enchant 977964), monsters keep the whole +100% (30% in all against players)'),
(277510, 0, 200, 'damage', '', 0, 1, '', '', '', 0, '', 25, 1,
    'WCME: Inner Hunt, the next Mongoose Bite or Counterattack deals 25 percent more (the player share)'),
(277510, 0, 201, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 35, 1,
    'WCME: Inner Hunt, 35 more on monsters (60 in all, the buff''s effect 0)'),
(274522, 2, 200, 'damage', '5176 5177 5178 5179 5180 6780 8905 9912 26984 26985 48459 48461 1105176 1105177 1105178 '
    '1105179 1105180 1106780 1108905 1109912 1126984 1126985 1148459 1148461 2912 8949 8950 8951 9875 9876 25298 '
    '26986 48464 48465 1102912 1108949 1108950 1108951 1109875 1109876 1125298 1126986 1148464 1148465 954800 955023 '
    '955024 955025 955026 955027 955028 955029 1954800 1955023 1955024 1955025 1955026 1955027 1955028 1955029 '
    '2304800 2305023 2305024 2305025 2305026 2305027 2305028 2305029', 0, 0, '', '', '', 0, 'target_monster', 0, 1,
    'WCME: Knight of the Eclipse, Wrath, Starfire and Starsurge deal the buff''s effect 2 percent more to monsters');
