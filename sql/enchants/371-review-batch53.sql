-- Ability review batch 53 (21 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 53 group A section); until then their bindings are only logged.
-- 1. Controlled Chaos (talent 36585, 272765; Mystic Enchant 1692602 teaches the same spell): the talent fired on every
--    harmful spell hit, instant ones too. Its new proc row watches the end of each harmful spell cast (the client
--    data's own trigger, once per cast instead of once per enemy hit), and with the build only a spell whose data has
--    a cast time counts (not triggered casts, auto shots or Chaos Bolt itself); each takes 2 sec off Chaos Bolt
--    (272775, every rank, already live).
-- 2. Eccentric Elementalist (talent 36445, 270989; Mystic Enchant 1692897), Wacky Wizardry (talent 36597, 272919;
--    Mystic Enchant 1692611) and Zany Zealot (talent 36442, 270896; Mystic Enchant 1692894): each enchant teaches its
--    talent's spell. Their trigger was an empty dummy and they rolled on any class's harmful spell. The new proc rows
--    watch your own spell casts, and with the build the shared random class spell script (as file 359 gave Crazy
--    Cultist) makes an offensive Shaman, Mage or Priest spell cast at an enemy have the spell data's 25% chance to cast
--    a random damaging spell of that class you know, usable right now, at that enemy for free.
-- 3. Faultline Fury (talent 43133, 289193; Mystic Enchant 1725427 teaches the same spell): the core rule granted
--    Seismic Pressure (289194, 30 sec, up to 4 stacks) from Sundering; it now grants it from Lava Lash (60103 and the
--    CoA 1160103). The stack buff's own modifier is a type the core does not know, so with the build a Sundering cast
--    uses all stacks and deals 289194's value (100%) more per stack to each monster it hits, and puts Seismic
--    Vulnerability (289196, 12 sec) on each of them; Lava Lash then deals that debuff's value (100%) more to a
--    monster carrying your copy. 289196 is copied with its damage-taken effect turned into a dummy: the client's class
--    mask also reached Lava Sweep, Ice Lash, Upheaval and the other Lash spells, and players.
-- Lead: 000-reset must put the core's Faultline Fury rule back: spells '760121 760396 760397 760398 760399' on
-- enchant_spell 289193, effect 0, rule 0. Every other row is listed in wcme_owned (the core has none for these ids)
-- and every binding is a spell_wcme_ name. Before the build: Controlled Chaos counts instant harmful spells as
-- today (once per cast, misses too); the three random spell talents trigger their empty dummies (nothing happens);
-- Lava Lash grants Seismic Pressure stacks that do nothing and Sundering no longer does; 289196 is never cast.
-- Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 272765), ('spell_proc', 270989),
    ('spell_proc', 272919), ('spell_proc', 270896), ('spell_dbc', 289196);

UPDATE `coa_mystic_enchant_proc` SET `spells` = '60103 1160103'
    WHERE `enchant_spell` = 289193 AND `effect` = 0 AND `rule` = 0;

DELETE FROM `spell_proc` WHERE `SpellId` IN (272765, 270989, 272919, 270896);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272765, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 0, 0, 0),
(270989, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 0, 0, 0),
(272919, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 0, 0, 0),
(270896, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 0, 0, 0);

DELETE FROM `spell_dbc` WHERE `ID` = 289196;
INSERT INTO `spell_dbc` VALUES
(289196, 0, 1, 0, 2097152, 131208, 16777220, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 20, 20, 29, 0, 0, 0, 0, 0, 6, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 99, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 5061, 0, 0, 'Seismic Vulnerability', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b53a_controlled_chaos',
    'spell_wcme_b53a_random_class_spell', 'spell_wcme_b53a_faultline_sundering', 'spell_wcme_b53a_faultline_lava_lash');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(272765, 'spell_wcme_b53a_controlled_chaos'),
