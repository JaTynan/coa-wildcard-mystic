-- Ability review batch 59 (21 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 59 group A section); until then their bindings are only logged and
-- nothing here changes what a player sees.
-- 1. A New Dawn (talent 41345, 760189-760191; Mystic Enchant copy 1180430): no rows. With the build the buff Light of
--    Dawn leaves on each ally it heals (760192 from the core proc row on 760191; the enchant's 1180431 from its core
--    rule) adds its 20% to your next direct Flash of Light, Holy Light or Holy Shock heal on that ally and is used up
--    by it. Family flags alone also match Unholy Light, Crusader's Promise and Light of the Guardian, so the build
--    checks the spell's name too.
-- 2. Light of Dawn (ability 41293, 760106 and 760134-760141; the CoA chain 2110106 and 2110134-2110141, same text):
--    with the build the cone skips allies at full health and, when more injured allies stand in it than the spell
--    may heal, keeps the most injured ones. No healing-power share is added (the text names none).
-- 3. Inner Light (talent 41873, 410010-410012): no rows. With the build its second value (10/20/30%) raises Shield of
--    Righteousness's self-heal (53600's heal from patch 55, the only Shield of Righteousness heal a player has); the
--    talent's healing modifier names the unused heal spell 853601 and never reached it.
-- 4. Void Eruption (ability 41296, 760122 and 760142-760148): with the build each enemy the blast hits adds 0.5 sec
--    to the Void buff (760185, 5 sec, so up to 10 sec at 10 enemies), the buff's third value (20%) raises your
--    periodic Shadow damage from priest spells, and in Shadowform the blast puts the highest rank of Shadow Word: Pain
--    you know (stock or CoA chain) on each enemy hit. The CoA chain 2110122 (the Legendary enchant 1398184, which a
--    Hero can pick) is a different spell: its rank 1 already has its Shadow Word: Pain spread (029's script) and its
--    Void-Touched buff (data); this file binds the same script to its ranks 2110142-2110148 too.
-- 5. Combat Readiness (ability 41951, 86378; the CoA copy 1436378 that Mystic Enchant 1234954 teaches; 993031): new
--    proc rows let it see every melee or ranged attack, ability or harmful spell that hits you (also when absorbed);
--    the trigger effect is switched off, so before the build nothing happens. With the build each hit adds a Combat
--    Insight stack (86379; 1436379 for the CoA copy), whose first value counts against monsters and third against
--    players (the data applied both to everyone), and the buff ends once its 10 sec "not attacked" timer (886378,
--    2236378, refreshed by every stack) runs out.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 86378), ('spell_proc', 993031),
    ('spell_proc', 1436378);

DELETE FROM `spell_proc` WHERE `SpellId` IN (86378, 993031, 1436378);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(86378, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x7, 0x0, 0x403, 0x0, 0x1, 0, 100, 0, 0),
(993031, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x7, 0x0, 0x403, 0x0, 0x1, 0, 100, 0, 0),
(1436378, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x7, 0x0, 0x403, 0x0, 0x1, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b59a_light_of_dawn',
    'spell_wcme_b59a_void_eruption', 'spell_wcme_b59a_combat_readiness', 'spell_wcme_b59a_combat_readiness_idle');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(760106, 'spell_wcme_b59a_light_of_dawn'), (760134, 'spell_wcme_b59a_light_of_dawn'),
(760135, 'spell_wcme_b59a_light_of_dawn'), (760136, 'spell_wcme_b59a_light_of_dawn'),
(760137, 'spell_wcme_b59a_light_of_dawn'), (760138, 'spell_wcme_b59a_light_of_dawn'),
(760139, 'spell_wcme_b59a_light_of_dawn'), (760140, 'spell_wcme_b59a_light_of_dawn'),
(760141, 'spell_wcme_b59a_light_of_dawn'), (2110106, 'spell_wcme_b59a_light_of_dawn'),
(2110134, 'spell_wcme_b59a_light_of_dawn'), (2110135, 'spell_wcme_b59a_light_of_dawn'),
(2110136, 'spell_wcme_b59a_light_of_dawn'), (2110137, 'spell_wcme_b59a_light_of_dawn'),
(2110138, 'spell_wcme_b59a_light_of_dawn'), (2110139, 'spell_wcme_b59a_light_of_dawn'),
(2110140, 'spell_wcme_b59a_light_of_dawn'), (2110141, 'spell_wcme_b59a_light_of_dawn'),
(760122, 'spell_wcme_b59a_void_eruption'), (760142, 'spell_wcme_b59a_void_eruption'),
(760143, 'spell_wcme_b59a_void_eruption'), (760144, 'spell_wcme_b59a_void_eruption'),
(760145, 'spell_wcme_b59a_void_eruption'), (760146, 'spell_wcme_b59a_void_eruption'),
(760147, 'spell_wcme_b59a_void_eruption'), (760148, 'spell_wcme_b59a_void_eruption'),
(86378, 'spell_wcme_b59a_combat_readiness'), (993031, 'spell_wcme_b59a_combat_readiness'),
(1436378, 'spell_wcme_b59a_combat_readiness'),
(886378, 'spell_wcme_b59a_combat_readiness_idle'), (2236378, 'spell_wcme_b59a_combat_readiness_idle');

