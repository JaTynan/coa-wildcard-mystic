-- Ability review batch 48 (20 Dec 2026), group K: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 48 group K section).
-- 1. Hydricles (ability 37546, 284854-284870; Mystic Enchants 852391 and 982725): the bolt takes the text's 0.4285 of
--    spell power and 0.278525 of attack power on every rank (spell_bonus_data, first rank covers the chain). With the
--    build, gaining Fingers of Frost (any of its auras; one charge per gain) gives back a charge of the Hydricles
--    you know. The Epic copy (982725) now teaches the Hydricles its own card shows and its data names (982726-982741:
--    cleaves to 3 more targets and needs a Fingers of Frost stack), not its unofferable twin's 1588304 (row changed in
--    file 006); with the build casting it uses up every Fingers of Frost stack.
-- 2. In the Zone (talent 37422, 283889; Mystic Enchants 1693234 and 3746): rule 200 lets the CoA Unfair Advantage
--    hits (1151675, 1151677) grant the shield too, on the core rule's shared 4 sec cooldown. The Epic copy (977896)
--    had no proc row or binding. Its proc row here disables every effect, so before the build it stays inert; with
--    the build its script (spell_wcme_b48k_in_the_zone_epic) grants its shield (977897) from Unfair Advantage hits at
--    most once every 4 sec, tripled while a Ghostly Strike buff is up. With the build the talent's shield adds 10% of
--    attack power.
-- 3. Inescapable Roots (talent 37447, 284057; Mystic Enchant 978749): with the build your Entangling Roots (every
--    stock and CoA rank, Nature's Grasp's roots) lock the target for half the root's duration (284058 or 978750):
--    it cannot use its own spells that would free it, and a shapeshift no longer drops your roots (snares still go).
--    Damage counts double toward breaking the roots.
-- 4. Infused Shot (talent 37457, 284139; Mystic Enchant 1692984): the talent had no proc row and fired on any
--    offensive spell; now only offensive Arcane spells you cast grant a stack (284141). The buff's own mana part
--    (effect 1) is kept from firing. With the build the damage bonus reaches only Arcane Shot (stock and CoA ranks;
--    before it, the buff's class mask also raises Oil Dipped Arrow, Blooming Shot, Flame Shot and Assassinate, which
--    never use it up), and only an Arcane Shot hit uses up all stacks and costs 5% of base mana per stack.
-- 5. Into Darkness (ability 37423, 283896; Mystic Enchants 852355 and 977899): using it (and the Epic's 926889)
--    removes your invulnerabilities (core script spell_wcme_strip_invulnerability). With the build its stealth buff
--    absorbs all periodic damage for its 10 sec, Preparation no longer resets the Epic's Into Darkness, and the
--    Epic's Into Darkness cannot be used under the High Risk ruleset.
-- The rule's comment starts WCME:; the spell_proc and spell_bonus_data rows are owned. No core row is changed. Safe
-- to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 284139), ('spell_proc', 284141),
    ('spell_proc', 977896), ('spell_bonus_data', 284854);

