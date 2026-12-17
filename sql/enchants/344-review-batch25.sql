-- Ability review batch 25 (17 Dec 2026), group A: priority-2 rows. Paraphrased; no tooltip text. The scripts are C++
-- (patch 55, review batch 25 group A); these rows bind them and change the data.
-- 1. All that is Right (277746): the stock Seal of Righteousness damage spells 25742 and 21085 cannot set off procs
--    (proc-suppress attribute), which is why the talent never stacked. The three damage spells (25742, 21085 and the
--    CoA 1125742) are bound to spell_wcme_b25a_all_that_is_right, which gives a stack of 277747 when they deal damage
--    while the talent is active. The file 007 proc route (action row, spell_proc row, binding) is removed so the CoA
--    seal does not stack twice.
-- 2. Arcane Charge (282881): the impact helper 282883 now hits every enemy within 5 yards of the charge target
--    (target point, enemy area) and travels at charge speed, so it lands about when you arrive; the mana part around
--    you is unchanged. It takes 0.12 of spell power and 0.12 of attack power. Feral Charge (bear 16979, 1116979,
--    1316979 and cat 49376, 1149376, 1349376) is bound to spell_wcme_b25a_arcane_charge_feral, which casts the helper
--    on the Feral Charge target; Charge keeps its Charge Root route from files 007 and 013.
-- 3. Arcane Infusion (281654): the core's Arcane Shot rule also counts the CoA Arcane Shot ranks and only adds a stack
--    of 281655 while you have fewer than 2 (its stack limit). A new rule: Arcane Shot while you hold 2 stacks gives
--    Missile Barrage (44401) and removes 281655, which is the third stack of the description.
-- 4. Blade Vortex (285477, Mystic Enchant 986038): no longer linked to the Reborn twin 1589904 (file 004), and file
--    004's placeholder rows for both are removed so their own data (vortex 986043 and its periodic crit) is back. Both
--    proc on damaging melee spells and are bound to spell_wcme_b25a_blade_vortex: under any Blade Flurry, 20% per combo
--    point to create the vortex. The vortex 986043 takes 0.1 of attack power per tick (spell power is added by the
--    script); the twin's Blade Flurry cooldown cut and duration increase are gone. The Mystic Enchant 986038 also
--    procs on auto-attacks: one-handed swings take 2 sec off Blade Flurry's cooldown, at most once a second, and
--    986043 is bound to spell_wcme_b25a_blade_vortex_location, which puts 986038's vortex on the target's position
--    (285477's stays on the caster). 986038's own effect 2 (Blade Flurry's attack speed bonus halved) is back with its
--    client data now that the placeholder row is gone.
-- 5. Bloom (273348, and the same-shaped 1571884): bound to spell_wcme_b25a_bloom, which heals only allies with your
--    Seed of Life; 273348 then removes that seed. Mystic Enchant 852219 no longer also teaches 966753 (a single-target
--    namesake) from file 008; it still teaches 273348 from its own data.
-- Until the build with patch 55's batch 25 group A section, the binding names do not exist: the core logs them at
-- start; All that is Right gives no stacks at all (the file 007 route is removed here and the new binding is not in the
-- binary yet), Feral Charge adds no impact, Blade Vortex does nothing (only 986038's halved Blade Flurry speed is
-- live), Bloom heals as before; the Arcane Infusion rules and the Arcane Charge helper change work at once.
-- 000-reset puts the core's 281654 effect 0 rule 0 spells and conditions back. Safe to run again: 000-reset removes
-- owned spell_proc, spell_bonus_data and spell_dbc rows, every spell_wcme_ binding, WCME: rows and the teach table
-- first; this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 282883), ('spell_bonus_data', 282883),
    ('spell_bonus_data', 986043), ('spell_proc', 285477), ('spell_proc', 986038);

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 277746;
DELETE FROM `spell_proc` WHERE `SpellId` = 277746;
DELETE FROM `spell_script_names` WHERE `spell_id` = 277746 AND `ScriptName` = 'spell_wcme_enchant_action';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (25742, 21085, 1125742) AND
    `ScriptName` = 'spell_wcme_b25a_all_that_is_right';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(25742, 'spell_wcme_b25a_all_that_is_right'),
(21085, 'spell_wcme_b25a_all_that_is_right'),
(1125742, 'spell_wcme_b25a_all_that_is_right');

DELETE FROM `spell_dbc` WHERE `ID` = 282883;
INSERT INTO `spell_dbc` VALUES
(282883, 0, 0, 0, 65536, 136, 0, 65536, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 8, 0, 0, 0, 101, 0, 80, 1, 0, 0, 0, 0, 0, 0, 0, 13, 42.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 64, 0, 1, 0, 0, 2.0, 0.0, 0.0, 4, 0, 0, 0, 0, 0, 53, 22, 0, 16, 30, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 282884, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5964, 0, 63728, 0, 0, 'Arcane Charge', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Arcane Charge impact deals $s1 damage.', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.166, 0.0, 0.0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (282883, 986043);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(282883, 0.12, 0, 0.12, 0, 'Arcane Charge impact: 0.12 spell power and 0.12 attack power'),
(986043, 0, 0, 0, 0.1, 'Blade Vortex: 0.1 attack power per tick (spell power added by spell_wcme_b25a_blade_vortex)');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (16979, 1116979, 1316979, 49376, 1149376, 1349376) AND
    `ScriptName` = 'spell_wcme_b25a_arcane_charge_feral';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(16979, 'spell_wcme_b25a_arcane_charge_feral'),
(1116979, 'spell_wcme_b25a_arcane_charge_feral'),
(1316979, 'spell_wcme_b25a_arcane_charge_feral'),
(49376, 'spell_wcme_b25a_arcane_charge_feral'),
(1149376, 'spell_wcme_b25a_arcane_charge_feral'),
(1349376, 'spell_wcme_b25a_arcane_charge_feral');

UPDATE `coa_mystic_enchant_proc` SET `spells` = '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045',
    `conditions` = 'stacks:281655<2' WHERE `enchant_spell` = 281654 AND `effect` = 0 AND `rule` = 0;
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 281654 AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(281654, 0, 200, 'cast', 0, '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045',
    100, 0, '', '', 'stacks:281655>=2', '281655', '44401', 0, 0,
    'WCME: Arcane Infusion, Arcane Shot at 2 stacks gives Missile Barrage and uses the stacks');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (285477, 986038) AND `spell_effect` = 1589904 AND `type` = 2;
DELETE FROM `spell_dbc` WHERE `ID` IN (285477, 986038);
DELETE FROM `spell_proc` WHERE `SpellId` IN (285477, 986038);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(285477, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(986038, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (285477, 986038) AND `ScriptName` = 'spell_wcme_b25a_blade_vortex';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(285477, 'spell_wcme_b25a_blade_vortex'),
(986038, 'spell_wcme_b25a_blade_vortex');
DELETE FROM `spell_script_names` WHERE `spell_id` = 986043 AND `ScriptName` = 'spell_wcme_b25a_blade_vortex_location';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(986043, 'spell_wcme_b25a_blade_vortex_location');

DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 852219 AND `taught_spell` = 966753;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (273348, 1571884) AND `ScriptName` = 'spell_wcme_b25a_bloom';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(273348, 'spell_wcme_b25a_bloom'),
(1571884, 'spell_wcme_b25a_bloom');

-- Ability review batch 25 (17 Dec 2026), group B: priority-2 rows. Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 25 group B); these rows bind it and give it data.
-- 1. Chilling Blows (talent 281535, also its Mystic Enchant 1693086): no rows. The C++ makes each Frostbrand Attack hit
--    add 0.3 sec to the player's Deep Freeze on the target, or take 1.5 sec (281537's amount) off Deep Freeze's
--    cooldown when the target is a creature permanently immune to stuns (template immunity or an Ascension boss). The
--    attack-speed buff on Deep Freeze damage stays file 007's action.
-- 2. Counterpoise (talent 282348, Mystic Enchants 1693374, 728 (84524) and 1236090 (1582736)): all three auras are
--    bound to spell_wcme_b25b_counterpoise, which keeps melee haste (84525) on the player above half rage and melee
--    crit (84526) at or below half, one at a time. 282348 and 84524 no longer pull in 1582736 (file 001's twin link,
--    which cast hidden copies of both buffs with no rage test): the rows are deleted here.
-- 3. Dark Surgeon (talent 274209, also its Mystic Enchant 1692687): the C++ applies Surgical Treatment (274204, heal
--    over time on allies within 40 yards) when a Rogue finishing move lands on its target, one stack per combo point,
--    added to stacks already there and capped at 5. 274204 now stacks
--    to 5 (the client row otherwise) and takes 0.1065 of spell power and of attack power per tick per stack. The
--    Premeditation bonus point already reached 14183 through SpellAffect.dbc; two rows below extend it to the other
--    Premeditation copies (1114183, 1214183). Usable out of stealth is the spell's own ignore-stealth effect. The twin
--    link to 1573136 (file 003: Backstab and Mutilate gave a Circle of Healing buff, not in this tooltip) is deleted.
-- 4. Deadly Instinct (buff 272361 of talent 272362, also its Mystic Enchant 1692575): the buff's two modifiers use
--    kinds the core ignores, so two bonus rules give the damage instead: 35% (the buff's effect 1) on Counterattack
--    and Mongoose Bite for every target, plus 15 more on monsters (50% in all, the buff's effect 0). The buff now has
--    5 charges, each spent by Counterattack or Mongoose Bite damage after the hit (spell_wcme_b25b_deadly_instinct
--    keeps the other spells that share their class flags, such as Wyrm Bite, from spending one). The rules list only
--    the Counterattack and Mongoose Bite spells a Hero can get. 983802 is Savage Blade 983797's own buff, not a copy.
-- 5. Divine Charge (280260): bound to spell_wcme_b25b_divine_charge, which puts every player it reaches (you and your
--    party) who is outdoors on the steed (280262: mount and speed) with the trample (280261: Divine Trample 280263
--    every 0.5 sec) while it lasts; 280262 is bound to spell_wcme_b25b_divine_charge_steed, which ends the trample
--    when the rider leaves the steed. Divine Trample takes 0.05 of spell power and of attack power. Mystic Enchant
--    850090 no longer also teaches 280262 (file 008): the core already teaches 280260, which now works
--    (taught-spell doubles option 1).
-- Until the build with patch 55's batch 25 group B section, the binding names do not exist: the core logs them at
-- start, Counterpoise gives neither buff (its twin link is removed here), Divine Charge does nothing but its dummy
-- aura, Dark Surgeon and Chilling Blows do nothing new, and Deadly Instinct's charges can also be spent by abilities
-- sharing its class flags. The Premeditation rows and the bonus rules need no build.
-- Safe to run again: 000-reset removes owned spell_proc, spell_bonus_data and spell_dbc rows, every spell_wcme_
-- binding, every WCME: rule and link and every wcme_spellaffect_dbc row first; this file deletes its own rows before
-- inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 274204), ('spell_bonus_data', 274204),
    ('spell_bonus_data', 280263), ('spell_proc', 272361);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (282348, 84524) AND `spell_effect` = 1582736 AND `type` = 2;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (282348, 84524, 1582736) AND
    `ScriptName` = 'spell_wcme_b25b_counterpoise';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(282348, 'spell_wcme_b25b_counterpoise'),
(84524, 'spell_wcme_b25b_counterpoise'),
(1582736, 'spell_wcme_b25b_counterpoise');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 274209 AND `spell_effect` = 1573136 AND `type` = 2;
DELETE FROM `spell_dbc` WHERE `ID` = 274204;
INSERT INTO `spell_dbc` VALUES
(274204, 0, 1, 0, 65536, 0, 1611137024, 640, 1048576, 512, 67108864, 0, 2, 32768, 1207959552, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 80, 20, 0, 32, 0, 0, 0, 0, 0, 5, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 1.7999999523162842, 0.0, 0.0, 49, 0, -1, 0, 0, 0, 30, 1, 0, 0, 0, 0, 23, 23, 0, 8, 0, 0, 1000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, -3, 0, 0, 0, 0, 0, 276953, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 14438, 0, 0, 'Surgical Treatment', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 5, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.30149999260902405, 0.0, 0.0, 0, 0);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (274204, 280263);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(274204, 0, 0.1065, 0, 0.1065, 'Dark Surgeon: Surgical Treatment, spell power and attack power per tick'),
(280263, 0.05, 0, 0.05, 0, 'Divine Charge: Divine Trample, spell power and attack power per hit');
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (962201, 962202);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(962201, 274209, 1114183),
(962202, 274209, 1214183);

DELETE FROM `spell_proc` WHERE `SpellId` = 272361;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272361, 0, 9, 0x0, 0x80000, 0x2000000, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 5);
DELETE FROM `spell_script_names` WHERE `spell_id` = 272361 AND `ScriptName` = 'spell_wcme_b25b_deadly_instinct';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(272361, 'spell_wcme_b25b_deadly_instinct');
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 272361 AND `rule` IN (200, 201);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(272361, 1, 200, 'damage', '1495 1496 14269 14270 14271 14279 19306 19308 20909 20910 27067 36916 48998 48999 53339 700036 901003 901004 1101495 1114269 1114270 1114271 1119306 1120909 1120910 1127067 1136916 1148998 1148999 1153339 1219306 3001495', 0, 0, '', '', '', 0, '', 0, 1,
    'WCME: Deadly Instinct, Counterattack and Mongoose Bite deal the buff''s effect 1 percent more'),
(272361, 0, 201, 'damage', '1495 1496 14269 14270 14271 14279 19306 19308 20909 20910 27067 36916 48998 48999 53339 700036 901003 901004 1101495 1114269 1114270 1114271 1119306 1120909 1120910 1127067 1136916 1148998 1148999 1153339 1219306 3001495', 0, 0, '', '', '', 0, 'target_monster', 15, 1,
    'WCME: Deadly Instinct, 15 more on monsters (50 in all, the buff''s effect 0)');

DELETE FROM `spell_script_names` WHERE (`spell_id` = 280260 AND `ScriptName` = 'spell_wcme_b25b_divine_charge') OR
    (`spell_id` = 280262 AND `ScriptName` = 'spell_wcme_b25b_divine_charge_steed');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280260, 'spell_wcme_b25b_divine_charge'),
(280262, 'spell_wcme_b25b_divine_charge_steed');
DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 850090 AND `taught_spell` = 280262;
