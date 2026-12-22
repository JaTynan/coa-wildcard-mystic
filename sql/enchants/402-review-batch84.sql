-- Ability review, group 84A (22 Dec 2026). Paraphrased; no tooltip text.
-- 1. Glyph of Obliterate (talent and Mystic Enchant 118607): file 012 gave it a list naming only the plain Obliterate
--    ranks, so the elemental versions (Obliterating Aether, Fire, Ice, Light, Storm, Void: 907878-907893, 903190-903213,
--    903222-903229), whose texts say they use Obliterate's modifiers, got nothing from it. It now uses the client's own
--    class mask, which only Obliterate, those versions, Thorn Break and their off-hand strikes carry. File 012 also left
--    the glyph's older half in place (20 points of weapon damage) beside the 25 percent it added, so Obliterate gained
--    close to half more damage; the text promises 25 percent, and that is now all it gives. File 012's list stays in the
--    table but no longer counts: the core reads such a list only when the mask is empty.
-- 2. Frost Spree (913453) and the five sprees that share its script (913450, 913456, 913459, 913462, 913465) take Killing
--    Spree's modifiers, so Edge of Fury's stacks (276391) already raised their strikes but were never used up. They are
--    now used up when the spree ends, as Killing Spree's are, with the same script.
--    The Legendary Edge of Fury (986234) counts them too with the next build; spell_wcme_b84a_edge_elemental_spree then
--    spends its stacks (986235). Until the build that name is unknown (logged) and nothing is spent.
-- 3. The random enchants of file 011 that name Steady Shot's ranks one by one (Powerful, Critical, Concentrated, Brutal,
--    Accurate, Focused Steady Shot) now name Mystic Shot (907916) and Shadow Shot (276811) too, whose texts say they take
--    Steady Shot's modifiers. A number above 4294000000 is a negative spell id: every rank of the chain that starts with
--    that spell.
-- In patch 55: Mystic Shot and Shadow Shot (any slow counts), Edge of Fury's strikes without moving, and the off-hand
-- hits of the elemental Obliterates with Threat of Thassarian. Feral Frenzy's change is in file 008.
-- This file is data only: live at the next start; the first spree binding uses a script of review batch 26.
-- Safe to run again: 000-reset removes owned spell_dbc rows, every spell_wcme_ binding and all wcme_spellaffect_dbc rows
-- first; this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 118607);
DELETE FROM `spell_dbc` WHERE `ID` = 118607;
INSERT INTO `spell_dbc` VALUES
(118607, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 0, 0, 1, 1, 0.0, 0.0, 0.0, 0, 24, 24, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 131072, 0, 0, 0, 0, 0, 0, 2639, 0, 0, 'Glyph of Obliterate', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (913450, 913453, 913456, 913459, 913462, 913465) AND
    `ScriptName` = 'spell_wcme_b26a_edge_of_fury_spree';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(913450, 'spell_wcme_b26a_edge_of_fury_spree'),
(913453, 'spell_wcme_b26a_edge_of_fury_spree'),
(913456, 'spell_wcme_b26a_edge_of_fury_spree'),
(913459, 'spell_wcme_b26a_edge_of_fury_spree'),
(913462, 'spell_wcme_b26a_edge_of_fury_spree'),
(913465, 'spell_wcme_b26a_edge_of_fury_spree');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b84a_edge_elemental_spree';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(913450, 'spell_wcme_b84a_edge_elemental_spree'),
(913453, 'spell_wcme_b84a_edge_elemental_spree'),
(913456, 'spell_wcme_b84a_edge_elemental_spree'),
(913459, 'spell_wcme_b84a_edge_elemental_spree'),
(913462, 'spell_wcme_b84a_edge_elemental_spree'),
(913465, 'spell_wcme_b84a_edge_elemental_spree');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 973080 AND 973091;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(973080, 98784, 4294059380), (973081, 98784, 4294690485), (973082, 98789, 4294059380),
(973083, 98789, 4294690485), (973084, 98795, 4294059380), (973085, 98795, 4294690485),
(973086, 98796, 4294059380), (973087, 98796, 4294690485), (973088, 98797, 4294059380),
(973089, 98797, 4294690485), (973090, 98804, 4294059380), (973091, 98804, 4294690485);

-- Ability review batch 84, group B: Fire Storm, Hailstorm, Frost Bomb, Icy Penance. Paraphrased; no tooltip text.
-- 1. Fire Storm (37188, 281840-281846): the text's total for each rank is spread over the 8 hits of its 12 sec. Each hit
--    (281847-281853) dealt about a tenth less than that, and rank 5's about a third less (a slip in the client data).
--    Every hit now deals an eighth of the rank's total, with no extra per level. Spell power share unchanged.
--    Reborn copy (1581077-1581083): its text gives 0.16 of spell power per hit; the client default was 0.286.
-- 2. Hailstorm (37186, 281800-281808): each hit (281809-281817) takes the text's 0.10725 of spell power and 0.0697125 of
--    attack power. Rank 1 had no share at all, the other ranks the client default of 0.143. Its text counts 4 hits, but
--    12 sec at one hit per 1.5 sec is 8: client-patch/spell_texts.py corrects the text.
--    Reborn copy (1581009-1581017): 0.2145 of spell power per hit, as its text gives (was 0.143, rank 1 none).
-- 3. File 008 no longer gives the Mystic Enchants that teach Fire Storm (852322, 1591031), Hailstorm (852320, 1591029),
--    Frost Bomb (852207) and Icy Penance (852199) a second spell of the same name: it was the hidden hit of the real one,
--    and the enchants already teach the real one, which works.
-- 4. The six reaver strikes (43015-43018, 43026, 43027; 903150, 903158, 903166, 903174, 907860, 907861) say they take
--    Crusader Strike's modifiers. Those with a class flag reached them already; the random enchants of file 011 that name
--    Crusader Strike's ids one by one (Powerful, Critical, Concentrated, Brutal, Accurate, Focused) did not. They do now.
--    Focused raises a spell power share, so like on Crusader Strike it only counts while something else gives one.
-- 5. Concentrated Blizzard, a random enchant of the same kind, now lowers Hailstorm's mana cost too, both copies. A number
--    above 4294000000 is a negative spell id: every rank of the chain that starts with that spell.
-- Data only: live at the next start.
-- Safe to run again: 000-reset removes owned rows and all wcme_spellaffect_dbc rows first; this file deletes its own
-- rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 281847), ('spell_dbc', 281848), ('spell_dbc', 281849), ('spell_dbc', 281850),
    ('spell_dbc', 281851), ('spell_dbc', 281852), ('spell_dbc', 281853), ('spell_bonus_data', 281809),
    ('spell_bonus_data', 281810), ('spell_bonus_data', 281811), ('spell_bonus_data', 281812), ('spell_bonus_data', 281813),
    ('spell_bonus_data', 281814), ('spell_bonus_data', 281815), ('spell_bonus_data', 281816), ('spell_bonus_data', 281817),
    ('spell_bonus_data', 1581018), ('spell_bonus_data', 1581019), ('spell_bonus_data', 1581020), ('spell_bonus_data', 1581021),
    ('spell_bonus_data', 1581022), ('spell_bonus_data', 1581023), ('spell_bonus_data', 1581024), ('spell_bonus_data', 1581025),
    ('spell_bonus_data', 1581026), ('spell_bonus_data', 1581084), ('spell_bonus_data', 1581085), ('spell_bonus_data', 1581086),
    ('spell_bonus_data', 1581087), ('spell_bonus_data', 1581088), ('spell_bonus_data', 1581089), ('spell_bonus_data', 1581090);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (281809, 281810, 281811, 281812, 281813, 281814, 281815, 281816, 281817, 1581018, 1581019, 1581020, 1581021, 1581022, 1581023, 1581024, 1581025, 1581026, 1581084, 1581085, 1581086, 1581087, 1581088, 1581089, 1581090);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(281809, 0.10725, 0, 0.0697125, 0, 'WCME: Hailstorm hit rank 1'),
