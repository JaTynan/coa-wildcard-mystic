-- The last abilities found that did nothing (27 Dec 2026).
-- 1. Raging Zephyr (280325): its creature 280328 did not exist, so nothing pulled anyone. A copy of the CoA zephyr.
-- 2. Bone Spear (982748): physical melee abilities have a 15% chance to give a charge back.
-- 3. Celestial Replenishment (talent 275263, enchant 1574868): an Eclipse is cast by another aura, and such casts have
--    no cast event, so the mana never came. It listens for the Eclipse landing now.
-- 4. The Hero's Frost Wyrm (280740), the Tentacles of the Old Gods (Whispers of the Old Gods, Leap of the Old Gods, Void
--    Herald and the other enchants that call them) and Mirage's copy (280452): their creatures did not exist.
-- 5. Conjure Refreshment ranks 1 and 2 made empty placeholder items: they are a food and drink for level 40 and 55 now.
-- 1, 2 and 4 need patches/I8-last-silent-pieces.ps1 (the zephyr's behaviour, Bone Spear's 2 charges, the breath, the strikes); until then the
-- creatures go away at once and Bone Spear can be used freely, as before. Safe to run again. Tried on the test
-- server, not tested in game.
DROP TEMPORARY TABLE IF EXISTS `wcme_new_creature`;
CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY, `source` INT NOT NULL, `name` VARCHAR(64) NOT NULL);
INSERT INTO `wcme_new_creature` VALUES
(280328, 4078281, 'Raging Zephyr'),
(280741, 50177, 'Frost Wyrm'),
(280452, 840000, 'Mirage'),
(965447, 50272, 'Tentacle of the Old Gods'),
(965446, 50272, 'Tentacle of the Old Gods'),
(764719, 50272, 'Tentacle of the Old Gods'),
(1165447, 50272, 'Tentacle of the Old Gods'),
(11965447, 50272, 'Tentacle of the Old Gods');
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature`;
CREATE TEMPORARY TABLE `wcme_tmp_creature` SELECT `n`.`id` AS `new_id`, `n`.`name` AS `new_name`, `t`.*
    FROM `wcme_new_creature` `n` JOIN `creature_template` `t` ON `t`.`entry` = `n`.`source`;
UPDATE `wcme_tmp_creature` SET `entry` = `new_id`, `name` = `new_name`, `ScriptName` = 'npc_ascension_summoned_effect';
ALTER TABLE `wcme_tmp_creature` DROP COLUMN `new_id`, DROP COLUMN `new_name`;
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature`;
DROP TEMPORARY TABLE `wcme_tmp_creature`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_model`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_model` SELECT `n`.`id` AS `new_id`, `m`.*
    FROM `wcme_new_creature` `n` JOIN `creature_template_model` `m` ON `m`.`CreatureID` = `n`.`source`;
