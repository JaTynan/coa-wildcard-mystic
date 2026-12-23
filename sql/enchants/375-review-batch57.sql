-- Ability review batch 57 (21 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 57 group A section); until then their bindings are only logged.
-- 1. Unstable Chronoglass (ability 137867, 280145; Mystic Enchant 850082 teaches it; the Chronomancer copy 503836 too):
--    the glass the spell summons (280146; the Chronomancer's 506015) did not exist, so the cast summoned nothing. Each
--    is now a copy of the invisible stalker (18814), selectable and attackable but immune to all damage (immunity set
--    315), so it stays in place for the summon's 30 sec. It carries two auras of its own (creature_template_addon):
--    the redirect (280147; class copy 506638) is copied as an owner aura (30 yards) so the summoner holds the spell
--    magnet and the glass is the unit spells turn to: the core's stock magnet path sends the next 3 harmful spells
--    cast at the summoner to the glass, one charge each (the glass shows Immune). The glass's look (280148; 503870) is
--    copied to last the 30 sec without its stun. Both summon spells use summon properties 61 (ally, guardian): the
--    core makes the glass a guardian of the caster, so it has an owner for the owner aura and takes the caster's
--    faction (not the stalker's 35), so enemy casters can be redirected to it. As in the core's magnet rule, only
--    magic-class spells are redirected (taken as the text's spell casts). All live after a restart; no build needed.
-- 2. Ursine Frenzy (talent 37077, 278460; Mystic Enchant 1693502): the core rule also counts the CoA Thrash ranks
--    (1100790-1100795), live after a restart. A proc row lets the buff (278461) see Mangle (Bear) hits (every Mangle
--    (Bear) copy carries its class flag); with the build each hit adds a stack, up to 3, without extending the buff.
--    Until then the row does nothing (the buff has no proc effect of its own).
-- 3. Venomous Fury (ability 36807, 275659 and its 11 ranks; Mystic Enchant 852252 teaches it): with the build the flat
--    spell power share goes (100% on ranks 1-8, none on 9-11; the build clears it, so nothing changes before), each
--    combo point adds 5.87% of spell power and of attack power, and up to 30 extra energy (the cap is blank in the
--    data; 30 as Ferocious Bite) is spent for the rank's multiplier plus (attack power + spell power) / 410 damage
--    each.
-- 4. Venomous Wound (talent 36704, 274418; Mystic Enchant 1692696): with the build each hit of your Instant Poison (any
--    spell the debuff 274420 raises) on the target uses one of its 3 charges, and a critical Slam, Overpower or Mortal
--    Strike (the core rule's list plus Mortal Strike 688200-688203) on a target with any bleed applies it, not only
--    the core's listed bleeds of yours. Nothing here changes before the build.
-- 5. Viper's Bite (ability 138339, 289375; Mystic Enchant 850211 teaches it): with the build each strike (289376) on a
--    bleeding target also deals the Physical bonus strike (289377), and on a poisoned target the Nature one (289378).
--    The Ranger copy's strike (803105) gains its poison bonus (803940); its bleed bonus stays with the core.
-- Lead: 000-reset must put the core's Ursine Frenzy rule back (spells on enchant_spell 278460, effect 0, rule 0). Every
-- other row is listed in wcme_owned (the core has none for these ids; a creature is made only if the world data
-- lacks it), bindings are spell_wcme_ names. Safe to run again: this file deletes its own rows before inserting. Not
-- tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 280147), ('spell_dbc', 506638),
    ('spell_dbc', 280148), ('spell_dbc', 503870), ('spell_proc', 278461);
CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_creature` VALUES (280146), (506015);
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;
DROP TEMPORARY TABLE `wcme_new_creature`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template` SELECT * FROM `creature_template` WHERE `entry` = 18814;
UPDATE `wcme_tmp_creature_template` SET `entry` = 280146, `name` = 'Unstable Chronoglass', `unit_flags` = 0,
    `CreatureImmunitiesId` = 315;
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template`
    WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template` SET `entry` = 506015;
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template`
    WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_model`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_model` SELECT * FROM `creature_template_model`
    WHERE `CreatureID` = 18814;
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 280146;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model`
    WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 506015;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model`
    WHERE `CreatureID` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_model`;

DELETE `a` FROM `creature_template_addon` `a`
    JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creature_template' AND `o`.`id` = `a`.`entry`
    WHERE `a`.`entry` IN (280146, 506015);
INSERT IGNORE INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`,
    `visibilityDistanceType`, `auras`)
    SELECT `t`.`entry`, 0, 0, 0, 1, 0, 0, IF(`t`.`entry` = 280146, '280147 280148', '506638 503870')
    FROM `creature_template` `t` JOIN `wcme_owned` `o` ON `o`.`tbl` = 'creature_template' AND `o`.`id` = `t`.`entry`
    WHERE `t`.`entry` IN (280146, 506015);

DELETE FROM `spell_dbc` WHERE `ID` IN (280147, 506638, 280148, 503870);
INSERT INTO `spell_dbc` VALUES
(280147, 0, 0, 0, 536871168, 1024, 4, 458752, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0,
0, 0, 100, 3, 0, 1, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0,
143, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 10, 0, 0, 96, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 86211, 0, 0,
'Unstable Chronoglass', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, 4928484, 20, 20, 20, 20, 20, 20, 20, 20, 0, 0, 0, 0, 0, 0, 0,
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(506638, 0, 0, 0, 536871168, 1024, 4, 458752, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0,
0, 0, 100, 3, 0, 1, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0,
143, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 10, 0, 0, 96, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 63722, 0, 0,
'Unstable Chronoglass', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, 4928484, 20, 20, 20, 20, 20, 20, 20, 20, 0, 0, 0, 0, 0, 0, 0,
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 28, 0, 0, 0, 0, 0, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(280148, 100, 0, 0, 536871040, 0, 524288, 0, 0, 0, 0, 58720256, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0,
0, 0, 0, 0, 100, 20, 0, 0, 0, 9, 3, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1,
0, 0, 6, 0, 0, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19992, 0, 63722, 0, 0,
'Unstable Chronoglass', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Aura', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, 20, 20, 20, 20, 20, 20, 20, 20, 20, 0, 0, 0, 0, 0, 0, 0, 16712190,
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 5, 1, 0, 0, 1.0, 1.0,
1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(503870, 100, 0, 0, 536871040, 0, 524288, 1073741824, 0, 0, 0, 58720256, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
1, 0, 0, 0, 0, 0, 0, 100, 20, 0, 0, 0, 9, 3, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0,
0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19992, 0, 63722, 0, 0,
'Unstable Chronoglass', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Aura', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, 20, 20, 20, 20, 20, 20, 20, 20, 20, 0, 0, 0, 0, 0, 0, 0, 16712190,
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 28, 0, 0, 0, 5, 1, 0, 0, 1.0, 1.0,
1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

UPDATE `coa_mystic_enchant_proc` SET `spells` = CONCAT('33745 48567 48568 291026 291027 291028 291029 291030 291031 ',
    '291041 291056 300933 300934 300935 300936 300937 300938 300939 852443 901149 901150 901151 901152 901153 901154 ',
    '1133745 1133746 1133747 1148567 1148568 1148580 1148581 1100790 1100791 1100792 1100793 1100794 1100795')
    WHERE `enchant_spell` = 278460 AND `effect` = 0 AND `rule` = 0;

DELETE FROM `spell_proc` WHERE `SpellId` = 278461;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(278461, 0, 7, 0x0, 0x40, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b57a_ursine_frenzy',
    'spell_wcme_b57a_venomous_fury', 'spell_wcme_b57a_venomous_wound', 'spell_wcme_b57a_vipers_bite');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(278461, 'spell_wcme_b57a_ursine_frenzy'),
(275659, 'spell_wcme_b57a_venomous_fury'), (275692, 'spell_wcme_b57a_venomous_fury'),
(275693, 'spell_wcme_b57a_venomous_fury'), (275694, 'spell_wcme_b57a_venomous_fury'),
(275696, 'spell_wcme_b57a_venomous_fury'), (275695, 'spell_wcme_b57a_venomous_fury'),
(275697, 'spell_wcme_b57a_venomous_fury'), (275698, 'spell_wcme_b57a_venomous_fury'),
(275672, 'spell_wcme_b57a_venomous_fury'), (275673, 'spell_wcme_b57a_venomous_fury'),
(275674, 'spell_wcme_b57a_venomous_fury'),
(274418, 'spell_wcme_b57a_venomous_wound'),
(289376, 'spell_wcme_b57a_vipers_bite'), (803105, 'spell_wcme_b57a_vipers_bite');

-- Ability review batch 57 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 57 group B section); until then their bindings are only logged.
-- 1. Volcanic Shell (ability 138270, 281060-281064; Mystic Enchant 850167 teaches it): with the build the absorb adds
--    twice the caster's fire spell power to its amount (spell_wcme_b57b_volcanic_shell on every rank).
-- 2. Wailing Arrow (ability 37094, 979224): with the build each tick of your Black Arrow (every stock and CoA rank)
--    adds a Wailing Fury stack (979089, up to 10) while you know Wailing Arrow. Wailing Arrow uses all stacks up as it
--    is fired: 20% more damage and 10 more debuff percent a stack, the shares Wailing Fury's own data gives. The debuff
--    (50% plus the stacks) raises the damage your Dark Arrows arrows and Shadow Artillery (hit and ticks, every copy)
--    deal to the target, against monsters only. Its own class mask matched no spell, so it did nothing before.
-- 3. Warbreaker (ability 37503, 284476 and ranks 284882-284886; Rare Mystic Enchant 852368 teaches it; the copies
--    1587448 and Colossus Smash (Warbreaker) 982207-982226 from the Epic Warbreaker enchant 982206): the armor bypass
--    debuff's class mask is cleared, so it helps every attack of the caster against that target, auto attacks
--    included (it only helped Warbreaker and Colossus Smash), and the smash itself ignores armor (custom attribute),
--    as file 218 did for Colossus Smash. Live after a restart. File 008 no longer swaps 852368's spell for 982208, a
--    movement speed buff of the same name: the enchant teaches Warbreaker again.
-- 4. Warcry (ability 36593, 272851; Mystic Enchant 852217 teaches it; the Legendary Warcry enchant 965337 teaches the
--    copy 1571219): the copy gives the critical strike bonus to melee and ranged attacks only (weapon critical chance,
--    as the text says) instead of every kind including spells, and both copies drop the two riders that belong to
--    talents: Battle Fatigue on nearby enemies (272848; 1571220) and 10 rage (272856; 1571199). The Legendary
--    enchant's own Battle Fatigue (983849, file 015) stays. Battle Fatigue (272854) now applies its debuff on every
--    Warcry (rule 200, no 30 sec limit; file 145's shout rule keeps its limit and no longer lists either Warcry), and
--    Echoing Warcry (1571194) gives its 10 rage on a Warcry (rule 200; its file 185 shout rule does not list Warcry,
--    so this is the only rage source). Live after a restart.
-- 5. Water Ascendance (ability 37735, 290122; Mystic Enchant 852438 teaches it): while it lasts you also have its
--    cast-while-moving aura for Nature heals (290124) and its 40% movement slow (290125); both leave with it (live
--    after a restart). With the build casting it applies your highest known Riptide to up to 4 nearby group members,
--    you included, most injured first.
-- Every row added here is listed in wcme_owned or marked WCME: (the core has none for these ids); the bindings are
-- spell_wcme_ names. No core row is changed. Safe to run again: this file deletes its own rows before inserting. Not
-- tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 284476), ('spell_dbc', 284882),
    ('spell_dbc', 284883), ('spell_dbc', 284884), ('spell_dbc', 284885), ('spell_dbc', 284886), ('spell_dbc', 1587448),
    ('spell_dbc', 982207), ('spell_dbc', 982222), ('spell_dbc', 982223), ('spell_dbc', 982224), ('spell_dbc', 982225),
    ('spell_dbc', 982226), ('spell_dbc', 272851), ('spell_dbc', 1571219), ('spell_custom_attr', 284476),
    ('spell_custom_attr', 284882), ('spell_custom_attr', 284883), ('spell_custom_attr', 284884),
    ('spell_custom_attr', 284885), ('spell_custom_attr', 284886), ('spell_custom_attr', 1587448),
    ('spell_custom_attr', 982207),
    ('spell_custom_attr', 982222), ('spell_custom_attr', 982223), ('spell_custom_attr', 982224),
    ('spell_custom_attr', 982225), ('spell_custom_attr', 982226);

DELETE FROM `spell_dbc` WHERE `ID` IN (284476, 284882, 284883, 284884, 284885, 284886, 1587448, 982207, 982222,
    982223, 982224, 982225, 982226, 272851, 1571219);
INSERT INTO `spell_dbc` VALUES
(284476, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 38, 30, 30, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 129, 29, -1, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Warbreaker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(284882, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 48, 40, 40, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 129, 29, -1, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Warbreaker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(284883, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 58, 50, 50, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 129, 29, -1, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Warbreaker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(284884, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 68, 60, 60, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 129, 29, -1, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Warbreaker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 4', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(284885, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 78, 70, 70, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 129, 29, -1, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Warbreaker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 5', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(284886, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 0, 80, 80, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 129, 29, -1, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Warbreaker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 6', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1587448, 0, 0, 0, 2424848, 134218376, 0, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 45000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 30, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 5, 0.0, 0.0, 0.0, 149, 29, 15, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 14, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Warbreaker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(982207, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 45000, 45000, 0, 0, 0, 0, 0, 0, 38, 30, 30, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 129, 29, 43, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Colossus Smash (Warbreaker)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(982222, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 45000, 45000, 0, 0, 0, 0, 0, 0, 48, 40, 40, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 149, 29, 64, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Colossus Smash (Warbreaker)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(982223, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 45000, 45000, 0, 0, 0, 0, 0, 0, 58, 50, 50, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 169, 29, 95, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Colossus Smash (Warbreaker)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(982224, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 45000, 45000, 0, 0, 0, 0, 0, 0, 68, 60, 60, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 199, 29, 140, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Colossus Smash (Warbreaker)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 4', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(982225, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 45000, 45000, 0, 0, 0, 0, 0, 0, 78, 70, 70, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 199, 29, 208, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Colossus Smash (Warbreaker)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 5', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(982226, 3, 0, 0, 2424848, 134218376, 4096, 128, 0, 32768, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 45000, 45000, 0, 0, 0, 0, 0, 0, 0, 80, 80, 1, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 199, 29, 309, 0, 0, 0, 22, 22, 22, 15, 15, 15, 14, 14, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21993, 0, 23807, 0, 0, 'Colossus Smash (Warbreaker)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 6', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 10, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
INSERT INTO `spell_dbc` VALUES
(272851, 0, 0, 0, 262160, 0, 0, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 120000, 0, 0, 0, 0, 0, 101, 0, 80, 10, 10, 8, 1, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 14, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, 0, 52, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 246, 0, 2729, 0, 50, 'Warcry', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(1571219, 0, 0, 0, 262160, 0, 0, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 120000, 0, 0, 0, 0, 0, 101, 0, 80, 1, 1, 32, 1, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 19, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 52, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 246, 0, 2729, 0, 50, 'Warcry', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_custom_attr` WHERE `spell_id` IN (284476, 284882, 284883, 284884, 284885, 284886, 1587448, 982207,
    982222, 982223, 982224, 982225, 982226);
INSERT INTO `spell_custom_attr` (`spell_id`, `attributes`) VALUES (284476, 32768), (284882, 32768), (284883, 32768),
    (284884, 32768), (284885, 32768), (284886, 32768), (1587448, 32768), (982207, 32768), (982222, 32768),
    (982223, 32768), (982224, 32768), (982225, 32768), (982226, 32768);

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (272854, 1571194) AND `rule` = 200;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(272854, 200, '272851 1571219', 0, '', '', 100, 0, 'cast_self', '272848', 0,
    'Battle Fatigue: every Warcry applies Battle Fatigue to enemies within 10 yards, outside the shouts'' limit'),
(1571194, 200, '272851 1571219', 0, '', '', 100, 0, 'cast_self', '272856', 0,
    'Echoing Warcry: a Warcry generates 10 rage');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 290122 AND `spell_effect` IN (290124, 290125)
    AND `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(290122, 290124, 2, 'WCME: Water Ascendance lets Nature heals be cast while moving'),
(290122, 290125, 2, 'WCME: Water Ascendance slows its caster by 40% while it lasts');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b57b_volcanic_shell',
    'spell_wcme_b57b_wailing_arrow', 'spell_wcme_b57b_water_ascendance');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-281060, 'spell_wcme_b57b_volcanic_shell'), (979224, 'spell_wcme_b57b_wailing_arrow'),
(290122, 'spell_wcme_b57b_water_ascendance');
