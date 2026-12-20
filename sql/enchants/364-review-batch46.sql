-- Ability review batch 46 (20 Dec 2026), group G: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 46 group G section).
-- 1. Fury of the Eagle (ability 36983, 277595; Mystic Enchant 852289 teaches it): each of its six hits (277596) now
--    takes 0.1 of spell power and 0.1 of attack power, as the text's formula reads (the core had no coefficient row).
--    With the build, each strike hits at most 5 enemies (the data allowed 6).
-- 2. Garden of Growth (talent 37246, 282188 and Mystic Enchant 1693147; Mystic Enchant 702 (84375)): the core's rule
--    already stacks 282189 on the ally from Healing Touch and Nourish critical heals; the enchant copy 84375 had no
--    proc row, rule or binding: its rows below stack its own aura (84376) from Healing Touch critical heals. With the
--    build, spell_wcme_b46g_garden_of_growth spends the stacks at the copy's maximum (2, 3), blooms each of your
--    Living Seeds within 30 or 20 yards of the ally without using it up, and then, for the talent, plants Living Seed
--    on the ally (your best Living Seed rank's percent of the heal, assumed 30% when you know none; assumed: the new
--    seed does not bloom at once). The CoA Mystic Enchant 1235894 (1582294) is not offered to players.
-- 3. Gathering Dread (talent 43127, 288927; Mystic Enchant 4309): spell damage, damage over time and harmful
--    non-damage-class spells taken now also roll the 20% chance for a Dread stack (the core's row counted only melee
--    and ranged hits; rule 200 covers the spell hits). Dread already raises the stock Reign of Dread damage through the
--    client's SpellAffect rows; the rows below add the CoA Reign of Dread (1118800, damage 1118803). With the build, 15
--    stacks grant the client's duration helper (288929, +2.5 sec) and Dread and the helper leave when Reign of Dread
--    ends.
-- 4. Glacial Rune (ability 138249, 280835; Mystic Enchant 850147 teaches it): the explosion (280836) now takes 0.3 of
--    spell power and 0.15 of attack power, as the text says (the data had 0.4 spell power). With the build, the freeze
--    holds one target at a time and lasts at most 8 sec on players (the Runemaster copy 805730 too).
-- 5. Glimmer of Light (talent 36993, 277692 and Mystic Enchant 1693426): the CoA Flash of Light copies already grant
--    stacks (file 170's rule 200). With the build, the stacks (277693) lose their proc charge, so they build to
--    5, and a Holy Shock heal (every rank, stock and CoA) removes them once it has landed. The Epic copy (979202,
--    Mystic Enchant 1591180) stops granting the Legendary paladin copy 1180300 (its twin link is deleted here) and
--    gets its own design: with the build, spell_wcme_b46g_glimmer_epic plants Glimmer of Light (979201, 20 sec) on
--    allies healed by Holy Shock, at most 3 and never on your Beacon of Light targets (every Beacon copy: 53563,
--    1153563, 1253563, 1567798), and your direct heals on them
--    heal 15% more (30% for Flash of Light).
-- Lead: 000-reset must put back the core's spell_proc row for 288927 (this file replaces it):
--    (288927, 0, 0, 0x0, 0x0, 0x0, 0x2A8, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 0, 0, 0). Delete the 979202 twin link row from
--    001-twin-links.sql (this file deletes it after 001 runs meanwhile). The 84375 and 1582294 bindings to
--    spell_ascension_mystic_enchant_proc are listed in wcme_owned as core_script; the rules' comments start WCME:; the
--    spell_proc, spell_bonus_data and wcme_spellaffect_dbc rows are owned. Until the build: the coefficient rows, the
--    Dread spell-damage rows and the CoA Reign SpellAffect rows work at once; the Garden enchant copy stacks but does
--    not bloom; Glimmer stacks are still used up by the next Flash of Light; the Epic
--    Glimmer copy does nothing (unknown script name, logged). Safe to run again: this file deletes its own rows before
--    inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 84375), ('spell_proc', 288927),
    ('spell_proc', 979202), ('spell_bonus_data', 277596), ('spell_bonus_data', 280836), ('core_script', 84375);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 979202 AND `spell_effect` = 1180300 AND
    `comment` LIKE 'WCME:%';