DELETE FROM `spell_proc` WHERE `SpellId` IN (284139, 284141, 977896);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(284139, 64, 0, 0x0, 0x0, 0x0, 0x11000, 0x7, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(284141, 0, 9, 0x800, 0x0, 0x0, 0x100, 0x1, 0x2, 0x0, 0x0, 0x2, 0, 100, 0, 0),
(977896, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x2, 0x0, 0x2, 0x7, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 284854;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(284854, 0.4285, 0, 0.278525, 0, 'Hydricles: the text''s spell and attack power share, every rank');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (283889, 977896) AND
    `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(283889, 0, 200, 'damage', 0, '1151675 1151677', 100, 4000, '', '', '', '', '', 0, 0,
    'WCME: In the Zone: the CoA Unfair Advantage hits grant the shield too');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (339, 1062, 5195, 5196, 9852, 9853, 14185, 19970, 19971, 19972,
    19973, 19974, 19975, 26989, 27010, 53308, 53313, 93715, 283890, 283896, 283898, 284141, 926888, 926889, 977897,
    982726, 982727, 982728, 982729, 982730, 982731, 982732, 982733, 982734, 982735, 982736, 982737, 982738, 982739,
    982740, 982741, 1100339, 1101062, 1105195, 1105196, 1109852, 1109853, 1114185, 1119970, 1119971, 1119972,
    1119973, 1119974, 1119975, 1126989, 1127010, 1153308, 1153313, 1585895, 1585897, 977896) AND `ScriptName` IN
    ('spell_wcme_b48k_hydricles_frost', 'spell_wcme_b48k_in_the_zone_ghostly', 'spell_wcme_b48k_in_the_zone_shield',
    'spell_wcme_b48k_in_the_zone_epic', 'spell_wcme_b48k_into_darkness_high_risk',
    'spell_wcme_b48k_inescapable_roots', 'spell_wcme_b48k_infused_shot', 'spell_wcme_b48k_into_darkness_shield',
    'spell_wcme_b48k_preparation_keeps_darkness', 'spell_wcme_strip_invulnerability');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(982726, 'spell_wcme_b48k_hydricles_frost'), (982727, 'spell_wcme_b48k_hydricles_frost'),
(982728, 'spell_wcme_b48k_hydricles_frost'), (982729, 'spell_wcme_b48k_hydricles_frost'),
(982730, 'spell_wcme_b48k_hydricles_frost'), (982731, 'spell_wcme_b48k_hydricles_frost'),
(982732, 'spell_wcme_b48k_hydricles_frost'), (982733, 'spell_wcme_b48k_hydricles_frost'),
(982734, 'spell_wcme_b48k_hydricles_frost'), (982735, 'spell_wcme_b48k_hydricles_frost'),
(982736, 'spell_wcme_b48k_hydricles_frost'), (982737, 'spell_wcme_b48k_hydricles_frost'),
(982738, 'spell_wcme_b48k_hydricles_frost'), (982739, 'spell_wcme_b48k_hydricles_frost'),
(982740, 'spell_wcme_b48k_hydricles_frost'), (982741, 'spell_wcme_b48k_hydricles_frost'),
(283890, 'spell_wcme_b48k_in_the_zone_shield'), (977897, 'spell_wcme_b48k_in_the_zone_ghostly'),
(977896, 'spell_wcme_b48k_in_the_zone_epic'), (926889, 'spell_wcme_b48k_into_darkness_high_risk'),
(339, 'spell_wcme_b48k_inescapable_roots'), (1062, 'spell_wcme_b48k_inescapable_roots'),
(5195, 'spell_wcme_b48k_inescapable_roots'), (5196, 'spell_wcme_b48k_inescapable_roots'),
(9852, 'spell_wcme_b48k_inescapable_roots'), (9853, 'spell_wcme_b48k_inescapable_roots'),
(26989, 'spell_wcme_b48k_inescapable_roots'), (53308, 'spell_wcme_b48k_inescapable_roots'),
(19975, 'spell_wcme_b48k_inescapable_roots'), (19974, 'spell_wcme_b48k_inescapable_roots'),
(19973, 'spell_wcme_b48k_inescapable_roots'), (19972, 'spell_wcme_b48k_inescapable_roots'),
(19971, 'spell_wcme_b48k_inescapable_roots'), (19970, 'spell_wcme_b48k_inescapable_roots'),
(27010, 'spell_wcme_b48k_inescapable_roots'), (53313, 'spell_wcme_b48k_inescapable_roots'),
(93715, 'spell_wcme_b48k_inescapable_roots'),
(1100339, 'spell_wcme_b48k_inescapable_roots'), (1101062, 'spell_wcme_b48k_inescapable_roots'),
(1105195, 'spell_wcme_b48k_inescapable_roots'), (1105196, 'spell_wcme_b48k_inescapable_roots'),
(1109852, 'spell_wcme_b48k_inescapable_roots'), (1109853, 'spell_wcme_b48k_inescapable_roots'),
(1126989, 'spell_wcme_b48k_inescapable_roots'), (1153308, 'spell_wcme_b48k_inescapable_roots'),
(1119975, 'spell_wcme_b48k_inescapable_roots'), (1119974, 'spell_wcme_b48k_inescapable_roots'),
(1119973, 'spell_wcme_b48k_inescapable_roots'), (1119972, 'spell_wcme_b48k_inescapable_roots'),
(1119971, 'spell_wcme_b48k_inescapable_roots'), (1119970, 'spell_wcme_b48k_inescapable_roots'),
(1127010, 'spell_wcme_b48k_inescapable_roots'), (1153313, 'spell_wcme_b48k_inescapable_roots'),
(284141, 'spell_wcme_b48k_infused_shot'),
(283898, 'spell_wcme_b48k_into_darkness_shield'), (926888, 'spell_wcme_b48k_into_darkness_shield'),
(1585897, 'spell_wcme_b48k_into_darkness_shield'),
(14185, 'spell_wcme_b48k_preparation_keeps_darkness'), (1114185, 'spell_wcme_b48k_preparation_keeps_darkness'),
(283896, 'spell_wcme_strip_invulnerability'), (926889, 'spell_wcme_strip_invulnerability'),
(1585895, 'spell_wcme_strip_invulnerability');

-- Ability review batch 48 (20 Dec 2026), group L: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 48 group L section).
-- 1. Judgement of Mercy (talent 37083, 278518; Mystic Enchant 1693504): the core's rule gives Holy spells the 25% roll
--    for the "next Judgement" marker (278520); rule 200 gives the same roll to direct heals of other schools (Holy
--    heals keep the core's cast rule, so they roll once). The marker's second effect (+100% hit chance with every
--    attack, which the text does not promise) is removed: our copy of 278520 (spell_dbc, owned) has it blanked. Its
--    proc row disables every effect, so before the build the marker does nothing; with the build the next Judgement
--    hit heals up to 5 allies around the judged enemy (278519) and uses up the marker, and nothing happens while a
--    Seal of Fervor is active (spell_wcme_b48l_mercy_judgement acts from its proc check).
-- 2. Legacy of the Arcanist (talent 36462, 271284; Mystic Enchant 1693390): the core's rule stores Fire (271292) from
--    direct Fire damage; rules 200-202 store Nature (271295), Frost (271293) and Arcane (271294) in that order after
--    Fire, so a spell of several schools stores only its first. With the build, casting Meteor (every rank of all four
--    Meteor chains) spends the stored elements for their Arcanist's Meteors (271288-271291, 31.2% of spell power and
--    20.28% of attack power, the target and up to 2 more), and the Arcanist's Meteors store nothing themselves. The
--    Legendary copy (984117) keeps its own script (file 033); with the build its Resonances add only half their school
--    damage against players. The copy 1568559's enchant is not offered.
-- 3. Light of the Guardian (ability 37689, 286025 and ranks 286174-286180; Mystic Enchant 4759 teaches it): its heal
--    takes the text's share of spell power (rank 1 31.23%, ranks 2-8 24%). With the build a dodge, parry or block
--    makes it usable, and its effective healing is dealt as damage split among enemies within 8 yards. The Mystic
--    Enchant 4264 copy (999635 in place of Holy Light) becomes usable the same way and deals 70% with extra threat.
--    The other Light of the Guardian (1590660, taught by Mystic Enchant 1235302): its damage (1590664) takes 60% of
--    spell power and 40% more threat; with the build its absorb takes 52% of spell power and its damage reduction
--    applies to creatures only.
-- 4. Lightning Rod (talent 36457, 271175; Mystic Enchant 1692504): Living Lightning Rod (271178) had no proc row: it
--    now uses one charge per Lightning Bolt cast. With the build the rod stays on one target, a critical direct Nature
--    heal on an ally strikes it with Lightning Bolt, and Living Lightning's critical hits add charges (up to 5). The
--    Mystic Enchant 3901 copy (982001, a different text): Lightning Bolt deals its 5% more to targets with your
--    Entangling Roots (bonus rule 200; the core reads nothing from its class-script aura).
-- Not here: Loa's Assault (37965) is held: nothing binds it to the existing Shard of Gonk script, Echo of
-- Windreaver cannot empower Glaive Toss as data stands, there is no free-Slam aura, and its colour choices are not
-- taught.
-- The rules' comments start WCME:; the spell_dbc, spell_proc, spell_bonus_data and spell_threat rows are listed in
-- wcme_owned (the core has none for these ids). The spell_dbc copy needs a server start; the client keeps its own
-- data (only the server decides hit chance). Safe to run again: this file deletes its own rows before inserting. Not
-- tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 278520), ('spell_proc', 278520),
    ('spell_proc', 271178), ('spell_bonus_data', 271288), ('spell_bonus_data', 271289), ('spell_bonus_data', 271290),
    ('spell_bonus_data', 271291), ('spell_bonus_data', 286025), ('spell_bonus_data', 286174),
    ('spell_bonus_data', 286175), ('spell_bonus_data', 286176), ('spell_bonus_data', 286177),
    ('spell_bonus_data', 286178), ('spell_bonus_data', 286179), ('spell_bonus_data', 286180),
    ('spell_bonus_data', 1590664), ('spell_threat', 1590664);

DELETE FROM `spell_dbc` WHERE `ID` = 278520;
INSERT INTO `spell_dbc` VALUES
(278520, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 44, 44, 18, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 278519, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 8388608, 0, 8, 0, 0, 0, 0, 0, 5651, 0, 0, 'Judgement of Mercy', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 1, 1, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (278520, 271178);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(278520, 0, 10, 0x800000, 0x0, 0x0, 0x11010, 0x7, 0x2, 0x0, 0x2, 0x7, 0, 100, 0, 0),
(271178, 0, 11, 0x1, 0x0, 0x0, 0x10000, 0x1, 0x1, 0x0, 0xA, 0x0, 0, 100, 0, 1);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (271288, 271289, 271290, 271291, 286025, 286174, 286175, 286176,
    286177, 286178, 286179, 286180, 1590664);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(271288, 0.312, 0, 0.2028, 0, 'Legacy of the Arcanist: Arcanist''s Meteor (Fire)'),
(271289, 0.312, 0, 0.2028, 0, 'Legacy of the Arcanist: Arcanist''s Meteor (Frost)'),
(271290, 0.312, 0, 0.2028, 0, 'Legacy of the Arcanist: Arcanist''s Meteor (Arcane)'),
(271291, 0.312, 0, 0.2028, 0, 'Legacy of the Arcanist: Arcanist''s Meteor (Nature)'),
(286025, 0.312312, 0, 0, 0, 'Light of the Guardian rank 1'),
(286174, 0.24, 0, 0, 0, 'Light of the Guardian rank 2'),
(286175, 0.24, 0, 0, 0, 'Light of the Guardian rank 3'),
(286176, 0.24, 0, 0, 0, 'Light of the Guardian rank 4'),
(286177, 0.24, 0, 0, 0, 'Light of the Guardian rank 5'),
(286178, 0.24, 0, 0, 0, 'Light of the Guardian rank 6'),
(286179, 0.24, 0, 0, 0, 'Light of the Guardian rank 7'),
(286180, 0.24, 0, 0, 0, 'Light of the Guardian rank 8'),
(1590664, 0.6, 0, 0, 0, 'Light of the Guardian (1590660): Holy damage');

DELETE FROM `spell_threat` WHERE `entry` = 1590664;
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES
(1590664, 0, 1.4, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND
    ((`enchant_spell` = 278518 AND `rule` = 200) OR (`enchant_spell` = 271284 AND `rule` IN (200, 201, 202)));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(278518, 0, 200, 'direct_heal', 125, '', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Judgement of Mercy: direct heals of other schools also roll for the next-Judgement marker'),
(271284, 0, 200, 'direct_damage', 8, '', 100, 0, '', '', '', '', '271295', 0, 0,
    'WCME: Legacy of the Arcanist: direct Nature damage stores the Nature element'),
(271284, 0, 201, 'direct_damage', 16, '', 100, 0, '', '', '', '', '271293', 0, 0,
    'WCME: Legacy of the Arcanist: direct Frost damage stores the Frost element'),
(271284, 0, 202, 'direct_damage', 64, '', 100, 0, '', '', '', '', '271294', 0, 0,
    'WCME: Legacy of the Arcanist: direct Arcane damage stores the Arcane element');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 982001 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(982001, 0, 200, 'damage', '', 0, 1, '',
    '339 1062 5195 5196 9852 9853 26989 53308 19970 19971 19972 19973 19974 19975 27010 53313 93715 1100339 '
    '1101062 1105195 1105196 1109852 1109853 1126989 1153308 1119970 1119971 1119972 1119973 1119974 1119975 '
    '1127010 1153313',
    '', 0, '', 0, 1,
    'WCME: Lightning Rod (Mystic Enchant 3901): Lightning Bolt deals its effect 0 percent more to your rooted targets');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b48l_mercy_judgement',
    'spell_wcme_b48l_arcanist_elements', 'spell_wcme_b48l_arcanist_meteor', 'spell_wcme_b48l_guardian_light',
    'spell_wcme_b48l_guardian_strike', 'spell_wcme_b48l_guardian_protection', 'spell_wcme_b48l_lightning_rod');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(278520, 'spell_wcme_b48l_mercy_judgement'),
(271284, 'spell_wcme_b48l_arcanist_elements'),
(-760040, 'spell_wcme_b48l_arcanist_meteor'),
(-1760040, 'spell_wcme_b48l_arcanist_meteor'),
(-2110040, 'spell_wcme_b48l_arcanist_meteor'),
(-500135, 'spell_wcme_b48l_arcanist_meteor'),
(-286025, 'spell_wcme_b48l_guardian_light'),
(999635, 'spell_wcme_b48l_guardian_light'),
(999636, 'spell_wcme_b48l_guardian_strike'),
(1590658, 'spell_wcme_b48l_guardian_protection'),
(271175, 'spell_wcme_b48l_lightning_rod');