UPDATE `wcme_tmp_creature_model` SET `CreatureID` = `new_id`;
ALTER TABLE `wcme_tmp_creature_model` DROP COLUMN `new_id`;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_model`;
DROP TEMPORARY TABLE `wcme_tmp_creature_model`;
DROP TEMPORARY TABLE `wcme_new_creature`;

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('core_script', 280325), ('core_script', 982748), ('spell_proc', 982748), ('core_script', 280740),
    ('core_script', 280451), ('core_script', 280454), ('core_script', 272951), ('core_script', 284809),
    ('core_script', 965446), ('core_script', 992728), ('core_script', 1588181), ('core_script', 1571328),
    ('core_script', 3571328);
DELETE FROM `spell_script_names` WHERE (`spell_id` IN (280325, 280740, 280451, 272951, 284809, 965446,
    992728, 1588181, 1571328, 3571328) AND `ScriptName` = 'spell_ascension_summoned_effect_summon')
    OR (`spell_id` = 982748 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc')
    OR (`spell_id` = 280451 AND `ScriptName` = 'spell_wcme_mirage')
    OR (`spell_id` = 280454 AND `ScriptName` = 'aura_wcme_mirage_return');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280325, 'spell_ascension_summoned_effect_summon'),
(280740, 'spell_ascension_summoned_effect_summon'),
(280451, 'spell_ascension_summoned_effect_summon'),
(280451, 'spell_wcme_mirage'),
(280454, 'aura_wcme_mirage_return'),
(272951, 'spell_ascension_summoned_effect_summon'),
(284809, 'spell_ascension_summoned_effect_summon'),
(965446, 'spell_ascension_summoned_effect_summon'),
(992728, 'spell_ascension_summoned_effect_summon'),
(1588181, 'spell_ascension_summoned_effect_summon'),
(1571328, 'spell_ascension_summoned_effect_summon'),
(3571328, 'spell_ascension_summoned_effect_summon'),
(982748, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 982748 AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(982748, 1, 0, 'direct_damage', 1, '', 15, 0, '', '', 'melee_ability', '', '1588351', 0, 0,
    'WCME: Bone Spear: a physical melee ability gives a charge back');
DELETE FROM `spell_proc` WHERE `SpellId` = 982748;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(982748, 0, 0, 0, 0, 0, 16, 1, 2, 0, 0, 0, 0, 100, 0, 0);

UPDATE `coa_mystic_enchant_proc` SET `event` = 'hit' WHERE `enchant_spell` IN (275263, 1574868) AND `effect` = 0
    AND `rule` = 0;

UPDATE `item_template` `i` JOIN `item_template` `s` ON `s`.`entry` = 43518
SET `i`.`name` = IF(`i`.`entry` = 8096, 'Conjured Mana Berries', 'Conjured Mana Chips'), `i`.`class` = `s`.`class`,
    `i`.`subclass` = `s`.`subclass`, `i`.`displayid` = `s`.`displayid`, `i`.`Quality` = `s`.`Quality`,
    `i`.`Flags` = `s`.`Flags`, `i`.`ItemLevel` = IF(`i`.`entry` = 8096, 45, 65),
    `i`.`RequiredLevel` = IF(`i`.`entry` = 8096, 40, 55), `i`.`stackable` = `s`.`stackable`,
    `i`.`spellid_1` = IF(`i`.`entry` = 8096, 44671, 44672), `i`.`spelltrigger_1` = `s`.`spelltrigger_1`,
    `i`.`spellcharges_1` = `s`.`spellcharges_1`, `i`.`spellcategory_1` = `s`.`spellcategory_1`,
    `i`.`spellcooldown_1` = `s`.`spellcooldown_1`, `i`.`spellcategorycooldown_1` = `s`.`spellcategorycooldown_1`,
    `i`.`bonding` = `s`.`bonding`, `i`.`Material` = `s`.`Material`, `i`.`FoodType` = `s`.`FoodType`,
    `i`.`AllowableClass` = -1, `i`.`AllowableRace` = -1
WHERE `i`.`entry` IN (8096, 8097);

-- The breath of the Frost Wyrm (the client's own helper of the name, made to deal damage) and the strike of a Tentacle.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 280744), ('spell_dbc', 1195013), ('spell_bonus_data', 280744), ('spell_bonus_data', 1195013),
    ('spell_dbc', 284809), ('spell_dbc', 965446), ('spell_dbc', 1588181), ('spell_dbc', 1195014),
    ('spell_dbc', 1195015), ('spell_proc', 1195014), ('spell_proc', 1195015);
DELETE FROM `spell_dbc` WHERE `ID` IN (280744, 1195013, 284809, 965446, 1588181, 1195014, 1195015);
INSERT INTO `spell_dbc` VALUES
(280744, 0, 0, 0, 150994960, 136, 4, 33554432, 128, 425992, 4096, 33554432, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 524288, 0, 0, 101, 0, 80, 30, 30, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 1, 1, 5.0, 0.0, 0.0, 149, -1, -1, 0, 0, 0, 16, 0, 0, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24695, 0, 50, 'Frost Wyrm Breath', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(1195013, 0, 0, 0, 0, 0, 1073741824, 0, 128, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 80, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, 1, 1.0, 0.0, 0.0, 4, 0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 646464, 0, 25206, 0, 50, 'Tentacle of C''Thun', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 182, 0),
(284809, 0, 0, 0, 400, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 6, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 28, 3, 0, 1, 0, 1, 0.0, 0.0, 0.0, 0, 0, -1, 0, 0, 0, 86, 1, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 965447, 0, 0, 61, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25215, 0, 3848, 0, 0, 'Whispers of the Old Gods', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(965446, 0, 0, 0, 400, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 6, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 28, 3, 0, 1, 0, 1, 0.0, 0.0, 0.0, 0, 0, -1, 0, 0, 0, 74, 1, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 965446, 0, 0, 61, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25215, 0, 3848, 0, 0, 'Whispers of the Old Gods', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1588181, 0, 0, 0, 400, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 6, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 28, 3, 0, 1, 0, 1, 0.0, 0.0, 0.0, 0, 0, -1, 0, 0, 0, 86, 1, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 11965447, 0, 0, 61, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25215, 0, 3848, 0, 0, 'Whispers of the Old Gods', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1195014, 0, 1, 0, 2147484112, 1024, 4, 393216, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Madness of the Old Gods leap trigger dummy', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(1195015, 0, 1, 0, 2147484112, 1024, 4, 393216, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Madness of the Old Gods leap trigger dummy', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (280744, 1195013);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280744, 0.25, 0, 0.16, 0, 'WCME: Frost Wyrm, a breath'),
(1195013, 0.08, 0, 0.03, 0, 'WCME: Tentacle of the Old Gods, a strike');

-- Mind Blast against monsters: 2 sec off Heroic Leap with Leap of the Old Gods, 5 sec off Grasp of Darkness with the
-- Legendary Whispers of the Old Gods. A hidden aura that comes with the enchant watches for it.
DELETE FROM `spell_linked_spell` WHERE `spell_effect` IN (1195014, 1195015) AND `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(284808, 1195014, 2, 'WCME: Leap of the Old Gods: Mind Blast'),
(965445, 1195015, 2, 'WCME: Whispers of the Old Gods: Mind Blast');
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_enchant_action' AND `spell_id` IN (1195014, 1195015);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1195014, 'spell_wcme_enchant_action'), (1195015, 'spell_wcme_enchant_action');
DELETE FROM `spell_proc` WHERE `SpellId` IN (1195014, 1195015);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1195014, 0, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(1195015, 0, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 100, 0, 0);
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (1195014, 1195015);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `target_aura`, `requires_aura`, `action`,
    `action_spells`, `amount`, `comment`) VALUES
