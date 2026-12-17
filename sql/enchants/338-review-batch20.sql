-- Ability review batch 20 (17 Dec 2026), group G: priority-1 code rows. Paraphrased; no tooltip text. Temporal Shield,
-- Timeguard and Touch of Elune are C++ (patch 55, review batch 20 group G); these rows give it data.
-- 1. Stormcloak (280110, also taught by Mystic Enchant 850080): its 2-point absorb broke on the first hit and its
--    half-damage clause had no code. Bound to the class copy's barrier script (aura_ascension_stormcloak, the core's
--    Stormbringer copy 804833): the absorb never runs out, and each attack that is not a periodic tick has the spell's
--    own 25% chance to be halved (effect 2). Its 60% dispel resistance was already real data. Works without a build.
-- 2. Sunwell (280645, also taught by Mystic Enchant 850127): a lone dummy aura. It now carries its visual aura 280646
--    while it lasts, which every 3 sec casts 280647: removes charm, fear and sleep effects from party and raid members
--    within 40 yd (the class copy 560123 does the same through its own script). Works without a build.
-- 3. Temporal Shield (283386; Pain Suppression's transform 954268 from Mystic Enchant 954267; copy 1584443): proc rule
--    so the shield sees each hit taken (any damage, triggered spells too); the C++ (spell_wcme_b20g_temporal_shield)
--    adds it up and heals 75% when the shield runs its full time.
-- 4. Timeguard (280120, also taught by Mystic Enchant 850081): spell_wcme_b20g_timeguard (3 hits, 35% floor, 40% less).
-- Touch of Elune (278080, Mystic Enchant 852306) needs no rows: the C++ reads the mark directly.
-- Until the build, Temporal Shield and Timeguard do nothing new (their script names are unknown and logged).
-- Lead: add 'aura_ascension_stormcloak' to 000-reset's core_script list.
-- Safe to run again: 000-reset removes owned core_script bindings, every spell_wcme_ binding, owned spell_proc rows and
-- WCME: spell_linked_spell rows first. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 280110), ('spell_proc', 283386), ('spell_proc', 954268), ('spell_proc', 1584443);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 280645 AND `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(280645, 280646, 2, 'WCME: Sunwell carries its 3 sec charm, fear and sleep dispel (280646 -> 280647)');

DELETE FROM `spell_proc` WHERE `SpellId` IN (283386, 954268, 1584443);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(283386, 0, 0, 0x0, 0x0, 0x0, 0x100000, 0x0, 0x0, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(954268, 0, 0, 0x0, 0x0, 0x0, 0x100000, 0x0, 0x0, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(1584443, 0, 0, 0x0, 0x0, 0x0, 0x100000, 0x0, 0x0, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 280110 AND `ScriptName` = 'aura_ascension_stormcloak';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (283386, 954268, 1584443) AND
    `ScriptName` = 'spell_wcme_b20g_temporal_shield';
DELETE FROM `spell_script_names` WHERE `spell_id` = 280120 AND `ScriptName` = 'spell_wcme_b20g_timeguard';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280110, 'aura_ascension_stormcloak'),
(283386, 'spell_wcme_b20g_temporal_shield'),
(954268, 'spell_wcme_b20g_temporal_shield'),
(1584443, 'spell_wcme_b20g_temporal_shield'),
(280120, 'spell_wcme_b20g_timeguard');

-- Ability review batch 20 (17 Dec 2026), group H: priority-1 code rows. Paraphrased; no tooltip text. The behaviour
-- is C++ (patch 55, review batch 20 group H); these rows give it data.
-- 1. Wraith (chain 284732, 284753, 284754, 284735-284737; also the same ability's other copies 982593-982596 and
--    1588003, 1588005-1588007): every rank chain is bound to spell_wcme_b20h_wraith, which keeps the damage the direct
--    hit dealt on the haunt and heals the rogue for it when the haunt ends or is dispelled. The per combo point attack
--    power and spell power shares are C++ too (they find the chains by id).
-- 1b. Wraith's Epic Mystic Enchant (982592): its tooltip turns Haunt into Wraith (982593), but its data names no spell
--    to swap, so nothing happened. It now teaches Wraith 982593 while active (added next to Haunt, as the other
--    transforms in file 008). Its chance per combo point to trigger Ghastly Wraith is its own data (982597, 982598).
-- 2. Draconic Knowledge (talent 435691-435693): new hidden server-side helpers 1190104-1190108, owner area auras the
--    tamed dragon casts with the amount from its Intellect: 1190104 haste rating (Bronze), 1190105 mana per 5 sec
--    (Blue), 1190106 crit rating (Red), 1190107 healing done (effect 0, Green) and spell damage (effect 1, any other
--    dragon), 1190108 attack power (Black). Cloned from the Mystic Enchant copy's haste helper (1445684); no client
--    row, so no buff icon shows.
-- 3. Draconic Knowledge's Mystic Enchant copy (1435693): its spell power helper (1445686) gave 20% of the dragon's
--    Intellect; its tooltip says 16%, so the server row's base points drop by 4 (amount 16).
-- Umbral Wounds (299000) and Point of No Escape (53298, 53299, Mystic Enchant 953298) need no rows: the C++ reads their
-- auras directly.
-- No 000-reset edits: the binding is a spell_wcme_ script, the spell_dbc rows are listed in wcme_owned, and 000-reset
-- empties wcme_enchant_teach.
-- Safe to run again: 000-reset removes every owned spell_dbc row and every spell_wcme_ binding first. Not tested in
-- game: unverified. The enchant's teach row and the 16% spell power row work at once; until the next build, Wraith's
-- binding names an unknown script (logged, nothing changes) and the helpers are unused.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 1190104), ('spell_dbc', 1190105), ('spell_dbc', 1190106), ('spell_dbc', 1190107),
('spell_dbc', 1190108), ('spell_dbc', 1445686);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (-284732, -982593, -1588003)
    AND `ScriptName` = 'spell_wcme_b20h_wraith';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-284732, 'spell_wcme_b20h_wraith'),
(-982593, 'spell_wcme_b20h_wraith'),
(-1588003, 'spell_wcme_b20h_wraith');

DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 982592;
INSERT INTO `wcme_enchant_teach` (`enchant_spell`, `taught_spell`, `comment`) VALUES
(982592, 982593, 'Wraith (Epic): teaches Wraith 982593, the ability it turns Haunt into (transform)');

DELETE FROM `spell_dbc` WHERE `ID` IN (1190104, 1190105, 1190106, 1190107, 1190108, 1445686);
INSERT INTO `spell_dbc` VALUES
(1190104, 0, 0, 0, 536870912, 0, 0, 268435456, 1048576, 0, 0, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 143, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 12, 0, 0, 189, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 917504, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1701, 0, 50, 'Draconic Knowledge (Bronze: haste rating)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190105, 0, 0, 0, 536870912, 0, 0, 268435456, 1048576, 0, 0, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 143, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 12, 0, 0, 85, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1701, 0, 50, 'Draconic Knowledge (Blue: mana per 5 sec)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190106, 0, 0, 0, 536870912, 0, 0, 268435456, 1048576, 0, 0, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 143, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 12, 0, 0, 189, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1792, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1701, 0, 50, 'Draconic Knowledge (Red: crit rating)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190107, 0, 0, 0, 536870912, 0, 0, 268435456, 1048576, 0, 0, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 143, 143, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 12, 12, 0, 135, 13, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 126, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1701, 0, 50, 'Draconic Knowledge (Green healing, other spell damage)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190108, 0, 0, 0, 536870912, 0, 0, 268435456, 1048576, 0, 0, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 143, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 12, 0, 0, 344, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1701, 0, 50, 'Draconic Knowledge (Black: attack power)', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1445686, 0, 0, 0, 536870912, 0, 0, 268435456, 1048576, 0, 0, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 143, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 15, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 12, 0, 0, 345, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4667, 0, 50, 'Draconic Knowledge', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
