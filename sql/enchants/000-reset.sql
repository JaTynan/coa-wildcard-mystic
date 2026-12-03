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
-- Tables read by the patched world server (from the build with the teach/override change); this repo owns
-- them outright, so they are emptied and refilled by the files after this one.
CREATE TABLE IF NOT EXISTS `wcme_enchant_teach` (`enchant_spell` INT UNSIGNED NOT NULL, `taught_spell` INT UNSIGNED NOT NULL,
    `comment` VARCHAR(255) NOT NULL DEFAULT '', PRIMARY KEY (`enchant_spell`));
CREATE TABLE IF NOT EXISTS `wcme_enchant_override` (`enchant_spell` INT UNSIGNED NOT NULL, `roll` TINYINT UNSIGNED NOT NULL,
    `comment` VARCHAR(255) NOT NULL DEFAULT '', PRIMARY KEY (`enchant_spell`));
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
DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_wcme\_%';
DELETE `l` FROM `coa_mystic_enchant_aura_link` `l` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'aura_link' AND `o`.`id` = `l`.`enchant_spell`;
-- Extra rules we add to the core's own Mystic Enchant rule table (file 170): marked by a comment starting WCME:.
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%';
-- Bonus rules we add to the core's Mystic Enchant bonus table (file 194): marked by a comment starting WCME:.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%';
-- Bindings to the core's own scripts that we add (files 173, 178, 198, 209 and 210), listed in wcme_owned as core_script.
DELETE `s` FROM `spell_script_names` `s` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'core_script' AND `s`.`ScriptName` IN ('spell_ascension_mystic_enchant_proc', 'spell_mage_living_bomb', 'aura_ascension_summoned_effect_tick', 'spell_dk_death_pact') AND `o`.`id` = `s`.`spell_id`;
-- Spell power and attack power coefficients we add (file 178), listed in wcme_owned as spell_bonus_data.
DELETE `b` FROM `spell_bonus_data` `b` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'spell_bonus_data' AND `o`.`id` = `b`.`entry`;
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
-- World objects we place (file 201: Mystic altars), listed in wcme_owned as gameobject; deleting the file removes them.
DELETE `g` FROM `gameobject` `g` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'gameobject' AND `o`.`id` = `g`.`guid`
    WHERE `g`.`Comment` LIKE 'WCME:%';
