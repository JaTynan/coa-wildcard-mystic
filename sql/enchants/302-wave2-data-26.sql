-- Fix wave 2, data batch 26 (10 Dec 2026): the BADREF entries, spells that name a creature, item or game object our world data
-- does not have. Data only: every table here is read at server start (no build). Rebuilt and new spell rows are in file 303.
-- Method: each id was searched in sql/enchants, client-patch and the core's world SQL (base, updates, pending); none was found
-- (the live world database was not queried: check the ids below with a SELECT before merging). Where a creature needs only a
-- passive aura, it is a copy of the core's invisible stalker (18814, flags: trigger) with the aura as its first spell. The core's
-- TriggerAI casts that spell on the creature when it is summoned, with the summoner as the original caster, and a trigger with a
-- spell takes its summoner's faction and level (TemporarySummon.cpp:219). The aura's periodic casts come from the creature, because
-- the triggered spells have no explicit unit target (SpellInfo::NeedsToBeTriggeredByCaster).
--  1. Creeping Frost (285207; enchant copies 983300 and 1589234): creature 840038 now exists and holds 983303 (three slows that grow
--     in radius). The talent never fired: a proc row makes Deep Freeze (stock 44572 and ranks, CoA 1144572, one class flag) cast the
--     summon. All three spells share the creature.
--  2. Caltrops (280745): creature 280746 holds 280747 (the periodic damage and slow). Enchant copy 850138 is another spell.
--  3. My Greatest Invention! (281290): creature 281294 holds 281291 (the periodic heal). The Tinker twin (560744) has its own creature.
--  4. Bear Attack (281383): code (the bears must fight).
--  5. Maggot Trap (285854): code (trap object and fighting maggots).
--  6. Incessant Screams (290190): creature 840115 holds a new helper (1190084, file 303): after 4 seconds it casts Psychic Scream
--     rank 4 (10890) from the creature's place. The image has no look of the player (invisible stalker).
--  7. Air Ascendance (954831, Reborn copy 2304831): the transform points at the existing Greater Air Elemental (300183), whose model
--     is a fitting elemental form (file 303). A new hidden helper (1190085, held while the form lasts) resets Stormstrike when a Shaman
--     Shock, Lightning Bolt or Chain Lightning is cast. NOT done: the extra Elemental damage on Stormstrike (the text gives no number).
--  8. Unstable Chronoglass (280145): creature 280146 holds 280147 (the spell redirect, 3 charges).
--  9. Sun Gate (280155): code.
-- 10. Falcon's Call (280160): code (a falcon per enemy). The slow already works.
-- 11. Primal Totem (280315): creature 280316 holds 280317 (the stat aura for party and raid).
-- 12. Harvesting Grounds (280695): code (the pull-back).
-- 13. Gravebound Champion (280520): code.
-- 14. Phoenix Egg (280580): creature 280581 holds 280583 (the periodic heal).
-- 15. Deathball (289170): code (the Tinker device script is class-bound).
-- 16. Build: Spider Bomb Factory (289200): already done by file 154 (creatures 289203 and 289204 and the proc row).
-- 17. Conjure Refreshment (42951, 42952): file 303 points ranks 1 and 2 at the existing Conjured Mana Biscuit (34062), the item the
--     rank 1 table already conjures. Items 8096 and 8097 stay missing (only vendor rows name them).
-- 18. Ritual of Refreshment (43602, CoA 1143987): game objects 186163 (portal, completes with the rank 2 table spell 43600) and 186161
--     (table) are copies of the rank 1 pair 186162 and 186160.
-- 19. Totem of Wrath (30709): creature 18111 is a copy of 17539 holding the rank 2 aura (57684) and 30708. CoA ranks 1157720-2 name other
--     totem creatures that were not checked.
-- Safe to run again: a creature or game object id is made and owned only if the world data does not already have it (an existing row
-- is never touched); 000-reset removes the owned ones and the owned spell_proc rows, linked spells,
-- actions and the script binding. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 285207),
('spell_proc', 983300),
('spell_proc', 1589234),
('spell_proc', 1190085);
CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_creature` VALUES (840038), (280746), (281294), (280316), (280146), (280581), (840115), (18111);
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;
DROP TEMPORARY TABLE `wcme_new_creature`;
CREATE TEMPORARY TABLE `wcme_new_gameobject` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_gameobject` VALUES (186161), (186163);
DELETE FROM `wcme_new_gameobject` WHERE `id` IN (SELECT `entry` FROM `gameobject_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'gameobject_template', `id` FROM `wcme_new_gameobject`;
DROP TEMPORARY TABLE `wcme_new_gameobject`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template` SELECT * FROM `creature_template` WHERE `entry` = 18814;
UPDATE `wcme_tmp_creature_template` SET `entry` = 840038, `name` = 'Creeping Frost';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template` SET `entry` = 280746, `name` = 'Caltrops';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template` SET `entry` = 281294, `name` = 'My Greatest Invention';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template` SET `entry` = 280316, `name` = 'Primal Totem';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template` SET `entry` = 280146, `name` = 'Unstable Chronoglass';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template` SET `entry` = 280581, `name` = 'Phoenix Egg';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template` SET `entry` = 840115, `name` = 'Incessant Screams';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_model`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_model` SELECT * FROM `creature_template_model` WHERE `CreatureID` = 18814;
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 840038;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 280746;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 281294;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 280316;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 280146;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 280581;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 840115;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_model`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_spell`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_spell` SELECT * FROM `creature_template_spell` WHERE 0;
INSERT INTO `wcme_tmp_creature_template_spell` (`CreatureID`, `Index`, `Spell`, `VerifiedBuild`) VALUES
(840038, 0, 983303, 12340),
(280746, 0, 280747, 12340),
(281294, 0, 281291, 12340),
(280316, 0, 280317, 12340),
(280146, 0, 280147, 12340),
(280581, 0, 280583, 12340),
(840115, 0, 1190084, 12340);
INSERT IGNORE INTO `creature_template_spell` SELECT * FROM `wcme_tmp_creature_template_spell` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_spell`;
DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template` SELECT * FROM `creature_template` WHERE `entry` = 17539;
UPDATE `wcme_tmp_creature_template` SET `entry` = 18111, `name` = 'Totem of Wrath II';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_model`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_model` SELECT * FROM `creature_template_model` WHERE `CreatureID` = 17539;
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 18111;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_model`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_spell`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_spell` SELECT * FROM `creature_template_spell` WHERE `CreatureID` = 17539;
UPDATE `wcme_tmp_creature_template_spell` SET `CreatureID` = 18111, `Spell` = IF(`Spell` = 57658, 57684, `Spell`);
INSERT IGNORE INTO `creature_template_spell` SELECT * FROM `wcme_tmp_creature_template_spell` WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_spell`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_addon`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_addon` SELECT * FROM `creature_template_addon` WHERE `entry` = 17539;
UPDATE `wcme_tmp_creature_template_addon` SET `entry` = 18111;
INSERT IGNORE INTO `creature_template_addon` SELECT * FROM `wcme_tmp_creature_template_addon` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_addon`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_gameobject_template`;
CREATE TEMPORARY TABLE `wcme_tmp_gameobject_template` SELECT * FROM `gameobject_template` WHERE `entry` IN (186160, 186162);
UPDATE `wcme_tmp_gameobject_template`
    SET `Data1` = IF(`entry` = 186162, 43600, `Data1`), `entry` = IF(`entry` = 186162, 186163, 186161);
INSERT IGNORE INTO `gameobject_template` SELECT * FROM `wcme_tmp_gameobject_template` WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'gameobject_template');
DROP TEMPORARY TABLE `wcme_tmp_gameobject_template`;

DELETE FROM `spell_proc` WHERE `SpellId` IN (285207, 983300, 1589234, 1190085);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(285207, 0, 3, 0x0, 0x100000, 0x0, 69904, 0x0, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(983300, 0, 3, 0x0, 0x100000, 0x0, 69904, 0x0, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(1589234, 0, 3, 0x0, 0x100000, 0x0, 69904, 0x0, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(1190085, 0, 0, 0x0, 0x0, 0x0, 87312, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (954831, 2304831);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(954831, 1190085, 2, 'WCME: Air Ascendance holds the helper that resets Stormstrike'),
(2304831, 1190085, 2, 'WCME: Air Ascendance (Reborn copy) holds the helper that resets Stormstrike');

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 1190085;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(1190085, 0, '8042 8044 8045 8046 10412 10413 10414 25454 49230 49231 1108042 1108044 1108045 1108046 1110412 1110413 1110414 1125454 1149230 1149231 8050 8052 8053 10447 10448 25457 29228 49232 49233 1108050 1108052 1108053 1110447 1110448 1125457 1129228 1149232 1149233 8056 8058 10472 10473 25464 49235 49236 1108056 1108058 1110472 1110473 1125464 1149235 1149236 403 529 548 915 943 6041 10391 10392 15207 15208 25448 25449 49237 49238 1100403 1100529 1100548 1100915 1100943 1106041 1110391 1110392 1115207 1115208 1125448 1125449 1145284 1145286 1145287 1145288 421 492 493 930 2860 10605 25439 25442 49270 49271 688012 688013 688014 688015 1100421 1100422 1100930 1102860 1110605 1125439 1125442 1145297 1145298 1145299 1145300 1145301 1145302 1149268 1149269 1149270', 0, '', '954831 2304831', 100, 0, 'reset_cooldown', '17364 17373 17374 17375 17376 17377 17378 17379 1117364 688204 688205 688206 688207 997755', 0, 'WCME: Air Ascendance: a Shaman Shock, Lightning Bolt or Chain Lightning resets Stormstrike');

DELETE FROM `spell_script_names` WHERE `spell_id` = 1190085 AND `ScriptName` = 'spell_wcme_enchant_action';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1190085, 'spell_wcme_enchant_action');
