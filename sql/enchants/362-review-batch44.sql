-- Ability review batch 44 (20 Dec 2026), group C: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 44 group C section) for its main clause.
-- 1. Erupting Void (talent 37448, 284064 and Mystic Enchant 1693252; Mystic Enchants 3814 (978753) and 1235989
--    (1586397)): its only effect lengthened a Chaos Burn timer that no obtainable spell starts, so the talent did
--    nothing. The Backlash talent ranks (34935, 34938, 34939; CoA 1134935, 1134938, 1134939) are bound to
--    spell_wcme_b44c_erupting_void: each Backlash proc now sends out the copy's wave (284065, 978754, 1586398;
--    knockback and a 50% slow for 4 sec around you) and doubles that proc's 8 sec cooldown.
-- 2. Eruption (talent 36482, 271576; Mystic Enchant 1692523; CoA Mystic Enchant 1235331, 1568885): the buff (271584,
--    CoA 1568888) now lasts for one Pyroblast: the proc rows below use it up on the next Pyroblast hit (its crit bonus
--    counts for that hit). Using up the stock buff grants Flame Eruptions (271578, 6 sec), and the build's
--    spell_wcme_b44c_eruption_flametongue makes each Flametongue Attack (10444, CoA 1110444) also strike every other
--    enemy within 8 yards (assumed radius) for the same base damage. The CoA copy had no rule at all: rule 200 grants
--    its buff on Lava Lash and Fire Blast damage (every obtainable rank, stock and CoA), as its text says.
-- 3. Exorcist's Bite (talent 14329, 299960; Mystic Enchant 4824): C++ only, no rows here. The core's rule already
--    grants the buff (299961, 6 sec) on Exorcism damage; with the build, Deadly Bite (272353) raises its 40% share of
--    the triggering hit by the buff's 50% while the buff is up (assumed: 50% of the share, so 40% becomes 60%).
-- 4. Expunge (talent 37326, 283244 and Mystic Enchant 1693181; Mystic Enchant 3490, 926174; CoA Mystic Enchant
--    1235925, 1584001): the proc rows make Chimera Shot and Mongoose Bite (Chimera Shot alone for the CoA copy, as its
--    text says) apply Cobra Venom (283245, 965958, CoA 1584002); the client data pointed at Steady Shot. With the
--    build, reaching 3 stacks or the target dying expunges the venom: the stock copy bursts with 965941 (5.7 per
--    level, 0.35 spell power, 0.5 ranged attack power, 10 yards; Mystic Enchant 3490's copy bursts with the same
--    spell), the CoA copy with 1584004 (its scaled base, 0.2 ranged attack power), whose damage resets Chimera Shot
--    (stock 53209 and CoA 1153209) and restores 20% of base mana. The CoA venom ticks get their 0.03 ranged attack
--    power per stack. The CoA copy's 2 sec off Chimera Shot already works (its second effect). The proc rows match
--    Mongoose Bite by its own class flag and Chimera Shot by its own (Raptor Strike shares Mongoose Bite's first
--    word, so the client's word would have counted it too).
-- 5. Favour of the Spirit (talent 36664, 273922; Mystic Enchant 1692668): the core's rule cut Penance's cooldown on
--    every holy heal, overheal and Penance's own ticks included. spell_wcme_b44c_favour_spirit lets only heals that
--    restore health, and that neither are channeled nor come from a channel, count. The cut (273923) names only the
--    stock Penance and one Icy Penance chain; spell_wcme_b44c_penance_cooldown also cuts the CoA Penance (1147540)
--    and the other Icy Penance chains (92754, CoA 1568670).
-- Lead: no 000-reset change. Every new binding is spell_wcme_ except 1568885's spell_ascension_mystic_enchant_proc,
-- which 000-reset's core_script list already names; it is listed in wcme_owned as core_script. The rule's comment
-- starts WCME:, and the spell_proc and spell_bonus_data rows are listed in wcme_owned (the core has none for these
-- ids). Until the build, the bindings name unknown scripts (logged): Erupting Void and Favour of the Spirit stay as
-- they were, Eruption's buffs are used up by the next Pyroblast (the stock one already grants Flame Eruptions, which
-- does nothing yet), the CoA Eruption buff is granted at once, Cobra Venom is applied by the right shots at once
-- but does not burst, and the coefficient rows work at once. Safe to run again: this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 271584), ('spell_proc', 1568888),
    ('spell_proc', 1568885), ('spell_proc', 283244), ('spell_proc', 926174), ('spell_proc', 1584001),
    ('spell_bonus_data', 965941), ('spell_bonus_data', 1584002), ('spell_bonus_data', 1584004),
    ('core_script', 1568885);