(281810, 0.10725, 0, 0.0697125, 0, 'WCME: Hailstorm hit rank 2'),
(281811, 0.10725, 0, 0.0697125, 0, 'WCME: Hailstorm hit rank 3'),
(281812, 0.10725, 0, 0.0697125, 0, 'WCME: Hailstorm hit rank 4'),
(281813, 0.10725, 0, 0.0697125, 0, 'WCME: Hailstorm hit rank 5'),
(281814, 0.10725, 0, 0.0697125, 0, 'WCME: Hailstorm hit rank 6'),
(281815, 0.10725, 0, 0.0697125, 0, 'WCME: Hailstorm hit rank 7'),
(281816, 0.10725, 0, 0.0697125, 0, 'WCME: Hailstorm hit rank 8'),
(281817, 0.10725, 0, 0.0697125, 0, 'WCME: Hailstorm hit rank 9'),
(1581018, 0.2145, 0, 0, 0, 'WCME: Hailstorm hit rank 1, Reborn copy'),
(1581019, 0.2145, 0, 0, 0, 'WCME: Hailstorm hit rank 2, Reborn copy'),
(1581020, 0.2145, 0, 0, 0, 'WCME: Hailstorm hit rank 3, Reborn copy'),
(1581021, 0.2145, 0, 0, 0, 'WCME: Hailstorm hit rank 4, Reborn copy'),
(1581022, 0.2145, 0, 0, 0, 'WCME: Hailstorm hit rank 5, Reborn copy'),
(1581023, 0.2145, 0, 0, 0, 'WCME: Hailstorm hit rank 6, Reborn copy'),
(1581024, 0.2145, 0, 0, 0, 'WCME: Hailstorm hit rank 7, Reborn copy'),
(1581025, 0.2145, 0, 0, 0, 'WCME: Hailstorm hit rank 8, Reborn copy'),
(1581026, 0.2145, 0, 0, 0, 'WCME: Hailstorm hit rank 9, Reborn copy'),
(1581084, 0.16, 0, 0, 0, 'WCME: Fire Storm hit rank 1, Reborn copy'),
(1581085, 0.16, 0, 0, 0, 'WCME: Fire Storm hit rank 2, Reborn copy'),
(1581086, 0.16, 0, 0, 0, 'WCME: Fire Storm hit rank 3, Reborn copy'),
(1581087, 0.16, 0, 0, 0, 'WCME: Fire Storm hit rank 4, Reborn copy'),
(1581088, 0.16, 0, 0, 0, 'WCME: Fire Storm hit rank 5, Reborn copy'),
(1581089, 0.16, 0, 0, 0, 'WCME: Fire Storm hit rank 6, Reborn copy'),
(1581090, 0.16, 0, 0, 0, 'WCME: Fire Storm hit rank 7, Reborn copy');

