-- Ability review batch 24 (17 Dec 2026), group A: priority-2 rows. Paraphrased; no tooltip text. The damage is C++
-- (patch 55, review batch 24 group A); these rows bind it.
-- 1. Light Lash (907120), Lightning Lash (907870), Mana Lash (907080) and Void Lash (907100), the Lava Lash copies the
--    pool and Mystic Enchants 852071, 852009, 852069 and 852070 teach: bound to spell_wcme_b24a_windfury_lash, which
--    adds the copy's second-effect percent when the off-hand weapon carries Windfury. Rime Lash (907862) keeps its
--    own spell_wcme_rime_lash from file 150 (patch C3), which already does the same.
-- 2. Ice Lash (273561, also taught by Mystic Enchant 852220): bound to spell_wcme_b24a_frostbrand_lash, the same for
--    Frostbrand on the off-hand weapon.
-- 3. Ice Shock (274680 and its ranks 274691-274696, also taught by Mystic Enchant 852239): bound to
--    spell_wcme_b24a_ice_shock, which adds spell power and attack power per combo point to the hit.
-- 4. Mystic Enchant 852239 no longer also teaches 978656, an energy-restore helper that only shares the Ice Shock
--    name: its row is gone from file 008. The enchant still teaches 274680 from its own data.
-- Until the build with patch 55's batch 24 group A section, the binding names do not exist: the core logs them at
-- start and the Lashes and Ice Shock behave as before (no bonus, no power scaling).
-- Safe to run again: 000-reset removes every spell_wcme_ binding first; this file deletes its own rows before
-- inserting. Not tested in game: unverified.

DELETE FROM `spell_script_names` WHERE `spell_id` IN (907120, 907870, 907080, 907100) AND
    `ScriptName` = 'spell_wcme_b24a_windfury_lash';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(907120, 'spell_wcme_b24a_windfury_lash'),
(907870, 'spell_wcme_b24a_windfury_lash'),
(907080, 'spell_wcme_b24a_windfury_lash'),
(907100, 'spell_wcme_b24a_windfury_lash');

DELETE FROM `spell_script_names` WHERE `spell_id` = 273561 AND `ScriptName` = 'spell_wcme_b24a_frostbrand_lash';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(273561, 'spell_wcme_b24a_frostbrand_lash');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (274680, 274691, 274692, 274693, 274694, 274695, 274696) AND
    `ScriptName` = 'spell_wcme_b24a_ice_shock';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(274680, 'spell_wcme_b24a_ice_shock'),
(274691, 'spell_wcme_b24a_ice_shock'),
(274692, 'spell_wcme_b24a_ice_shock'),
(274693, 'spell_wcme_b24a_ice_shock'),
(274694, 'spell_wcme_b24a_ice_shock'),
(274695, 'spell_wcme_b24a_ice_shock'),
(274696, 'spell_wcme_b24a_ice_shock');


