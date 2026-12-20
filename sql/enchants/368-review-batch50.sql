-- Ability review batch 50 (20 Dec 2026), group O: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 50 group O section); until then their bindings are only logged.
-- 1. Pack Enhancement (talent 36948, 277190; Mystic Enchant 1693398): the core's rule grants Command of Precision from
--    Flametongue Attack. With the build Frostbrand Attack and Windfury Attack grant Command of Might and Command of
--    Fury, and casting Feral Spirit (stock and CoA) uses up every Command: each Command stack becomes a stack of its
--    buff on the summoned wolves (critical strike chance, damage, haste). The copies 984626 (Mystic Enchant 1591170)
--    and 1578906 are not offered to a Hero. 984626's proc row and binding are kept: harmless (its effect is switched
--    off, so the row fires nothing by itself) and they would give that copy its own Commands (984629-984631) and wolf
--    buffs (984632-984634) if it is ever offered.
-- 2. Penitent Reload (talent 12002, 288977; Mystic Enchant 4060): the instant cast with 3 charges is live data. With
--    the build the shot the buff made instant deals the buff's effect 1 percent more damage to monsters (the core
--    ignores that modifier kind). Both of the buff's effects carry Steady Shot's class flag, which the CoA shots share
--    (Locust, Quick Draw, Shadow, Frost, Holy, Flare, Thorn, Mystic, Umbral and Grove Shot): they take the instant cast
--    and use a charge on live too. Every damaging one is bound.
-- 3. Pestilent Reprisal (talent 14332, 299974; Mystic Enchant 4827): rule 200 lets the CoA Obliterates grant the buff
--    (299975) too. With the build the next Counterattack (stock and CoA ranks) that hits while it is up uses it and
--    deals its percent more per disease of yours on the target. Assumed: Counterattack only, as the text names it; the
--    separately named Counter variants (Flame, Frost, Storm, Shadow, Dawn and Aether Counter, 911740-911840) are left
--    out.
-- 4. Plagueblade Technique (talent 43125, 288970; Mystic Enchant 4307): it had no proc row and fired on every melee
--    ability; now only Plague Strike hits apply Plagueblade (288971). With the build each stack raises the poison and
--    disease damage you deal to that target by its amount.
-- 5. Poison Nova (ability 37582, 285202 and its ranks; Mystic Enchant 852406 teaches it): with the build each combo
--    point adds 4.2% of attack power plus Nature spell power. The CoA copy 1589205-1589213 adds its own 0.48% per point
--    the same way. The other copy (983281 and ranks, Mystic Enchant 983280) already has the core's script.
-- The rule's comment starts WCME:; the spell_proc rows are listed in wcme_owned (the core has none for these ids). No
-- core row is changed. Safe to run again: this file deletes its own rows before inserting. Not tested in game:
-- unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 984626), ('spell_proc', 288970);

DELETE FROM `spell_proc` WHERE `SpellId` IN (984626, 288970);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(984626, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x1, 0x2, 0x0, 0x2, 0x1, 0, 100, 0, 0),
(288970, 0, 15, 0x1, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 299974 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(299974, 0, 200, 'cast', 0, '1149020 1151423 1151424 1151425 1166198 1166972 1166973 1166974', 100, 0, '', '', '', '',
    '', 0, 0, 'WCME: Pestilent Reprisal: the CoA Obliterates grant the next-Counterattack buff too');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b50o_pack_commands',
    'spell_wcme_b50o_pack_feral_spirit', 'spell_wcme_b50o_penitent_shot', 'spell_wcme_b50o_pestilent_counterattack',
    'spell_wcme_b50o_poison_nova_power');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(277190, 'spell_wcme_b50o_pack_commands'), (984626, 'spell_wcme_b50o_pack_commands'),