DELETE FROM `spell_dbc` WHERE `ID` IN (281847, 281848, 281849, 281850, 281851, 281852, 281853);
INSERT INTO `spell_dbc` VALUES
(281847, 0, 0, 0, 0, 136, 1073741828, 1073741824, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 101, 0, 25, 20, 20, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, -1, 0, 0.0, 0.0, 33, 0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 547, 0, 0, 'Fire Storm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 5, 32, 0, 0, 10, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.286, 0.0, 0.0, 0, 0),
(281848, 0, 0, 0, 0, 136, 1073741828, 1073741824, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 101, 0, 39, 34, 34, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, -1, 0, 0.0, 0.0, 77, 0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 547, 0, 0, 'Fire Storm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 5, 32, 0, 0, 10, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.286, 0.0, 0.0, 0, 0),
(281849, 0, 0, 0, 0, 136, 1073741828, 1073741824, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 101, 0, 51, 46, 46, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, -1, 0, 0.0, 0.0, 125, 0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 547, 0, 0, 'Fire Storm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 5, 32, 0, 0, 10, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.286, 0.0, 0.0, 0, 0),
(281850, 0, 0, 0, 0, 136, 1073741828, 1073741824, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 101, 0, 63, 58, 58, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, -1, 0, 0.0, 0.0, 184, 0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 547, 0, 0, 'Fire Storm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 5, 32, 0, 0, 10, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.286, 0.0, 0.0, 0, 0),
(281851, 0, 0, 0, 0, 136, 1073741828, 1073741824, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 101, 0, 74, 69, 69, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, -1, 0, 0.0, 0.0, 259, 0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 547, 0, 0, 'Fire Storm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 5, 32, 0, 0, 10, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.286, 0.0, 0.0, 0, 0),
(281852, 0, 0, 0, 0, 136, 1073741828, 1073741824, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 101, 0, 76, 72, 72, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, -1, 0, 0.0, 0.0, 308, 0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 547, 0, 0, 'Fire Storm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 5, 32, 0, 0, 10, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.286, 0.0, 0.0, 0, 0),
(281853, 0, 0, 0, 0, 136, 1073741828, 1073741824, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 101, 0, 83, 79, 79, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, -1, 0, 0.0, 0.0, 387, 0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 547, 0, 0, 'Fire Storm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 5, 32, 0, 0, 10, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.286, 0.0, 0.0, 0, 0);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 973180 AND 973217;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(973180, 97769, 903150), (973181, 97769, 903158), (973182, 97769, 903166),
(973183, 97769, 903174), (973184, 97769, 907860), (973185, 97769, 907861),
(973186, 97774, 903150), (973187, 97774, 903158), (973188, 97774, 903166),
(973189, 97774, 903174), (973190, 97774, 907860), (973191, 97774, 907861),
(973192, 97780, 903150), (973193, 97780, 903158), (973194, 97780, 903166),
(973195, 97780, 903174), (973196, 97780, 907860), (973197, 97780, 907861),
(973198, 97781, 903150), (973199, 97781, 903158), (973200, 97781, 903166),
(973201, 97781, 903174), (973202, 97781, 907860), (973203, 97781, 907861),
(973204, 97782, 903150), (973205, 97782, 903158), (973206, 97782, 903166),
(973207, 97782, 903174), (973208, 97782, 907860), (973209, 97782, 907861),
(973210, 97789, 903150), (973211, 97789, 903158), (973212, 97789, 903166),
(973213, 97789, 903174), (973214, 97789, 907860), (973215, 97789, 907861),
(973216, 91684, 4294685496), (973217, 91684, 4293386287);
