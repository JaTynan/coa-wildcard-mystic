-- Runs first, every time: one-off backups of the original tables, then removes every row this repo owns
-- (spell_linked_spell rows marked WCME:, and spell_dbc / spell_proc rows listed in wcme_owned), so the files
-- after this one put back exactly what the repo holds.
CREATE TABLE IF NOT EXISTS `wcme_backup_spell_linked_spell` AS SELECT * FROM `spell_linked_spell`;
CREATE TABLE IF NOT EXISTS `wcme_backup_spell_proc` AS SELECT * FROM `spell_proc`;
CREATE TABLE IF NOT EXISTS `wcme_owned` (`tbl` VARCHAR(32) NOT NULL, `id` INT NOT NULL, PRIMARY KEY (`tbl`, `id`));
DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%';
-- Cast conditions of ours (file 187 onward).
DELETE FROM `conditions` WHERE `Comment` LIKE 'WCME:%';
DELETE `s` FROM `spell_dbc` `s` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'spell_dbc' AND `o`.`id` = `s`.`ID`;
DELETE `p` FROM `spell_proc` `p` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'spell_proc' AND `o`.`id` = `p`.`SpellId`;
-- Core rows that file 239 replaces or removes (Deadly Brew -51625, Vindication chain -9452) come back from the one-off backup.
INSERT IGNORE INTO `spell_proc` SELECT * FROM `wcme_backup_spell_proc` WHERE `SpellId` IN (-9452, -51625);
-- Core proc rows that file 249 replaces (Power Overwhelming, Shadow Strikes, An Honest Mistake), put back with the core's
-- own values: the backup above was taken before the core added them, so it cannot restore them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(283578, 0, 0, 0, 0, 0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(284347, 0, 0, 0, 0, 0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(284374, 0, 0, 0, 0, 0, 0x11110, 0x7, 0x2, 0x1, 0x2, 6, 0, 100, 0, 0);
-- Core proc rows that file 314 replaces (Killing Machine: buff 51124 and talent ranks), from the one-off backup.
INSERT IGNORE INTO `spell_proc` SELECT * FROM `wcme_backup_spell_proc` WHERE `SpellId` IN (51123, 51124, 51127, 51128, 51129, 51130);
-- Core proc rows that file 328 replaces (Demonic Synergy 283397, Savage Defense's shield 62606), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(283397, 0, 0, 0, 0, 0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(62606, 0, 0, 0, 0, 0, 0x0, 0x0, 0x0, 0x403, 0x0, 0, 0, 0, 0, 0);
-- Core proc row that file 340 replaces (Demolisher 273786: Mortal Strike applies Demolish), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(273786, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core proc row that file 542 replaces (Stormbringer 273056: without it its grounds set it off again and again).
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(273056, 0, 0, 0, 0, 0, 0x10110, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core proc row that file 349 replaces (Soul Leech chain -30293), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-30293, 0, 5, 0x181, 0x8200C0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core proc row that file 439 replaces (Double Down 275235), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(275235, 0, 8, 0x2, 0, 0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0);
-- Core proc rows that file 461 replaces (Combustion 11129 and its CoA copy 1111129) or removes (CoA Blazing Speed -1131641),
-- with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(11129, 4, 3, 0x8C00017, 0x31048, 0, 0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 3),
(1111129, 4, 3, 0x8C00017, 0x31048, 0, 0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 3),
(-1131641, 0, 0, 0, 0, 0, 680, 0x0, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core binding that file 461 removes (CoA Blazing Speed 1131641), as the core ships it.
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-1131641, 'spell_mage_blazing_speed');
-- Core bindings that file 462 removes (CoA Empowered Fire -1131656, and the second copy of the CoA Fire Ward's script), as
-- the core ships them.
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-1131656, 'spell_mage_empowered_fire'), (1100543, 'spell_mage_fire_frost_ward'),
(1108457, 'spell_mage_fire_frost_ward'), (1108458, 'spell_mage_fire_frost_ward'),
(1110223, 'spell_mage_fire_frost_ward'), (1110225, 'spell_mage_fire_frost_ward'),
(1127128, 'spell_mage_fire_frost_ward'), (1143010, 'spell_mage_fire_frost_ward');
-- Core proc row that file 470 replaces (CoA Cut to the Chase -1151664), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1151664, 0, 8, 0x20000, 0x8, 0x0, 0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core proc rows that file 472 replaces (Honor Among Thieves, stock and CoA), with the core's values.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(51698, 0, 0, 0, 0, 0, 0x15554, 0x3, 0x4, 0x2, 0x0, 0, 0, 33, 1000, 0),
(51700, 0, 0, 0, 0, 0, 0x15554, 0x3, 0x4, 0x2, 0x0, 0, 0, 66, 1000, 0),
(51701, 0, 0, 0, 0, 0, 0x15554, 0x3, 0x4, 0x2, 0x0, 0, 0, 100, 1000, 0),
(1151698, 0, 0, 0, 0, 0, 0, 0x3, 0x4, 0x2, 0x0, 0, 0, 33, 1000, 0),
(1151700, 0, 0, 0, 0, 0, 0, 0x3, 0x4, 0x2, 0x0, 0, 0, 66, 1000, 0),
(1151701, 0, 0, 0, 0, 0, 0, 0x3, 0x4, 0x2, 0x0, 0, 0, 100, 1000, 0);
-- Core proc rows that file 474 replaces (Lightning Mastery -16578 and Shamanism -62097), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-16578, 0, 11, 0x3, 0x2000, 0x0, 0x10000, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(-62097, 8, 0, 0x0, 0x0, 0x0, 0x10010, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core proc row that file 353 replaces (Inducing Trauma 281528), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281528, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core proc rows that file 460 replaces (Arcane Concentration -11213 and -1111213, Clearcasting 12536 and 1112536), with
-- the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-11213, 0, 3, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-1111213, 0, 3, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(12536, 0, 3, 0x20C21AF7, 0x29040, 0x0, 0x0, 0x0, 0x1, 0x0, 0xC, 0, 0, 0, 0, 0),
(1112536, 0, 3, 0x20C21AF7, 0x29040, 0x0, 0x0, 0x0, 0x1, 0x0, 0xC, 0, 0, 0, 0, 0);
-- Core proc row and bindings that file 461 replaces (CoA Magic Absorption -1129441), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1129441, 0, 0, 0, 0, 0, 0, 0x7, 0x0, 0x8, 0x0, 0, 0, 0, 1000, 0);
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-1129441, 'spell_ascension_reborn_magic_absorption'), (-1129441, 'spell_mage_magic_absorption');
-- Core proc rows that file 444 replaces (Hydromancer 272057 and its Doused 272029), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272029, 0, 11, 0x3, 0, 0, 0x20000, 0x1, 0x2, 0x3, 0x0, 0, 0, 100, 0, 0),
(272057, 0, 3, 0x60, 0x1000, 0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0);
-- Core proc rows that file 381 replaces (Fingers of Frost 44543, 44545), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(44543, 0, 3, 0x00100220, 0x00001000, 0, 0, 0x0, 0x1, 0x0, 0x2, 0, 0, 7, 0, 0),
(44545, 0, 3, 0x00100220, 0x00001000, 0, 0, 0x0, 0x1, 0x0, 0x2, 0, 0, 15, 0, 0);
-- Core proc rows that file 435 replaces (Resourcefulness 34493, Bloodstained Recklessness 282105), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(34493, 0, 9, 0, 0x40, 0x24000, 0x50100, 1, 2, 0, 0, 0, 0, 0, 1000, 0),
(282105, 0, 0, 0, 0, 0, 2, 7, 2, 0, 3, 0, 0, 100, 1000, 0);
-- Spell group rows we add to core group 1058 (batch 65 group B: Master Poisoner's crit debuffs 45176 and 1145176
-- join the core's same-effect group; the core's own 21183, 1121183 and 30708 rows stay).
DELETE FROM `spell_group` WHERE `id` = 1058 AND `spell_id` IN (45176, 1145176);
-- The same group: Skull Crusher's Crushed Skull (batch 128 group A).
DELETE FROM `spell_group` WHERE `id` = 1058 AND `spell_id` = 179;
-- Spell group rows we add to core group 1107 (file 457: Bestial Wrath and its CoA copy; the core's own rows stay).
DELETE FROM `spell_group` WHERE `id` = 1107 AND `spell_id` IN (19574, 1119574);
-- Stupefied and its Epic share the group for slower casting (file 448).
DELETE FROM `spell_group` WHERE `id` = 1096 AND `spell_id` IN (81260, 281644);
-- Spell group rows we add to core groups 1030 and 1031 (batch 83 group A: the elemental Mangles' bleed debuffs join the
-- core's Mangle rows, which stay).
DELETE FROM `spell_group` WHERE `id` IN (1030, 1031) AND `spell_id` BETWEEN 939020 AND 939340;
-- Spell group we add (batch 66 group A: the rogue, warrior and paladin Deflection talents do not stack), id 2190318.
DELETE FROM `spell_group` WHERE `id` IN (2190318);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190318);
-- Core proc rows that file 386 replaces (Bloodsurge -46913, Recklessness 1719 and its CoA copy 1101719), with the
-- core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-46913, 0, 0, 0, 0, 0, 0x00010010, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 6000, 0),
(1719, 0, 4, 0x2E600444, 0x00404745, 0, 0, 0x1, 0x2, 0x0, 0x8, 0, 0, 0, 0, 0),
(1101719, 0, 4, 0x2E600444, 0x00404745, 0, 0, 0x1, 0x2, 0x0, 0x8, 0, 0, 0, 0, 0);
-- Core rows that file 387 removes (stock Burnout's proc row -44449 and its spell_mage_burnout binding), with the core's
-- values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-44449, 0, 3, 0x20E21277, 0x00019048, 0x0, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 8, 0);
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (-44449, 'spell_mage_burnout');
-- Core binding that file 455 replaces (stock Rip's script), put back.
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (-1079, 'spell_dru_rip');
-- Core proc row that file 388 replaces (Light's Beacon, CoA copy 1153651), with the core's values
-- (core: rev_20261010_10_custom_races_world.sql, coa_custom_15_spell_proc_add).
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1153651, 0, 10, 0xC0008000, 0x00010000, 0, 0, 0x2, 0x0, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core proc rows that file 407 replaces (the Reborn Hot Streak chain -1144445 and Backdraft chain -1147258), with the
-- core's values (core: rev_20261010_10_custom_races_world.sql, coa_custom_15_spell_proc_add).
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1144445, 0, 3, 0x00000013, 0x00011000, 0, 0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-1147258, 0, 5, 0x00000000, 0x00800000, 0, 0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core binding that the batch 77 file removes (stock Mocking Blow's no damage on taunt-immune targets).
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (694, 'spell_warr_mocking_blow');
-- Review batch 116 takes this core binding off Celestial Fury's burst (its bonus counted twice), put back here.
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (285541, 'spell_wildcard_skillcard_damage');
-- Rows we add inside the core's group 1088 (review batch 78 group B: Battle Shout and Blessing of Might with the other
-- Strength and Agility buffs).
DELETE FROM `spell_group` WHERE `id` = 1088 AND `spell_id` IN (-1002, -1003, 6673, 19740, 25782);
-- Core proc rows that file 397 replaces (Furious Attacks 46910 and 46911, melee abilities count too), put back as the
-- core ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(46910, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 5.5, 0, 0, 0),
(46911, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 7.5, 0, 0, 0);
-- Core proc rows that file 398 replaces (Unbridled Wrath 12322, 12999 and the copies), with the core's values.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(12322, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 3, 0, 0, 0),
(12999, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 6, 0, 0, 0),
(1112322, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 3, 0, 0, 0),
(1112999, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 6, 0, 0, 0);
-- Spell group we add (file 398: one capstone threat cut at a time), id 2190445.
DELETE FROM `spell_group` WHERE `id` IN (2190445);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190445);
-- Spell group we add (file 403: Master Shapeshifter's enchant, one 4% per spell), id 2190510.
DELETE FROM `spell_group` WHERE `id` IN (2190510);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190510);
-- Core proc rows and binding that file 458 replaces (Concussive Barrage 35100 and 35102, CoA 1135100), with the core's
-- values.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1135100, 0, 9, 0x1000, 0, 0x1, 0, 0x0, 0x2, 0, 0x0, 0, 0, 0, 0, 0),
(-35100, 0, 9, 0x1000, 0, 0x1, 0x100, 0x1, 0x2, 0, 0x0, 0, 0, 0, 0, 0),
(35102, 0, 0, 0, 0, 0, 332116, 0x7, 0x2, 0, 0x2, 0, 0, 100, 0, 0);
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (35102, 'aura_wildcard_skillcard_proc');
-- Core proc rows that file 459 replaces (Expose Weakness 34500 and CoA 1134500, CoA Entrapment 1119184), with the core's
-- values.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1134500, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(-1119184, 0, 9, 16, 8192, 0, 0, 0, 4, 0, 2, 0, 0, 0, 0, 0),
(-34500, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0);
-- Spell group rows we add to core group 1022 (file 459: the CoA Hunting for Sport's party haste is a melee haste buff).
DELETE FROM `spell_group` WHERE `id` = 1022 AND `spell_id` IN (1119189, 1119190, 1119191);
-- Core binding that file 314 removes (Vendetta rank 2, also covered by the core's all-ranks row).
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (50154, 'spell_dk_vendetta');
-- Core binding that file 453 removes (the CoA Eclipse's second script), put back.
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (-1148516, 'spell_dru_eclipse');
-- Core proc rows that file 440 replaces (Fire Fire Fireball 283064, its Epic 1583491 and the counter 1583492, Fired Up's
-- buff 283635), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(283064, 0, 3, 0x1, 0x0, 0x0, 0x10000, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(283635, 4, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x4, 0x0, 0x0, 0, 0, 100, 0, 1),
(1583491, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(1583492, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core proc row that file 491 replaces (Deep Wounds, every rank), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-12834, 0, 0, 0, 0, 0, 0, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0);
-- Core proc rows that file 444 replaces (Judgement of The Three Hammers 280210, the Epic Insatiable 1587135), with the
-- core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(280210, 0, 0, 0x0, 0x0, 0x0, 0x11154, 0x1, 0x2, 0x0, 0x0, 0, 0, 20, 0, 0),
(1587135, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core proc row that file 450 replaces (Tribal Rage 284460), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(284460, 0, 0, 0, 0, 0, 332116, 0x1, 0x2, 0x2, 0x2, 0, 0, 100, 0, 0);
-- Core proc row that file 450 replaces (Blood Presence's heal 63611), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(63611, 0, 0, 0, 0, 0, 0, 0x1, 0x2, 0x0, 0x1, 0, 0, 0, 0, 0);
-- Core proc rows that file 451 replaces (Scent of Blood's buffs 50421 and 1150421), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(50421, 0, 0, 0, 0, 0, 0, 0x0, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0),
(1150421, 0, 0, 0, 0, 0, 0, 0x0, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core proc rows that file 451 replaces (Acclimation 49200 and Chill of the Grave 49149, with their CoA copies), with the
-- core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-49200, 126, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x0, 0x2, 0, 0, 0, 0, 0),
(-1149200, 126, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x0, 0x2, 0, 0, 0, 0, 0),
(-49149, 0, 15, 0x6, 0x20002, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-1149149, 0, 15, 0x6, 0x20002, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core proc rows that file 452 replaces (Dirge and its CoA copy), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-49223, 0, 15, 0x11, 0x8020000, 0, 0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-1149223, 0, 15, 0x11, 0x8020000, 0, 0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Tables read by the patched world server (from the build with the teach/override change); this repo owns
-- them outright, so they are emptied and refilled by the files after this one.
CREATE TABLE IF NOT EXISTS `wcme_enchant_teach` (`enchant_spell` INT UNSIGNED NOT NULL, `taught_spell` INT UNSIGNED NOT NULL,
    `comment` VARCHAR(255) NOT NULL DEFAULT '', PRIMARY KEY (`enchant_spell`));
CREATE TABLE IF NOT EXISTS `wcme_enchant_override` (`enchant_spell` INT UNSIGNED NOT NULL, `roll` TINYINT UNSIGNED NOT NULL,
    `comment` VARCHAR(255) NOT NULL DEFAULT '', PRIMARY KEY (`enchant_spell`));
CREATE TABLE IF NOT EXISTS `wcme_enchant_need` (`enchant_spell` INT UNSIGNED NOT NULL, `known_spell` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`enchant_spell`, `known_spell`));
CREATE TABLE IF NOT EXISTS `wcme_enchant_swap` (`enchant_spell` INT UNSIGNED NOT NULL, `original` INT UNSIGNED NOT NULL,
    `replacement` INT UNSIGNED NOT NULL, `comment` VARCHAR(255) NOT NULL DEFAULT '',
    PRIMARY KEY (`enchant_spell`, `original`, `replacement`));
-- Buffs whose "against monsters" and "against players" amounts count (patches/H2-against-monsters.ps1).
CREATE TABLE IF NOT EXISTS `wcme_against_bonus` (`spell` INT UNSIGNED NOT NULL, `effect` TINYINT UNSIGNED NOT NULL,
    `spells` VARCHAR(255) NOT NULL DEFAULT '', `used_up_ms` INT UNSIGNED NOT NULL DEFAULT 0,
    `comment` VARCHAR(255) NOT NULL DEFAULT '', PRIMARY KEY (`spell`, `effect`));
DELETE FROM `wcme_against_bonus`;
DELETE FROM `wcme_enchant_swap`;
DELETE FROM `wcme_enchant_need`;
DELETE FROM `wcme_enchant_teach`;
DELETE FROM `wcme_enchant_override`;
-- Read by the patched world server (patch 63-enchant-target-cooldowns): spells whose procs have a cooldown per target
-- plus a short shared one, instead of their spell_proc cooldown. Servers without the patch ignore it.
CREATE TABLE IF NOT EXISTS `wcme_proc_target_cooldown` (`spell_id` INT UNSIGNED NOT NULL, `target_cooldown_ms` INT UNSIGNED NOT NULL,
    `shared_cooldown_ms` INT UNSIGNED NOT NULL DEFAULT 100, `comment` VARCHAR(255) NOT NULL DEFAULT '', PRIMARY KEY (`spell_id`));
DELETE FROM `wcme_proc_target_cooldown`;
-- Read by the patched world server's spell_wcme_enchant_action (patch mystic-enchants-actions).
CREATE TABLE IF NOT EXISTS `wcme_enchant_action` (`enchant_spell` INT UNSIGNED NOT NULL, `rule` TINYINT UNSIGNED NOT NULL,
    `spells` TEXT NOT NULL, `school_mask` INT UNSIGNED NOT NULL DEFAULT 0, `target_aura` TEXT NOT NULL, `requires_aura` TEXT NOT NULL,
    `chance` FLOAT NOT NULL DEFAULT 100, `cooldown_ms` INT UNSIGNED NOT NULL DEFAULT 0, `action` VARCHAR(24) NOT NULL,
    `action_spells` TEXT NOT NULL, `amount` INT NOT NULL DEFAULT 0, `comment` VARCHAR(255) NOT NULL DEFAULT '',
    PRIMARY KEY (`enchant_spell`, `rule`));
DELETE FROM `wcme_enchant_action`;
-- Read by the patched world server's ability companions (patch 55, wcme_spell_companions): while a player knows
-- ability_spell they have the aura passive_spell. flags 1 = only with no weapon in the off hand.
CREATE TABLE IF NOT EXISTS `wcme_spell_companion` (`ability_spell` INT UNSIGNED NOT NULL, `passive_spell` INT UNSIGNED NOT NULL,
    `flags` INT UNSIGNED NOT NULL DEFAULT 0, `comment` VARCHAR(255) NOT NULL DEFAULT '', PRIMARY KEY (`ability_spell`, `passive_spell`));
DELETE FROM `wcme_spell_companion`;
-- Rank chains we add for enchants' replacement abilities (file 521).
DELETE FROM `spell_ranks` WHERE `first_spell_id` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'spell_ranks');
DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_wcme\_%';
DELETE `l` FROM `coa_mystic_enchant_aura_link` `l` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'aura_link' AND `o`.`id` = `l`.`enchant_spell`;
-- Core link that file 463 replaces (Icy Slaughter 1180760: every Icy Veins counts), with the core's values.
INSERT IGNORE INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1180760, '1112472 1212472', 1180762,
    'Icy Slaughter (enchant 1691163): under Icy Veins, Cone of Cold and Deep Freeze cost no mana and deal 20% more');
-- Core link that file 464 widens (Divine Reprieve 1180910: stock Divine Plea counts too), back to the core's value.
UPDATE `coa_mystic_enchant_aura_link` SET `aura` = '1154428' WHERE `enchant_spell` = 1180910 AND `grant_spell` = 1180911;
-- Core link that file 470 replaces (Natural Energy 1570716: the stock Envenom counts too), with the core's values.
INSERT IGNORE INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1570716, '1132645 1132646 1132684 1157992 1157993', 1570717, 'Natural Energy (enchant 1235390)');
-- Core link that file 471 replaces (Hazardous Escape 1590509: the stock Sprint counts too), with the core's values.
INSERT IGNORE INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1590509, '1102983 1108696 1111305 1161922', 1590511, 'Hazardous Escape (enchant 1236039)');
-- Core link that file 450 replaces (Words of Healing 1567626: stock Borrowed Time counts too), with the core's values.
INSERT IGNORE INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1567626, '1159887 1159888 1159889 1159890 1159891 1259887 1259888 1259889 1259890 1259891 1576968', 1567627,
    'Words of Healing (enchant 1235647)');
-- Pet and guardian auras we add to the core's Mystic Enchant table (file 410: Brambles on the treants), marked by a comment
-- starting WCME:, and the core script bound to that helper.
DELETE FROM `coa_mystic_enchant_minion_aura` WHERE `comment` LIKE 'WCME:%';
DELETE FROM `spell_script_names` WHERE `spell_id` = 1191760 AND `ScriptName` = 'spell_dru_brambles_treant';
-- Extra rules we add to the core's own Mystic Enchant rule table (file 170): marked by a comment starting WCME:.
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%';
-- The core's Stormborn rule, whose cooldown file 255 sets (once per Stormstrike cast), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 0 WHERE `enchant_spell` = 274078 AND `effect` = 0 AND `rule` = 0;
-- The core's Engaging Shots rule (file 274 limits it to targets that are not players), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 272141 AND `effect` = 0 AND `rule` = 0;
-- The core's Shadow Reserves rule (file 469 switches it off: the buff follows Spirit Tap), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `chance` = 100 WHERE `enchant_spell` = 1180670 AND `effect` = 0 AND `rule` = 0;
-- The core's Whispers of the Old Gods Madness rule (file 323 sets its chance to 0), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `chance` = 100 WHERE `enchant_spell` = 272950 AND `effect` = 2 AND `rule` = 0;
-- The core's Agile Coordination rule (file 342 rolls it per combo point), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `chance_per_combo` = 0 WHERE `enchant_spell` = 275090 AND `effect` = 1 AND `rule` = 0;
-- The core's Arcane Infusion rule (file 344 adds the CoA Arcane Shot ranks and a stack condition), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `spells` = '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045',
    `conditions` = '' WHERE `enchant_spell` = 281654 AND `effect` = 0 AND `rule` = 0;
-- The core's Celestial Power rule (file 520: no Star's Fury on targets with your Moonfire), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 1181330 AND `effect` = 0 AND `rule` = 0;
-- The core's Magical Ammunition rule (file 434 makes it the elemental Multi-Shots' rule), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `school_mask` = 126, `spells` = '', `requires_aura` = '', `consume_aura` = ''
    WHERE `enchant_spell` = 277515 AND `effect` = 0 AND `rule` = 0;
-- The core's Frost Reserve Water Shield rule (file 345 sets its chance to 0), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `chance` = 100 WHERE `enchant_spell` = 282123 AND `effect` = 1 AND `rule` = 0;
-- The core's Celestial Replenishment rule (file 529: when the Eclipse lands), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `event` = 'cast' WHERE `enchant_spell` = 1574868 AND `effect` = 0 AND `rule` = 0;
-- The core's Harnessed Energy rule (file 346 sets its chance to 0), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `chance` = 100 WHERE `enchant_spell` = 283730 AND `effect` = 2 AND `rule` = 0;
-- The core's Ragefire Cleave rules (file 346 adds Fireball and Ignite copies, a stack condition and its spending), as
-- the core ships them.
UPDATE `coa_mystic_enchant_proc` SET `target_aura` = '133 143 145 3140 8400 8401 8402 10148 10149 10150 10151 12654 '
    '25306 27070 38692 42832 42833' WHERE `enchant_spell` = 284950 AND `effect` IN (1, 2) AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '', `consume_aura` = '' WHERE `enchant_spell` = 284950 AND
    `effect` = 2 AND `rule` = 0;
-- The core's Remorseless Execution rule (file 408 makes it need Remorseless Attacks or Random mode), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `requires_aura` = '' WHERE `enchant_spell` = 273891 AND `effect` = 1 AND `rule` = 0;
-- The core's Jadefire Affliction rule (file 444 makes it need Everlasting Affliction or Random mode), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `requires_aura` = '' WHERE `enchant_spell` = 285707 AND `effect` = 0 AND `rule` = 0;
-- The core's Refilling the Well rules (file 447 counts a heal that reaches several people once), as the core ships them.
UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 0 WHERE `enchant_spell` IN (282128, 1582124) AND `effect` = 0 AND
    `rule` = 0;
-- The core's Pack Alpha (1579878) rule (file 346 limits it to targets that are not players), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 1579878 AND `effect` = 0 AND `rule` = 0;
-- Charged Tides, Reborn copy (review batch 116).
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 1589331 AND `effect` = 0 AND `rule` = 0;
-- The core's Forked Lightning rule (review batch 125 turns it off next to the Epic Lightning Strikes Twice), as shipped.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 1579746 AND `effect` = 0 AND `rule` = 0;
-- The core's Rapid Blinking rule (file 447 limits it to creatures, as its text does), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 1570088 AND `rule` = 0;
-- The core's Blink and you'll miss it! rule (batch 39 group B counts every school, creatures only), as the core
-- ships it.
UPDATE `coa_mystic_enchant_proc` SET `school_mask` = 126, `conditions` = '' WHERE `enchant_spell` = 272185 AND
    `effect` = 1 AND `rule` = 0;
-- The core's two priest Energizing Prayer (1583762) rules (batch 119 group B asks for a heal to full health and counts
-- every Desperate Prayer), as the core ships them.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_health>=100' WHERE `enchant_spell` = 1583762 AND
    `effect` = 0 AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `event` = 'cast', `conditions` = 'target_out_of_combat',
    `spells` = '1119236 1119238 1119240 1119241 1119242 1119243 1125437 1148172 1148173' WHERE
    `enchant_spell` = 1583762 AND `effect` = 1 AND `rule` = 0;
-- The core's Reborn Good Fortune rule (file 441 makes Renew grant Serendipity), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `trigger_spells` = '', `requires_aura` = '' WHERE `enchant_spell` = 1586239 AND
    `effect` = 0 AND `rule` = 0;
-- The core's Paragon of Light rule (file 446 stops it at ten stacks), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 273748 AND `effect` = 0 AND `rule` = 0;
-- Bonus rules we add to the core's Mystic Enchant bonus table (file 194): marked by a comment starting WCME:.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%';
-- The core's Precision Impact (1180200) Fireball and Pyroblast rule (file 343 adds the Meteor burns), as the core ships it.
UPDATE `coa_mystic_enchant_bonus` SET `target_aura` = '83360 355160 403030 955183 1002155 1002241 2112727 2119010 2119384 2123444 2123449 2125760 2129037 2135103 2135371 2157444 2157449' WHERE `enchant_spell` = 1180200 AND `effect` = 1 AND `rule` = 0;
-- The core's Precision Impact (1180200) Meteor and Scorch rule (file 435 adds the Arctis burns), as the core ships it.
UPDATE `coa_mystic_enchant_bonus` SET `target_aura` = '133 143 145 3140 8400 8401 8402 10148 10149 10150 10151 10578 11366 12505 12522 12523 12524 12525 12526 13438 15662 16412 16413 16415 17273 17274 18082 18105 18108 18199 18796 18809 20228 20793 21159 23411 24611 25306 27070 27132 31263 33938 33975 36277 38535 38692 40877 41484 42832 42833 42834 42890 42891 49512 61909 64698 69583 70282 70409 70516 71153 80625 80648 92239 92687 98401 100115 150470 350018 350019 350097 355423 377821 434345 688000 688001 688002 688003 762350 800070 800971 801080 900939 992696 992933 993084 993091 993931 999133 1100133 1100143 1100145 1103140 1108400 1108401 1108402 1110148 1110149 1110150 1110151 1111366 1112505 1112522 1112523 1112524 1112525 1112526 1113438 1115662 1116412 1116413 1116415 1117273 1117274 1118082 1118105 1118108 1118199 1118796 1118809 1120228 1121159 1121162 1123411 1125306 1127070 1127132 1131263 1133938 1133975 1136277 1138535 1138692 1142832 1142833 1142834 1142890 1142891 1149512 1211366 1403640 1461366 1462505 1462522 1462523 1462524 1462525 1462526 1468809 1477132 1483938 1492890 1492891 1567753 2100165 2101004 2101005 2101006 2101007 2101217 2102184 2102185 2102186 2102187 2102834 2102835 2102836 2102837 2107200 2107201 2107202 2107203 2122741 2122742 2122743 2122744 2122780 2122781 2122782 2122783 2125008 2125009 2125010 2125011 2125626 2125627 2125628 2125629 2126100 2126101 2126102 2126103 2126104 2126105 2126106 2126107 2126583 2126584 2126585 2126586 2130125 2135018 2135019 2135020 2135021 2135346 2135347 2135348 2135349 2135440 2135441 2135442 2135443 2135444 2135445 2135446 2135447 2140132 2140133 2140134 2140135 2141870 2141871 2141872 2141873 2142660 2142661 2142662 2142663 2147244 2156741 2156742 2156743 2156744 2156780 2156781 2156782 2156783 10008401' WHERE `enchant_spell` = 1180200 AND `effect` = 0 AND `rule` = 0;
-- The core's Focused Fire enchant (1335030) damage rule, as the core ships it (file 416 removes it).
INSERT IGNORE INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(1335030, 0, 0, 'damage', '', 0, 0, '', '', '', 0, 'pet', 2, 1,
    'Focused Fire (enchant 1135030): all damage +2% while your pet is out');
-- Bindings to the core's own scripts that we add (files 173, 178, 198, 209, 210, 212, 219, 241, 254, 314, 330, 331,
-- 332, 333, 334, 337, 338, 340, 342, 345, 346, 347, 352, 353, 379, 406, 416, 417, 418, 420, 421, 422, 423, 424, 425,
-- 426, 428, 429, 431, 434, 435, 436, 437, 439, 440, 441, 444, 445, 446, 447, 448, 449, 450, 451, 452, 453, 454, 455,
-- 456, 457, 458, 459, 460, 461, 462, 463, 464, 465, 466, 467, 468, 469, 470, 471, 472, 473, 474, 475, 476, 477, 478 and
-- 479), listed in wcme_owned as core_script.
DELETE `s` FROM `spell_script_names` `s` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'core_script' AND `s`.`ScriptName` IN ('spell_ascension_mystic_enchant_proc', 'spell_wcme_mirage', 'aura_wcme_mirage_return', 'spell_hun_rapid_recuperation_trigger', 'spell_hun_lock_and_load', 'spell_hero_warrior_bloodsurge_bloodthirst', 'spell_ascension_witch_hunter_dark_tonic', 'spell_ascension_tinker_augmentation', 'spell_mage_living_bomb', 'aura_ascension_summoned_effect_tick', 'spell_dk_death_pact', 'spell_dk_chains_of_ice', 'spell_wildcard_deconstruct', 'spell_pal_light_s_beacon', 'spell_rog_glyph_of_backstab', 'spell_rog_nerves_of_steel', 'spell_sha_clearcasting', 'spell_sha_elemental_focus', 'spell_pal_aura_mastery', 'spell_pal_improved_lay_of_hands', 'spell_pal_divine_sacrifice', 'spell_pri_improved_spirit_tap', 'spell_wildcard_opener_consume', 'spell_dru_predatory_strikes', 'spell_hun_glyph_of_arcane_shot', 'spell_ascension_reborn_proc_trigger_spell', 'aura_hero_mage_power_surge_mana_shield', 'spell_mage_magic_absorption', 'aura_wildcard_waking_nightmare', 'spell_dk_death_coil', 'aura_wildcard_blaze', 'spell_sha_thunderstorm', 'spell_ascension_mystic_apply_corruption', 'aura_hero_fire_fire_fireball', 'aura_wildcard_fingers_light_consumption', 'spell_ascension_cultist_gaze_of_cthun_jump', 'aura_wildcard_vindication',
    'aura_ascension_wildcard_bloodbath_damage', 'spell_dru_living_seed', 'spell_ascension_wildcard_frost_spree',
    'spell_pri_divine_hymn',
    'spell_warr_deep_wounds_aura', 'spell_rog_setup', 'spell_gen_proc_from_direct_damage',
    'spell_warl_glyph_of_corruption_nightfall',
    'spell_warr_execute', 'spell_warr_bloodthirst', 'aura_ascension_ancient_war', 'aura_ascension_backtrack',
    'spell_ascension_tinker_ability', 'spell_ascension_dimensional_divergence',
    'spell_hero_paladin_judgement_unsealed', 'spell_ascension_reborn_saber_slash',
    'spell_ascension_reborn_tidal_force',
    'aura_ascension_stormcloak', 'spell_dru_survival_instincts', 'spell_rog_rupture',
    'spell_pal_sacred_shield_dummy', 'spell_pal_sacred_shield', 'spell_dru_starfall_dummy', 'spell_dru_starfall_aoe',
    'spell_ascension_wildcard_shadowfall_tick', 'aura_wildcard_missile_barrage_overload',
    'spell_wildcard_arcane_barrage_overload', 'aura_wildcard_avatar_lightning',
    'spell_warr_rend', 'spell_warr_last_stand',
    'spell_hun_improved_mend_pet',
    'spell_dru_feral_swiftness', 'spell_ascension_reborn_feral_swiftness',
    'spell_rog_mutilate', 'spell_dru_nourish', 'spell_wildcard_divine_circle_consume',
    'spell_pal_spiritual_attunement',
    'spell_mage_focus_magic', 'spell_mage_ignite', 'spell_mage_master_of_elements', 'spell_hun_tame_beast',
    'spell_warl_improved_drain_soul', 'spell_warl_fel_synergy',
    'spell_ascension_wildcard_elemental_blast', 'spell_sha_imp_water_shield', 'spell_ascension_summoned_effect_ally_area',
    'spell_warr_improved_spell_reflection',
    'spell_ascension_summoned_effect_summon',
    'spell_wildcard_cauterizing_heal', 'aura_wildcard_cauterizing_hot',
    'spell_ascension_mystic_atonement_heal',
    'spell_warr_overpower') AND `o`.`id` = `s`.`spell_id`;
-- Core rule that file 454 changes (Earthen Power Well: one roll per cast), put back as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `event` = 'direct_damage', `trigger_spells` = ''
    WHERE `enchant_spell` = 1582842 AND `effect` = 0 AND `rule` = 0;
-- Core rules that file 460 changes (Fiery, Arctic and Arcane Power Well, Stay Frosty: one roll per cast), put back as the core
-- ships them.
UPDATE `coa_mystic_enchant_proc` SET `event` = 'direct_damage', `trigger_spells` = ''
    WHERE `enchant_spell` IN (1582821, 1582863, 1582905, 1583513) AND `effect` = 0 AND `rule` = 0;
-- The same for the Holy and Dark Power Well (file 469).
UPDATE `coa_mystic_enchant_proc` SET `event` = 'direct_damage', `trigger_spells` = ''
    WHERE `enchant_spell` IN (1582800, 1582884) AND `effect` = 0 AND `rule` = 0;
-- Core rows that file 437 changes (Conservation: heals that restore health; Crimson Ward: the 5 second limit on parries
-- alone; Consecrated Zeal 1584023: its proc row and script), put back as the core ships them.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 281632 AND `effect` = 0 AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 5000 WHERE `enchant_spell` = 288950 AND `effect` = 0 AND
    `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `chance` = 100 WHERE `enchant_spell` = 288950 AND `effect` = 0 AND `rule` = 1;
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1584023, 0, 10, 0x20, 0x0, 0x0, 0x40000, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0);
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1584023, 'spell_ascension_mystic_consecrated_zeal');
-- Core bindings the delete above also takes (file 355 binds Feral Swiftness's scripts to more forms; file 440 replaces
-- the script of the Epic Fire Fire Fireball), put back.
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (5487, 'spell_dru_feral_swiftness'),
    (9634, 'spell_dru_feral_swiftness'), (1100768, 'spell_ascension_reborn_feral_swiftness'),
    (1583491, 'spell_ascension_mystic_enchant_proc');
-- Core and base proc rows that file 252 replaces (Dreadnaught, Second Sunrise, The Art of War, Juggernaut, Improved Consecration,
-- Bloodbath), put back with the values the core ships, so removing file 252 restores them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(285275, 0, 0, 0, 0, 0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(285400, 0, 0, 0, 0, 0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(-53486, 0, 10, 8388608, 163840, 0, 0, 0, 2, 2, 2, 0, 0, 0, 0, 0),
(-64976, 0, 4, 1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0),
(410000, 0, 10, 32, 0, 0, 262144, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(410001, 0, 10, 32, 0, 0, 262144, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(410002, 0, 10, 32, 0, 0, 262144, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(954814, 1, 0, 0, 0, 0, 16, 1, 2, 3, 0, 0, 0, 100, 0, 0);
-- Core proc rows that file 257 replaces (Fear Ward, Arcane Blast, Impact, Improved Hamstring, Enrage, Shredding Blows, Flurry's chain
-- row, Setup, Ruthlessness, Inspiration), put back with the values the core ships, so removing file 257 restores them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(6346, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0, 0, 0, 0, 0),
(36032, 0, 3, 0x1000, 0x8000, 0x0, 0x0, 0x0, 0x1, 0x0, 0x0, 0, 0, 0, 0, 0),
(64343, 0, 3, 0x2, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-12289, 0, 4, 0x2, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-12319, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(-12966, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0),
(-13983, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x18, 0x0, 0, 0, 0, 1000, 0),
(-14156, 0, 8, 0x3E0000, 0x9, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0, 0, 0, 0, 0),
(-14892, 0, 6, 0x10001E00, 0x10004, 0x0, 0x0, 0x0, 0x2, 0x2, 0x2, 0, 0, 0, 0, 0);
-- The CoA Inspiration's core row (file 468 adds Prayer of Mending), put back as the core ships it.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1114892, 0, 6, 0x10001E00, 0x10004, 0x0, 0x0, 0x0, 0x2, 0x2, 0x2, 0, 0, 0, 0, 0);
-- Enrage's chain row: the core's migration 20261022_70 replaces the base row, so this one overwrites it.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-12317, 0, 0, 0x0, 0x0, 0x0, 0x226A8, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- The core's Runic Contagion rule (file 257 makes it cast the Rune Strike enabler), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `trigger_spells` = '' WHERE `enchant_spell` = 288975 AND `effect` = 0 AND `rule` = 0;
-- Core proc row that file 297 replaces (Shadow Embrace chain: every direct-damage Shadow spell, not only Shadow Bolt and Haunt), put back as
-- the core ships it.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-32385, 0, 5, 0x1, 0x40000, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core proc row that file 300 replaces (Frozen Power, cooldown 10 seconds), put back as the core ships it.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-63373, 0, 11, 0x80000000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core proc row that file 406 replaces (Disciple of the Tides, direct critical heals only), put back as the core ships it.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(274918, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core proc row that file 306 replaces (Bear Attack, cooldown 30 seconds), put back as the core ships it.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281383, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core proc row that file 362 replaces (Flamekeeper, melee crits incl. auto attacks), put back as the core ships it.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281376, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core rule rows that file 363 changes in place (Frosty Frost Frostbolt's Frostbolt list and counting, Harvest Essence and
-- Teachings of Arugal gain a cast_time condition), put back as the core ships them.
UPDATE `coa_mystic_enchant_proc` SET `spells` = '116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842', `conditions` = '', `consume_aura` = '', `trigger_spells` = '' WHERE `enchant_spell` = 277465 AND `effect` = 0 AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 275962 AND `effect` = 0 AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '', `chance` = 100 WHERE `enchant_spell` = 275798 AND `effect` = 0 AND `rule` = 0;
-- Core rule that file 434 changes (Afflicted Soul: Ruptured Soul uses up the owner's stacks), put back as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `consume_aura` = '' WHERE `enchant_spell` = 275968 AND `effect` = 1 AND `rule` = 0;
-- Core proc row that file 364 replaces (Gathering Dread, also spell damage taken), put back as the core ships it.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(288927, 0, 0, 0x0, 0x0, 0x0, 0x2A8, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core rule row that file 365 changes in place (Elemental Fusion: CoA Shocks, per-element timers), put back as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `spells` = '8042 8044 8045 8046 8050 8052 8053 8056 8058 10412 10413 10414 10447 10448 10472 10473 25454 25457 25464 29228 49230 49231 49232 49233 49235 49236', `cooldown_ms` = 10000, `trigger_spells` = '' WHERE `enchant_spell` = 277175 AND `effect` = 0 AND `rule` = 0;
-- Core rule rows that file 369 changes in place (Punisher: split by target), put back as the core ships them.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 283883 AND `effect` IN (0, 2) AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `spells` = '20271 53407 53408', `target_aura` = '' WHERE `enchant_spell` = 288845 AND `effect` = 0 AND `rule` = 0;
-- Core rule row that file 371 changes in place (Faultline Fury: Lava Lash grants the stacks), put back as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `spells` = '760121 760396 760397 760398 760399' WHERE `enchant_spell` = 289193 AND `effect` = 0 AND `rule` = 0;
-- Core rule row that file 371 changes in place (Shroud of Concealment, cast-time spells), put back as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `chance` = 100 WHERE `enchant_spell` = 285009 AND `effect` = 0 AND `rule` = 0;
-- Core rule row that file 374 changes in place (Titan's Fury: its 12 sec limit), put back as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 0 WHERE `enchant_spell` = 273662 AND `effect` = 0 AND `rule` = 0;
-- Core rule row that file 375 changes in place (Ursine Frenzy: CoA Thrash ranks), put back as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `spells` = CONCAT('33745 48567 48568 291026 291027 291028 291029 291030 291031 ',
    '291041 291056 300933 300934 300935 300936 300937 300938 300939 852443 901149 901150 901151 901152 901153 901154 ',
    '1133745 1133746 1133747 1148567 1148568 1148580 1148581')
    WHERE `enchant_spell` = 278460 AND `effect` = 0 AND `rule` = 0;
-- Core rule rows that file 376 turns off (Whirling Bladestorm's knock at the cast, Wild Wrath's auto-reset helper),
-- put back as the core ships them.
UPDATE `coa_mystic_enchant_proc` SET `chance` = 100 WHERE `enchant_spell` = 283499 AND `effect` = 0 AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `chance` = 100 WHERE `enchant_spell` = 283053 AND `effect` = 1 AND `rule` = 0;
-- Core rule rows that file 446 narrows (Natural Penance, Nature's Flow: direct critical heals), put back as the core ships them.
UPDATE `coa_mystic_enchant_proc` SET `event` = 'critical_heal', `school_mask` = 8, `spells` = '', `conditions` = '' WHERE `enchant_spell` IN (274947, 285219) AND `effect` = 0 AND `rule` = 0;
-- Core rule rows that file 456 narrows (Blooming Power: Nature's Grace only if known), put back as the core ships them.
UPDATE `coa_mystic_enchant_proc` SET `requires_aura` = '' WHERE `enchant_spell` IN (272216, 1570130) AND `effect` = 1 AND
    `rule` = 0;
-- Core rule row that file 406 narrows (Field Surgeon: heals that restore health), put back as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 281949 AND `effect` = 1 AND `rule` = 0;
-- Core rule row that file 468 narrows (Promise of Renewal: a target above 75% health), put back as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = '' WHERE `enchant_spell` = 1181090 AND `effect` = 0 AND `rule` = 0;
-- Core proc rows that file 346 replaces (Hastened Strikes, auto attacks only; Eclipse, as the core's talent data
-- migration leaves it; the CoA Eclipse, as the core's custom races migration leaves it), put back as the core ships
-- them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(283227, 0, 0, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x2, 0, 0, 0, 0, 0),
(-48516, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-1148516, 0, 7, 0x5, 0x0, 0x0, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0);
-- Core proc rows that file 260 replaces (Primal Fury's Blood Frenzy, Natural Alacrity, Aspect of the Hawk and Dragonhawk, Reckoning,
-- Blade Twisting, Holy Concentration, Go for the Throat, Serendipity, Infected Wounds, Earth and Moon, Focused Attacks, Piercing
-- Shots, Cobra Strikes, Seal of Justice, Seal of Light), put back with the values the core ships (migrations applied; REPLACE,
-- because several migrations change the base rows).
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-16952, 0, 7, 0x39000, 0x400, 0x40000, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(17116, 0, 7, 0x10000261, 0x2000020, 0x8000, 0x0, 0x7, 0x1, 0x0, 0x8, 0, 0, 0, 0, 0),
(-13165, 0, 0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-61846, 0, 0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-20177, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0),
(-31124, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-34753, 0, 6, 0x1800, 0x4, 0x1000, 0x0, 0x0, 0x2, 0x2, 0x2, 0, 0, 0, 1, 0),
(-34950, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(-63730, 0, 6, 0x800, 0x4, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 100, 0),
(-48483, 0, 7, 0x8800, 0x440, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-48506, 0, 7, 0x5, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-51634, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x2, 0x2, 0, 0, 0, 0, 0),
(-53234, 0, 9, 0x20000, 0x1, 0x1, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(-53256, 0, 9, 0x800, 0x800001, 0x0, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(20164, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 5, 0, 0, 0);
-- Spell power and attack power coefficients we add (file 178), listed in wcme_owned as spell_bonus_data.
DELETE `b` FROM `spell_bonus_data` `b` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'spell_bonus_data' AND `o`.`id` = `b`.`entry`;
-- Core bonus rows that file 513 replaces (Death Coil, Multi-Shot's other ranks, Heroic Throw), put back as the core ships them.
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(6789,0.214,0,0,0,'Warlock - Death Coil'),
(14288,0,0,0.2,0,'Hunter - Multi Shot'),
(14289,0,0,0.2,0,'Hunter - Multi Shot'),
(14290,0,0,0.2,0,'Hunter - Multi Shot'),
(17925,0.214,0,0,0,'Warlock - Death Coil'),
(17926,0.214,0,0,0,'Warlock - Death Coil'),
(25294,0,0,0.2,0,'Hunter - Multi Shot'),
(27021,0,0,0.2,0,'Hunter - Multi Shot'),
(27223,0.214,0,0,0,'Warlock - Death Coil'),
(47859,0.214,0,0,0,'Warlock - Death Coil'),
(47860,0.214,0,0,0,'Warlock - Death Coil'),
(49047,0,0,0.2,0,'Hunter - Multi Shot'),
(49048,0,0,0.2,0,'Hunter - Multi Shot'),
(57755,0,0,0.5,0,'Warrior - Shattering Throw');
-- Core bonus rows that file 545 replaces (Scorch, Searing Pain, every rank), put back as the core ships them.
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(2948,0.4286,0,0,0,'Mage - Scorch'),
(5676,0.396,0,0,0,'Warlock - Searing Pain'),
(8444,0.4286,0,0,0,'Mage - Scorch'),
(8445,0.4286,0,0,0,'Mage - Scorch'),
(8446,0.4286,0,0,0,'Mage - Scorch'),
(10205,0.4286,0,0,0,'Mage - Scorch'),
(10206,0.4286,0,0,0,'Mage - Scorch'),
(10207,0.4286,0,0,0,'Mage - Scorch'),
(17919,0.4286,0,0,0,'Warlock - Searing Pain'),
(17920,0.4286,0,0,0,'Warlock - Searing Pain'),
(17921,0.4286,0,0,0,'Warlock - Searing Pain'),
(17922,0.4286,0,0,0,'Warlock - Searing Pain'),
(17923,0.4286,0,0,0,'Warlock - Searing Pain'),
(27073,0.4286,0,0,0,'Mage - Scorch'),
(27074,0.4286,0,0,0,'Mage - Scorch'),
(27210,0.4286,0,0,0,'Warlock - Searing Pain'),
(30459,0.4286,0,0,0,'Warlock - Searing Pain'),
(42858,0.4286,0,0,0,'Mage - Scorch'),
(42859,0.4286,0,0,0,'Mage - Scorch'),
(47814,0.4286,0,0,0,'Warlock - Searing Pain'),
(47815,0.4286,0,0,0,'Warlock - Searing Pain'),
(1102948,0.4286,0,0,0,'Mage - Scorch'),
(1105676,0.396,0,0,0,'Warlock - Searing Pain'),
(1108444,0.4286,0,0,0,'Mage - Scorch'),
(1108445,0.4286,0,0,0,'Mage - Scorch'),
(1108446,0.4286,0,0,0,'Mage - Scorch'),
(1110205,0.4286,0,0,0,'Mage - Scorch'),
(1110206,0.4286,0,0,0,'Mage - Scorch'),
(1110207,0.4286,0,0,0,'Mage - Scorch'),
(1117919,0.4286,0,0,0,'Warlock - Searing Pain'),
(1117920,0.4286,0,0,0,'Warlock - Searing Pain'),
(1117921,0.4286,0,0,0,'Warlock - Searing Pain'),
(1117922,0.4286,0,0,0,'Warlock - Searing Pain'),
(1117923,0.4286,0,0,0,'Warlock - Searing Pain'),
(1127073,0.4286,0,0,0,'Mage - Scorch'),
(1127074,0.4286,0,0,0,'Mage - Scorch'),
(1127210,0.4286,0,0,0,'Warlock - Searing Pain'),
(1130459,0.4286,0,0,0,'Warlock - Searing Pain'),
(1142858,0.4286,0,0,0,'Mage - Scorch'),
(1142859,0.4286,0,0,0,'Mage - Scorch'),
(1147814,0.4286,0,0,0,'Warlock - Searing Pain'),
(1147815,0.4286,0,0,0,'Warlock - Searing Pain');
-- Core bonus rows that file 455 replaces (Rake, every rank), put back as the core ships them.
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1822,0,0,0.01,0.06,'Druid - Rake ($AP*0.18 / number of ticks)'),
(1823,0,0,0.01,0.06,'Druid - Rake ($AP*0.18 / number of ticks)'),
(1824,0,0,0.01,0.06,'Druid - Rake ($AP*0.18 / number of ticks)'),
(1826,0,0,0.01,0.06,'Druid - Rake'),
(9904,0,0,0.01,0.06,'Druid - Rake ($AP*0.18 / number of ticks)'),
(27003,0,0,0.01,0.06,'Druid - Rake ($AP*0.18 / number of ticks)'),
(48573,0,0,0.01,0.06,'Druid - Rake ($AP*0.18 / number of ticks)'),
(48574,0,0,0.01,0.06,'Druid - Rake ($AP*0.18 / number of ticks)');
-- Core bonus rows that file 389 replaces (Flash Heal ranks 2-11), put back as the core ships them, so removing
-- file 389 restores them.
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(9472,0.8057,0,0,0,'Priest - Flash Heal'),
(9473,0.8057,0,0,0,'Priest - Flash Heal'),
(9474,0.8057,0,0,0,'Priest - Flash Heal'),
(10915,0.8057,0,0,0,'Priest - Flash Heal'),
(10916,0.8057,0,0,0,'Priest - Flash Heal'),
(10917,0.8057,0,0,0,'Priest - Flash Heal'),
(25233,0.8057,0,0,0,'Priest - Flash Heal'),
(25235,0.8057,0,0,0,'Priest - Flash Heal'),
(48070,0.8057,0,0,0,'Priest - Flash Heal'),
(48071,0.8057,0,0,0,'Priest - Flash Heal');
-- Core bonus rows that file 410 replaces (Tranquility pulses), put back as the core ships them, so removing file 410
-- restores them.
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(44203,0.538,0,0,0,'Druid - Tranquility Triggered'),
(44205,0.538,0,0,0,'Druid - Tranquility Triggered'),
(44206,0.538,0,0,0,'Druid - Tranquility Triggered'),
(44207,0.538,0,0,0,'Druid - Tranquility Triggered'),
(44208,0.538,0,0,0,'Druid - Tranquility Triggered'),
(48444,0.538,0,0,0,'Druid - Tranquility Triggered'),
(48445,0.538,0,0,0,'Druid - Tranquility Triggered');
-- Core bonus rows that file 389 replaces (Instant, Deadly and Wound Poison proc spells), put back as the core ships
-- them, so removing file 389 restores them.
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(8680,0,0,0.1,0,'Rogue - Instant Poison Rank 1'),
(8685,0,0,0.1,0,'Rogue - Instant Poison Rank 2'),
(8689,0,0,0.1,0,'Rogue - Instant Poison Rank 3'),
(11335,0,0,0.1,0,'Rogue - Instant Poison Rank 4'),
(11336,0,0,0.1,0,'Rogue - Instant Poison Rank 5'),
(11337,0,0,0.1,0,'Rogue - Instant Poison Rank 6'),
(26890,0,0,0.1,0,'Rogue - Instant Poison Rank 7'),
(57964,0,0,0.1,0,'Rogue - Instant Poison Rank 8'),
(57965,0,0,0.1,0,'Rogue - Instant Poison Rank 9'),
(2818,0,0,0,0.03,'Rogue - Deadly Poison Rank 1($AP*0.12 / number of ticks)'),
(2819,0,0,0,0.03,'Rogue - Deadly Poison Rank 2($AP*0.12 / number of ticks)'),
(11353,0,0,0,0.03,'Rogue - Deadly Poison Rank 3($AP*0.12 / number of ticks)'),
(11354,0,0,0,0.03,'Rogue - Deadly Poison Rank 4($AP*0.12 / number of ticks)'),
(25349,0,0,0,0.03,'Rogue - Deadly Poison Rank 5($AP*0.12 / number of ticks)'),
(26968,0,0,0,0.03,'Rogue - Deadly Poison Rank 6($AP*0.12 / number of ticks)'),
(27187,0,0,0,0.03,'Rogue - Deadly Poison Rank 7($AP*0.12 / number of ticks)'),
(13218,0,0,0.04,0,'Rogue - Wound Poison Rank 1'),
(13222,0,0,0.04,0,'Rogue - Wound Poison Rank 2'),
(13223,0,0,0.04,0,'Rogue - Wound Poison Rank 3'),
(13224,0,0,0.04,0,'Rogue - Wound Poison Rank 4'),
(27189,0,0,0.04,0,'Rogue - Wound Poison Rank 5'),
(57974,0,0,0.04,0,'Rogue - Wound Poison Rank 6'),
(57975,0,0,0.04,0,'Rogue - Wound Poison Rank 7');
-- Core bonus rows that file 292 replaces (Revenge, Immolation Trap, Explosive Trap), put back as the core ships them, so removing
-- file 292 restores them.
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(6572,0,0,0.31,0,'Warrior - Revenge'),
(6574,0,0,0.31,0,'Warrior - Revenge'),
(7379,0,0,0.31,0,'Warrior - Revenge'),
(11600,0,0,0.31,0,'Warrior - Revenge'),
(11601,0,0,0.31,0,'Warrior - Revenge'),
(13797,0,0,0,0.02,'Hunter - Immolation Trap($RAP*0.1 / number of ticks)'),
(13812,0,0,0.1,0.1,'Hunter - Explosive Trap Effect'),
(14298,0,0,0,0.02,'Hunter - Immolation Trap($RAP*0.1 / number of ticks)'),
(14299,0,0,0,0.02,'Hunter - Immolation Trap($RAP*0.1 / number of ticks)'),
(14300,0,0,0,0.02,'Hunter - Immolation Trap($RAP*0.1 / number of ticks)'),
(14301,0,0,0,0.02,'Hunter - Immolation Trap($RAP*0.1 / number of ticks)'),
(14314,0,0,0.1,0.1,'Hunter - Explosive Trap Effect'),
(14315,0,0,0.1,0.1,'Hunter - Explosive Trap Effect'),
(25269,0,0,0.31,0,'Warrior - Revenge'),
(25288,0,0,0.31,0,'Warrior - Revenge'),
(27024,0,0,0,0.02,'Hunter - Immolation Trap($RAP*0.1 / number of ticks)'),
(27026,0,0,0.1,0.1,'Hunter - Explosive Trap Effect'),
(30357,0,0,0.31,0,'Warrior - Revenge'),
(49053,0,0,0,0.02,'Hunter - Immolation Trap($RAP*0.1 / number of ticks)'),
(49054,0,0,0,0.02,'Hunter - Immolation Trap($RAP*0.1 / number of ticks)'),
(49064,0,0,0.1,0.1,'Hunter - Explosive Trap Effect'),
(49065,0,0,0.1,0.1,'Hunter - Explosive Trap Effect'),
(57823,0,0,0.31,0,'Warrior - Revenge');
-- Spell groups we add (file 292: Anticipation, Dual Wield, Blade Flurry and Sweeping Strikes), ids 2190001-2190003.
DELETE FROM `spell_group` WHERE `id` IN (2190001, 2190002, 2190003);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190001, 2190002, 2190003);
-- Spell group we add (file 300: Nerves of Cold Steel with Dual Wield Mastery), id 2190006.
DELETE FROM `spell_group` WHERE `id` IN (2190006);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190006);
-- Spell group we add (review batch 21 group A: Soul Harvest copies do not stack), id 2190007.
DELETE FROM `spell_group` WHERE `id` IN (2190007);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190007);
-- Spell group we add (review batch 27 group B: Torn to Scraps with the major armor debuffs), id 2190010, and its row
-- inside the core's group 1015.
DELETE FROM `spell_group` WHERE `id` IN (2190010) OR (`id` = 1015 AND `spell_id` = -2190010);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190010);
-- Spell groups we add (review batch 36: Guile of Elune's party buffs 2190013, Feral Swiftness dodge passives 2190014).
DELETE FROM `spell_group` WHERE `id` IN (2190013, 2190014);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190013, 2190014);
-- Spell group we add (review batch 38: Arrows of Fire and Arrows of Frost replace each other), id 2190017.
DELETE FROM `spell_group` WHERE `id` IN (2190017);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190017);
-- Spell group we add (review batch 39 group A2: Unleashed Storm with the spell damage taken debuffs), id 2190020, and
-- its row inside the core's group 1101.
DELETE FROM `spell_group` WHERE `id` IN (2190020) OR (`id` = 1101 AND `spell_id` = -2190020);
-- Pet auras we add (file 195), listed in wcme_owned as spell_pet_auras.
DELETE `p` FROM `spell_pet_auras` `p` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'spell_pet_auras' AND `o`.`id` = `p`.`spell`;
-- Mystic Enchant cards we add or switch on (file 184, written by client-patch/custom_cards.py), read by the patched
-- world server at start-up (LoadExtraCards in patches/mystic-enchants-wildcard.patch); and their scroll items, listed
-- in wcme_owned as item_template (and their item_dbc rows, as item_dbc).
CREATE TABLE IF NOT EXISTS `wcme_mystic_enchant` (`id` INT UNSIGNED NOT NULL, `spell` INT UNSIGNED NOT NULL,
    `item` INT UNSIGNED NOT NULL, `weight` FLOAT NOT NULL DEFAULT 100, `quality` INT UNSIGNED NOT NULL,
    `required_level` INT UNSIGNED NOT NULL DEFAULT 0, `realms` INT UNSIGNED NOT NULL DEFAULT 1,
    `class_mask` BIGINT UNSIGNED NOT NULL DEFAULT 512, `comment` VARCHAR(255) NOT NULL DEFAULT '', PRIMARY KEY (`spell`));
DELETE FROM `wcme_mystic_enchant`;
DELETE `i` FROM `item_template` `i` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'item_template' AND `o`.`id` = `i`.`entry`;
DELETE `i` FROM `item_dbc` `i` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'item_dbc' AND `o`.`id` = `i`.`ID`;
-- Scrolls file 499 added or named, listed in wcme_owned as item_scroll, back to an "Ascension Appearance" placeholder
-- (never deleted: the server throws away a scroll in a player's bag whose item is gone).
UPDATE `item_template` `i` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'item_scroll' AND `o`.`id` = `i`.`entry`
SET `i`.`name` = CONCAT('Ascension Appearance ', `i`.`entry`), `i`.`Quality` = 4, `i`.`Flags` = 0, `i`.`SellPrice` = 0,
    `i`.`AllowableClass` = -1, `i`.`AllowableRace` = -1, `i`.`ItemLevel` = 1, `i`.`RequiredLevel` = 1,
    `i`.`stackable` = 1, `i`.`description` = '';
-- Quality tier copies of crafted consumables and enchants (file 483, written by client-patch/quality_tiers.py), read
-- by the patched world server at start-up (patches/E3-quality-tiers.ps1); the item copies are listed in wcme_owned
-- with the scrolls above.
CREATE TABLE IF NOT EXISTS `wcme_quality_item` (`item` INT UNSIGNED NOT NULL, `base` INT UNSIGNED NOT NULL,
    `tier` TINYINT UNSIGNED NOT NULL, PRIMARY KEY (`item`));
CREATE TABLE IF NOT EXISTS `wcme_quality_enchant` (`enchant` INT UNSIGNED NOT NULL, `base` INT UNSIGNED NOT NULL,
    `tier` TINYINT UNSIGNED NOT NULL, PRIMARY KEY (`enchant`));
DELETE FROM `wcme_quality_item`;
DELETE FROM `wcme_quality_enchant`;
-- Trophy fish (file 484, written by client-patch/trophy_fish.py), rolled by the patched world server on every catch
-- (patches/E4-trophy-fish.ps1); the trophy items are listed in wcme_owned with the scrolls above.
CREATE TABLE IF NOT EXISTS `wcme_trophy_fish` (`item` INT UNSIGNED NOT NULL, `zone` INT UNSIGNED NOT NULL,
    `kind` TINYINT UNSIGNED NOT NULL, `condition` TINYINT UNSIGNED NOT NULL, `gate` SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (`item`));
DELETE FROM `wcme_trophy_fish`;
-- Nat Pagle's Anglers (file 485, written by client-patch/anglers.py): the faction and its template, listed in
-- wcme_owned as faction_dbc and factiontemplate_dbc; the Quartermaster's spawns (creature), wares and their rank
-- conditions; the creature and items go with the owned creatures and items here.
DELETE `f` FROM `faction_dbc` `f` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'faction_dbc' AND `o`.`id` = `f`.`ID`;
DELETE `f` FROM `factiontemplate_dbc` `f` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'factiontemplate_dbc' AND `o`.`id` = `f`.`ID`;
DELETE `c` FROM `creature` `c` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creature' AND `o`.`id` = `c`.`guid`;
DELETE `v` FROM `npc_vendor` `v` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creature_template' AND `o`.`id` = `v`.`entry`;
DELETE `c` FROM `conditions` `c` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creature_template' AND `o`.`id` = `c`.`SourceGroup`
    AND `c`.`SourceTypeOrReferenceId` = 23;
-- The fish journal's titles (file 486, written by client-patch/angler_journal.py), read by the patched world server
-- at start-up (patches/E6-angler-journal.ps1); its one new title row is listed in wcme_owned as chartitles_dbc.
CREATE TABLE IF NOT EXISTS `wcme_angler_title` (`zone` INT UNSIGNED NOT NULL, `continent` TINYINT UNSIGNED NOT NULL,
    `title` INT UNSIGNED NOT NULL, `name` VARCHAR(64) NOT NULL DEFAULT '', PRIMARY KEY (`zone`, `continent`));
DELETE FROM `wcme_angler_title`;
DELETE `t` FROM `chartitles_dbc` `t` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'chartitles_dbc' AND `o`.`id` = `t`.`ID`;
-- Stock achievement title rewards that file 486 clears (the reused raid titles), put back from a one-off backup.
CREATE TABLE IF NOT EXISTS `wcme_backup_achievement_reward` AS SELECT * FROM `achievement_reward`;
INSERT IGNORE INTO `achievement_reward` SELECT * FROM `wcme_backup_achievement_reward`;
UPDATE `achievement_reward` `r` JOIN `wcme_backup_achievement_reward` `b` ON `b`.`ID` = `r`.`ID`
    SET `r`.`TitleA` = `b`.`TitleA`, `r`.`TitleH` = `b`.`TitleH`;
-- The zone lures and baits (file 487, written by client-patch/angler_tackle.py), read by the patched world server at
-- start-up (patches/E7-angler-tackle.ps1).
CREATE TABLE IF NOT EXISTS `wcme_angler_tackle` (`item` INT UNSIGNED NOT NULL PRIMARY KEY,
    `kind` TINYINT UNSIGNED NOT NULL, `zone` INT UNSIGNED NOT NULL, `fish` INT UNSIGNED NOT NULL);
DELETE FROM `wcme_angler_tackle`;
-- Sashimi (file 489, written by client-patch/sashimi.py): the recipes' Cooking rows, listed in wcme_owned as
-- skilllineability_dbc, and the sashimi buffs in the core's Well Fed group; the items go with the owned items here.
DELETE `s` FROM `skilllineability_dbc` `s` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'skilllineability_dbc'
    AND `o`.`id` = `s`.`ID`;
DELETE FROM `spell_group` WHERE `id` = 1001 AND `spell_id` BETWEEN 9990124 AND 9990127;
-- The Anglers' daily bounties (file 490, written by client-patch/angler_bounty.py): quests listed in wcme_owned as
-- quest_template, their pools as pool_template, and the catches they count, read by the patched world server
-- (patches/E9-angler-bounty.ps1); the credit creatures and the Tackle Box go with the owned creatures and items here.
CREATE TABLE IF NOT EXISTS `wcme_angler_bounty` (`credit` INT UNSIGNED NOT NULL PRIMARY KEY,
    `zone` INT UNSIGNED NOT NULL, `condition` TINYINT UNSIGNED NOT NULL);
DELETE FROM `wcme_angler_bounty`;
DELETE `q` FROM `quest_template_addon` `q` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'quest_template'
    AND `o`.`id` = `q`.`ID`;
DELETE `q` FROM `creature_queststarter` `q` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'quest_template'
    AND `o`.`id` = `q`.`quest`;
DELETE `q` FROM `creature_questender` `q` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'quest_template'
    AND `o`.`id` = `q`.`quest`;
DELETE `p` FROM `pool_quest` `p` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'quest_template' AND `o`.`id` = `p`.`entry`;
DELETE `p` FROM `pool_template` `p` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'pool_template' AND `o`.`id` = `p`.`entry`;
DELETE `q` FROM `quest_template` `q` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'quest_template' AND `o`.`id` = `q`.`ID`;
-- Extra SpellAffect rows (modifier -> named target spell), loaded into the server's SpellAffect data by the build
-- with patch mystic-enchants-spellaffect-sql. A row here REPLACES the SpellAffect.dbc row with the same ID,
-- and the client data already uses some IDs from 900000 up (901388-901397, scattered ones between 912000 and 938443, 975170-975176,
-- 999997-999999; checked 23 Nov 2026). Free blocks in use: 900000-908890 less 901388-901397 (file 011), 950000-950017
-- (012), 951000-951009 (011). Take new IDs from 950018-975169 and check them against SpellAffect.dbc first.
CREATE TABLE IF NOT EXISTS `wcme_spellaffect_dbc` (`ID` INT UNSIGNED NOT NULL, `ModifierSpellID` INT UNSIGNED NOT NULL,
    `AffectedSpellID` INT UNSIGNED NOT NULL, PRIMARY KEY (`ID`));
DELETE FROM `wcme_spellaffect_dbc`;
-- Creature family rows we replace (file 206: pet talent trees), listed in wcme_owned as creaturefamily_dbc.
DELETE `c` FROM `creaturefamily_dbc` `c` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creaturefamily_dbc' AND `o`.`id` = `c`.`ID`;
-- World objects we place (file 201: Mystic altars) are replaced by file 201 itself, so a run that stops part way
-- never leaves them missing.
-- Creatures and game objects we make (file 302), listed in wcme_owned as creature_template and gameobject_template.
DELETE `c` FROM `creature_template_model` `c` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creature_template' AND `o`.`id` = `c`.`CreatureID`;
DELETE `c` FROM `creature_template_spell` `c` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creature_template' AND `o`.`id` = `c`.`CreatureID`;
DELETE `c` FROM `creature_template_addon` `c` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creature_template' AND `o`.`id` = `c`.`entry`;
DELETE `c` FROM `creature_template` `c` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creature_template' AND `o`.`id` = `c`.`entry`;
DELETE `g` FROM `gameobject_template_addon` `g` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'gameobject_template' AND `o`.`id` = `g`.`entry`;
DELETE `g` FROM `gameobject_template` `g` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'gameobject_template' AND `o`.`id` = `g`.`entry`;
-- Threat rows we add (files 212, 215 and 221), listed in wcme_owned as spell_threat.
DELETE `t` FROM `spell_threat` `t` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'spell_threat' AND `o`.`id` = `t`.`entry`;
-- One-off clean-up: an unmerged draft of file 221 kept saved copies of core rows in these tables. Never used live;
-- dropped here so nothing is left behind if they were ever created. Safe to run every time.
DROP TABLE IF EXISTS `wcme_core_spell_proc`, `wcme_wrote_spell_proc`, `wcme_core_spell_bonus_data`, `wcme_wrote_spell_bonus_data`;
-- Custom spell attributes (file 218: Colossus Smash ignores armor), listed in wcme_owned as spell_custom_attr.
DELETE `c` FROM `spell_custom_attr` `c` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'spell_custom_attr' AND `o`.`id` = `c`.`spell_id`;
-- Spell group rows we add to group 1061 (files 286 and 288: Stormbound Shot, Storm Sever, Shadow Sever), listed in wcme_owned as spell_group.
DELETE `g` FROM `spell_group` `g` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'spell_group' AND `o`.`id` = `g`.`spell_id` AND `g`.`id` = 1061;
-- Core bonus rows that file 295 replaces (Counterattack), put back as the core ships them, so removing file 295 restores them.
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(19306,0,0,0.2,0,'Hunter - Counterattack'),
(20909,0,0,0.2,0,'Hunter - Counterattack'),
(20910,0,0,0.2,0,'Hunter - Counterattack'),
(27067,0,0,0.2,0,'Hunter - Counterattack'),
(48998,0,0,0.2,0,'Hunter - Counterattack'),
(48999,0,0,0.2,0,'Hunter - Counterattack');
-- Members file 445 adds to the core's cast time debuff group 1096 (Mass Slow).
DELETE FROM `spell_group` WHERE `id` = 1096 AND `spell_id` IN (281627, 1580437);
-- Spell groups we add (file 295: healing talents that do not stack), id 2190004; 2190005 was the all-damage group.
DELETE FROM `spell_group` WHERE `id` IN (2190004, 2190005);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190004, 2190005);
-- Item 9200838 (file 307: Icy Onslaught's scroll) back to the core's values (pending migration 20261005_01).
UPDATE `item_template` SET `class` = 15, `subclass` = 1, `SoundOverrideSubclass` = -1, `name` = 'Soul of Ascension',
    `Quality` = 5, `Flags` = 131072, `FlagsExtra` = 0, `BuyPrice` = 0, `SellPrice` = 0, `InventoryType` = 0,
    `AllowableClass` = -1, `AllowableRace` = -1, `ItemLevel` = 4, `RequiredLevel` = 1, `maxcount` = 0, `stackable` = 1000,
    `bonding` = 1
WHERE `entry` = 9200838;
-- Scrolls of Fortune (file 308: made white) back to the core's Artifact quality.
UPDATE `item_template` SET `Quality` = 6 WHERE `entry` IN (97913, 97914, 97915, 97916, 97917, 97918, 97919, 97920,
    97921, 97922, 97923, 97924, 97925, 97926, 97927, 97928, 97929, 97930, 97931, 97932, 97933, 97934, 97935, 97936,
    97937, 97938, 97939, 97940, 97941, 97942, 97943, 97944, 97945, 97946, 97947, 97948, 97949, 97950, 97951, 97952,
    752026, 752027, 752028, 752029, 752039, 752040, 752041, 752042, 752043, 752044, 752045, 752046, 1101244, 1111244,
    1121244, 1131244, 1141244, 1151244, 1161244, 1171244);
-- Stack sizes that file 309 raises (bigger stacks), back to the sizes kept on its first run.
CREATE TABLE IF NOT EXISTS `wcme_backup_item_stack` (`entry` INT UNSIGNED NOT NULL, `stackable` INT NOT NULL,
    PRIMARY KEY (`entry`));
UPDATE `item_template` `t` JOIN `wcme_backup_item_stack` `b` ON `b`.`entry` = `t`.`entry`
SET `t`.`stackable` = `b`.`stackable`;
-- Petrification Totem's slow (file 378): the core gives creature 903581 no creature spell.
DELETE FROM `creature_template_spell` WHERE `CreatureID` = 903581 AND `Index` = 0 AND `Spell` = 1190671;
-- Core proc row that file 404 replaces (Lightning Shield chain -324: no longer set off by the wearer's own swings), put
-- back as the core ships it.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-324, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x0, 0x2, 0, 0, 0, 3500, 0);
-- Core proc row that file 413 replaces (Icy Talons chain -50880), with the core's values.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-50880, 0, 15, 0x0, 0x4000000, 0x0, 0x0, 0x0, 0x2, 0x0, 0x2, 0, 0, 0, 0, 0);
-- Core proc row that file 378 replaces (Raging Berserker chain -20500), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-20500, 0, 4, 0x10000000, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- The core's Maelstrom Weapon row (file 445 lets every spell the buff speeds up use it up), as the core ships it.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(53817, 0, 11, 451, 32768, 0, 0, 0, 1, 0, 8, 0, 0, 0, 0, 0);
-- Spell group we add (file 378: the two Demoralizing Banner auras do not stack), id 2190275.
DELETE FROM `spell_group` WHERE `id` IN (2190275);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190275);
-- Core rows that file 379 replaces (Moonkin Form's passive 24905; Revitalize -48539, as pending migration 20261003_30
-- leaves it; the Faerie Fire (Feral) strikes 60089 and 1160089), put back as the core ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(24905, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 15, 0, 0, 0),
(-48539, 0, 0, 0x0, 0x0, 0x0, 0x44000, 0x2, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0);
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`,
    `comments`) VALUES
(60089,0,0,0.15,0,'Druid - Faerie Fire (feral),\n damage'),
(1160089,0,0,0.05,0,'Warcraft Reborn Druid - Faerie Fire (Feral)');
-- Core proc rows that file 456 replaces (Natural Perfection chains -33881 and -1133881), with the core's values.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-33881, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x2, 0x0, 0, 0, 0, 0, 0),
(-1133881, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x2, 0x0, 0, 0, 0, 0, 0);
-- Core rows that file 417 replaces (Lock and Load chain -56342; Explosive Shot's damage 53352), put back as the core
-- ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-56342, 0, 9, 0x18, 0x8000000, 0x24000, 0x0, 0x0, 0x6, 0x0, 0x2, 0, 0, 0, 22000, 0);
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`,
    `comments`) VALUES
(53352,0,0,0.16,0,'Hunter - Explosive Shot (triggered)');
-- Core proc rows that file 419 replaces (Judgement of Light 20185, Righteous Vengeance -53380, Seal of Command 20375, Seal of
-- Vengeance 31801), put back as the core ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(20185, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 15, 0, 0, 0),
(-53380, 0, 10, 0, 0, 0, 0, 1, 2, 2, 2, 0, 0, 0, 0, 0),
(20375, 0, 10, 0, 1474560, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(31801, 0, 0, 0, 0, 0, 0, 1, 2, 0, 2, 0, 0, 100, 0, 0);
-- Core bonus rows that file 419 replaces (Holy Vengeance and its Judgement), put back as the core ships them.
REPLACE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(31803,0,0.013,0,0.025,'Paladin - Seal of Vengeance'),
(31804,0.22,0,0.14,0,'Paladin - Judgement of Vengeance');
-- Spell group we add (file 419: Two-Handed Weapon Specialization and its Mystic Enchant copy), id 2190740.
DELETE FROM `spell_group` WHERE `id` IN (2190740);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190740);
-- Core proc row that file 420 replaces (Body and Soul chain -64127), put back as the core ships it.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-64127, 0, 6, 1, 1, 0, 0, 6, 2, 0, 0, 0, 0, 0, 0, 0);
-- Core rows that file 421 replaces (Pain and Suffering chain -47580; Thrill of the Hunt chain -34497), put back as the
-- core ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-47580, 0, 6, 0x2000, 0x100000, 0x40, 0x10000, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-34497, 0, 9, 0x60800, 0x800001, 0x201, 0x0, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0);
-- The core's proc rows that file 422 replaces (Focus Magic, Hot Streak, Ignite), as the core ships them, and the core's
-- one charge for the first four mana gems (file 422 gives them three).
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(54646, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(-44445, 0, 3, 4194323, 69632, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(-11119, 4, 3, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0);
UPDATE `item_template` SET `spellcharges_2` = -1 WHERE `entry` IN (5513, 5514, 8007, 8008);
-- Core rows that file 422 replaces (Master of Elements chain -29074; Deep Freeze's damage 71757), put back as the core
-- ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-29074, 20, 3, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 8, 0);
REPLACE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(71757, 2.143, 0, 0, 0, 'Mage - Deep Freeze');
-- Core rows that file 423 replaces or removes (Seed of Corruption chain -27243; Improved Drain Soul chain -18213; Unstable
-- Affliction in the Immolate group 1099), put back as the core ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-27243, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0),
(-18213, 32, 5, 16384, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0);
INSERT IGNORE INTO `spell_group` (`id`, `spell_id`) VALUES (1099, 30108);
-- Core rows that file 423 replaces (group B: Decimation chain -63156, Demonic Pact's pet passive 53646, Fel Synergy chain
-- -47230; Rain of Fire's damage), put back as the core ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-63156, 0, 5, 1, 192, 0, 0, 1, 2, 0, 0, 2, 0, 0, 0, 0),
(53646, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 20000, 0),
(-47230, 0, 0, 0, 0, 0, 0, 1, 2, 0, 2, 0, 0, 0, 0, 0);
REPLACE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(42218,0.286,0,0,0,'Warlock - Rain of Fire Triggered Rank 1'),
(42223,0.286,0,0,0,'Warlock - Rain of Fire Triggered Rank 1'),
(42224,0.286,0,0,0,'Warlock - Rain of Fire Triggered Rank 1'),
(42225,0.286,0,0,0,'Warlock - Rain of Fire Triggered Rank 1'),
(42226,0.286,0,0,0,'Warlock - Rain of Fire Triggered Rank 1'),
(47817,0.286,0,0,0,'Warlock - Rain of Fire Triggered Rank 1'),
(47818,0.286,0,0,0,'Warlock - Rain of Fire Triggered Rank 1');
-- Core proc rows that file 424 replaces (Earth Shield chain -974, Nature's Guardian chain -30881), as the core ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-974, 0, 0, 0, 0, 0, 0, 1, 0, 0, 2, 0, 0, 0, 3500, 0),
(-30881, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 30000, 0);
-- The core's own proc rows that 425-review-batch106.sql replaces: Sudden Death, Second Wind and Sudden Death's buff.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-29723, 0, 4, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(-29834, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0),
(52437, 1, 4, 536870912, 0, 0, 16, 0, 4, 0, 0, 0, 0, 0, 0, 0);
-- Core proc rows that file 426 replaces (Power Surge 828574 to 828576; Spell Power's capstone 835583), put back as the core
-- ships them.
REPLACE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(828574, 0, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(828575, 0, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(828576, 0, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(835583, 0, 0, 0, 0, 0, 65536, 1, 2, 2, 0, 0, 0, 0, 30000, 0);
-- Core rows that file 427 replaces (Lacerate 33745, 48567 and 48568), put back as the core ships them.
REPLACE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(33745, 0, 0, 0, 0.01, 'Druid - Lacerate($AP*0.05 / number of ticks)'),
(48567, 0, 0, 0, 0.01, 'Druid - Lacerate($AP*0.05 / number of ticks)'),
(48568, 0, 0, 0, 0.01, 'Druid - Lacerate($AP*0.05 / number of ticks)');
-- Core creature that file 428 changes (group A: the Wild Imp of the Hand of Gul'dan enchant), as the core ships it.
UPDATE `creature_template` SET `name` = 'Hand of Gul''dan', `unit_class` = 1, `family` = 0, `type` = 10,
    `HealthModifier` = 1 WHERE `entry` = 855352;
UPDATE `creature_template_model` SET `CreatureDisplayID` = 11686 WHERE `CreatureID` = 855352 AND `Idx` = 0;
-- Rows files 497, 498, 501, 503 and 504 add without listing them in wcme_owned (found 27 Dec): the core's rule script on
-- our enchants, Raging Momentum's script, Boomer's explosion share and the one-cost-cut-at-a-time group.
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_ascension_mystic_enchant_proc' AND `spell_id` IN (
    81027, 81126, 81215, 81218, 81273, 81276, 81295, 84451, 84472, 284972, 414032, 414494, 909017, 915286, 949395,
    949396, 954653, 977785, 977859, 979290, 979292, 979750, 979769, 982395, 982870, 982950, 982963, 983115,
    983520, 986266, 1194951, 1588582);
DELETE FROM `spell_script_names` WHERE `spell_id` = 983650 AND `ScriptName` = 'aura_wildcard_raging_momentum';
DELETE FROM `spell_bonus_data` WHERE `entry` = 81115 AND `comments` LIKE 'WCME:%';
DELETE FROM `spell_group` WHERE `id` = 2191892;
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2191892;
DELETE FROM `wcme_owned`;
-- Core proc row that file 445 replaces (Martial Crescendo 271051), put back as the core ships it.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`,
    `Chance`, `Cooldown`, `Charges`) VALUES