(1195014, 0, '8092 8102 8103 8104 8105 8106 10945 10946 10947 13860 20830 60447 100645 157656 256962 340057 355627 385007 700034 975195 983778 983779 983780 983781 983782 983783 983784 983785 983786 992852 1108092 1108102 1108103 1108104 1108105 1108106 1110945 1110946 1110947 1411446 1411447 2100198 2100199 2100200 2100201 2102721 2102722 2102723 2125192', 'monster', '', 'reduce_cooldown', '6544 86358 1186358', 2000,
    'WCME: Leap of the Old Gods: Mind Blast takes 2 sec off Heroic Leap'),
(1195015, 0, '8092 8102 8103 8104 8105 8106 10945 10946 10947 13860 20830 60447 100645 157656 256962 340057 355627 385007 700034 975195 983778 983779 983780 983781 983782 983783 983784 983785 983786 992852 1108092 1108102 1108103 1108104 1108105 1108106 1110945 1110946 1110947 1411446 1411447 2100198 2100199 2100200 2100201 2102721 2102722 2102723 2125192', 'monster', '', 'reduce_cooldown', '272954 272971 272972 272973 272974 272975 272976 986248 986364 986365 986366 986367 986368 986369 986370 986371 992950 1571354', 5000,
    'WCME: Whispers of the Old Gods: Mind Blast takes 5 sec off Grasp of Darkness');

-- Leap of the Old Gods: only Heroic Leap calls the tentacles (one for each enemy it lands on) and gives Madness of the
-- Old Gods (272952; the World Drop's own version 965471). The client's rows name no spell, so every melee ability did
-- it, and two of the three gave a mark without the damage bonus.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('core_script', 284808), ('core_script', 982690), ('core_script', 1588180),
    ('spell_proc', 284808), ('spell_proc', 982690), ('spell_proc', 1588180);
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_ascension_mystic_enchant_proc' AND `spell_id` IN
    (284808, 982690, 1588180);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(284808, 'spell_ascension_mystic_enchant_proc'), (982690, 'spell_ascension_mystic_enchant_proc'),
(1588180, 'spell_ascension_mystic_enchant_proc');
DELETE FROM `spell_proc` WHERE `SpellId` IN (284808, 982690, 1588180);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(284808, 0, 0, 0, 0, 0, 16, 7, 2, 0, 2, 0, 0, 100, 0, 0),
(982690, 0, 0, 0, 0, 0, 16, 7, 2, 0, 2, 0, 0, 100, 0, 0),
(1588180, 0, 0, 0, 0, 0, 16, 7, 2, 0, 2, 0, 0, 100, 0, 0);
-- Mirage: the threat drop ends with the invisibility.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = -280451 AND `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(-280451, -280453, 0, 'WCME: Mirage: the threat drop ends with it');
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (284808, 982690, 1588180) AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(284808, 0, 0, 'hit', 0, '52174 86359 1186359', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Leap of the Old Gods: Heroic Leap landing'),
(284808, 1, 0, 'hit', 0, '52174 86359 1186359', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Leap of the Old Gods: Heroic Leap landing'),
(284808, 2, 0, 'hit', 0, '52174 86359 1186359', 100, 0, '', '', '', '', '272952', 0, 0, 'WCME: Leap of the Old Gods: Heroic Leap landing'),
(982690, 0, 0, 'hit', 0, '52174 86359 1186359', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Leap of the Old Gods: Heroic Leap landing'),
(982690, 1, 0, 'hit', 0, '52174 86359 1186359', 100, 0, '', '', '', '', '965471', 0, 0, 'WCME: Leap of the Old Gods: Heroic Leap landing'),
(1588180, 0, 0, 'hit', 0, '52174 86359 1186359', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Leap of the Old Gods: Heroic Leap landing'),
(1588180, 1, 0, 'hit', 0, '52174 86359 1186359', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Leap of the Old Gods: Heroic Leap landing'),
(1588180, 2, 0, 'hit', 0, '52174 86359 1186359', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Leap of the Old Gods: Heroic Leap landing');
