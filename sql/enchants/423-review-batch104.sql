-- Ability review batch 104 (22 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- 423-review-batch104.sql, group A (22 Dec 2026): Warlock, Affliction. Paraphrased; no tooltip text.
-- 1. Seed of Corruption (40249, 27243 and its 5 later ranks): ranks 1 to 5 carry no proc flags in the client data and
--    the core's row set none either, so only rank 6 ever went off from damage; the others waited for the target's
--    death. The row now names every kind of damage taken. Live at the next start. With the build (patch 55) damage from
--    triggered spells counts, the limit is the core's fixed amount (515 to 1518 by rank; the client data has 0, and the
--    client patch puts the numbers in the tooltip), and Corruption can be on the same target.
-- 2. Improved Drain Soul (40578, 18213 and 18372): it paid for kills worth no experience or honor. The talent's row now
--    asks for one that is. The Mystic Enchants (918213, 1318372) had neither a proc row nor the script: both are here,
--    for every kill, because their texts set no such rule. The threat part of 1318372 missed most Affliction spells
--    (its first class mask was empty); it gets the talent's. Live at the next start; the mana in warrior stances and
--    druid forms comes with the build.
-- 3. Unstable Affliction (40719, 30108 and ranks): the core let a caster keep only one of Unstable Affliction and
--    Immolate on a target. The Hero versions' texts set no such limit (the Reborn copies' do, and keep it). Live at the
--    next start.
-- Life Tap, Improved Life Tap, Soul Siphon, Improved Fear and Drain Mana are code only (patch 55). Corruption and Curse
-- of Exhaustion: no change.
-- Safe to run again: 000-reset puts the core's rows back first; this file deletes its own rows before inserting. Not
-- tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', -27243),
('spell_proc', -18213),
('spell_proc', 918213),
('spell_proc', 1318372),
('spell_dbc', 1318372),
('core_script', 918213),
('core_script', 1318372);