(271051, 0, 0, 0, 0, 0, 327952, 1, 2, 0, 0, 0, 0, 100, 0, 0);
-- Core proc rows that file 449 replaces (Tools of War 271020, Thousand Cuts 277588), put back as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(271020, 0, 0, 0, 0, 0, 327952, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(277588, 8, 0, 0, 0, 0, 332116, 1, 2, 3, 2, 6, 0, 100, 0, 0);
-- Core proc rows that file 454 replaces (Natural Reaction, chains -57878 and -1157878), put back as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1157878, 0, 0, 0, 0, 0, 0, 1, 0, 16, 0, 0, 0, 0, 0, 0),
(-57878, 0, 0, 0, 0, 0, 0, 1, 0, 16, 0, 0, 0, 0, 0, 0);
-- Core proc rows that file 470 replaces (Turn the Tables, chains -51627 and -1151627), put back as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1151627, 0, 0, 0, 0, 0, 0, 0, 0, 112, 0, 0, 0, 0, 0, 0),
(-51627, 0, 0, 0, 0, 0, 0, 0, 0, 112, 0, 0, 0, 0, 0, 0);
-- Poison rates we add (file 470: the CoA Instant and Wound Poisons); the core has no row for them.
DELETE FROM `spell_enchant_proc_data` WHERE `entry` IN (10323, 10324, 10325, 10623, 10624, 10625, 12641, 13768, 13769,
    10703, 10704, 10705, 10706, 12644, 13772, 13773);
