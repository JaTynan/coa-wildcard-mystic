-- Ability review batch 49 (20 Dec 2026), group M: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 49 group M section). Until then the new proc rows are inert (every
-- effect is disabled; the scripts do the work in their proc checks) and the maggots stand idle.
-- 1. Lycan Claws (talent 36812, 275749): it had no proc row and never fired. With the build a hit of a single-target
--    Cat Form ability, or a tick of Arugal's Gift, has a 12% chance to deal its Shadow strike (275761, 7.5% of spell
--    power and 7.5% of attack power, doubled in Worgen Form), grant Mind Shock (965738) and take 2 sec off Goldrinn's
--    Fury. Mind Shock now resets Mind Blast when gained; the next Mind Blast it makes free deals 30% more, has no
--    cooldown and uses it up (its old generated proc row is replaced by an inert one). Its Mystic Enchants are not
--    offered.
-- 2. Macro-Gravity Zone (ability 137884, 280270; Mystic Enchant 1725318 teaches it): with the build a sixth stack of
--    Macro-Gravity stuns the target (280272); the stun's own data then clears the stacks and gives 30 sec of
--    immunity (280273).
-- 3. Maelstrom (talent 37072, 278420): it had no proc row. With the build Lightning Overload damage adds a stack,
--    Stormstrike and Lava Burst add two (matched by their own spell ids, not by flags other Hero abilities share),
--    and Earth Shock (Stone Shard counts, file 204) at 40 stacks spends them for Unleashed Maelstrom (278424): for
--    12 sec critical Lava Burst and direct Shaman Nature damage add 70% of the hit as Nature damage over 4 sec (278423).
--    Its Mystic Enchant is not offered.
-- 4. Maggot Trap (ability 37673, 285854; Mystic Enchant 4753 teaches it; Mystic Enchant 4248 teaches 92376): the
--    trap object 80163 and the two maggots (80473, 80474) did not exist. The trap is a copy of Snake Trap's object
--    (183957) that casts 92377 (two maggots of each kind for 15 sec); the maggots are copies of the Venomous Snake
--    (19833) with the Maggot model (16030). With the build they fight the trapped enemy like the snakes do. Before
--    the build the trap works and the maggots appear, but they stand idle for their 15 sec (NullCreatureAI). Each of
--    80163, 80473 and 80474 is made only if the world data does not already have it.
-- 5. Malediction (ability 138299, 289020; Mystic Enchant 1725276 teaches it): its damage over time takes 10% of spell
--    power and 6.5% of attack power per tick. With the build its 20% applies only to the next 5 direct spell hits
--    from the caster, its pets or guardians.
-- Every row added here is listed in wcme_owned (the core has none for these ids); a creature or game object is made
-- only if the world data does not have it. No core row is changed. Safe to run again: this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 275749), ('spell_proc', 965738),
    ('spell_proc', 278420), ('spell_proc', 278424), ('spell_bonus_data', 275761), ('spell_bonus_data', 289021);