DELETE FROM `spell_proc` WHERE `SpellId` IN (-27243, -18213, 918213, 1318372);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-27243, 0, 0, 0, 0, 0, 664232, 1, 0, 0, 0, 0, 0, 0, 0, 0),
(-18213, 32, 5, 16384, 0, 0, 2, 0, 0, 0, 1, 0, 0, 0, 0, 0),
(918213, 32, 5, 16384, 0, 0, 2, 0, 0, 0, 0, 0, 0, 100, 0, 0),
(1318372, 32, 5, 16384, 0, 0, 2, 0, 0, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (918213, 1318372) AND
    `ScriptName` = 'spell_warl_improved_drain_soul';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(918213, 'spell_warl_improved_drain_soul'),
(1318372, 'spell_warl_improved_drain_soul');

DELETE FROM `spell_dbc` WHERE `ID` = 1318372;
INSERT INTO `spell_dbc` VALUES
(1318372, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 45, 45, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 99, -21, 14, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 16384, 0, 0, 2152252442, 266011, 256, 0, 0, 0, 0, 0, 113, 0, 0, 'Improved Drain Soul', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0);

-- Immolate (348) and the Reborn pair stay in the group.
DELETE FROM `spell_group` WHERE `id` = 1099 AND `spell_id` = 30108;

-- Part B
-- Ability review batch 104 group B (22 Dec 2026), Warlock (Demonology) and Rain of Fire. Paraphrased; no tooltip text.
-- 1. Burning Resolve (41874, 901314 to 901316): the client data ties the talent to Dark Apotheosis, which its text does
--    not say, so it gave nothing in any other form. It now always gives its parry and stamina. Live at the next start.
-- 2. Decimation (41032, 63156 and 63158): only Shadow Bolt, Incinerate and Soul Fire counted; the text names direct
--    damage from every Fire or Shadow spell. Auto attacks and damage over time do not count. Its hidden third effect, a
--    bonus to all Fire damage that the text does not mention, is off. Live at the next start.
-- 3. Demonic Pact (40890, the pets' passive 53646): the pet's ordinary melee swings set it off too; the text asks for
--    the critical strikes of its spells and abilities. The 20 sec cooldown is unchanged. Live at the next start.
-- 4. Fel Synergy (40888, 47230 and 47231): Auto Shot and other Physical damage healed the pet, and magic damage from
--    melee abilities did not. It is now all damage that is not only Physical. The Mystic Enchant (1347231) had neither
--    a proc row nor a script and did nothing; it uses the talent's. Live at the next start.
-- 5. Soul Link (40601): the version that the Mystic Enchant 1398246 teaches (1469028) had no pet aura, so the cast did
--    nothing. Live at the next start. The build (patch 55) also stops the pet's shields and resistances from taking the
--    shared damage away.
-- 6. Rain of Fire (40181, 5740 and ranks): the text's total is eight hits in 8 sec; it hit four times. It now hits
--    every second. Each hit takes half the spell power it did (0.143, like Blizzard), so the spell power total is
--    unchanged. Live at the next start.
-- Create Healthstone, Demonic Empowerment, Eye of Kilrogg and Soulshatter: no change.
-- Safe to run again: 000-reset removes owned rows first and puts the core's rows back; this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 901314),
('spell_dbc', 901315),
('spell_dbc', 901316),
('spell_dbc', 5740),
('spell_dbc', 6219),
('spell_dbc', 11677),
('spell_dbc', 11678),
('spell_dbc', 27212),
('spell_dbc', 47819),
('spell_dbc', 47820),
('spell_proc', -63156),
('spell_proc', 53646),
('spell_proc', -47230),
('spell_proc', 1347231),
('core_script', 1347231),
('spell_pet_auras', 1469028),
('spell_bonus_data', 42218),
('spell_bonus_data', 42223),
('spell_bonus_data', 42224),
('spell_bonus_data', 42225),
('spell_bonus_data', 42226),
('spell_bonus_data', 47817),
('spell_bonus_data', 47818);

DELETE FROM `spell_dbc` WHERE `ID` IN (901314, 901315, 901316, 5740, 6219, 11677, 11678, 27212, 47819, 47820);
INSERT INTO `spell_dbc` VALUES
(901314, 0, 0, 0, 464, 0, 1073741824, 33554432, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 69904, 33, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -8, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 47, 137, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 3, 0, 2, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4939, 0, 0, 'Burning Resolve', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(901315, 0, 0, 0, 464, 0, 1073741824, 33554432, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 69904, 33, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -15, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 47, 137, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 3, 0, 2, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4939, 0, 0, 'Burning Resolve', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(901316, 0, 0, 0, 464, 0, 1073741824, 33554432, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 69904, 33, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -21, 2, 2, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 47, 137, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 3, 0, 2, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4939, 0, 0, 'Burning Resolve', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(5740, 0, 0, 0, 65536, 268435596, 1078460416, 0, 0, 8192, 33554432, 0, 2097152, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 14, 0, 31756, 0, 101, 0, 25, 20, 20, 31, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 27, 6, 0, 1, 0, 0, 0.30000001192092896, 0.0, 0.0, 41, 0, 0, 0, 0, 0, 28, 1, 0, 0, 0, 0, 14, 0, 0, 4, 23, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42223, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10379, 0, 547, 0, 0, 'Rain of Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 57, 133, 1500, 0, 5, 32, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(6219, 0, 0, 0, 65536, 268435596, 1078460416, 0, 0, 8192, 33554432, 0, 2097152, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 14, 0, 31756, 0, 101, 0, 39, 34, 34, 31, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 27, 6, 0, 1, 0, 0, 0.4000000059604645, 0.0, 0.0, 95, 0, 0, 0, 0, 0, 28, 1, 0, 0, 0, 0, 14, 0, 0, 4, 23, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42224, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10379, 0, 547, 0, 0, 'Rain of Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 57, 133, 1500, 0, 5, 32, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(11677, 0, 0, 0, 65536, 268435596, 1078460416, 0, 0, 8192, 33554432, 0, 2097152, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 14, 0, 31756, 0, 101, 0, 51, 46, 46, 31, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 27, 6, 0, 1, 0, 0, 0.5, 0.0, 0.0, 154, 0, 0, 0, 0, 0, 28, 1, 0, 0, 0, 0, 14, 0, 0, 4, 23, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42225, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10379, 0, 547, 0, 0, 'Rain of Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 57, 133, 1500, 0, 5, 32, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(11678, 0, 0, 0, 65536, 268435596, 1078460416, 0, 0, 8192, 33554432, 0, 2097152, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 14, 0, 31756, 0, 101, 0, 63, 58, 58, 31, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 27, 6, 0, 1, 0, 0, 0.6000000238418579, 0.0, 0.0, 225, 0, 0, 0, 0, 0, 28, 1, 0, 0, 0, 0, 14, 0, 0, 4, 23, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42226, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10379, 0, 547, 0, 0, 'Rain of Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 57, 133, 1500, 0, 5, 32, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(27212, 0, 0, 0, 65536, 268435596, 1078460416, 0, 0, 8192, 33554432, 0, 2097152, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 14, 0, 31788, 0, 101, 0, 74, 69, 69, 31, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 27, 6, 0, 1, 0, 0, 0.800000011920929, 0.0, 0.0, 302, 0, 0, 0, 0, 0, 28, 1, 0, 0, 0, 0, 14, 0, 0, 4, 23, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42218, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10379, 0, 547, 0, 0, 'Rain of Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 57, 133, 1500, 0, 5, 32, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(47819, 0, 0, 0, 65536, 268435596, 1078460416, 0, 0, 8192, 33554432, 0, 2097152, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 14, 0, 31788, 0, 101, 0, 76, 72, 72, 31, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 27, 6, 0, 1, 0, 0, 1.600000023841858, 0.0, 0.0, 384, 0, 0, 0, 0, 0, 28, 1, 0, 0, 0, 0, 14, 0, 0, 4, 23, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 47817, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10379, 0, 547, 0, 0, 'Rain of Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 57, 133, 1500, 0, 5, 32, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(47820, 0, 0, 0, 65536, 268435596, 1078460416, 0, 0, 8192, 33554432, 0, 2097152, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 14, 0, 31788, 0, 101, 0, 83, 79, 79, 31, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 27, 6, 0, 1, 0, 0, 2.0, 0.0, 0.0, 484, 0, 0, 0, 0, 0, 28, 1, 0, 0, 0, 0, 14, 0, 0, 4, 23, 0, 0, 1000, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 47818, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10379, 0, 547, 0, 0, 'Rain of Fire', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 57, 133, 1500, 0, 5, 32, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (-63156, 53646, -47230, 1347231);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-63156, 36, 0, 0, 0, 0, 69904, 1, 2, 0, 0, 6, 0, 0, 0, 0),
(53646, 0, 0, 0, 0, 0, 69904, 1, 2, 2, 0, 0, 0, 0, 20000, 0),
(-47230, 126, 0, 0, 0, 0, 332112, 1, 2, 0, 2, 0, 0, 0, 0, 0),
(1347231, 126, 0, 0, 0, 0, 332112, 1, 2, 0, 2, 0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 1347231 AND `ScriptName` = 'spell_warl_fel_synergy';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1347231, 'spell_warl_fel_synergy');

DELETE FROM `spell_pet_auras` WHERE `spell` = 1469028 AND `effectId` = 0;
INSERT INTO `spell_pet_auras` (`spell`, `effectId`, `pet`, `aura`) VALUES
(1469028, 0, 0, 1475228);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (42218, 42223, 42224, 42225, 42226, 47817, 47818);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(42218, 0.143, 0, 0, 0, 'WCME: Rain of Fire, one hit a second'),
(42223, 0.143, 0, 0, 0, 'WCME: Rain of Fire, one hit a second'),
(42224, 0.143, 0, 0, 0, 'WCME: Rain of Fire, one hit a second'),
(42225, 0.143, 0, 0, 0, 'WCME: Rain of Fire, one hit a second'),
(42226, 0.143, 0, 0, 0, 'WCME: Rain of Fire, one hit a second'),
(47817, 0.143, 0, 0, 0, 'WCME: Rain of Fire, one hit a second'),
(47818, 0.143, 0, 0, 0, 'WCME: Rain of Fire, one hit a second');