-- Threat rows we add (file 221), listed in wcme_owned as spell_threat.
DELETE `t` FROM `spell_threat` `t` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'spell_threat' AND `o`.`id` = `t`.`entry`;
-- Core rows a later file changes in place (file 221: spell_proc and spell_bonus_data). That file saves the core's row
-- (wcme_core_*) and then what it wrote (wcme_wrote_*). Here each column goes back to the saved core value only while the
-- live column still holds exactly what we wrote; a column something else changed since (a core migration) keeps the
-- new value, and so do the columns we never touched. Both copies are then emptied, so deleting file 221 brings the core rows back at the next start. Explicit columns throughout, so
-- a column the core adds later does not break this.
CREATE TABLE IF NOT EXISTS `wcme_core_spell_proc` (`SpellId` INT NOT NULL, `SchoolMask` TINYINT UNSIGNED NOT NULL, `SpellFamilyName` SMALLINT UNSIGNED NOT NULL, `SpellFamilyMask0` INT UNSIGNED NOT NULL, `SpellFamilyMask1` INT UNSIGNED NOT NULL, `SpellFamilyMask2` INT UNSIGNED NOT NULL, `ProcFlags` INT UNSIGNED NOT NULL, `SpellTypeMask` INT UNSIGNED NOT NULL, `SpellPhaseMask` INT UNSIGNED NOT NULL, `HitMask` INT UNSIGNED NOT NULL, `AttributesMask` INT UNSIGNED NOT NULL, `DisableEffectsMask` INT UNSIGNED NOT NULL, `ProcsPerMinute` FLOAT NOT NULL, `Chance` FLOAT NOT NULL, `Cooldown` INT UNSIGNED NOT NULL, `Charges` TINYINT UNSIGNED NOT NULL, PRIMARY KEY (`SpellId`));
CREATE TABLE IF NOT EXISTS `wcme_wrote_spell_proc` (`SpellId` INT NOT NULL, `SchoolMask` TINYINT UNSIGNED NOT NULL, `SpellFamilyName` SMALLINT UNSIGNED NOT NULL, `SpellFamilyMask0` INT UNSIGNED NOT NULL, `SpellFamilyMask1` INT UNSIGNED NOT NULL, `SpellFamilyMask2` INT UNSIGNED NOT NULL, `ProcFlags` INT UNSIGNED NOT NULL, `SpellTypeMask` INT UNSIGNED NOT NULL, `SpellPhaseMask` INT UNSIGNED NOT NULL, `HitMask` INT UNSIGNED NOT NULL, `AttributesMask` INT UNSIGNED NOT NULL, `DisableEffectsMask` INT UNSIGNED NOT NULL, `ProcsPerMinute` FLOAT NOT NULL, `Chance` FLOAT NOT NULL, `Cooldown` INT UNSIGNED NOT NULL, `Charges` TINYINT UNSIGNED NOT NULL, PRIMARY KEY (`SpellId`));
CREATE TABLE IF NOT EXISTS `wcme_core_spell_bonus_data` (`entry` INT UNSIGNED NOT NULL, `direct_bonus` FLOAT NOT NULL, `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL, PRIMARY KEY (`entry`));
CREATE TABLE IF NOT EXISTS `wcme_wrote_spell_bonus_data` (`entry` INT UNSIGNED NOT NULL, `direct_bonus` FLOAT NOT NULL, `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL, PRIMARY KEY (`entry`));
UPDATE `spell_proc` `l` JOIN `wcme_wrote_spell_proc` `w` ON `w`.`SpellId` = `l`.`SpellId` JOIN `wcme_core_spell_proc` `c` ON `c`.`SpellId` = `l`.`SpellId`
SET `l`.`SchoolMask` = IF(`l`.`SchoolMask` <=> `w`.`SchoolMask`, `c`.`SchoolMask`, `l`.`SchoolMask`),
    `l`.`SpellFamilyName` = IF(`l`.`SpellFamilyName` <=> `w`.`SpellFamilyName`, `c`.`SpellFamilyName`, `l`.`SpellFamilyName`),
    `l`.`SpellFamilyMask0` = IF(`l`.`SpellFamilyMask0` <=> `w`.`SpellFamilyMask0`, `c`.`SpellFamilyMask0`, `l`.`SpellFamilyMask0`),
    `l`.`SpellFamilyMask1` = IF(`l`.`SpellFamilyMask1` <=> `w`.`SpellFamilyMask1`, `c`.`SpellFamilyMask1`, `l`.`SpellFamilyMask1`),
    `l`.`SpellFamilyMask2` = IF(`l`.`SpellFamilyMask2` <=> `w`.`SpellFamilyMask2`, `c`.`SpellFamilyMask2`, `l`.`SpellFamilyMask2`),
    `l`.`ProcFlags` = IF(`l`.`ProcFlags` <=> `w`.`ProcFlags`, `c`.`ProcFlags`, `l`.`ProcFlags`),
    `l`.`SpellTypeMask` = IF(`l`.`SpellTypeMask` <=> `w`.`SpellTypeMask`, `c`.`SpellTypeMask`, `l`.`SpellTypeMask`),
    `l`.`SpellPhaseMask` = IF(`l`.`SpellPhaseMask` <=> `w`.`SpellPhaseMask`, `c`.`SpellPhaseMask`, `l`.`SpellPhaseMask`),
    `l`.`HitMask` = IF(`l`.`HitMask` <=> `w`.`HitMask`, `c`.`HitMask`, `l`.`HitMask`),
    `l`.`AttributesMask` = IF(`l`.`AttributesMask` <=> `w`.`AttributesMask`, `c`.`AttributesMask`, `l`.`AttributesMask`),
    `l`.`DisableEffectsMask` = IF(`l`.`DisableEffectsMask` <=> `w`.`DisableEffectsMask`, `c`.`DisableEffectsMask`, `l`.`DisableEffectsMask`),
    `l`.`ProcsPerMinute` = IF(`l`.`ProcsPerMinute` <=> `w`.`ProcsPerMinute`, `c`.`ProcsPerMinute`, `l`.`ProcsPerMinute`),
    `l`.`Chance` = IF(`l`.`Chance` <=> `w`.`Chance`, `c`.`Chance`, `l`.`Chance`),
    `l`.`Cooldown` = IF(`l`.`Cooldown` <=> `w`.`Cooldown`, `c`.`Cooldown`, `l`.`Cooldown`),
    `l`.`Charges` = IF(`l`.`Charges` <=> `w`.`Charges`, `c`.`Charges`, `l`.`Charges`);
DELETE FROM `wcme_core_spell_proc`;
DELETE FROM `wcme_wrote_spell_proc`;
UPDATE `spell_bonus_data` `l` JOIN `wcme_wrote_spell_bonus_data` `w` ON `w`.`entry` = `l`.`entry` JOIN `wcme_core_spell_bonus_data` `c` ON `c`.`entry` = `l`.`entry`
SET `l`.`direct_bonus` = IF(`l`.`direct_bonus` <=> `w`.`direct_bonus`, `c`.`direct_bonus`, `l`.`direct_bonus`),
    `l`.`dot_bonus` = IF(`l`.`dot_bonus` <=> `w`.`dot_bonus`, `c`.`dot_bonus`, `l`.`dot_bonus`),
    `l`.`ap_bonus` = IF(`l`.`ap_bonus` <=> `w`.`ap_bonus`, `c`.`ap_bonus`, `l`.`ap_bonus`),
    `l`.`ap_dot_bonus` = IF(`l`.`ap_dot_bonus` <=> `w`.`ap_dot_bonus`, `c`.`ap_dot_bonus`, `l`.`ap_dot_bonus`),
    `l`.`comments` = IF(BINARY `l`.`comments` <=> BINARY `w`.`comments`, `c`.`comments`, `l`.`comments`);
DELETE FROM `wcme_core_spell_bonus_data`;
DELETE FROM `wcme_wrote_spell_bonus_data`;
DELETE FROM `wcme_owned`;