DELETE FROM `spell_proc` WHERE `SpellId` IN (275749, 965738, 278420, 278424);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(275749, 0, 0, 0x0, 0x0, 0x0, 0x50010, 0x7, 0x2, 0x0, 0x0, 0x7, 0, 100, 0, 0),
(965738, 0, 6, 0x2000, 0x0, 0x0, 0x10000, 0x7, 0x2, 0x0, 0x0, 0x7, 0, 100, 0, 0),
(278420, 0, 11, 0x0, 0x0, 0x0, 0x10010, 0x1, 0x2, 0x0, 0x2, 0x1, 0, 100, 0, 0),
(278424, 0, 11, 0x0, 0x0, 0x0, 0x10010, 0x1, 0x2, 0x2, 0x2, 0x1, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (275761, 289021);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(275761, 0.075, 0, 0.075, 0, 'Lycan Claws: the text''s spell and attack power share'),
(289021, 0, 0.1, 0, 0.065, 'Malediction: the text''s spell and attack power share per tick');

CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_creature` VALUES (80473), (80474);
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;
DROP TEMPORARY TABLE `wcme_new_creature`;
CREATE TEMPORARY TABLE `wcme_new_gameobject` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_gameobject` VALUES (80163);
DELETE FROM `wcme_new_gameobject` WHERE `id` IN (SELECT `entry` FROM `gameobject_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'gameobject_template', `id` FROM `wcme_new_gameobject`;
DROP TEMPORARY TABLE `wcme_new_gameobject`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template` SELECT * FROM `creature_template` WHERE `entry` = 19833;
UPDATE `wcme_tmp_creature_template` SET `entry` = 80473, `name` = 'Venomous Maggot', `AIName` = 'NullCreatureAI',
    `ScriptName` = 'npc_wcme_b49m_maggot';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template` SET `entry` = 80474;
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_model`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_model` SELECT * FROM `creature_template_model` WHERE `CreatureID` = 16030;
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 80473;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 80474;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_model`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_gameobject_template`;
CREATE TEMPORARY TABLE `wcme_tmp_gameobject_template` SELECT * FROM `gameobject_template` WHERE `entry` = 183957;
UPDATE `wcme_tmp_gameobject_template` SET `entry` = 80163, `name` = 'Maggot Trap', `Data3` = 92377;
INSERT IGNORE INTO `gameobject_template` SELECT * FROM `wcme_tmp_gameobject_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'gameobject_template');
DROP TEMPORARY TABLE `wcme_tmp_gameobject_template`;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b49m_lycan_claws', 'spell_wcme_b49m_lycan_strike',
    'spell_wcme_b49m_mind_shock', 'spell_wcme_b49m_mind_shock_spent', 'spell_wcme_b49m_macro_gravity',
    'spell_wcme_b49m_maelstrom', 'spell_wcme_b49m_unleashed_maelstrom');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(275749, 'spell_wcme_b49m_lycan_claws'),
(275761, 'spell_wcme_b49m_lycan_strike'),
(965738, 'spell_wcme_b49m_mind_shock'),
(965738, 'spell_wcme_b49m_mind_shock_spent'),
(280271, 'spell_wcme_b49m_macro_gravity'),
(278420, 'spell_wcme_b49m_maelstrom'),
(278424, 'spell_wcme_b49m_unleashed_maelstrom');