(270989, 'spell_wcme_b53a_random_class_spell'),
(272919, 'spell_wcme_b53a_random_class_spell'),
(270896, 'spell_wcme_b53a_random_class_spell'),
(271588, 'spell_wcme_b53a_faultline_sundering'), (760121, 'spell_wcme_b53a_faultline_sundering'),
(760396, 'spell_wcme_b53a_faultline_sundering'), (760397, 'spell_wcme_b53a_faultline_sundering'),
(760398, 'spell_wcme_b53a_faultline_sundering'), (760399, 'spell_wcme_b53a_faultline_sundering'),
(2110121, 'spell_wcme_b53a_faultline_sundering'),
(60103, 'spell_wcme_b53a_faultline_lava_lash'), (1160103, 'spell_wcme_b53a_faultline_lava_lash');

-- Ability review batch 53 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 53 group B section); until then their bindings are only logged.
-- 1. Frozen Munitions (talent 36967, 277499): its proc row lets hunter-family attacks and Auto Shot add a stack
--    (277504, at most 3; with the build one per attack, however many targets it hits). The stack buff and the
--    Frostbolt buff (277503) are copied as plain holders; the Frostbolt copy cuts cast time per stack through
--    wcme_spellaffect_dbc 970100-970131 (both Frostbolt rank chains). With the build each hit also stacks 277503, and
--    the next Ice Lance, Frostbolt or Frozen Orb uses every stack: Ice Lance deals more per stack on a 1 sec global
--    cooldown, Frostbolt deals more per stack to monsters, Frozen Orb's pulses deal more per stack (helper 1190541,
--    every Frozen Orb rank). Until the build the stacks show but change nothing.
-- 2. Shadow Counter (ability 36670, 273990; Legendary 800324): both copies gain the stock loss-of-control immunity
--    set while channelling; 273990 also ignores interrupts through the hidden helper 1190543 (spell_linked_spell,
--    live after a restart). With the build every direct hit is absorbed (273990: from players only) and the first
--    one sends the Hero to the attacker (273990: Shadowstep 36554; 800324: its own strike 681495). 800324's text
--    names loss of control only, so it gets no interrupt or silence immunity.
-- 3. Shielded Slash (ability 37662, 285790-286168): ranks 2-8 now hit the same area as rank 1 (live after a
--    restart). With the build each hit adds the Hero's shield block value, capped as Shield Slam caps it.
-- 4. Shot Weaving (talent 36724, 274591): Gunslinger's Barrage (274600) takes 40% of spell power and 40% of ranged
--    attack power, as the talent's own text gives them (Barrage's own text differs; live after a restart). With the
--    build, on a Path of Agility or Duality, an Arcane Missiles channel under Missile Barrage is faster (helper
--    1190542) and a critical Gunslinger's Barrage starts Piercing Shots for a Hero who has it.
-- 5. Shroud of Concealment (talent 37561, 285009; Epic 977739): the core rule could not work for spells with a cast
--    time (Stealth is gone before the cast ends), so its chance is set to 0. With the build a damaging spell with a
--    cast time that breaks Stealth keeps the short stealth 283725 from the cast's start until 1 sec after it is cast
--    or stopped; the Epic (Mage spells) gives its 991784 for 1 sec from the cast's start, as its own text says.
--    Until the build the talent does nothing, as it did for cast-time spells before.
-- Lead: 000-reset must put the core's Shroud of Concealment rule back (chance 100 on enchant_spell 285009, effect 0,
-- rule 0). Every other row is listed in wcme_owned (the core has none for these ids), the linked row's comment starts
-- WCME:, bindings are spell_wcme_ names and 000-reset empties wcme_spellaffect_dbc. Safe to run again: this file
-- deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 273990), ('spell_dbc', 800324),
    ('spell_dbc', 277504), ('spell_dbc', 277503), ('spell_dbc', 285791), ('spell_dbc', 286163),
    ('spell_dbc', 286164), ('spell_dbc', 286165), ('spell_dbc', 286166), ('spell_dbc', 286167),
    ('spell_dbc', 286168), ('spell_dbc', 1190541), ('spell_dbc', 1190542), ('spell_dbc', 1190543),
    ('spell_proc', 277499), ('spell_bonus_data', 274600);

UPDATE `coa_mystic_enchant_proc` SET `chance` = 0 WHERE `enchant_spell` = 285009 AND `effect` = 0 AND `rule` = 0;