-- Core rows that file 456 replaces (Glyph of Remove Curse 56364; the CoA Regrowths), put back as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(56364, 0, 3, 0, 16777216, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0);
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1108936, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1108938, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1108939, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1108940, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1108941, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1109750, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1109856, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1109857, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1109858, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1126980, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1148442, 0.3, 0.1878, 0, 0, 'Druid - Regrowth'),
(1148443, 0.3, 0.1878, 0, 0, 'Druid - Regrowth');
-- Core proc rows that file 466 replaces (Conviction 20121, Crusader of the Light 1554925), put back as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(20121, 0, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 0, 6000, 0),
(1554925, 0, 0, 0, 0, 0, 87380, 0, 3, 0, 2, 0, 0, 0, 0, 0);
-- Core proc rows that file 468 replaces (the CoA Prayer of Mending's buff, chain -1141635; Radiant Star 1180830), put back
-- as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1141635, 0, 0, 0, 0, 0, 0, 1, 0, 0, 2, 0, 0, 0, 0, 0),
(1180830, 0, 0, 0, 0, 0, 262144, 0, 3, 0, 2, 0, 0, 0, 0, 0);

-- Spell group we add (file 460: Arcane Power and the Mystic Enchant Rune of Power do not stack), id 2191520.
DELETE FROM `spell_group` WHERE `id` IN (2191520);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2191520);