-- Ability review batch 49 (20 Dec 2026), group N: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 49 group N section).
-- 1. Master Assassin (talent 37147, 281555; Mystic Enchant 1693344): the core's rule gives the bleed bonus (281562)
--    only for the stock Shadow Dance; rule 200 gives it for the CoA Shadow Dance (1151713) too. With the build, a
--    Garrote (every stock and CoA rank) used while Shadow Dance is up also puts the same rank's bleed and silence on up
--    to 3 more enemies within 10 yards of its target (enemies immune to the bleed are skipped), and those extra
--    Garrotes give no combo points.
-- 2. Mending Tide (talent 36577, 272657; Mystic Enchant 1692593): the Mending Tides heal (272661) takes the text's
--    0.02413 of spell power and 0.005 of attack power, cut by 60% on 25 Dec 2026 with patch F5 (0.009652 and 0.002,
--    James's balance call). With the build each pulse heals its holder and the 5 allies
--    nearest to it. The Epic copy (965309): with the build any Improved Chain Heal rank a Hero can learn arms the next
--    Chain Heal, and the CoA Chain Heal ranks now keep Riptide as the stock ones do (existing script
--    spell_wcme_chain_heal_keep_riptide, file 026).
-- 3. Mycelial Ring (ability 138274, 281100-281105; Mystic Enchant 1725373 teaches it): each mushroom's explosion
--    (293550-293555) takes the text's 0.35 of spell power. With the build the ring grows 12 mushrooms on its edge,
--    deals its Nature damage every second for 10 sec to enemies inside, and at its end heals up to 15 allies inside for
--    the heal's base plus 65% of spell power; the mushrooms explode 2 sec after landing. Ranks 2-6 of the ring
--    (681552-681556) get a script that keeps the ring's own end trigger off enemies; rank 1 (681291, shared with the
--    Venomancer) is left alone because the core already makes that effect inert.
-- 4. Mystical Pursuit (talent 12007, 299984; Mystic Enchant 4830): rule 200 adds the damage spells of stock Arcane
--    Missiles ranks 1 and 2 (7268, 7271) and the rank 1 damage spells of the other Arcane Missiles chains (12000016,
--    12000038, 12000060, 12000082, 12000104), which the core's rule leaves out, so every rank grants the two charges.
--    With the build an off-hand auto attack with a charge triggers Seal of Arcane Wrath from the off-hand (299992) and
--    uses up the charge.
-- 5. Nightmare Mauling (talent 36471, 271401; Mystic Enchant 1692511): with the build Swipe (Bear) (every stock and CoA
--    rank) heals you for 15% of the damage it deals to each target with your Corruption.
-- The rules' comments start WCME:; the spell_bonus_data rows are listed in wcme_owned (the core has none for these
-- ids). No core row is changed. Safe to run again: this file deletes its own rows before inserting. Not tested in
-- game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 272661), ('spell_bonus_data', 293550),
    ('spell_bonus_data', 293551), ('spell_bonus_data', 293552), ('spell_bonus_data', 293553),
    ('spell_bonus_data', 293554), ('spell_bonus_data', 293555);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (272661, 293550, 293551, 293552, 293553, 293554, 293555);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(272661, 0.009652, 0, 0.002, 0, 'Mending Tide: Mending Tides heal, 40% of the original spell and attack power share'),