-- Ability review batch 24 (17 Dec 2026), group B. Paraphrased; no tooltip text. Frugal Disposition's behaviour and
-- the bonus-table change for Precision Impact are C++ (patch 55, review batch 24 group B); these rows give it data.
-- 1. Frugal Disposition (talent 282093, also its Mystic Enchant 1692941, and the older Mystic Enchant 81513): both
--    auras proc on heals with the Lesser Healing Wave class flag 0x80 and are bound to
--    spell_wcme_b24b_frugal_disposition, which keeps only spells named Lesser Healing Wave (every rank and copy;
--    Tidal Shield, Restoration Bolt and Low Tide share the flag and do not count). The twin link to 1581956 (file
--    003) is gone, so Healing Wave no longer counts and the overheal share is the copy's own (75% for 282093, half
--    for 81513). The heal over time helpers 282095 and 81514 take no spell power (the amount is the overheal share,
--    plus what a running one had not healed yet). The crit buff 282096 becomes a marker (dummy aura, no class mask,
--    no time limit) so its client modifier no longer reaches Tidal Shield and the other flag sharers; its +100% crit
--    is a WCME: bonus rule for the Lesser Healing Wave ids only, and the script removes the marker when the next
--    Lesser Healing Wave lands or the enchant goes. The Mystic Enchant 1581956 keeps its own core script.
-- 2. Precision Impact (talent 290200, also its Mystic Enchant 1693463): a second rule gives every other Fireball,
--    Pyroblast and Meteor a player can get (CoA, Wildcard and class copies, every rank) the same 20% Meteor reset as
--    the core's rule. The reset helper 290199 now also resets the CoA Meteor 2110040 and the class Meteor 500135
--    (it only named 760040; effects 1 and 2 added, the rest is the client row; no tooltip text kept).
-- 3. Precision Impact (Mystic Enchant 1180200): the core's Fireball and Pyroblast +10% rule now also looks for the
--    Meteor burns (760042, 2110042 and their ranks; the 1760040 Meteor copy is left out: it is only in a skill
--    line, has no summoned-effect row and no way to learn it). With the C++ the bonus table counts the player's own
--    ground-effect anchors (rows of the core's summoned-effect table, not selectable, not hostile to the player) as
--    the player, so the burn the Meteor anchor applies is yours and its ticks also get the +20% Meteor rule.
-- Until the build, Frugal Disposition does nothing (its script name is unknown and logged; the twin no longer
-- covers it, and nothing applies the 282096 marker) and the 1180200 rows find no burn of yours; the Precision
-- Impact reset rows work at once.
-- 000-reset puts the core's 1180200 effect 1 rule back, and file 003 no longer links 282093 or 81513 to 1581956.
-- Safe to run again: 000-reset removes owned spell_proc, spell_bonus_data and spell_dbc rows, every spell_wcme_
-- binding and every WCME: rule first, and puts the core's 1180200 rule back; this file deletes its own rows before
-- inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 282093), ('spell_proc', 81513),
    ('spell_proc', 282096), ('spell_bonus_data', 282095), ('spell_bonus_data', 81514), ('spell_dbc', 290199),
    ('spell_dbc', 282096);

DELETE FROM `spell_proc` WHERE `SpellId` IN (282093, 81513, 282096);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(282093, 0, 11, 0x80, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(81513, 0, 11, 0x80, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_dbc` WHERE `ID` = 282096;
INSERT INTO `spell_dbc` VALUES
(282096, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 99, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25357, 0, 20, 'Indulgent Disposition', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 282096 AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(282096, 0, 200, 'crit', '8004 8006 8008 8010 10466 10467 10468 25420 27624 44256 46181 49275 49276 49309 75366 980707 992707 992842 1108004 1108008 1108010 1110466 1110467 1110468 1125420 1127624 1144256 1146181 1149275 1149276 1149309 1175366 1408504 1408508 1425920', 0, 0, '', '', '', 0, '', 100, 1,
    'WCME: Frugal Disposition, the next Lesser Healing Wave is a critical heal');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (282095, 81514);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(282095, 0, 0, 0, 0, 'Frugal Disposition (talent): heal over time is the overheal share only'),
(81514, 0, 0, 0, 0, 'Frugal Disposition (Mystic Enchant 81513): heal over time is the overheal share only');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (282093, 81513) AND
    `ScriptName` = 'spell_wcme_b24b_frugal_disposition';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(282093, 'spell_wcme_b24b_frugal_disposition'),
(81513, 'spell_wcme_b24b_frugal_disposition');

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 290200 AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(290200, 0, 200, 'cast', 0, '31263 500135 500649 500650 500651 500652 502055 502056 688000 688001 688002 688003 1100133 1100143 1100145 1103140 1108400 1108401 1108402 1110148 1110149 1110150 1110151 1111366 1112505 1112522 1112523 1112524 1112525 1112526 1118809 1125306 1127070 1127132 1133938 1138692 1142832 1142833 1142890 1142891 1461366 1462505 1462522 1462523 1462524 1462525 1462526 1468809 1477132 1483938 1492890 1492891 2110040 2110156 2110157 2110158 2110159 2110160 2110161', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Precision Impact, every other Fireball, Pyroblast and Meteor copy');

DELETE FROM `spell_dbc` WHERE `ID` = 290199;
INSERT INTO `spell_dbc` VALUES
(290199, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 36, 36, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 195, 195, 195, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 760040, 2110040, 500135, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Precision Impact Meteor CDR', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

UPDATE `coa_mystic_enchant_bonus` SET `target_aura` = '83360 355160 403030 760042 760168 760169 760170 760171 760172 760173 955183 1002155 1002241 2110042 2110168 2110169 2110170 2110171 2110172 2110173 2112727 2119010 2119384 2123444 2123449 2125760 2129037 2135103 2135371 2157444 2157449'
    WHERE `enchant_spell` = 1180200 AND `effect` = 1 AND `rule` = 0;
