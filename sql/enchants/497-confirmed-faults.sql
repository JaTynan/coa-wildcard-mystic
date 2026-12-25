-- Faults the test-server sweep confirmed (26 Dec 2026). Paraphrased. The code part is patches/G3-confirmed-faults.ps1.
-- 1. Damage that ignored your gear, or took another share than the text: nobody had written the spell power and attack
--    power shares for these spells, so the server gave none, or the client data's own guess (spell power only). Each row
--    is the share its text names; a row on the first rank counts for every rank. Where the text gives several ranks
--    different shares (Bone Arrow's bleed) each rank has its row.
--    Two texts name a total as if it came with every tick. Ray of Frost: 115% of spell power and 74.75% of attack power
--    are spread over its 5 ticks. Beam of Hatred (902186 and ranks): 144% and 93% over its 10, which is what the talent's
--    beam has (13% and 8.45% each). Every tick at the full share would be 5 and 10 times any other channel.
--    Left as it is: Caltrops (280749). Its 12 traps strike twice a second, so its share on every strike made it 3 to 6
--    times a whole build's damage in the simulator. It needs a limit on how often one enemy is struck first.
-- 2. Enforcer (84675): 15% of your damaging Holy hits make your next Physical ability cost nothing, for 10 sec (the
--    length its buff has). The buff (84676) was an empty spell and nothing set it off.
-- 3. Absolute Hellfire (982665): Rain of Fire deals 20% more to an enemy that burns in your Flamestrike.
-- 4. Dark Flames (81512): 4% (6% since file 496) more Shadow damage to an enemy with your Ignite, while you know Ignite's last rank.
-- 5. Accrual and Focused Viper Sting (90496, 90497) raised the damage of a sting that deals none. They raise the mana it
--    drains now, as Improved Stings does.
-- 6. Dusk Till Dawn (414494): Shadowburn hits up to 5 targets, and your damaging spells with a cast time give the stacks
--    (414497), as for the talent (283093, file 361). At 5 stacks patch G3 spends them and adds Corruption.
-- 7. Dark Arrow (81279): 10% of ranged auto attacks mark the target (9931034); patch G3 raises the skeleton.
-- Until the build, the scripts of 6 and 7 are missing: each Shadowburn hit casts rank 1 Corruption and the stacks stay, a
-- marked enemy raises nothing, and the drain of 5 rounds to nothing below about 5,000 mana.
-- Data only; read at server start. Safe to run again. Replayed on the test server, not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 285085), ('spell_bonus_data', 1588938), ('spell_bonus_data', 285446),
    ('spell_bonus_data', 1589811), ('spell_bonus_data', 285149), ('spell_bonus_data', 1589094),
    ('spell_bonus_data', 284879), ('spell_bonus_data', 284881), ('spell_bonus_data', 286181),
    ('spell_bonus_data', 286182), ('spell_bonus_data', 286183), ('spell_bonus_data', 286184),
    ('spell_bonus_data', 286185), ('spell_bonus_data', 286186), ('spell_bonus_data', 286187),
    ('spell_bonus_data', 982744), ('spell_bonus_data', 901081), ('spell_bonus_data', 1588344),
    ('spell_bonus_data', 1588346), ('spell_bonus_data', 984514), ('spell_bonus_data', 902187),
    ('spell_bonus_data', 1583721), ('spell_bonus_data', 1584423), ('spell_bonus_data', 1587733),
    ('spell_bonus_data', 1590292), ('spell_bonus_data', 1590293), ('spell_bonus_data', 930451),
    ('spell_bonus_data', 1567159), ('spell_bonus_data', 1567169), ('spell_bonus_data', 1580666),
    ('spell_bonus_data', 1590472), ('spell_bonus_data', 1568346), ('spell_bonus_data', 1587697),
    ('spell_proc', 84675), ('spell_proc', 84676), ('spell_proc', 414494), ('spell_proc', 414497), ('spell_proc', 81279),
    ('spell_dbc', 84676), ('spell_dbc', 414494);

DELETE FROM `spell_bonus_data` WHERE `entry` IN
    (285085, 1588938, 285446, 1589811, 285149, 1589094, 284879, 284881, 286181, 286182, 286183, 286184, 286185,
    286186, 286187, 982744, 901081, 1588344, 1588346, 984514, 902187, 1583721, 1584423, 1587733, 1590292, 1590293,
    930451, 1567159, 1567169, 1580666, 1590472, 1568346, 1587697);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(285085, 0.33, 0, 0.21, 0, 'WCME: Stone Shard'),