(51533, 'spell_wcme_b50o_pack_feral_spirit'), (1151533, 'spell_wcme_b50o_pack_feral_spirit'),
(34120, 'spell_wcme_b50o_penitent_shot'), (49051, 'spell_wcme_b50o_penitent_shot'),
(49052, 'spell_wcme_b50o_penitent_shot'), (56641, 'spell_wcme_b50o_penitent_shot'),
(57306, 'spell_wcme_b50o_penitent_shot'), (57307, 'spell_wcme_b50o_penitent_shot'),
(57308, 'spell_wcme_b50o_penitent_shot'), (57309, 'spell_wcme_b50o_penitent_shot'),
(271745, 'spell_wcme_b50o_penitent_shot'), (271753, 'spell_wcme_b50o_penitent_shot'),
(271754, 'spell_wcme_b50o_penitent_shot'), (271755, 'spell_wcme_b50o_penitent_shot'),
(271756, 'spell_wcme_b50o_penitent_shot'), (271757, 'spell_wcme_b50o_penitent_shot'),
(271758, 'spell_wcme_b50o_penitent_shot'), (271759, 'spell_wcme_b50o_penitent_shot'),
(276811, 'spell_wcme_b50o_penitent_shot'), (276828, 'spell_wcme_b50o_penitent_shot'),
(276829, 'spell_wcme_b50o_penitent_shot'), (276830, 'spell_wcme_b50o_penitent_shot'),
(276831, 'spell_wcme_b50o_penitent_shot'), (276832, 'spell_wcme_b50o_penitent_shot'),
(276833, 'spell_wcme_b50o_penitent_shot'), (276834, 'spell_wcme_b50o_penitent_shot'),
(285612, 'spell_wcme_b50o_penitent_shot'), (286042, 'spell_wcme_b50o_penitent_shot'),
(286043, 'spell_wcme_b50o_penitent_shot'), (286044, 'spell_wcme_b50o_penitent_shot'),
(286045, 'spell_wcme_b50o_penitent_shot'), (286046, 'spell_wcme_b50o_penitent_shot'),
(286047, 'spell_wcme_b50o_penitent_shot'), (286048, 'spell_wcme_b50o_penitent_shot'),
(656641, 'spell_wcme_b50o_penitent_shot'), (903060, 'spell_wcme_b50o_penitent_shot'),
(903061, 'spell_wcme_b50o_penitent_shot'), (903062, 'spell_wcme_b50o_penitent_shot'),
(903063, 'spell_wcme_b50o_penitent_shot'), (903064, 'spell_wcme_b50o_penitent_shot'),
(903065, 'spell_wcme_b50o_penitent_shot'), (903066, 'spell_wcme_b50o_penitent_shot'),
(903067, 'spell_wcme_b50o_penitent_shot'), (903068, 'spell_wcme_b50o_penitent_shot'),
(903069, 'spell_wcme_b50o_penitent_shot'), (903070, 'spell_wcme_b50o_penitent_shot'),
(903071, 'spell_wcme_b50o_penitent_shot'), (903072, 'spell_wcme_b50o_penitent_shot'),
(903073, 'spell_wcme_b50o_penitent_shot'), (903074, 'spell_wcme_b50o_penitent_shot'),
(903075, 'spell_wcme_b50o_penitent_shot'), (903076, 'spell_wcme_b50o_penitent_shot'),
(903077, 'spell_wcme_b50o_penitent_shot'), (903078, 'spell_wcme_b50o_penitent_shot'),
(903079, 'spell_wcme_b50o_penitent_shot'), (903080, 'spell_wcme_b50o_penitent_shot'),
(903081, 'spell_wcme_b50o_penitent_shot'), (903082, 'spell_wcme_b50o_penitent_shot'),
(903083, 'spell_wcme_b50o_penitent_shot'), (903084, 'spell_wcme_b50o_penitent_shot'),
(903085, 'spell_wcme_b50o_penitent_shot'), (903086, 'spell_wcme_b50o_penitent_shot'),
(903087, 'spell_wcme_b50o_penitent_shot'), (903088, 'spell_wcme_b50o_penitent_shot'),
(903089, 'spell_wcme_b50o_penitent_shot'), (903090, 'spell_wcme_b50o_penitent_shot'),
(903091, 'spell_wcme_b50o_penitent_shot'), (903092, 'spell_wcme_b50o_penitent_shot'),
(903093, 'spell_wcme_b50o_penitent_shot'), (903094, 'spell_wcme_b50o_penitent_shot'),
(903095, 'spell_wcme_b50o_penitent_shot'), (903096, 'spell_wcme_b50o_penitent_shot'),
(903097, 'spell_wcme_b50o_penitent_shot'), (903098, 'spell_wcme_b50o_penitent_shot'),
(903099, 'spell_wcme_b50o_penitent_shot'), (907916, 'spell_wcme_b50o_penitent_shot'),
(907917, 'spell_wcme_b50o_penitent_shot'), (907918, 'spell_wcme_b50o_penitent_shot'),
(907919, 'spell_wcme_b50o_penitent_shot'), (907920, 'spell_wcme_b50o_penitent_shot'),
(907921, 'spell_wcme_b50o_penitent_shot'), (907922, 'spell_wcme_b50o_penitent_shot'),
(907923, 'spell_wcme_b50o_penitent_shot'), (907924, 'spell_wcme_b50o_penitent_shot'),
(907925, 'spell_wcme_b50o_penitent_shot'), (907926, 'spell_wcme_b50o_penitent_shot'),
(907927, 'spell_wcme_b50o_penitent_shot'), (907928, 'spell_wcme_b50o_penitent_shot'),
(907929, 'spell_wcme_b50o_penitent_shot'), (907930, 'spell_wcme_b50o_penitent_shot'),
(907931, 'spell_wcme_b50o_penitent_shot'), (954052, 'spell_wcme_b50o_penitent_shot'),
(954475, 'spell_wcme_b50o_penitent_shot'), (954476, 'spell_wcme_b50o_penitent_shot'),
(954477, 'spell_wcme_b50o_penitent_shot'), (954478, 'spell_wcme_b50o_penitent_shot'),
(954479, 'spell_wcme_b50o_penitent_shot'), (954480, 'spell_wcme_b50o_penitent_shot'),
(954481, 'spell_wcme_b50o_penitent_shot'), (997010, 'spell_wcme_b50o_penitent_shot'),
(997012, 'spell_wcme_b50o_penitent_shot'), (997013, 'spell_wcme_b50o_penitent_shot'),
(997014, 'spell_wcme_b50o_penitent_shot'), (1156641, 'spell_wcme_b50o_penitent_shot'),
(1156644, 'spell_wcme_b50o_penitent_shot'), (1156645, 'spell_wcme_b50o_penitent_shot'),
(1156646, 'spell_wcme_b50o_penitent_shot'), (1156647, 'spell_wcme_b50o_penitent_shot'),
(1569208, 'spell_wcme_b50o_penitent_shot'), (19306, 'spell_wcme_b50o_pestilent_counterattack'),
(19308, 'spell_wcme_b50o_pestilent_counterattack'), (20909, 'spell_wcme_b50o_pestilent_counterattack'),
(20910, 'spell_wcme_b50o_pestilent_counterattack'), (27067, 'spell_wcme_b50o_pestilent_counterattack'),
(48998, 'spell_wcme_b50o_pestilent_counterattack'), (48999, 'spell_wcme_b50o_pestilent_counterattack'),
(1119306, 'spell_wcme_b50o_pestilent_counterattack'), (1120909, 'spell_wcme_b50o_pestilent_counterattack'),
(1120910, 'spell_wcme_b50o_pestilent_counterattack'), (1127067, 'spell_wcme_b50o_pestilent_counterattack'),
(1148998, 'spell_wcme_b50o_pestilent_counterattack'), (1148999, 'spell_wcme_b50o_pestilent_counterattack'),
(285202, 'spell_wcme_b50o_poison_nova_power'), (285204, 'spell_wcme_b50o_poison_nova_power'),
(285205, 'spell_wcme_b50o_poison_nova_power'), (285206, 'spell_wcme_b50o_poison_nova_power'),
(285209, 'spell_wcme_b50o_poison_nova_power'), (285210, 'spell_wcme_b50o_poison_nova_power'),
(285211, 'spell_wcme_b50o_poison_nova_power'), (285212, 'spell_wcme_b50o_poison_nova_power'),
(285215, 'spell_wcme_b50o_poison_nova_power'), (285216, 'spell_wcme_b50o_poison_nova_power'),
(1589205, 'spell_wcme_b50o_poison_nova_power'), (1589206, 'spell_wcme_b50o_poison_nova_power'),
(1589207, 'spell_wcme_b50o_poison_nova_power'), (1589208, 'spell_wcme_b50o_poison_nova_power'),
(1589209, 'spell_wcme_b50o_poison_nova_power'), (1589210, 'spell_wcme_b50o_poison_nova_power'),
(1589211, 'spell_wcme_b50o_poison_nova_power'), (1589212, 'spell_wcme_b50o_poison_nova_power'),
(1589213, 'spell_wcme_b50o_poison_nova_power');

