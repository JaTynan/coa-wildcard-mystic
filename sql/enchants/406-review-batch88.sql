-- Ability review batch 88 (22 Dec 2026), group A. Paraphrased; no tooltip text.
-- 1. Druidic Storm (talent 36492, 271679): the 35% bonus to Lightning Bolt, Chain Lightning and Earth Shock also watched
--    the always-on Nature's Grace talents, so it was there from login without a Nature's Grace. It now watches the short
--    haste buffs only. Data only: live at the next start.
-- 2. Defias Gunslinger (talent 36904, 276669): the strikes that go by Sinister Strike's modifiers (Thrust, Eclipse
--    Strike, Pistol Shot and the six elemental strikes) grant Gunslinger's Strike too. Data only: live at the next start.
--    The larger bonus against monsters is code (wcme_b88a_hooks, next build).
-- 3. Disciple of the Tides (talent 36749, 274918): only direct critical heals grant the buff, not periodic ones. Data only:
--    live at the next start. The core's row is put back by 000-reset.
-- 4. Down For The Count (talent 37161, 281649): the extra strike is worked out from the damage really dealt, critical
--    strikes included, and the elemental Sprees count (spell_wcme_b88a_down_for_the_count, next build; before it, as now).
-- 5. Deter and Punish (talent 37436, 283979; Mystic Enchant 977988): during Deterrence a parried melee attack is answered
--    too, through the talent's own hidden buff 283980 (given by the next build; before it, as now).
-- 6. Divine Circle (talent 36474, 271483): the Reborn Circle of Healing (1134861 and its ranks) got the buff's bonus but
--    never used the buff up, so every further cast in its 10 sec had it too. The core's script that ends the buff is
--    now bound to that version as well; it is in the live build. Data only: live at the next start.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 274918), ('spell_proc', 281649), ('spell_proc', 283980), ('aura_link', 271679),
    ('core_script', -1134861);

UPDATE `coa_mystic_enchant_aura_link` SET `aura` = '16886 116886 285538 816886 1116886 1216886 1590195 1590197 1590198',
    `comment` = 'WCME: Druidic Storm: Lightning damage boost while the Nature''s Grace buff is active'
    WHERE `enchant_spell` = 271679 AND `grant_spell` = 271670;

-- First ranks: the action script also accepts every later rank of a listed first rank.
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 276669 AND `rule` = 1;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`,
    `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(276669, 1, '274269 274514 276631 903000 903012 903024 903036 903048 907894 1573260 1573603 1577613', 0, '', '', 100, 0,
    'cast_self', '276632', 0, 'Defias Gunslinger: strikes that use Sinister Strike''s modifiers grant it too');