DELETE FROM `spell_proc` WHERE `SpellId` IN (271584, 1568888, 1568885, 283244, 926174, 1584001);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(271584, 0, 3, 0x400000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 1),
(1568888, 0, 3, 0x400000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 1),
(1568885, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(283244, 0, 9, 0x0, 0x0, 0x2000001, 0x110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(926174, 0, 9, 0x0, 0x0, 0x2000001, 0x110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1584001, 0, 9, 0x0, 0x0, 0x1, 0x100, 0x1, 0x2, 0x0, 0x0, 0x2, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (965941, 1584002, 1584004);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(965941, 0.35, 0, 0.5, 0, 'Expunge: burst, spell power and ranged attack power'),
(1584002, 0, 0, 0, 0.03, 'Expunge (CoA): Cobra Venom tick, ranged attack power per stack'),
(1584004, 0, 0, 0.2, 0, 'Expunge (CoA): burst, ranged attack power');

DELETE FROM `spell_script_names` WHERE `spell_id` = 1568885 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1568885, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (34935, 34938, 34939, 1134935, 1134938, 1134939, 10444, 1110444,
    283244, 926174, 1584001, 283245, 965958, 1584002, 1584004, 273922, 273923) AND `ScriptName` IN (
    'spell_wcme_b44c_erupting_void', 'spell_wcme_b44c_eruption_flametongue', 'spell_wcme_b44c_expunge',
    'spell_wcme_b44c_cobra_venom', 'spell_wcme_b44c_expunge_reset', 'spell_wcme_b44c_favour_spirit',
    'spell_wcme_b44c_penance_cooldown');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(34935, 'spell_wcme_b44c_erupting_void'),
(34938, 'spell_wcme_b44c_erupting_void'),
(34939, 'spell_wcme_b44c_erupting_void'),
(1134935, 'spell_wcme_b44c_erupting_void'),
(1134938, 'spell_wcme_b44c_erupting_void'),
(1134939, 'spell_wcme_b44c_erupting_void'),
(10444, 'spell_wcme_b44c_eruption_flametongue'),
(1110444, 'spell_wcme_b44c_eruption_flametongue'),
(283244, 'spell_wcme_b44c_expunge'),
(926174, 'spell_wcme_b44c_expunge'),
(1584001, 'spell_wcme_b44c_expunge'),
(283245, 'spell_wcme_b44c_cobra_venom'),
(965958, 'spell_wcme_b44c_cobra_venom'),
(1584002, 'spell_wcme_b44c_cobra_venom'),
(1584004, 'spell_wcme_b44c_expunge_reset'),
(273922, 'spell_wcme_b44c_favour_spirit'),
(273923, 'spell_wcme_b44c_penance_cooldown');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND `enchant_spell` = 1568885;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1568885, 1, 200, 'damage', 0, '60103 254121 1160103 1260103 2136 2137 2138 8412 8413 10197 10199 27078 27079 42872 '
    '42873 1102136 1102137 1102138 1108412 1108413 1110197 1110199 1127078 1127079 1142872 1142873', 100, 0, '', '',
    '', '', '', 0, 0, 'WCME: Eruption (CoA) from Lava Lash and Fire Blast damage');

-- Ability review batch 44 (20 Dec 2026), group D: CODE-NEW rows. Paraphrased; no tooltip text. The Shots' damage
-- clauses and Flamekeeper's white-hit clause need the next server build (patch 55's batch 44 group D section).
-- 1. Voidbound Shot (General ability 50037, ranks 904740 to 904748; Mystic Enchant 852052 teaches it), 2. Lightbound
--    Shot (50038, 904760 to 904768; Mystic Enchant 852053), 3. Flamebound Shot (50039, 904780 to 904788; Mystic
--    Enchant 852054): Aimed Shot copies. The C++ adds 20% of ranged attack power to the flat part of Voidbound and
--    Lightbound Shot (Flamebound Shot already had it from fix wave 1) and lands the flat part after the weapon
--    percentage, as the text reads. The rows below put each first rank in the core's healing-taken group 1061, so
--    their healing reduction does not stack with Aimed Shot, Mortal Strike and the like (the core already counts only
--    the strongest reduction; Stormbound Shot joined the group the same way in file 286).
-- 4. Flamesinger Shot (General ability 138018, ranks 910660 to 910666; Mystic Enchant 852118 teaches it): a Kill
--    Shot copy that already gets the core's 40% of ranged attack power through Kill Shot's class flag. The C++ makes
--    the flat part twice the rank's value and lands it after the 150% weapon damage (it was 1.5 times). No rows here.
-- 5. Flamekeeper (talent 37120, 281376, Mystic Enchant 1692924; CoA Mystic Enchant 1235696, 1579788): melee critical
--    strikes refresh the caster's Fireball and Pyroblast effects on the target. The proc row now listens to melee
--    auto attacks and melee abilities only, on critical strikes (the core's row listened to ranged and periodic
--    damage, not to auto attacks). Rule 200 adds melee abilities of any school (the core's rule counts physical
--    only); rule 201 counts white critical strikes through the build's new 'critical' condition. The CoA copy had no
--    proc row, rule or binding: it gets the same rows, and its first effect casts the talent's Fireball and Pyroblast
--    refresh (281377, every rank) in place of its own (rank 1 Fireball and Pyroblast only).
-- 6. Flamekeeper, Epic (Mystic Enchant 552, 81118): same refresh clause, plus its Fireball periodic effect stacks
--    three times (already live: its second effect raises Fireball's maximum stacks, which the core reads) and deals
--    more damage from attack power. It had no proc row, rule or binding, so it never refreshed: it gets the same
--    proc row and rules as 281376 on its first and third effects (99999 refreshes every Fireball and Pyroblast rank,
--    102706 Pyrolate, Fuego and Arctis). With the build, spell_wcme_b44d_flamekeeper_fireball on every Fireball rank
--    (stock 133 chain, CoA 1100133 chain) adds 5% of attack power to each tick per stack while the Epic is up
--    (assumed: the text gives no number; 20% over the 8 sec effect per stack).
-- Lead: 000-reset must put back the core's spell_proc row for 281376 (this file replaces it):
--    (281376, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0). The 1579788 binding is listed in
--    wcme_owned as core_script (the reset's list already names spell_ascension_mystic_enchant_proc); the rules'
--    comments start WCME:, the spell_proc rows and the group 1061 rows are listed in wcme_owned.
-- Until the build: rule 201's 'critical' condition is unknown, so the core logs it and skips those rows (white hits
-- do not refresh yet); the Epic's Fireball ticks get no attack power yet (the binding names an unknown script);
-- melee ability crits refresh at once, for the talent and the CoA copy; the Shots keep their old damage; the group
-- rows work at once. Safe to run again: this file deletes its own rows before inserting. Not tested in game:
-- unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_group', 904740), ('spell_group', 904760),
    ('spell_group', 904780), ('spell_proc', 281376), ('spell_proc', 1579788), ('core_script', 1579788),
    ('spell_proc', 81118), ('core_script', 81118);

DELETE FROM `spell_group` WHERE `id` = 1061 AND `spell_id` IN (904740, 904760, 904780);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES (1061, 904740), (1061, 904760), (1061, 904780);

DELETE FROM `spell_proc` WHERE `SpellId` IN (281376, 1579788, 81118);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281376, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x0, 0x2, 0x2, 0x2, 0x0, 0, 100, 0, 0),
(1579788, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x0, 0x2, 0x2, 0x2, 0x0, 0, 100, 0, 0),
(81118, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x0, 0x2, 0x2, 0x2, 0x2, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (1579788, 81118) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1579788, 'spell_ascension_mystic_enchant_proc'),
(81118, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b44d_flamekeeper_fireball' AND `spell_id` IN (
    133, 143, 145, 3140, 8400, 8401, 8402, 10148, 10149, 10150, 10151, 25306, 27070, 38692, 42832, 42833,
    1100133, 1100143, 1100145, 1103140, 1108400, 1108401, 1108402, 1110148, 1110149, 1110150, 1110151, 1125306,
    1127070, 1138692, 1142832, 1142833);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(133, 'spell_wcme_b44d_flamekeeper_fireball'),
(143, 'spell_wcme_b44d_flamekeeper_fireball'),
(145, 'spell_wcme_b44d_flamekeeper_fireball'),
(3140, 'spell_wcme_b44d_flamekeeper_fireball'),
(8400, 'spell_wcme_b44d_flamekeeper_fireball'),
(8401, 'spell_wcme_b44d_flamekeeper_fireball'),
(8402, 'spell_wcme_b44d_flamekeeper_fireball'),
(10148, 'spell_wcme_b44d_flamekeeper_fireball'),
(10149, 'spell_wcme_b44d_flamekeeper_fireball'),
(10150, 'spell_wcme_b44d_flamekeeper_fireball'),
(10151, 'spell_wcme_b44d_flamekeeper_fireball'),
(25306, 'spell_wcme_b44d_flamekeeper_fireball'),
(27070, 'spell_wcme_b44d_flamekeeper_fireball'),
(38692, 'spell_wcme_b44d_flamekeeper_fireball'),
(42832, 'spell_wcme_b44d_flamekeeper_fireball'),
(42833, 'spell_wcme_b44d_flamekeeper_fireball'),
(1100133, 'spell_wcme_b44d_flamekeeper_fireball'),
(1100143, 'spell_wcme_b44d_flamekeeper_fireball'),
(1100145, 'spell_wcme_b44d_flamekeeper_fireball'),
(1103140, 'spell_wcme_b44d_flamekeeper_fireball'),
(1108400, 'spell_wcme_b44d_flamekeeper_fireball'),
(1108401, 'spell_wcme_b44d_flamekeeper_fireball'),
(1108402, 'spell_wcme_b44d_flamekeeper_fireball'),
(1110148, 'spell_wcme_b44d_flamekeeper_fireball'),
(1110149, 'spell_wcme_b44d_flamekeeper_fireball'),
(1110150, 'spell_wcme_b44d_flamekeeper_fireball'),
(1110151, 'spell_wcme_b44d_flamekeeper_fireball'),
(1125306, 'spell_wcme_b44d_flamekeeper_fireball'),
(1127070, 'spell_wcme_b44d_flamekeeper_fireball'),
(1138692, 'spell_wcme_b44d_flamekeeper_fireball'),
(1142832, 'spell_wcme_b44d_flamekeeper_fireball'),
(1142833, 'spell_wcme_b44d_flamekeeper_fireball');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` IN (200, 201) AND
    `enchant_spell` IN (281376, 1579788, 81118);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(281376, 0, 200, 'critical_damage', 0, '', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Flamekeeper, melee ability crits of any school refresh Fireball and Pyroblast'),
(281376, 0, 201, 'auto_attack', 0, '', 100, 0, '', '', 'critical', '', '', 0, 0,
    'WCME: Flamekeeper, white crits refresh Fireball and Pyroblast'),
(281376, 1, 200, 'critical_damage', 0, '', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Flamekeeper, melee ability crits of any school refresh Pyrolate, Fuego and Arctis'),
(281376, 1, 201, 'auto_attack', 0, '', 100, 0, '', '', 'critical', '', '', 0, 0,
    'WCME: Flamekeeper, white crits refresh Pyrolate, Fuego and Arctis'),
(1579788, 0, 200, 'critical_damage', 0, '', 100, 0, '', '', '', '', '281377', 0, 0,
    'WCME: Flamekeeper (CoA), melee ability crits refresh every Fireball and Pyroblast rank'),
(1579788, 0, 201, 'auto_attack', 0, '', 100, 0, '', '', 'critical', '', '281377', 0, 0,
    'WCME: Flamekeeper (CoA), white crits refresh every Fireball and Pyroblast rank'),
(1579788, 1, 200, 'critical_damage', 0, '', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Flamekeeper (CoA), melee ability crits refresh Pyrolate, Fuego and Arctis'),
(1579788, 1, 201, 'auto_attack', 0, '', 100, 0, '', '', 'critical', '', '', 0, 0,
    'WCME: Flamekeeper (CoA), white crits refresh Pyrolate, Fuego and Arctis'),
(81118, 0, 200, 'critical_damage', 0, '', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Flamekeeper (Epic), melee ability crits refresh Fireball and Pyroblast'),
(81118, 0, 201, 'auto_attack', 0, '', 100, 0, '', '', 'critical', '', '', 0, 0,
    'WCME: Flamekeeper (Epic), white crits refresh Fireball and Pyroblast'),
(81118, 2, 200, 'critical_damage', 0, '', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Flamekeeper (Epic), melee ability crits refresh Pyrolate, Fuego and Arctis'),
(81118, 2, 201, 'auto_attack', 0, '', 100, 0, '', '', 'critical', '', '', 0, 0,
    'WCME: Flamekeeper (Epic), white crits refresh Pyrolate, Fuego and Arctis');