-- Core proc rows that file 462 replaces (Playing with Fire 31638 and 31639), put back as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(31638, 0, 0, 0, 0, 0, 65792, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(31639, 0, 0, 0, 0, 0, 65792, 1, 2, 0, 0, 0, 0, 0, 0, 0);

-- Core rows that file 463 removes or replaces (Frostbite, Frost Channeling, the CoA Frost Ward's second script and the
-- rule of Glacial Cascade), put back as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(11071, 16, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(12496, 16, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(12497, 16, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(12519, 16, 0, 0, 0, 0, 327680, 1, 2, 0, 0, 0, 0, 0, 0, 0);
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1106143, 'spell_mage_fire_frost_ward'),
(1108461, 'spell_mage_fire_frost_ward'),
(1108462, 'spell_mage_fire_frost_ward'),
(1110177, 'spell_mage_fire_frost_ward'),
(1128609, 'spell_mage_fire_frost_ward'),
(1132796, 'spell_mage_fire_frost_ward'),
(1143012, 'spell_mage_fire_frost_ward');
UPDATE `coa_mystic_enchant_proc` SET `spells` = '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 1138697 1142841 1142842', `requires_aura` = '', `consume_aura` = '', `trigger_spells` = ''
    WHERE `enchant_spell` = 1579022 AND `effect` = 0 AND `rule` = 0;

-- Core proc rows that file 463 replaces (Winter's Chill, chains -11180 and -1111180), put back as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-11180, 16, 3, 0, 0, 0, 0, 0, 2, 3, 0, 0, 0, 0, 0, 0),
(-1111180, 16, 3, 0, 0, 0, 0, 0, 2, 3, 0, 0, 0, 0, 0, 0);

-- Spells that file 463 adds to the core's haste group 1122 (Icy Veins and similar cast speed buffs).
DELETE FROM `spell_group` WHERE `id` = 1122 AND `spell_id` IN (12472, 997193, 64701, 965719);
-- Riposte in the core's group of attack speed slows (file 471).
DELETE FROM `spell_group` WHERE `id` = 1059 AND `spell_id` = 14251;

-- Core proc rows that file 467 replaces (Focused Will -45234 and its CoA copy -1145234), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-45234, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0, 0),
(-1145234, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0, 0);

-- Core proc row that file 467 replaces (the CoA Martyrdom -1114531), put back as the core ships it.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1114531, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0, 0);

-- Core proc rows that file 468 replaces (Blessed Resilience, stock and CoA), put back as the core ships them.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-33142, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0, 0),
(-1133142, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0, 0);

-- Core proc row that file 469 replaces (Improved Spirit Tap 15337), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-15337, 0, 6, 0x802000, 0x2, 0, 0, 0x1, 0x2, 0x2, 0x2, 0, 0, 0, 0, 0);

