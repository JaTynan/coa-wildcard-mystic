-- Ability review batch 83 (22 Dec 2026), group A: re-check of the elemental strikes. Paraphrased; no tooltip text.
-- 1. Light Breaker, Rime Breaker, Storm Breaker (907540-907548, 907580-907588, 907600-907608; Mystic Enchants 852090,
--    852092 and 852093 teach them): the text gives a two-handed weapon 80% of the weapon percentage; nothing did it.
--    They now use spell_wcme_b26b_flare_breaker, which batch 26 made for their sibling Flare Breaker: the flat damage
--    per Sunder Armor stays whole.
-- 2. Storm Mangle (939300 and ranks; Mystic Enchant 850073 teaches it): the text says its bleed debuff does not stack
--    with similar ones, but it sat outside the core's Bleed Debuffs group, so Storm Mangle beside Mangle or Trauma
--    raised Shred and Maul damage twice. Its Cat and Bear first ranks (939320, 939340) join the core's Mangle groups 1031 and
--    1030 (part of 1033), with the other five elements' (Aether, Dusk, Dawn, Flame, Frost), which are the same debuff.
--    Berserk also clears its Bear cooldown (spell_wcme_b83a_berserk_mangle, next build; before it, as now).
-- 3. The six Siphons (913192-913251: Flame, Frost, Storm, Shadow, Holy, Aether; Mystic Enchants 852171-852176 teach
--    them) count as Death Strike. With the next build a full Bloodletter's Rhythm makes them free too, and
--    spell_wcme_b83a_siphon_rhythm spends it; Threat of Thassarian's off-hand hit uses their own school (patch 55).
--    Until the build both new names are unknown scripts (logged) and nothing changes for them.
-- 4. The random enchants of file 011 that name their targets one by one now name these too: Powerful, Critical, Brutal,
--    Accurate and Focused Devastate the three Breakers; the same five for Mangle (Cat) and for Mangle (Bear) Storm
--    Mangle's Cat and Bear spells. The Focused ones raise a spell power share, so like on Devastate and Mangle they only
--    count while something else gives such a share. A number above 4294000000 is a negative spell id: every rank of the
--    chain that starts with that spell.
-- Safe to run again: 000-reset takes the group rows and every spell_wcme_ binding out and empties wcme_spellaffect_dbc
-- first; this file deletes its own rows before inserting. Not tested in game: unverified.

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b26b_flare_breaker' AND
    (`spell_id` BETWEEN 907540 AND 907548 OR `spell_id` BETWEEN 907580 AND 907588 OR
    `spell_id` BETWEEN 907600 AND 907608);
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b83a_siphon_rhythm',
    'spell_wcme_b83a_berserk_mangle');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(907540, 'spell_wcme_b26b_flare_breaker'),