DELETE FROM `spell_proc` WHERE `SpellId` IN (274918, 281649, 283980);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
-- the core's row without the periodic flag (0x40000)
(274918, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
-- melee ability hits; the Spree's strikes are triggered spells
(281649, 0, 8, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
-- melee attacks and abilities taken: hit, critical, dodged, parried, blocked or absorbed
(283980, 0, 0, 0x0, 0x0, 0x0, 0x28, 0x0, 0x0, 0x2473, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = -1134861 AND `ScriptName` = 'spell_wildcard_divine_circle_consume';
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b88a_down_for_the_count', 'spell_wcme_b88a_deter');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(281649, 'spell_wcme_b88a_down_for_the_count'),
(283980, 'spell_wcme_b88a_deter'),
(-1134861, 'spell_wildcard_divine_circle_consume');

-- Ability review batch 88 (22 Dec 2026), group B. Paraphrased; no tooltip text.
-- 1. Elemental Burst (37034, 278033): its buff (278035) halves the time between Searing Totem attacks through a class
--    flag that only the stock totem's attack carries. The CoA Searing Totem's attack (1103606 and its ranks) was never
--    sped up. The buff now also names the flag both share; everything else with that flag is instant, so it gains
--    nothing. Data only: live at the next start.
-- 2. Elemental Equilibrium (37580, 285174): it borrowed the Reborn copy (1589159). That gave the copy's smaller, shorter
--    buff (8% for 10 sec, not 10% for 14 sec), and a spell of several schools counted for one element only. It now runs
--    on its own spell with one marker per element, so a spell of several schools counts for each of them. The buff
--    itself is chosen in patch 55 group B of batch 88 (next build; before it, the copy's buff as now). The same code
--    gives the older enchant copy (983228) its own 10% buff and 16 sec limit.
-- 3. Fatal Vanguard (37028, 277990): the talent and its companion (277991) worked in Defensive Stance only, which its
--    text does not say and where the CoA Execute cannot be used at all. The limit is gone, as on Shield Mastery. The
--    six elemental Executions already had its critical strike bonus; their critical strikes now cut Concussion Blow's
--    cooldown too. Data only: live at the next start.
-- 4. Field Surgeon (37201, 281949): its buff also came from heals that healed nothing. The rule now asks that the target
--    was missing health. The enchant copy (81417) borrowed the talent and so its 5% healing; it is back on its own
--    client data (3%), with the same rule. Data only: live at the next start.
-- Faerie Swarm, Elemental Lord, Flash of Adrenaline: patch 55 only. The other three entries: no change.
-- Safe to run again: 000-reset removes owned rows first and puts the changed core rule back; this file deletes its own
-- rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 278035), ('spell_dbc', 285174), ('spell_dbc', 277990), ('spell_dbc', 277991),
    ('spell_proc', 285174), ('spell_proc', 81417), ('core_script', 285174), ('core_script', 81417);

DELETE FROM `spell_linked_spell` WHERE (`spell_trigger` = 285174 AND `spell_effect` = 1589159 AND `type` = 2)
    OR (`spell_trigger` = 81417 AND `spell_effect` = 281949 AND `type` = 2);

-- 81417: file 004's emptied copy goes, so the client's own row counts again.
DELETE FROM `spell_dbc` WHERE `ID` IN (278035, 285174, 277990, 277991, 81417);
INSERT INTO `spell_dbc` VALUES
(278035, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 28, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -51, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 108, 0, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 38, 0, 10, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1073741824, 0, 0, 0, 0, 0, 1073741824, 0, 33554432, 42838, 0, 25386, 0, 0, 'Elemental Burst', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(285174, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 4, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5899, 6429, 0, 'Elemental Equilibrium', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(277990, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 24, 24, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65142, 0, 0, 'Fatal Vanguard', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(277991, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 34, 34, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 108, 42, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7, 15, 0, 0, 0, 0, 0, 0, 277992, 0.0, 0.0, 0.0, 536870912, 0, 0, 536870912, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Fatal Vanguard', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (285174, 81417);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(285174, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 100, 0, 0),
(81417, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (285174, 81417) AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(285174, 0, 200, 'direct_damage', 4, '', 100, 0, '', '', '', '', '1589162', 0, 0,
    'WCME: Elemental Equilibrium: Fire'),
(285174, 1, 200, 'direct_damage', 16, '', 100, 0, '', '', '', '', '1589163', 0, 0,
    'WCME: Elemental Equilibrium: Frost'),
(285174, 2, 200, 'direct_damage', 8, '', 100, 0, '', '', '', '', '1589164', 0, 0,
    'WCME: Elemental Equilibrium: Nature'),
(81417, 1, 200, 'direct_heal', 0, '', 100, 0, '', '', 'target_health_before<100', '', '', 0, 0,
    'WCME: Field Surgeon (enchant copy): heals that restore health');

-- Core rule row, put back by 000-reset.
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_health_before<100' WHERE `enchant_spell` = 281949 AND
    `effect` = 1 AND `rule` = 0;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (285174, 81417) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(285174, 'spell_ascension_mystic_enchant_proc'),
(81417, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 277990 AND `rule` = 1;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(277990, 1, '913474 913475 913476 913477 913478 913479', 0, '', '', 100, 0, 'reduce_cooldown',
    '12809 22427 32588 52719 340039 982176 1112809 1122427 1132588 1152719 1212809 273955', 2000,
    'Fatal Vanguard: a critical elemental Execution takes 2 sec off Concussion Blow too');