(1588938, 0.345, 0, 0.2242, 0, 'WCME: Stone Shard (CoA)'),
(285446, 0.06375, 0, 0.06375, 0, 'WCME: Hammerstorm'),
(1589811, 0.045, 0, 0.036, 0, 'WCME: Hammerstorm (CoA)'),
(285149, 0, 0.013, 0, 0.0085, 'WCME: Absolute Zero'),
(1589094, 0.013, 0, 0.0085, 0, 'WCME: Absolute Zero (CoA)'),
(284879, 0.6, 0, 0.63, 0, 'WCME: Bone Arrow'),
(284881, 0, 0.18, 0, 0.18, 'WCME: Bone Arrow bleed, rank 1'),
(286181, 0, 0.288, 0, 0.252, 'WCME: Bone Arrow bleed, rank 2'),
(286182, 0, 0.288, 0, 0.252, 'WCME: Bone Arrow bleed, rank 3'),
(286183, 0, 0.288, 0, 0.252, 'WCME: Bone Arrow bleed, rank 4'),
(286184, 0, 0.288, 0, 0.252, 'WCME: Bone Arrow bleed, rank 5'),
(286185, 0, 0.288, 0, 0.252, 'WCME: Bone Arrow bleed, rank 6'),
(286186, 0, 0.288, 0, 0.252, 'WCME: Bone Arrow bleed, rank 7'),
(286187, 0, 0.288, 0, 0.252, 'WCME: Bone Arrow bleed, rank 8'),
(982744, 0.36, 0, 0.36, 0, 'WCME: Bone Arrow (enchant copy)'),
(901081, 0, 0.072, 0, 0.072, 'WCME: Bone Arrow bleed (enchant copy)'),
(1588344, 0.33, 0, 0.33, 0, 'WCME: Bone Arrow (CoA)'),
(1588346, 0, 0.033, 0, 0.033, 'WCME: Bone Arrow bleed (CoA)'),
(984514, 0.23, 0, 0.1495, 0, 'WCME: Ray of Frost, each second'),
(902187, 0.144, 0, 0.093, 0, 'WCME: Beam of Hatred (enchant copy), each half second'),
(1583721, 0, 0, 0.45, 0, 'WCME: Flare Strike (CoA)'),
(1584423, 0.6, 0, 0.39, 0, 'WCME: Chaos Meteor'),
(1587733, 0.16, 0, 0.12, 0, 'WCME: Poison Rain (CoA)'),
(1590292, 0.3, 0, 0.195, 0, 'WCME: Chaos Burn'),
(1590293, 0, 0.3, 0, 0.195, 'WCME: Chaos Burn, each 3 sec'),
(930451, 0.4, 0, 0.26, 0, 'WCME: Temporal Blast (enchant copy)'),
(1567159, 0.3013, 0, 0.1958, 0, 'WCME: Holy Supernova (CoA)'),
(1567169, 0.3787, 0, 0.076, 0, 'WCME: Holy Supernova healing (CoA)'),
(1580666, 0.0965, 0, 0.0627, 0, 'WCME: Ice Age (CoA)'),
(1590472, 0.18, 0.03, 0.18, 0.03, 'WCME: Lunar Aspiration (CoA)'),
(1568346, 1.1, 0, 1.1, 0, 'WCME: Fel Strike (CoA)'),
(1587697, 0.129, 0.04, 0.0967, 0.026, 'WCME: Winterfall Firebreath (CoA)');

DELETE FROM `spell_proc` WHERE `SpellId` IN (84675, 84676, 414494, 414497, 81279);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(84675, 2, 0, 0, 0, 0, 0x10110, 1, 2, 0, 0, 0, 0, 15, 0, 0),
(84676, 1, 0, 0, 0, 0, 0x15510, 7, 1, 0, 0, 0, 0, 100, 0, 1),
(414494, 0, 0, 0, 0, 0, 0x15550, 0, 3, 0, 2, 0, 0, 100, 0, 0),
(414497, 0, 5, 0x80, 0, 0, 0x10000, 7, 6, 0, 0, 4, 0, 100, 0, 0),
(81279, 0, 0, 0, 0, 0, 0x40, 1, 2, 0, 0, 0, 0, 10, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (414494, 414497);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(414494, 'spell_ascension_mystic_enchant_proc'),
(414494, 'spell_wcme_b43a_dusk_till_dawn'),
(414497, 'spell_wcme_dusk_till_dawn_spread');

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 414494;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(414494, 2, 0, 'cast', 126, '', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Dusk Till Dawn: a stack for each damaging cast');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` = 240 AND `enchant_spell` IN (982665, 81512);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(982665, 0, 240, 'damage', '', 0, 1, '',
    CONCAT(
    '2120 2121 8422 8423 10215 10216 27086 42925 42926 800459 902120 902121 908422 908423 910215 ',
    '910216 972120 991347 991473 992967 1102120 1102121 1108422 1108423 1110215 1110216 1127086 ',
    '1142925 1142926'), '', 0, '', 0, 1,
    'WCME: Absolute Hellfire: Rain of Fire on a target burning in your Flamestrike'),
(81512, 0, 240, 'damage', '', 32, 0, '',
    '12654 1112654', '', 0, 'knows:12848|1112848|1212848|1312848', 0, 1,
    'WCME: Dark Flames: Shadow damage on a target with your Ignite');

UPDATE `spell_dbc` SET `EffectMiscValue_1` = 8 WHERE `ID` IN (90496, 90497);
DELETE FROM `spell_dbc` WHERE `ID` IN (84676, 414494);
INSERT INTO `spell_dbc` VALUES
(84676, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -101, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24834, 0, 0, 'Enforcer', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(414494, 0, 0, 0, 2147484112, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 3, 1999, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 107, 42, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 17, 10, 0, 0, 0, 0, 0, 0, 414497, 0.0, 0.0, 0.0, 128, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 54967, 0, 0, 'Dusk Till Dawn', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