(907541, 'spell_wcme_b26b_flare_breaker'),
(907542, 'spell_wcme_b26b_flare_breaker'),
(907543, 'spell_wcme_b26b_flare_breaker'),
(907544, 'spell_wcme_b26b_flare_breaker'),
(907545, 'spell_wcme_b26b_flare_breaker'),
(907546, 'spell_wcme_b26b_flare_breaker'),
(907547, 'spell_wcme_b26b_flare_breaker'),
(907548, 'spell_wcme_b26b_flare_breaker'),
(907580, 'spell_wcme_b26b_flare_breaker'),
(907581, 'spell_wcme_b26b_flare_breaker'),
(907582, 'spell_wcme_b26b_flare_breaker'),
(907583, 'spell_wcme_b26b_flare_breaker'),
(907584, 'spell_wcme_b26b_flare_breaker'),
(907585, 'spell_wcme_b26b_flare_breaker'),
(907586, 'spell_wcme_b26b_flare_breaker'),
(907587, 'spell_wcme_b26b_flare_breaker'),
(907588, 'spell_wcme_b26b_flare_breaker'),
(907600, 'spell_wcme_b26b_flare_breaker'),
(907601, 'spell_wcme_b26b_flare_breaker'),
(907602, 'spell_wcme_b26b_flare_breaker'),
(907603, 'spell_wcme_b26b_flare_breaker'),
(907604, 'spell_wcme_b26b_flare_breaker'),
(907605, 'spell_wcme_b26b_flare_breaker'),
(907606, 'spell_wcme_b26b_flare_breaker'),
(907607, 'spell_wcme_b26b_flare_breaker'),
(907608, 'spell_wcme_b26b_flare_breaker'),
(50334, 'spell_wcme_b83a_berserk_mangle'),
(1150334, 'spell_wcme_b83a_berserk_mangle'),
(913192, 'spell_wcme_b83a_siphon_rhythm'),
(913193, 'spell_wcme_b83a_siphon_rhythm'),
(913194, 'spell_wcme_b83a_siphon_rhythm'),
(913195, 'spell_wcme_b83a_siphon_rhythm'),
(913196, 'spell_wcme_b83a_siphon_rhythm'),
(913197, 'spell_wcme_b83a_siphon_rhythm'),
(913198, 'spell_wcme_b83a_siphon_rhythm'),
(913199, 'spell_wcme_b83a_siphon_rhythm'),
(913200, 'spell_wcme_b83a_siphon_rhythm'),
(913201, 'spell_wcme_b83a_siphon_rhythm'),
(913202, 'spell_wcme_b83a_siphon_rhythm'),
(913203, 'spell_wcme_b83a_siphon_rhythm'),
(913204, 'spell_wcme_b83a_siphon_rhythm'),
(913205, 'spell_wcme_b83a_siphon_rhythm'),
(913206, 'spell_wcme_b83a_siphon_rhythm'),
(913207, 'spell_wcme_b83a_siphon_rhythm'),
(913208, 'spell_wcme_b83a_siphon_rhythm'),
(913209, 'spell_wcme_b83a_siphon_rhythm'),
(913210, 'spell_wcme_b83a_siphon_rhythm'),
(913211, 'spell_wcme_b83a_siphon_rhythm'),
(913212, 'spell_wcme_b83a_siphon_rhythm'),
(913213, 'spell_wcme_b83a_siphon_rhythm'),
(913214, 'spell_wcme_b83a_siphon_rhythm'),
(913215, 'spell_wcme_b83a_siphon_rhythm'),
(913216, 'spell_wcme_b83a_siphon_rhythm'),
(913217, 'spell_wcme_b83a_siphon_rhythm'),
(913218, 'spell_wcme_b83a_siphon_rhythm'),
(913219, 'spell_wcme_b83a_siphon_rhythm'),
(913220, 'spell_wcme_b83a_siphon_rhythm'),
(913221, 'spell_wcme_b83a_siphon_rhythm'),
(913222, 'spell_wcme_b83a_siphon_rhythm'),
(913223, 'spell_wcme_b83a_siphon_rhythm'),
(913224, 'spell_wcme_b83a_siphon_rhythm'),
(913225, 'spell_wcme_b83a_siphon_rhythm'),
(913226, 'spell_wcme_b83a_siphon_rhythm'),
(913227, 'spell_wcme_b83a_siphon_rhythm'),
(913228, 'spell_wcme_b83a_siphon_rhythm'),
(913229, 'spell_wcme_b83a_siphon_rhythm'),
(913230, 'spell_wcme_b83a_siphon_rhythm'),
(913231, 'spell_wcme_b83a_siphon_rhythm'),
(913232, 'spell_wcme_b83a_siphon_rhythm'),
(913233, 'spell_wcme_b83a_siphon_rhythm'),
(913234, 'spell_wcme_b83a_siphon_rhythm'),
(913235, 'spell_wcme_b83a_siphon_rhythm'),
(913236, 'spell_wcme_b83a_siphon_rhythm'),
(913237, 'spell_wcme_b83a_siphon_rhythm'),
(913238, 'spell_wcme_b83a_siphon_rhythm'),
(913239, 'spell_wcme_b83a_siphon_rhythm'),
(913240, 'spell_wcme_b83a_siphon_rhythm'),
(913241, 'spell_wcme_b83a_siphon_rhythm'),
(913242, 'spell_wcme_b83a_siphon_rhythm'),
(913243, 'spell_wcme_b83a_siphon_rhythm'),
(913244, 'spell_wcme_b83a_siphon_rhythm'),
(913245, 'spell_wcme_b83a_siphon_rhythm'),
(913246, 'spell_wcme_b83a_siphon_rhythm'),
(913247, 'spell_wcme_b83a_siphon_rhythm'),
(913248, 'spell_wcme_b83a_siphon_rhythm'),
(913249, 'spell_wcme_b83a_siphon_rhythm'),
(913250, 'spell_wcme_b83a_siphon_rhythm'),
(913251, 'spell_wcme_b83a_siphon_rhythm');

