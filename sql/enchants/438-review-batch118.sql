-- Ability review batch 118 (23 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 118, group A (23 Dec 2026): Crusader's Hammer, Daring Escape, Dark Iron Land Mine, Dark Reclamation,
-- Dark Transfusion and Deadly Bite. Paraphrased; no tooltip text.
-- 1. Crusader's Hammer (286212) works, but the two Mystic Enchants that reward a Hammer of Justice stun did nothing:
--    Be Still and Die (982101, Execute) and Hammer of Penance (982102, Penance). Both now raise that damage against a
--    target with your Hammer of Justice, or Crusader's Hammer, on it. Live at the next start.
-- 2. Daring Escape (289263): ranged attacks missed only 60% of the time; all of them miss with the build (patch 55).
-- 3. Dark Iron Land Mine (282942, 92420) uses the Explosive Trap modifiers, and Stroll to Boom (982076) did nothing: it
--    now raises Explosive Trap and mine damage against targets in your Frost Trap. Live at the next start.
-- 4. Dark Reclamation (281471) and Soul Void (277143): the renamed Drain Soul versions count with the build (patch 55).
-- 5. Dark Transfusion (274210, 274215 to 274222): damage gains 30.8% of spell power and 30.8% of attack power (it was
--    16.1% of spell power); the heal gains 10.8% of bonus healing and 10.8% of attack power on every rank (rank 1 had
--    30.3% of bonus healing, ranks 2 to 9 nothing). The six Mystic Enchants that list Holy Nova by id reach it and the
--    Dark Surgeon's version (978640, 978641). Live at the next start. With the build (patch 55): six allies at most on
--    rank 9, and all ranks heal the most injured first; the combo point goes to your target within 30 yards.
--    Holy Flare (982067) did nothing, for Holy Nova either: it now raises both against targets in your Flare. Next start.
-- 6. Deadly Bite (272353): Savage Blade as the Legendary teaches it (983797) is a ranged attack and was not counted,
--    nor were hits that another ability triggers. Both count. Live at the next start. This replaces the row of files 015
--    and 017.
-- Safe to run again: 000-reset removes the owned rows, the WCME: rules and the wcme_ rows first, and this file deletes
-- its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 274210),
('spell_bonus_data', 274215),
('spell_bonus_data', 274216),
('spell_bonus_data', 274217),
('spell_bonus_data', 274218),
('spell_bonus_data', 274219),
('spell_bonus_data', 274220),
('spell_bonus_data', 274221),
('spell_bonus_data', 274222),
('spell_bonus_data', 274213),
('spell_bonus_data', 274223),
('spell_bonus_data', 274224),
('spell_bonus_data', 274225),
('spell_bonus_data', 274226),
('spell_bonus_data', 274227),
('spell_bonus_data', 274228),
('spell_bonus_data', 274229),
('spell_bonus_data', 274230),
('spell_proc', 272353);

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` IN (982101, 982102, 982076, 982067) AND `effect` = 0 AND `rule` = 230;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(982101, 0, 230, 'damage', '', 0, 1, '',
    '853 5588 5589 10308 1100853 1105588 1105589 1110308 286212 1590805 92577 977953 283959 1586113',
    '', 0, '', 0, 1,
    'WCME: Be Still and Die: Execute on a target with your Hammer of Justice'),
(982102, 0, 230, 'damage', '', 0, 1, '',
    '853 5588 5589 10308 1100853 1105588 1105589 1110308 286212 1590805 92577 977953 283959 1586113',
    '', 0, '', 0, 1,
    'WCME: Hammer of Penance: Penance on a target with your Hammer of Justice'),
(982076, 0, 230, 'damage', '', 0, 1, '',
    '13810 1113810',
    '', 0, '', 0, 1,
    'WCME: Stroll to Boom: Explosive Trap on a target in your Frost Trap'),
(982067, 0, 230, 'damage', '', 0, 1, '',
    '1543 1101543',
    '', 0, '', 0, 1,
    'WCME: Holy Flare: Holy Nova and Dark Transfusion on a target in your Flare');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (274210, 274215, 274216, 274217, 274218, 274219, 274220, 274221, 274222,
    274213, 274223, 274224, 274225, 274226, 274227, 274228, 274229, 274230);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(274210, 0.308, 0, 0.308, 0, 'WCME: Dark Transfusion damage (review batch 118)'),
(274215, 0.308, 0, 0.308, 0, 'WCME: Dark Transfusion damage (review batch 118)'),
(274216, 0.308, 0, 0.308, 0, 'WCME: Dark Transfusion damage (review batch 118)'),
(274217, 0.308, 0, 0.308, 0, 'WCME: Dark Transfusion damage (review batch 118)'),
(274218, 0.308, 0, 0.308, 0, 'WCME: Dark Transfusion damage (review batch 118)'),
(274219, 0.308, 0, 0.308, 0, 'WCME: Dark Transfusion damage (review batch 118)'),
(274220, 0.308, 0, 0.308, 0, 'WCME: Dark Transfusion damage (review batch 118)'),
(274221, 0.308, 0, 0.308, 0, 'WCME: Dark Transfusion damage (review batch 118)'),
(274222, 0.308, 0, 0.308, 0, 'WCME: Dark Transfusion damage (review batch 118)'),
(274213, 0.108, 0, 0.108, 0, 'WCME: Dark Transfusion heal (review batch 118)'),
(274223, 0.108, 0, 0.108, 0, 'WCME: Dark Transfusion heal (review batch 118)'),
(274224, 0.108, 0, 0.108, 0, 'WCME: Dark Transfusion heal (review batch 118)'),
(274225, 0.108, 0, 0.108, 0, 'WCME: Dark Transfusion heal (review batch 118)'),
(274226, 0.108, 0, 0.108, 0, 'WCME: Dark Transfusion heal (review batch 118)'),
(274227, 0.108, 0, 0.108, 0, 'WCME: Dark Transfusion heal (review batch 118)'),
(274228, 0.108, 0, 0.108, 0, 'WCME: Dark Transfusion heal (review batch 118)'),
(274229, 0.108, 0, 0.108, 0, 'WCME: Dark Transfusion heal (review batch 118)'),
(274230, 0.108, 0, 0.108, 0, 'WCME: Dark Transfusion heal (review batch 118)');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 983880 AND 983999;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(983880, 94018, 274210),
(983881, 94018, 274215),
(983882, 94018, 274216),
(983883, 94018, 274217),
(983884, 94018, 274218),
(983885, 94018, 274219),
(983886, 94018, 274220),
(983887, 94018, 274221),
(983888, 94018, 274222),
(983889, 94018, 274213),
(983890, 94018, 274223),
(983891, 94018, 274224),
(983892, 94018, 274225),
(983893, 94018, 274226),
(983894, 94018, 274227),
(983895, 94018, 274228),
(983896, 94018, 274229),
(983897, 94018, 274230),
(983898, 94018, 978640),
(983899, 94018, 978641),
(983900, 94023, 274210),
(983901, 94023, 274215),
(983902, 94023, 274216),
(983903, 94023, 274217),
(983904, 94023, 274218),
(983905, 94023, 274219),
(983906, 94023, 274220),
(983907, 94023, 274221),
(983908, 94023, 274222),
(983909, 94023, 274213),
(983910, 94023, 274223),
(983911, 94023, 274224),
(983912, 94023, 274225),
(983913, 94023, 274226),
(983914, 94023, 274227),
(983915, 94023, 274228),
(983916, 94023, 274229),
(983917, 94023, 274230),
(983918, 94023, 978640),
(983919, 94023, 978641),
(983920, 94029, 274210),
(983921, 94029, 274215),
(983922, 94029, 274216),
(983923, 94029, 274217),
(983924, 94029, 274218),
(983925, 94029, 274219),
(983926, 94029, 274220),
(983927, 94029, 274221),
(983928, 94029, 274222),
(983929, 94029, 274213),
(983930, 94029, 274223),
(983931, 94029, 274224),
(983932, 94029, 274225),
(983933, 94029, 274226),
(983934, 94029, 274227),
(983935, 94029, 274228),
(983936, 94029, 274229),
(983937, 94029, 274230),
(983938, 94029, 978640),
(983939, 94029, 978641),
(983940, 94030, 274210),
(983941, 94030, 274215),
(983942, 94030, 274216),
(983943, 94030, 274217),
(983944, 94030, 274218),
(983945, 94030, 274219),
(983946, 94030, 274220),
(983947, 94030, 274221),
(983948, 94030, 274222),
(983949, 94030, 274213),
(983950, 94030, 274223),
(983951, 94030, 274224),
(983952, 94030, 274225),
(983953, 94030, 274226),
(983954, 94030, 274227),
(983955, 94030, 274228),
(983956, 94030, 274229),
(983957, 94030, 274230),
(983958, 94030, 978640),
(983959, 94030, 978641),
(983960, 94031, 274210),
(983961, 94031, 274215),
(983962, 94031, 274216),
(983963, 94031, 274217),
(983964, 94031, 274218),
(983965, 94031, 274219),
(983966, 94031, 274220),
(983967, 94031, 274221),
(983968, 94031, 274222),
(983969, 94031, 274213),
(983970, 94031, 274223),
(983971, 94031, 274224),
(983972, 94031, 274225),
(983973, 94031, 274226),
(983974, 94031, 274227),
(983975, 94031, 274228),
(983976, 94031, 274229),
(983977, 94031, 274230),
(983978, 94031, 978640),
(983979, 94031, 978641),
(983980, 94038, 274210),
(983981, 94038, 274215),
(983982, 94038, 274216),
(983983, 94038, 274217),
(983984, 94038, 274218),
(983985, 94038, 274219),
(983986, 94038, 274220),
(983987, 94038, 274221),
(983988, 94038, 274222),
(983989, 94038, 274213),
(983990, 94038, 274223),
(983991, 94038, 274224),
(983992, 94038, 274225),
(983993, 94038, 274226),
(983994, 94038, 274227),
(983995, 94038, 274228),
(983996, 94038, 274229),
(983997, 94038, 274230),
(983998, 94038, 978640),
(983999, 94038, 978641);

DELETE FROM `spell_proc` WHERE `SpellId` = 272353;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272353, 0, 0, 0, 0, 0, 272, 1, 2, 0, 2, 0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_wcme\_%' AND `spell_id` IN (274212, 274213, 274223, 274224, 274225, 274226, 274227, 274228,
    274229, 274230);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(274212, 'spell_wcme_transfusion_combo'),
(274213, 'spell_wcme_dark_transfusion_heal'),
(274223, 'spell_wcme_dark_transfusion_heal'),
(274224, 'spell_wcme_dark_transfusion_heal'),
(274225, 'spell_wcme_dark_transfusion_heal'),
(274226, 'spell_wcme_dark_transfusion_heal'),
(274227, 'spell_wcme_dark_transfusion_heal'),
(274228, 'spell_wcme_dark_transfusion_heal'),
(274229, 'spell_wcme_dark_transfusion_heal'),
(274230, 'spell_wcme_dark_transfusion_heal');

-- Part B
-- Ability review batch 118, group B (23 Dec 2026): ten abilities, Death Mark to Dominant Word: Shield. Paraphrased;
-- no tooltip text.
-- 1. Death Mark (283169, twin 814184): marking a stealthed target no longer breaks its stealth, as Premeditation
--    (14183).
-- 2. Death's Advance (288817) and Divine Efficiency (283555): checked, they work; nothing here.
-- 3. Defense of Thundarian. The enchant 285753 missed the off-hand Stormstrike and the abilities that count as
--    Stormstrike (Voltaic Bite, Wind Strike, Lightning Blade): rule 220 adds them. The Epic 997119 had no rule at
--    all: Windfury now gives Cloaked in Wind (997467) and strikes up to 5 creatures nearby (997468, 40% extra
--    threat), and Thunder Clap (or Smash) damage to a creature gives Thundarian's Fury (997466), which raises the next
--    Windfury's damage to creatures by 50% and then empowers Cloaked in Wind (901160). The empowered physical part
--    raised damage taken by 2%; it lowers it now. 997488 lasts 300 ms, so both strikes of a Windfury get the bonus
--    before Fury is taken off.
-- 4. Demonic Burst: the Epic 954649 had no rule. Demonic Leap now sends out its Blast Wave (954650, with the power
--    shares of the other Demonic Burst) and gives Bursting Power (954654). A leap that fires twice counts once.
-- 5. Demonic Mind: 1586069 and 978704 lacked the 10% healing cut that 283942 has; none can be cast in a stance or
--    form.
-- 6. Divine Dash (284937): its heal over time (284938, twin 1588493) got nothing from spell power; it adds 22.56% a
--    tick.
-- 7. Divine Reset (277920): see file 145, changed in the same batch.
-- 8. Dominant Word: Shield, the Legendary (81472): its own effect. 881472 is its extra shield: no mechanic, no class
--    flags and no category, so Weakened Soul and the Power Word: Shield bonuses do not touch it. File 003 no longer
--    links the Epic 270561.
-- Live at the next start: 1, 3, 4, 6, 7 and the spells of 5. Needs the build (patch 55): Demonic Mind ending in a
-- stance, a form or with another Mind; Destabilize Time keeping its stacks; Icy Penance, Glacial Fire and the other
-- copies counting for 270561; all of 81472, which does nothing between this file and the build.
-- Safe to run again: 000-reset removes owned rows and WCME: rules, links and conditions first; this file deletes its
-- own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 881472),
('spell_dbc', 901160),
('spell_dbc', 997488),
('spell_proc', 954649),
('spell_proc', 997119),
('spell_proc', 997466),
('spell_bonus_data', 284938),
('spell_bonus_data', 954650),
('spell_bonus_data', 1588493),
('spell_threat', 997468),
('spell_custom_attr', 283169),
('spell_custom_attr', 814184),
('core_script', 997119),
('core_script', 997466);

DELETE FROM `spell_custom_attr` WHERE `spell_id` IN (283169, 814184);
INSERT INTO `spell_custom_attr` (`spell_id`, `attributes`) VALUES (283169, 64), (814184, 64);

DELETE FROM `spell_dbc` WHERE `ID` IN (881472, 901160, 997488);
INSERT INTO `spell_dbc` VALUES
(997488, 0, 0, 0, 262528, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 80, 1, 0, 593, 3, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18103, 18103, 0, 'Thundarian''s Fury Removal', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(901160, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.20000000298023224, 0.0, 0.0, -1, -3, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 22, 87, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 126, 1, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21636, 0, 0, 'Empowered Cloaked in Wind', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(881472, 0, 1, 0, 329728, 0, 1076363264, 536870912, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 8, 0, 0, 0, 101, 0, 0, 0, 0, 28, 0, 0, 0, 0, 0, 5, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 199, 0, -1, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 784, 0, 27311, 0, 0, 'Dominant Word: Shield', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 1, 1, 0, 0.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (954649, 997119, 997466);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(954649, 0, 0, 0, 0, 0, 87312, 7, 4, 0, 0, 0, 0, 100, 0, 0),
(997119, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 100, 0, 0),
(997466, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (997119, 997466) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `spell_id` = 954649 AND `ScriptName` = 'spell_wcme_enchant_action';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (283942, 978704, 1586069) AND `ScriptName` = 'spell_wcme_b45f_frozen_mind';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(997119, 'spell_ascension_mystic_enchant_proc'),
(997466, 'spell_ascension_mystic_enchant_proc'),
(954649, 'spell_wcme_enchant_action'),
(283942, 'spell_wcme_b45f_frozen_mind'),
(978704, 'spell_wcme_b45f_frozen_mind'),
(1586069, 'spell_wcme_b45f_frozen_mind');

DELETE FROM `coa_mystic_enchant_proc` WHERE (`enchant_spell` = 285753 AND `rule` = 220) OR `enchant_spell` IN (997119, 997466);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(285753, 0, 220, 'damage', 0, '32176 32875 32876 32877 32878 32879 32880 32881 901606 92830 93696 93697 93698 93699 93700 93701 93702 277107 277115 277116 277117 277118 277119 277120 277121 1578615 274827 274838 274839 274840 274841 274842 274843 274844 978946 979927 979928 979929 979930 979931 979932 979933 1574116 274828 274845 274846 274847 274848 274849 274850 274851 978947 979934 979935 979936 979937 979938 979939 979940 1574117 275037 984737 275051 978840 979913 979914 979915 979916 979917 979918 979919 1574534', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Defense of Thundarian, off-hand Stormstrike and the abilities that count as Stormstrike'),
(997119, 0, 220, 'damage', 0, '28 25504 33750 285755 1125504 1133750', 100, 0, '', '', '', '', '997467', 0, 0,
    'WCME: Defense of Thundarian (Epic), Windfury gives Cloaked in Wind'),
(997119, 0, 221, 'damage', 0, '6343 8198 8204 8205 11580 11581 13532 25264 47501 47502 498754 965956 982198 1106343 1108198 1108204 1108205 1111580 1111581 1113532 1125264 1147501 1147502 '
    '907380 907381 907382 907383 907384 907385 907386 907387 907388 907400 907401 907402 907403 907404 '
    '907405 907406 907407 907408 907420 907421 907422 907423 907424 907425 907426 907427 907428 907440 '
    '907441 907442 907443 907444 907445 907446 907447 907448 907460 907461 907462 907463 907464 907465 '
    '907466 907467 907468 907480 907481 907482 907483 907484 907485 907486 907487 907488 1578542 1578543 '
    '1578544 1578545 1578546 1578547 1578548 1578549 1578550', 100, 0, '', '', 'target_not_player', '', '997466', 0, 0,
    'WCME: Defense of Thundarian (Epic), Thunder Clap or a Smash on a creature gives Thundarian''s Fury'),
(997466, 2, 220, 'damage', 0, '28 25504 33750 285755 1125504 1133750', 100, 0, '', '', 'stacks:997488<1', '', '', 0, 0,
    'WCME: Thundarian''s Fury is used by the next Windfury');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 997466;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(997466, 0, 220, 'damage', '28 25504 33750 285755 1125504 1133750', 0, 0, '', '', '', 0, 'target_monster', 50, 1,
    'WCME: Thundarian''s Fury, Windfury deals 50 percent more to creatures');

DELETE FROM `spell_linked_spell` WHERE (`spell_trigger` = 997467 AND `spell_effect` = 997468) OR
    (`spell_trigger` = 997488 AND `spell_effect` = 901160) OR (`spell_trigger` = -997488 AND `spell_effect` = -997466) OR
    (`spell_trigger` = 1586069 AND `spell_effect` = 1586070) OR (`spell_trigger` = 978704 AND `spell_effect` = 283943);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(997467, 997468, 0, 'WCME: Defense of Thundarian (Epic), the strike on nearby creatures'),
(997488, 901160, 0, 'WCME: Thundarian''s Fury used up empowers Cloaked in Wind'),
(-997488, -997466, 0, 'WCME: Thundarian''s Fury is used up'),
(1586069, 1586070, 2, 'WCME: Demonic Mind applies its healing drawback companion'),
(978704, 283943, 2, 'WCME: Demonic Mind applies its healing drawback companion');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 997468;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 3, 997468, 0, 0, 31, 0, 3, 0, 0, 0, 0, 0, '', 'WCME: Defense of Thundarian strikes creatures only');

DELETE FROM `spell_threat` WHERE `entry` = 997468;
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES (997468, 0, 1.4, 0);

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 954649;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(954649, 0, '954521 2304521', 0, '', '', 100, 1500, 'cast_self', '954650 954654', 0,
    'Demonic Burst (Epic): Demonic Leap sends out a Blast Wave and gives Bursting Power');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (284938, 954650, 1588493);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(284938, 0, 0.2256, 0, 0, 'WCME: Divine Dash'),
(954650, 0.111, 0, 0.0722, 0, 'WCME: Demonic Burst (Epic) Blast Wave'),
(1588493, 0, 0.2256, 0, 0, 'WCME: Divine Dash (twin)');