-- Core proc row that file 469 replaces (Improved Mind Blast 1315316), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1315316, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 0, 0, 0);
-- Core proc row that file 473 replaces (Slaughter from the Shadows 51708), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-51708, 0, 0, 0, 0, 0, 0x10110, 1, 2, 0, 0, 0, 0, 0, 0, 0);
-- Spell groups we add (file 469: Spirit Tap does not stack with similar effects), ids 2191700 and 2191701.
DELETE FROM `spell_group` WHERE `id` IN (2191700, 2191701);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2191700, 2191701);
-- The Greater Fire Elemental's levels 1 to 67 (file 474 fills them in), as the core ships them.
UPDATE `pet_levelstats` SET `hp` = 1, `mana` = 1, `armor` = 1, `str` = 1, `agi` = 1, `sta` = 1, `inte` = 1, `spi` = 1
    WHERE `creature_entry` IN (15438, 1115438) AND `level` BETWEEN 1 AND 67;

-- Core proc row that file 475 replaces (Enhancing Totems -16259), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-16259, 0, 11, 0, 0, 0, 0x4400, 0x7, 0x1, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Greater Earth Elemental, levels 1 to 65 (file 475): the core's empty rows.
UPDATE `pet_levelstats` SET `hp` = 1, `armor` = 1, `str` = 1, `agi` = 1, `sta` = 1, `inte` = 1, `spi` = 1
    WHERE `creature_entry` IN (15352, 1115352) AND `level` < 66;