-- Ability review batch 59 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 59 group B section); until then their bindings are only logged and
-- nothing here changes what a player sees.
-- 1. Meditate (ability 42108, 965426, the only copy a player can get): with the build each tick restores 6% of your
--    base mana instead of a flat 6 mana, and the restore lasts 6 sec for each combo point the finishing move spends
--    (up to 30 sec at 5 points). The Forbidden Technique script on the same spell keeps working beside it.
-- 2. Smoke Bomb (ability 41952, 954501; the 2304501 copy too): no rows. With the build the cloud also marks allies
--    standing in it, and an enemy of the bomb's caster cannot aim a single-target spell from outside the cloud at a
--    unit inside it, or from inside at a unit outside (the core's Witch Hunter smoke rule; area spells still work).
-- 3. Roll the Bones (ability 41290, 760080): new proc rows let Lesser and Greater Ruthless Precision (760088,
--    760089) see finishing moves; every effect is switched off, so before the build they do nothing. With the build a
--    finishing move you cast has a 10% (Lesser) or 20% (Greater) chance to leave you with every combo point it spent.
--    The CoA copy 2110080 (the Legendary enchant 1398179, which a Hero can pick) had no roll at all: with the build it
--    rolls six dice over its six buffs and grants the ones that came up most often (one buff about 59% of the time,
--    two 35%, three 4%, five 1.5%), for 6 sec per combo point spent, replacing the last roll. Its Ruthless Precision
--    (2110087) keeps combo points like the Hero copy's (30%), Broadside (2110082) gives 1 more combo point to each
--    combo point generator you cast, and True Bearing (2110086) takes 2 sec per combo point spent off Adrenaline Rush.
--    Skull and Crossbones, Buried Treasure and Grand Melee already work from their data. Only the new script grants
--    these buffs, so their proc rows change nothing before the build.
-- 4. Booming Echoes (talent 41033, rank 3 863372 holds the capstone): with the build a Flame Shock gives the Fire
--    version of the buff (863376) and a Frost Shock the Frost version (863377) instead of always the Nature one
--    (863375, still given by Earth Shock); the buffs no longer end early at your next Flame Shock, and Elemental
--    Assassin's extra percent reaches all three. The +5/10/15% shock damage was already live.
-- 5. Capacitor Totem (ability 41956, 954518-954594; the 2304518 chain too): with the build its blast (954519, and
--    2304519) deals four times its damage to monsters that are immune to stuns by their template. Every
--    Static Charge rank gets the script, since with the build each totem rank casts its own rank.
-- Lead: every row is a spell_wcme_ binding or listed in wcme_owned (the core has no spell_proc row for 760088 or
-- 760089), so 000-reset takes it all back. Safe to run again: this file deletes its own rows before inserting. Not
-- tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 760088), ('spell_proc', 760089),
    ('spell_proc', 2110082), ('spell_proc', 2110086), ('spell_proc', 2110087);

DELETE FROM `spell_proc` WHERE `SpellId` IN (760088, 760089, 2110082, 2110086, 2110087);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(760088, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x5, 0x0, 0x0, 0x3, 0, 100, 0, 0),
(760089, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x5, 0x0, 0x0, 0x3, 0, 100, 0, 0),
(2110082, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x2, 0x0, 0x0, 0x4, 0, 100, 0, 0),
(2110086, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x1, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(2110087, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x5, 0x0, 0x0, 0x3, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b59b_meditate', 'spell_wcme_b59b_meditate_mana',
    'spell_wcme_b59b_ruthless_precision', 'spell_wcme_b59b_booming_echoes', 'spell_wcme_b59b_static_charge',
    'spell_wcme_b59b_coa_roll_the_bones', 'spell_wcme_b59b_broadside', 'spell_wcme_b59b_true_bearing');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(965426, 'spell_wcme_b59b_meditate'),
(965426, 'spell_wcme_b59b_meditate_mana'),
(760088, 'spell_wcme_b59b_ruthless_precision'), (760089, 'spell_wcme_b59b_ruthless_precision'),
(2110087, 'spell_wcme_b59b_ruthless_precision'), (2110080, 'spell_wcme_b59b_coa_roll_the_bones'),
(2110082, 'spell_wcme_b59b_broadside'), (2110086, 'spell_wcme_b59b_true_bearing'),
(863372, 'spell_wcme_b59b_booming_echoes'),
(954519, 'spell_wcme_b59b_static_charge'), (954595, 'spell_wcme_b59b_static_charge'),
(954596, 'spell_wcme_b59b_static_charge'), (954597, 'spell_wcme_b59b_static_charge'),
(954598, 'spell_wcme_b59b_static_charge'), (954599, 'spell_wcme_b59b_static_charge'),
(954600, 'spell_wcme_b59b_static_charge'), (954601, 'spell_wcme_b59b_static_charge'),
(2304519, 'spell_wcme_b59b_static_charge'), (2304595, 'spell_wcme_b59b_static_charge'),
(2304596, 'spell_wcme_b59b_static_charge'), (2304597, 'spell_wcme_b59b_static_charge'),
(2304598, 'spell_wcme_b59b_static_charge'), (2304599, 'spell_wcme_b59b_static_charge'),
(2304600, 'spell_wcme_b59b_static_charge'), (2304601, 'spell_wcme_b59b_static_charge');

-- Void Eruption (group A, entry 4): ranks 2-8 of the CoA chain get 029's Shadow Word: Pain spread, as rank 1 has.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (2110142, 2110143, 2110144, 2110145, 2110146, 2110147, 2110148)
    AND `ScriptName` = 'spell_wcme_void_eruption';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(2110142, 'spell_wcme_void_eruption'), (2110143, 'spell_wcme_void_eruption'), (2110144, 'spell_wcme_void_eruption'),
(2110145, 'spell_wcme_void_eruption'), (2110146, 'spell_wcme_void_eruption'), (2110147, 'spell_wcme_void_eruption'),
(2110148, 'spell_wcme_void_eruption');
