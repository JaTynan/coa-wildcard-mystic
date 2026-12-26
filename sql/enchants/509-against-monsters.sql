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
(300146, 0, '', 0, 'Astral Strike, monsters'),
(300146, 1, '', 0, 'Astral Strike, players'),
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