-- Core rows that file 475 changes (group B), with the core's values: Flurry's proc rows (-16256, -1116256) and
-- the CoA Grounding Totem creature's first spell.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-16256, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(-1116256, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0);
UPDATE `creature_template_spell` SET `Spell` = 8178 WHERE `CreatureID` = 1105925 AND `Index` = 0;

-- Core proc rows that file 476 replaces (Shamanistic Rage 30823 and its CoA copy 1130823), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(30823, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 18, 0, 0, 0),
(1130823, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 18, 0, 0, 0);

-- Core rows that file 476 changes (group B), with the core's values: the proc rows of Ancestral Healing (-16176,
-- -1116176) and of the CoA Earthliving Weapon (-1151940), and Healing Tide's rule.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-16176, 0, 11, 448, 0, 16, 0, 2, 2, 2, 0, 0, 0, 0, 0, 0),
(-1116176, 0, 11, 448, 0, 16, 0, 2, 2, 2, 0, 0, 0, 0, 0, 0),
(-1151940, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0);
UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 0,
    `spells` = '1105394 1106375 1106377 1110462 1110463 1125567 1158755 1158756 1158757'
    WHERE `enchant_spell` = 1180570 AND `effect` = 1 AND `rule` = 0;
-- Core rule that file 477 changes (Elemental Harmony 1181210), with the core's condition.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_health>=100'
    WHERE `enchant_spell` = 1181210 AND `effect` = 0 AND `rule` = 0;