-- Ability review batch 50 (20 Dec 2026), group P: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 50 group P section).
-- 1. Potion Toss (ability 10341, 285228 and ranks 286450-286462; Mystic Enchant 4520 teaches it): the direct heal takes
--    the text's 13.247% of healing power and 0.6% of attack power, each tick of the heal over time 2.586% and 6%, on
--    every rank (spell_bonus_data, first rank covers the chain; the data's own full healing power per tick is gone).
--    With the build an effective direct heal while you are in combat gives 1 combo point on your enemy, and the heal
--    uses the stronger of your Holy and Nature healing power, not both added.
-- 2. Power of Generosity (talent 37481, 284341 and Mystic Enchant 1693269; Mystic Enchant 3869, 979742): with the build
--    the talent is granted only by Power Infusion cast on another ally, not on yourself; the Epic 979742 by Power
--    Infusion cast on any friendly target, you included, as its own text says.
-- 3. Predator's Wrath (talent 36643, 273638 and Mystic Enchant 1692915): the buff Wrath grants (273631) had no proc
--    row and never fired. It now has one that fires nothing by itself (its effect is switched off); with the build a
--    Cat Form ability hit (a druid spell usable in Cat Form other than Wrath, as the Legendary's buff counts) adds
--    Nature damage (273635: 4 plus 20.25% of spell power and 13.2% of attack power); an area ability adds half (273636)
--    to each target it hits. The Legendary copy (977802) keeps its own scripts (file 026).
-- 4. Primordial Pulse (ability 138318, 289230-289235; Mystic Enchant 1725290 teaches it): the pulse (289236) takes 20%
--    of spell power. With the build it damages the enemies standing in the runes, at most the 5 nearest the centre.
-- 5. Providing for Nature (talent 37295, 283032 and Mystic Enchant 1693178; the Epic 911166 links it in file 003): it
--    had no proc row, so every spell or ability hit gave Nature's Grace and the Natural Destruction buff (283033). Both
--    effects are now switched off (the second is not in its text); with the build casting Entangling Roots, Mass
--    Entanglement, Nature's Grasp or Hypnosis grants Nature's Grace when you know its final rank or play Random mode.
--    Between patch night and the build the talent therefore gives nothing (in place of near-permanent haste).
-- The spell_proc and spell_bonus_data rows are listed in wcme_owned (the core has none for these ids). No core row is
-- changed. Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 273631), ('spell_proc', 283032),
    ('spell_bonus_data', 285228), ('spell_bonus_data', 273635), ('spell_bonus_data', 273636),
    ('spell_bonus_data', 289236);

DELETE FROM `spell_proc` WHERE `SpellId` IN (273631, 283032);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(273631, 0, 0, 0x0, 0x0, 0x0, 0x10010, 0x1, 0x2, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(283032, 0, 0, 0x0, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x0, 0x3, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (285228, 273635, 273636, 289236);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(285228, 0.13247, 0.02586, 0.006, 0.06, 'Potion Toss: the text''s healing and attack power shares, every rank'),
(273635, 0.2025, 0, 0.132, 0, 'Predator''s Wrath: Nature damage on a single target Cat Form ability'),
(273636, 0.10125, 0, 0.066, 0, 'Predator''s Wrath: half strength Nature damage on an area Cat Form ability'),
(289236, 0.2, 0, 0, 0, 'Primordial Pulse: rune pulse');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b50p_potion_toss', 'spell_wcme_b50p_generosity',
    'spell_wcme_b50p_predators_wrath', 'spell_wcme_b50p_providing_for_nature');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-285228, 'spell_wcme_b50p_potion_toss'),
(284341, 'spell_wcme_b50p_generosity'),
(979742, 'spell_wcme_b50p_generosity'),
(273631, 'spell_wcme_b50p_predators_wrath'),
(283032, 'spell_wcme_b50p_providing_for_nature');