DELETE FROM `spell_proc` WHERE `SpellId` IN (84375, 288927, 979202);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(84375, 0, 0, 0x0, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x2, 0x0, 0x0, 0, 100, 0, 0),
(288927, 0, 0, 0x0, 0x0, 0x0, 0xA22A8, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 20, 0, 0),
(979202, 0, 0, 0x0, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (277596, 280836);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(277596, 0.1, 0, 0.1, 0, 'Fury of the Eagle: each hit, spell power and attack power'),
(280836, 0.3, 0, 0.15, 0, 'Glacial Rune: explosion, spell power and attack power');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (969300, 969301);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(969300, 288928, 1118803),
(969301, 288929, 1118800);

DELETE FROM `spell_script_names` WHERE `spell_id` = 84375 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(84375, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (282188, 84375, 288928, 288912, 288915, 288917, 288919,
    288921, 288923, 288925, 1118800, 25914, 25917, 25913, 25903, 27175, 33074, 48820, 48821, 1125914, 1125913, 1125903,
    1127175, 1133074, 1148820, 1148821, 979202) AND `ScriptName` IN ('spell_wcme_b46g_garden_of_growth',
    'spell_wcme_b46g_dread', 'spell_wcme_b46g_reign_of_dread', 'spell_wcme_b46g_glimmer_consume',
    'spell_wcme_b46g_glimmer_epic');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(282188, 'spell_wcme_b46g_garden_of_growth'),
(84375, 'spell_wcme_b46g_garden_of_growth'),
(288928, 'spell_wcme_b46g_dread'),
(288912, 'spell_wcme_b46g_reign_of_dread'),
(288915, 'spell_wcme_b46g_reign_of_dread'),
(288917, 'spell_wcme_b46g_reign_of_dread'),
(288919, 'spell_wcme_b46g_reign_of_dread'),
(288921, 'spell_wcme_b46g_reign_of_dread'),
(288923, 'spell_wcme_b46g_reign_of_dread'),
(288925, 'spell_wcme_b46g_reign_of_dread'),
(1118800, 'spell_wcme_b46g_reign_of_dread'),
(25914, 'spell_wcme_b46g_glimmer_consume'),
(25917, 'spell_wcme_b46g_glimmer_consume'),
(25913, 'spell_wcme_b46g_glimmer_consume'),
(25903, 'spell_wcme_b46g_glimmer_consume'),
(27175, 'spell_wcme_b46g_glimmer_consume'),
(33074, 'spell_wcme_b46g_glimmer_consume'),
(48820, 'spell_wcme_b46g_glimmer_consume'),
(48821, 'spell_wcme_b46g_glimmer_consume'),
(1125914, 'spell_wcme_b46g_glimmer_consume'),
(1125913, 'spell_wcme_b46g_glimmer_consume'),
(1125903, 'spell_wcme_b46g_glimmer_consume'),
(1127175, 'spell_wcme_b46g_glimmer_consume'),
(1133074, 'spell_wcme_b46g_glimmer_consume'),
(1148820, 'spell_wcme_b46g_glimmer_consume'),
(1148821, 'spell_wcme_b46g_glimmer_consume'),
(979202, 'spell_wcme_b46g_glimmer_epic');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND
    `enchant_spell` IN (84375, 288927);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(84375, 0, 200, 'critical_heal', 0, '5185 5186 5187 5188 5189 6778 8903 9758 9888 9889 25297 26978 26979 28719 48377 '
    '48378 147256 254122 374607 995185 1105185 1105186 1105187 1105188 1105189 1106778 1108903 1109758 1109888 '
    '1109889 1125297 1126978 1126979 1128719 1148377 1148378 1405687 10005187', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Garden of Growth (Mystic Enchant 702), Healing Touch critical heals stack 84376 on the ally'),
(288927, 0, 200, 'damage', 0, '', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Gathering Dread, spell damage and damage over time taken also gather Dread');

-- Ability review batch 46 (20 Dec 2026), group H: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 46 group H section) for its main clause.
-- 1. Gloaming Embrace (talent 36588, 272808; Mystic Enchant 1692606): the talent's own proc fired on every melee
--    ability and marked every enemy near you, and nothing granted the buff. The proc row below listens to melee and
--    ranged abilities; with the build, Shadow Dance (51713, 1151713, 1251713, 271999, 1569654) puts Shadow Mark
--    (272811, 5 charges, 12 sec) on enemies within 8 yards, and an Ambush, Ravage or Deadly Throw hit on a target
--    you marked uses one mark (assumed: one mark per hit) and grants Gloaming Embrace (272813: 4% damage, up to 5
--    stacks, 15 sec). The buff's Ambush and Hemorrhage bonus against monsters uses a spell modifier the core ignores:
--    rule 200 adds it (15 per stack) for every obtainable Ambush and Hemorrhage rank, stock and CoA, on monsters.
--    The CoA Mystic Enchant 1235409 (1571106) is not offered to players.
-- 2. Grape Shot (ability 36901, ranks 276634 to 276642; Mystic Enchant 852273 teaches it): C++ only, no rows here.
--    With the build its damage adds (spell power + ranged attack power) x 0.0625 per combo point.
-- 3. Grasping Roots (ability 37370, 283493, Mystic Enchant 852350 teaches it; Mystic Enchant 3543 (955101) teaches
--    1584779 through file 006): the cast only summoned two still anchors. With the build either copy strikes every
--    enemy in a 10 yard line ahead (assumed width 5 yards; 955101's text gives the 10 yards) with 955107 for level x 4
--    plus 1 to 3 Nature damage, roots them for 3 sec (the cast's own duration) and pulls them back to where you cast
--    when the root runs out. 1584779's text names its own strike 1584781, whose data matches 955107, so both copies
--    cast 955107. The row below gives 955107 the texts' 0.2 spell power and 0.13 attack power.
-- 4. Heartchill (talent 138345, 289466; Mystic Enchant 850216 teaches it): C++ only, no rows here. With the build a
--    successful interrupt applies its 80% movement and haste slow (289468, 3 sec).
-- 5. Hemal Excision (ability 138284, 281200; Mystic Enchant 850176 teaches it): with the build the curses it removes
--    from the ally are kept on its 10 sec window (281202), which turns the ability into Excision (281201); Excision
--    places them on an enemy with their stacks and remaining time. Assumed: curses that have their own spell scripts
--    are not kept, and curses not cast by a player or a player's pet are not placed on players or their pets.
-- Lead: no 000-reset change. Every binding is spell_wcme_; the spell_proc and spell_bonus_data rows are listed in
-- wcme_owned (the core has none for these ids); the rule's comment starts WCME:. Until the build the bindings name
-- unknown scripts (logged): the proc row below (0x110, no family mask) lets Gloaming Embrace's data trigger mark
-- enemies around you on every melee and ranged ability hit (it was melee abilities only before) and the buff is still
-- never granted, so the rule does nothing; Grasping Roots, Heartchill and Hemal Excision stay as they were. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 272808), ('spell_bonus_data', 955107);

DELETE FROM `spell_proc` WHERE `SpellId` = 272808;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272808, 0, 0, 0x0, 0x0, 0x0, 0x110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 955107;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(955107, 0.2, 0, 0.13, 0, 'Grasping Roots: strike, spell power and attack power');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (272808, 51713, 1151713, 1251713, 271999, 1569654, 276634,
    276636, 276637, 276638, 276639, 276640, 276641, 276642, 283493, 1584779, 955107, 955105, 281200, 281201, 281202)
    AND `ScriptName` IN ('spell_wcme_b46h_gloaming_embrace', 'spell_wcme_b46h_gloaming_dance',
    'spell_wcme_b46h_grape_shot', 'spell_wcme_b46h_grasping_roots', 'spell_wcme_b46h_grasping_roots_strike',
    'spell_wcme_b46h_grasping_roots_hold', 'spell_wcme_b46h_hemal_excision', 'spell_wcme_b46h_excision',
    'spell_wcme_b46h_hemal_window');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(272808, 'spell_wcme_b46h_gloaming_embrace'),
(51713, 'spell_wcme_b46h_gloaming_dance'),
(1151713, 'spell_wcme_b46h_gloaming_dance'),
(1251713, 'spell_wcme_b46h_gloaming_dance'),
(271999, 'spell_wcme_b46h_gloaming_dance'),
(1569654, 'spell_wcme_b46h_gloaming_dance'),
(276634, 'spell_wcme_b46h_grape_shot'),
(276636, 'spell_wcme_b46h_grape_shot'),
(276637, 'spell_wcme_b46h_grape_shot'),
(276638, 'spell_wcme_b46h_grape_shot'),
(276639, 'spell_wcme_b46h_grape_shot'),
(276640, 'spell_wcme_b46h_grape_shot'),
(276641, 'spell_wcme_b46h_grape_shot'),
(276642, 'spell_wcme_b46h_grape_shot'),
(283493, 'spell_wcme_b46h_grasping_roots'),
(1584779, 'spell_wcme_b46h_grasping_roots'),
(955107, 'spell_wcme_b46h_grasping_roots_strike'),
(955105, 'spell_wcme_b46h_grasping_roots_hold'),
(281200, 'spell_wcme_b46h_hemal_excision'),
(281201, 'spell_wcme_b46h_excision'),
(281202, 'spell_wcme_b46h_hemal_window');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 272813 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(272813, 1, 200, 'damage', '8676 8724 8725 11267 11268 11269 27441 48689 48690 48691 1108676 1108724 1108725 1111267 '
    '1111268 1111269 1127441 1148689 1148690 1148691 16511 16512 17347 17348 26864 48660 1116511 1117347 1117348 '
    '1126864 1148660', 0, 0, '', '', '', 0, 'target_monster', 0, 1,
    'WCME: Gloaming Embrace, Ambush and Hemorrhage deal the buff''s effect 1 percent more to monsters');