-- Core proc row that file 478 replaces (Everlasting Affliction -47201), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-47201, 0, 5, 0x4009, 0x40000, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
-- Core rule that file 478 changes (Dark Harvest 1180950: stacks for a kill), as the core ships it.
UPDATE `coa_mystic_enchant_proc` SET `trigger_spells` = '' WHERE `enchant_spell` = 1180950 AND `effect` = 0 AND `rule` = 1;
-- Rows that file 478 adds to core groups: Veil of Shadows (1101) and the stack rule of Curse of Weakness (1063).
DELETE FROM `spell_group` WHERE `id` = 1101 AND `spell_id` IN (285822, 1590499);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 1063;
-- Spell group we add (file 479: one Firestone or Spellstone at a time), id 2191890.
DELETE FROM `spell_group` WHERE `id` = 2191890;
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2191890;

-- Core proc row that file 479 replaces (CoA Wrecking Crew, chain -1146867), with the core's values.
INSERT IGNORE INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1146867, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0);
-- Spell that file 479 adds to the core's Enrage group 1104 (the buff of Wrecking Crew rank 1 and of the CoA ranks).
DELETE FROM `spell_group` WHERE `id` = 1104 AND `spell_id` = 1157520;
-- Core bonus rows that files 496 and 500 replace, put back as the core ships them, and the balance numbers it lists (patch G2).
INSERT IGNORE INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(2643, 0, 0, 0.2, 0, 'Hunter - Multi Shot'),
(56641, 0, 0, 0.1, 0, 'Hunter - Steady Shot'),
(3044, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(14281, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(14282, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(14283, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(14284, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(14285, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(14286, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(14287, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(27019, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(49044, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(49045, 0, 0, 0.15, 0, 'Hunter - Arcane Shot'),
(34120, 0, 0, 0.1, 0, 'Hunter - Steady Shot'),
(49051, 0, 0, 0.1, 0, 'Hunter - Steady Shot'),
(49052, 0, 0, 0.1, 0, 'Hunter - Steady Shot');
CREATE TABLE IF NOT EXISTS `wcme_spell_tuning` (
    `spell` INT UNSIGNED NOT NULL, `effect` TINYINT UNSIGNED NOT NULL, `points` INT NULL, `roll` INT NULL,
    `per_level` FLOAT NULL, PRIMARY KEY (`spell`, `effect`));
DELETE FROM `wcme_spell_tuning`;
-- The core's numbers that file 500 changes: Languish, Lava Burn and Southpaw Strike.
UPDATE `coa_mystic_enchant_proc` SET `amount_pct` = 8 WHERE `enchant_spell` = 1567772 AND `effect` = 0;
UPDATE `coa_mystic_enchant_proc` SET `amount_pct` = 15 WHERE `enchant_spell` = 1567770 AND `effect` = 0;
UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 16000 WHERE `enchant_spell` = 273597;
-- One Missile Barrage at a time (file 496).
DELETE FROM `spell_group` WHERE `id` = 2191891;
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2191891;
