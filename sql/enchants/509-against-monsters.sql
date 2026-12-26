-- "More damage against monsters" and "against players" (26 Dec 2026). The client's spell modifier types 38 and 36 have no
-- place in the server's modifier table, so a buff that uses them did nothing unless a script or a bonus rule added it.
-- wcme_against_bonus names the buffs whose own amounts count: read at server start by the build with
-- patches/H2-against-monsters.ps1, ignored by older servers. An empty spell list means the buff's own class mask;
-- used_up_ms ends a "your next ..." buff that long after the cast, for abilities that hit several targets.
-- Only buffs that nothing else adds belong here, or they count twice (Dusk Blade 901111, Frozen Chaos 980675,
-- Seismic Pressure 289194, Unseen Assassin 277451, Shadow Visions 965902 and Predator's Wrath 977804 have scripts).
-- With it: Divine Wrath and Elemental Rage are used up by the spell they strengthen, and Winds of Steel builds and ends
-- as its text says (30% from physical melee abilities, 10% from auto attacks, 12% a stack with Titan's Grip, used up by
-- Steel Wind).
-- Safe to run again. Replayed on the test server, not tested in game.
DELETE FROM `wcme_against_bonus`;
INSERT INTO `wcme_against_bonus` (`spell`, `effect`, `spells`, `used_up_ms`, `comment`) VALUES
(902127, 1, '', 0, 'Druidic Overload, monsters'),
(902127, 2, '', 0, 'Druidic Overload, players'),
(979737, 0, '', 0, 'Divine Wrath, monsters'),
(979737, 1, '', 0, 'Divine Wrath, players'),
(983643, 0, '983641 983642 1589621 1589624', 500, 'Winds of Steel, monsters'),
(983643, 1, '983641 983642 1589621 1589624', 0, 'Winds of Steel, players'),
(983645, 0, '983641 983642 1589621 1589624', 500, 'Winds of Steel with Titans Grip, monsters'),
(983645, 1, '983641 983642 1589621 1589624', 0, 'Winds of Steel with Titans Grip, players'),
(984162, 0, '', 0, 'Rising Chaos, monsters'),
(985349, 0, '', 0, 'Elemental Rage, monsters');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 979737), ('spell_proc', 985349), ('spell_proc', 983640), ('core_script', 983640);

DELETE FROM `spell_proc` WHERE `SpellId` IN (979737, 985349, 983640);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(979737, 0, 6, 0x100080, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(985349, 0, 11, 0x0, 0x0, 0x20000000, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(983640, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 983640 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983640, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 983640;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(983640, 1, 0, 'damage', 1, '', 30, 100, '', '', 'melee_ability stacks:46917=0', '', '983643', 0, 0,
    'WCME: Steel Wind: physical melee abilities build Winds of Steel'),
(983640, 1, 1, 'auto_attack', 0, '', 10, 100, '', '', 'stacks:46917=0', '', '983643', 0, 0,
    'WCME: Steel Wind: auto attacks build Winds of Steel'),
(983640, 2, 0, 'damage', 1, '', 30, 100, '46917', '', 'melee_ability', '', '983645', 0, 0,
    'WCME: Steel Wind with Titan''s Grip: physical melee abilities build Winds of Steel'),
(983640, 2, 1, 'auto_attack', 0, '', 10, 100, '46917', '', '', '', '983645', 0, 0,
    'WCME: Steel Wind with Titan''s Grip: auto attacks build Winds of Steel');

-- The Steel Wind this enchant teaches (1589621) needs a marker for ten stacks (285355) that nothing gave, so it could
-- never be cast. The marker is up while Winds of Steel has ten stacks or more, checked at each hit.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('core_script', 1194976), ('spell_dbc', 1194976), ('spell_proc', 1194976);

DELETE FROM `spell_dbc` WHERE `ID` IN (1194976);
INSERT INTO `spell_dbc` VALUES
(1194976, 0, 0, 0, 2147484112, 0, 1073741824, 67108864, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 50, 50, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 4, 4, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6022, 0, 0, 'Steel Wind', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN
    (1194976);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1194976, 0, 0, 0x0, 0x0, 0x0, 0x55554, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_ascension_mystic_enchant_proc' AND `spell_id` IN
    (1194976);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1194976, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN
    (1194976);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1194976, 0, 0, 'damage', 0, '', 100, 0, '', '', 'stacks:983643>=10', '',
    '285355', 0, 0, 'WCME: Steel Wind: ten stacks allow a Steel Wind'),
(1194976, 0, 1, 'auto_attack', 0, '', 100, 0, '', '', 'stacks:983643>=10', '',
    '285355', 0, 0, 'WCME: Steel Wind: ten stacks allow a Steel Wind'),
(1194976, 1, 0, 'damage', 0, '', 100, 0, '', '', 'stacks:983645>=10', '',
    '285355', 0, 0, 'WCME: Steel Wind with Titan''s Grip: ten stacks allow a Steel Wind'),
(1194976, 1, 1, 'auto_attack', 0, '', 100, 0, '', '', 'stacks:983645>=10', '',
    '285355', 0, 0, 'WCME: Steel Wind with Titan''s Grip: ten stacks allow a Steel Wind'),
(1194976, 2, 0, 'damage', 0, '', 100, 0, '285355', '', 'stacks:983643<10 stacks:983645<10', '285355',
    '', 0, 0, 'WCME: Steel Wind: not with fewer than ten stacks'),
(1194976, 2, 1, 'auto_attack', 0, '', 100, 0, '285355', '', 'stacks:983643<10 stacks:983645<10', '285355',
    '', 0, 0, 'WCME: Steel Wind: not with fewer than ten stacks');

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_effect` IN
    (1194976, -285355, -285355);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(983640, 1194976, 2, 'WCME: Steel Wind: ten stacks of Winds of Steel allow a Steel Wind'),
(-983643, -285355, 0, 'WCME: Steel Wind: not without Winds of Steel'),
(-983645, -285355, 0, 'WCME: Steel Wind: not without Winds of Steel');