DELETE FROM `spell_group` WHERE `id` IN (1030, 1031) AND `spell_id` BETWEEN 939020 AND 939340;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(1031, 939020),
(1031, 939080),
(1031, 939140),
(1031, 939200),
(1031, 939260),
(1031, 939320),
(1030, 939040),
(1030, 939100),
(1030, 939160),
(1030, 939220),
(1030, 939280),
(1030, 939340);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 972880 AND 972904;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(972880, 95059, 4294059756), (972881, 95059, 4294059716), (972882, 95059, 4294059696),
(972883, 95064, 4294059756), (972884, 95064, 4294059716), (972885, 95064, 4294059696),
(972886, 95071, 4294059756), (972887, 95071, 4294059716), (972888, 95071, 4294059696),
(972889, 95072, 4294059756), (972890, 95072, 4294059716), (972891, 95072, 4294059696),
(972892, 95079, 4294059756), (972893, 95079, 4294059716), (972894, 95079, 4294059696),
(972895, 97352, 4294027976), (972896, 97357, 4294027976), (972897, 97364, 4294027976),
(972898, 97365, 4294027976), (972899, 97372, 4294027976), (972900, 97378, 4294027956),
(972901, 97383, 4294027956), (972902, 97390, 4294027956), (972903, 97391, 4294027956),
(972904, 97398, 4294027956);

-- Ability review batch 83 (22 Dec 2026), group B: the elemental Slams and Steady Shots. Paraphrased; no tooltip text.
-- 1. Arcane, Shadow, Burning, Frozen, Storm and Brilliant Slam (43010 to 43014, 43033) say they take Slam's modifiers;
--    Flare, Frost, Holy and Locust Shot (43005 to 43007, 43009) say they take Steady Shot's. Modifiers with a class flag
--    reached them already. The random enchants of file 011 that name their targets one by one did not: Powerful,
--    Critical, Quick, Brutal and Accurate Slam, and Powerful, Critical, Concentrated, Brutal, Accurate and Focused Steady
--    Shot. They do now. Damage and critical strikes go on the hidden strike each Slam casts (903242 to 903247), cast
--    time and hit chance on the Slam itself. Focused Slam raises a spell power share, which Slam and these six lack:
--    no row. A number above 4294000000 is a negative spell id: every rank of the chain that starts with that spell.
--    Data only: live at the next start.
-- 2. The next build (patch 55, no row here): the six Slams roll to hit once instead of twice and add their flat damage in
--    full, not 65% of it; the four shots deal their extra damage to targets under any slow, not only Dazed ones.
-- 3. Files 003, 006 and 008 no longer give the Mystic Enchants that teach Frost Shot, Locust Shot and Arcane, Shadow,
--    Burning and Brilliant Slam a second spell or a twin's bonus: each teaches its own ability, which works.
-- Safe to run again: 000-reset empties wcme_spellaffect_dbc first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 972980 AND 973033;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(972980, 84036, 903242), (972981, 84036, 903243), (972982, 84036, 903244),
(972983, 84036, 903245), (972984, 84036, 903246), (972985, 84036, 903247),
(972986, 88894, 903242), (972987, 88894, 903243), (972988, 88894, 903244),
(972989, 88894, 903245), (972990, 88894, 903246), (972991, 88894, 903247),
(972992, 88901, 903242), (972993, 88901, 903243), (972994, 88901, 903244),
(972995, 88901, 903245), (972996, 88901, 903246), (972997, 88901, 903247),
(972998, 88897, 4294064196), (972999, 88897, 4294064186), (973000, 88897, 4294064176),
(973001, 88897, 4294064166), (973002, 88897, 4294064156), (973003, 88897, 4294059390),
(973004, 88902, 4294064196), (973005, 88902, 4294064186), (973006, 88902, 4294064176),
(973007, 88902, 4294064166), (973008, 88902, 4294064156), (973009, 88902, 4294059390),
(973010, 98784, 4294064236), (973011, 98784, 4294064228), (973012, 98784, 4294064220),
(973013, 98784, 4294064204), (973014, 98789, 4294064236), (973015, 98789, 4294064228),
(973016, 98789, 4294064220), (973017, 98789, 4294064204), (973018, 98795, 4294064236),
(973019, 98795, 4294064228), (973020, 98795, 4294064220), (973021, 98795, 4294064204),
(973022, 98796, 4294064236), (973023, 98796, 4294064228), (973024, 98796, 4294064220),
(973025, 98796, 4294064204), (973026, 98797, 4294064236), (973027, 98797, 4294064228),
(973028, 98797, 4294064220), (973029, 98797, 4294064204), (973030, 98804, 4294064236),
(973031, 98804, 4294064228), (973032, 98804, 4294064220), (973033, 98804, 4294064204);