(293550, 0.35, 0, 0, 0, 'Mycelial Ring rank 1: mushroom explosion'),
(293551, 0.35, 0, 0, 0, 'Mycelial Ring rank 2: mushroom explosion'),
(293552, 0.35, 0, 0, 0, 'Mycelial Ring rank 3: mushroom explosion'),
(293553, 0.35, 0, 0, 0, 'Mycelial Ring rank 4: mushroom explosion'),
(293554, 0.35, 0, 0, 0, 'Mycelial Ring rank 5: mushroom explosion'),
(293555, 0.35, 0, 0, 0, 'Mycelial Ring rank 6: mushroom explosion');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (281555, 299984) AND
    `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(281555, 1, 200, 'cast', 0, '1151713', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Master Assassin: the CoA Shadow Dance grants the bleed bonus too'),
(299984, 0, 200, 'damage', 0, '7268 7271 12000016 12000038 12000060 12000082 12000104', 100, 0, '', '', '', '', '',
    0, 0, 'WCME: Mystical Pursuit: Arcane Missiles ranks 1 and 2 grant a charge too'),
(299984, 1, 200, 'damage', 0, '7268 7271 12000016 12000038 12000060 12000082 12000104', 100, 0, '', '', '', '', '',
    0, 0, 'WCME: Mystical Pursuit: Arcane Missiles ranks 1 and 2 grant the second charge too');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (703, 8631, 8632, 8633, 11289, 11290, 26839, 26884, 48675, 48676,
    1100703, 1108631, 1108632, 1108633, 1111289, 1111290, 1126839, 1126884, 1148675, 1148676, 272661, 1101064,
    1110622, 1110623, 1125422, 1125423, 1155458, 1155459, 281100, 281101, 281102, 281103, 281104, 281105, 681291,
    681552, 681553, 681554, 681555, 681556, 779, 780, 769, 9754, 9908, 26997, 48561, 48562, 1100779, 1100780, 1100769,
    1109754, 1109908, 1126997, 1148561, 1148562) AND `ScriptName` IN ('spell_wcme_b49n_master_assassin_garrote',
    'spell_wcme_b49n_mending_tides_targets', 'spell_wcme_chain_heal_keep_riptide', 'spell_wcme_b49n_mycelial_ring',
    'spell_wcme_b49n_mycelial_ring_area', 'spell_wcme_b49n_nightmare_swipe');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(703, 'spell_wcme_b49n_master_assassin_garrote'), (8631, 'spell_wcme_b49n_master_assassin_garrote'),
(8632, 'spell_wcme_b49n_master_assassin_garrote'), (8633, 'spell_wcme_b49n_master_assassin_garrote'),
(11289, 'spell_wcme_b49n_master_assassin_garrote'), (11290, 'spell_wcme_b49n_master_assassin_garrote'),
(26839, 'spell_wcme_b49n_master_assassin_garrote'), (26884, 'spell_wcme_b49n_master_assassin_garrote'),
(48675, 'spell_wcme_b49n_master_assassin_garrote'), (48676, 'spell_wcme_b49n_master_assassin_garrote'),
(1100703, 'spell_wcme_b49n_master_assassin_garrote'), (1108631, 'spell_wcme_b49n_master_assassin_garrote'),
(1108632, 'spell_wcme_b49n_master_assassin_garrote'), (1108633, 'spell_wcme_b49n_master_assassin_garrote'),
(1111289, 'spell_wcme_b49n_master_assassin_garrote'), (1111290, 'spell_wcme_b49n_master_assassin_garrote'),
(1126839, 'spell_wcme_b49n_master_assassin_garrote'), (1126884, 'spell_wcme_b49n_master_assassin_garrote'),
(1148675, 'spell_wcme_b49n_master_assassin_garrote'), (1148676, 'spell_wcme_b49n_master_assassin_garrote'),
(272661, 'spell_wcme_b49n_mending_tides_targets'),
(1101064, 'spell_wcme_chain_heal_keep_riptide'), (1110622, 'spell_wcme_chain_heal_keep_riptide'),
(1110623, 'spell_wcme_chain_heal_keep_riptide'), (1125422, 'spell_wcme_chain_heal_keep_riptide'),
(1125423, 'spell_wcme_chain_heal_keep_riptide'), (1155458, 'spell_wcme_chain_heal_keep_riptide'),
(1155459, 'spell_wcme_chain_heal_keep_riptide'),
(281100, 'spell_wcme_b49n_mycelial_ring'), (281101, 'spell_wcme_b49n_mycelial_ring'),
(281102, 'spell_wcme_b49n_mycelial_ring'), (281103, 'spell_wcme_b49n_mycelial_ring'),
(281104, 'spell_wcme_b49n_mycelial_ring'), (281105, 'spell_wcme_b49n_mycelial_ring'),
(681552, 'spell_wcme_b49n_mycelial_ring_area'),
(681553, 'spell_wcme_b49n_mycelial_ring_area'), (681554, 'spell_wcme_b49n_mycelial_ring_area'),
(681555, 'spell_wcme_b49n_mycelial_ring_area'), (681556, 'spell_wcme_b49n_mycelial_ring_area'),
(779, 'spell_wcme_b49n_nightmare_swipe'), (780, 'spell_wcme_b49n_nightmare_swipe'),
(769, 'spell_wcme_b49n_nightmare_swipe'), (9754, 'spell_wcme_b49n_nightmare_swipe'),
(9908, 'spell_wcme_b49n_nightmare_swipe'), (26997, 'spell_wcme_b49n_nightmare_swipe'),
(48561, 'spell_wcme_b49n_nightmare_swipe'), (48562, 'spell_wcme_b49n_nightmare_swipe'),
(1100779, 'spell_wcme_b49n_nightmare_swipe'), (1100780, 'spell_wcme_b49n_nightmare_swipe'),
(1100769, 'spell_wcme_b49n_nightmare_swipe'), (1109754, 'spell_wcme_b49n_nightmare_swipe'),
(1109908, 'spell_wcme_b49n_nightmare_swipe'), (1126997, 'spell_wcme_b49n_nightmare_swipe'),
(1148561, 'spell_wcme_b49n_nightmare_swipe'), (1148562, 'spell_wcme_b49n_nightmare_swipe');