DELETE FROM `spell_dbc` WHERE `ID` IN (273990, 800324, 277504, 277503, 285791, 286163, 286164, 286165, 286166,
    286167, 286168, 1190541, 1190542, 1190543);
INSERT INTO `spell_dbc` VALUES
(273990, 1158, 1, 0, 327680, 1028, 0, 0, 524288, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 1, 0, 31756, 174760, 100, 1, 0, 50, 50, 39, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, 4999, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 147, 69, 147, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1733, 127, 27, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32756, 0, 27423, 0, 0, 'Shadow Counter', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(800324, 1158, 1, 0, 327680, 1028, 0, 0, 524288, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 13000, 1, 0, 31756, 174760, 100, 1, 0, 8, 8, 39, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, 4999, 3999, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 147, 69, 69, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1733, 127, 127, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 32756, 0, 27423, 0, 0, 'Shadow Counter', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(277504, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 35, 35, 18, 3, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -34, 49, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 4, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 42832, 0, 5297, 0, 0, 'Frozen Munitions', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(277503, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 35, 35, 18, 3, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -35, 49, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5297, 0, 10, 'Frozen Munitions - Frostbolt', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(285791, 0, 0, 0, 65552, 134217728, 1073745920, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 0, 0, 0, 0, 0, 101, 0, 0, 30, 30, 0, 1, 200, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 64, 0, 2, 0, 0, 6, 0, 0, 0.0, 0.0, 0.0, 138, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 219, 0, 2779, 2779, 50, 'Shielded Slash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 0, 3, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(286163, 0, 0, 0, 65552, 134217728, 1073741824, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 0, 0, 0, 0, 0, 101, 0, 0, 40, 40, 0, 1, 200, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 64, 0, 2, 0, 0, 8, 0, 0, 0.0, 0.0, 0.0, 158, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 219, 0, 2779, 2779, 50, 'Shielded Slash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 0, 3, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(286164, 0, 0, 0, 65552, 134217728, 1073741824, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 0, 0, 0, 0, 0, 101, 0, 0, 50, 50, 0, 1, 200, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 64, 0, 2, 0, 0, 8, 0, 0, 0.0, 0.0, 0.0, 178, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 219, 0, 2779, 2779, 50, 'Shielded Slash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 0, 3, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(286165, 0, 0, 0, 65552, 134217728, 1073741824, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 0, 0, 0, 0, 0, 101, 0, 0, 56, 56, 0, 1, 200, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 64, 0, 2, 0, 0, 10, 0, 0, 0.0, 0.0, 0.0, 199, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 219, 0, 2779, 2779, 50, 'Shielded Slash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 0, 3, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(286166, 0, 0, 0, 65552, 134217728, 1073741824, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 0, 0, 0, 0, 0, 101, 0, 0, 65, 65, 0, 1, 200, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 64, 0, 2, 0, 0, 11, 0, 0, 0.0, 0.0, 0.0, 219, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 219, 0, 2779, 2779, 50, 'Shielded Slash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 0, 3, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(286167, 0, 0, 0, 65552, 134217728, 1073741824, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 0, 0, 0, 0, 0, 101, 0, 0, 72, 72, 0, 1, 200, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 64, 0, 2, 0, 0, 16, 0, 0, 0.0, 0.0, 0.0, 334, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 219, 0, 2779, 2779, 50, 'Shielded Slash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 0, 3, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(286168, 0, 0, 0, 65552, 134217728, 1073741824, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 0, 0, 0, 0, 0, 101, 0, 0, 77, 77, 0, 1, 200, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 64, 0, 2, 0, 0, 60, 0, 0, 0.0, 0.0, 0.0, 395, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 219, 0, 2779, 2779, 50, 'Shielded Slash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 0, 3, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190541, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 35, 35, 31, 3, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 1, 0.0, 0.0, 0.0, 19, 0, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5297, 0, 0, 'Frozen Munitions - Frozen Orb', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190542, 0, 0, 0, 2147811712, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 107, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 19, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2048, 0, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 1, 0, 100, 'Shot Weaving', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190543, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 68, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24752, 0, 0, 'Shadow Counter', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 970100 AND 970131;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(970100, 277503, 116),
(970101, 277503, 205),
(970102, 277503, 837),
(970103, 277503, 7322),
(970104, 277503, 8406),
(970105, 277503, 8407),
(970106, 277503, 8408),
(970107, 277503, 10179),
(970108, 277503, 10180),
(970109, 277503, 10181),
(970110, 277503, 25304),
(970111, 277503, 27071),
(970112, 277503, 27072),
(970113, 277503, 38697),
(970114, 277503, 42841),
(970115, 277503, 42842),
(970116, 277503, 1100116),
(970117, 277503, 1100205),
(970118, 277503, 1100837),
(970119, 277503, 1107322),
(970120, 277503, 1108406),
(970121, 277503, 1108407),
(970122, 277503, 1108408),
(970123, 277503, 1110179),
(970124, 277503, 1110180),
(970125, 277503, 1110181),
(970126, 277503, 1125304),
(970127, 277503, 1127071),
(970128, 277503, 1127072),
(970129, 277503, 1138697),
(970130, 277503, 1142841),
(970131, 277503, 1142842);

DELETE FROM `spell_proc` WHERE `SpellId` = 277499;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(277499, 0, 0, 0x0, 0x0, 0x0, 0x150, 0x1, 0x2, 0x0, 0x0, 0x6, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 274600;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(274600, 0.4, 0, 0.4, 0, 'Gunslinger''s Barrage: the talent text''s spell power and ranged attack power shares');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 273990 AND `spell_effect` = 1190543
    AND `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(273990, 1190543, 2, 'WCME: Shadow Counter: interrupt immunity while channelling');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b53b_frozen_munitions',
    'spell_wcme_b53b_frozen_munitions_spend', 'spell_wcme_b53b_frozen_munitions_orb', 'spell_wcme_b53b_shadow_counter',
    'spell_wcme_b53b_shielded_slash');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(277499, 'spell_wcme_b53b_frozen_munitions'),
(-116, 'spell_wcme_b53b_frozen_munitions_spend'),
(-1100116, 'spell_wcme_b53b_frozen_munitions_spend'),
(30455, 'spell_wcme_b53b_frozen_munitions_spend'),
(30483, 'spell_wcme_b53b_frozen_munitions_spend'),
(30484, 'spell_wcme_b53b_frozen_munitions_spend'),
(42913, 'spell_wcme_b53b_frozen_munitions_spend'),
(42914, 'spell_wcme_b53b_frozen_munitions_spend'),
(300908, 'spell_wcme_b53b_frozen_munitions_spend'),
(300909, 'spell_wcme_b53b_frozen_munitions_spend'),
(1130455, 'spell_wcme_b53b_frozen_munitions_spend'),
(1130456, 'spell_wcme_b53b_frozen_munitions_spend'),
(1130457, 'spell_wcme_b53b_frozen_munitions_spend'),
(1142913, 'spell_wcme_b53b_frozen_munitions_spend'),
(1142914, 'spell_wcme_b53b_frozen_munitions_spend'),
(1142915, 'spell_wcme_b53b_frozen_munitions_spend'),
(1142916, 'spell_wcme_b53b_frozen_munitions_spend'),
(-760014, 'spell_wcme_b53b_frozen_munitions_orb'),
(-2110014, 'spell_wcme_b53b_frozen_munitions_orb'),
(273990, 'spell_wcme_b53b_shadow_counter'),
(800324, 'spell_wcme_b53b_shadow_counter'),
(285790, 'spell_wcme_b53b_shielded_slash'),
(285791, 'spell_wcme_b53b_shielded_slash'),
(286163, 'spell_wcme_b53b_shielded_slash'),
(286164, 'spell_wcme_b53b_shielded_slash'),
(286165, 'spell_wcme_b53b_shielded_slash'),
(286166, 'spell_wcme_b53b_shielded_slash'),
(286167, 'spell_wcme_b53b_shielded_slash'),
(286168, 'spell_wcme_b53b_shielded_slash');
