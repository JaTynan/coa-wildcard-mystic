-- Ability review batch 45 (20 Dec 2026), group E: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 45 group E section) for its main clause.
-- 1. Flesh Hook (General ability 37290, 282999): the hook's pull and damage already worked, and the core already puts
--    Soft Flesh (283002, 30 sec) on every target hit, which the spell's own data refuses as a target. With the build,
--    spell_wcme_b45e_flesh_hook gives 10 rage per hit, takes Soft Flesh off again unless the target is a player, and
--    makes the cooldown 45 sec against a player. The Epic Mystic Enchant Flesh Hook (1692, 92580) taught nothing: the
--    teach row makes it teach its own Flesh Hook (92583: pull, 15 sec cooldown), whose coefficient row gives it 0.2 of
--    attack power and 0.2 of spell power, as its text has it; with the build it cannot be used on players
--    (spell_wcme_b45e_flesh_hook_epic).
-- 2. Forbidden Ritual (General ability 137855, ranks 280070 to 280079; Mystic Enchant 850078 teaches it): the core
--    gives absorb shields no healing power. With the build, spell_wcme_b45e_forbidden_ritual adds 20% of the caster's
--    bonus healing to every shield, and ranks 8 to 10 stop asking for a Cultist Insanity marker no Hero can have
--    (the client patch's racials.py VALUES clears it for the client too, with the next client patch).
-- 3. Fracture (General ability 138305, ranks 289090 to 289095; Mystic Enchant 850187 teaches it): the rows below give
--    every rank half of attack power, as its text reads. The server's Frost hybrid rule (Wildcard.FrostHybridScaling,
--    on by default) gives a Frost spell with an attack power share and no spell power share the same share of spell
--    power, so Fracture scales with half of each (server design, kept). With the build, hits on frozen targets always
--    critically strike (the core did this only for the Runemaster's own Fracture).
-- 4. Frenzied Growth (talent 37638, 285574 and Mystic Enchant 1693317; Mystic Enchants 5269 (986409) and 1236042
--    (1590237)): duration and healing already worked. With the build, Wild Growth's target count (stock and CoA ranks)
--    starts from each rank's own value (5; 6 for stock ranks 4 to 6) and reads its target modifiers, so 30% fewer
--    (285574) or 2 fewer (986409, 1590237) targets apply; and 986409's
--    healing bonus halves while a Grove Ranger passive is held (spell_wcme_b45e_frenzied_growth).
-- 5. Frozen Grave (talent 43113, 288836; Mystic Enchant 4297): the core rule already grants the buff when a Shadow
--    spell hits a target with the caster's Frost Fever. With the build, spell_wcme_b45e_frozen_grave also extends that
--    Frost Fever by 2 sec each time, up to 6 sec beyond its normal maximum.
-- Lead: no 000-reset change. The spell_bonus_data rows are listed in wcme_owned (the core has none for these ids);
-- every binding is spell_wcme_ (the core's own Wild Growth and Frozen Grave bindings stay). Until the build, the
-- bindings name unknown scripts (logged) and those entries stay as they were; Fracture's coefficient, the Epic Flesh
-- Hook's teach row and its coefficient work at once (until the build that Flesh Hook can still be used on players).
-- Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 289090), ('spell_bonus_data', 289091),
    ('spell_bonus_data', 289092), ('spell_bonus_data', 289093), ('spell_bonus_data', 289094),
    ('spell_bonus_data', 289095), ('spell_bonus_data', 92583);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (289090, 289091, 289092, 289093, 289094, 289095, 92583);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(289090, 0, 0, 0.5, 0, 'Fracture: attack power'),
(289091, 0, 0, 0.5, 0, 'Fracture: attack power'),
(289092, 0, 0, 0.5, 0, 'Fracture: attack power'),
(289093, 0, 0, 0.5, 0, 'Fracture: attack power'),
(289094, 0, 0, 0.5, 0, 'Fracture: attack power'),
(289095, 0, 0, 0.5, 0, 'Fracture: attack power'),
(92583, 0.2, 0, 0.2, 0, 'Flesh Hook (Epic Mystic Enchant): spell power and attack power');

DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 92580;
INSERT INTO `wcme_enchant_teach` (`enchant_spell`, `taught_spell`, `comment`) VALUES
(92580, 92583, 'Flesh Hook (Epic Mystic Enchant 1692): teaches Flesh Hook');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (282999, 92583, -280070, -48438, -1148438, 288836) AND
    `ScriptName` IN ('spell_wcme_b45e_flesh_hook', 'spell_wcme_b45e_flesh_hook_epic',
    'spell_wcme_b45e_forbidden_ritual', 'spell_wcme_b45e_frenzied_growth', 'spell_wcme_b45e_frozen_grave');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(282999, 'spell_wcme_b45e_flesh_hook'),
(92583, 'spell_wcme_b45e_flesh_hook_epic'),
(-280070, 'spell_wcme_b45e_forbidden_ritual'),
(-48438, 'spell_wcme_b45e_frenzied_growth'),
(-1148438, 'spell_wcme_b45e_frenzied_growth'),
(288836, 'spell_wcme_b45e_frozen_grave');

-- Ability review batch 45 (20 Dec 2026), group F: CODE-NEW rows. Paraphrased; no tooltip text. The forms clause of
-- Frozen Mind, Fulmination's jumps, and every clause of Harvest Essence and Teachings of Arugal need the next server
-- build (patch 55's batch 45 group F section); Frosty Frost Frostbolt is data only.
-- 1. Frosty Frost Frostbolt (talent 36960, 277465, also Mystic Enchant 1693407): the core's rule counted every
--    Frostbolt and nothing ever empowered one. Its rule 0 is changed in place: a Frostbolt cast while you hold a
--    Chills stack (277466) uses it up and grants the empowerment (277468) instead; rule 200 makes the empowered
--    Frostbolt use the empowerment up without counting; rule 201 counts the others. So every third Frostbolt takes
--    0.34 sec longer to cast and hits up to 5 more enemies near the target: the spell_dbc row raises 277468's jump
--    count from 5 to 6 targets, because the count includes the first target. Every rank of the CoA Frostbolt chain
--    (1100116 to 1142842, 16 ranks) counts, as the stock ranks do, in rule 0 and in both copies' rules.
--    The Epic copy (984622, Mystic Enchant 1591167) had no proc row, rule or binding. It is bound to the core's rule
--    script: rule 202 counts Frostbolts (Chills 984623), rule 201 turns the second stack into the empowerment
--    (984625: 20% longer cast), and rule 200 gives the empowered cast the 10-point Brain Freeze and Fingers of Frost
--    chance buff (984656, 1.5 sec, cast before the bolt lands). The empowerment's proc row uses it up when that
--    Frostbolt hits (only a Frostbolt it lengthened) and casts the extra Frost damage (984624), whose coefficient row
--    gives 0.435 spell power and 0.28 attack power.
-- 2. Frozen Mind (ability 37430, 283934; Mystic Enchant 852356 teaches it; Epic Mystic Enchant 977939 teaches
--    1586047 through file 006 and shows 978702's text; 978702 itself): the proc rows make a critical physical hit
--    taken (melee, ranged, either auto attack or ability) cast Iced on the attacker, 20% chance, once per 15 sec.
--    Iced stops the attacker's critical strikes for 5 sec (283935); the 978702 and 1586047 copies follow the
--    enchant's text, 3 sec (spell_dbc rows for 997321 and 1586048). With the build it cannot be cast in a stance or
--    form, and taking a stance or form ends it.
-- 3. Fulmination (ability 37032, ranks 278020 and 278274 to 278282; Mystic Enchant 852301 teaches it): the jump aura
--    (278021) was applied after the targets were chosen and only named the Overload copy. The SpellAffect row lets it
--    change Fulmination's own jump count, and the build's spell_wcme_b45f_fulmination applies it with the combo
--    points before targets are chosen: one more enemy per combo point; each jump does 20% less (the spell's own
--    chain multiplier). The coefficient rows give rank 1 0.28 spell power and 0.18 attack power and ranks 2 to 10
--    0.38 and 0.245, as each rank's text says (there were none: no spell power scaling).
-- 4. Harvest Essence (talent 36830, 275962, also Mystic Enchant 1692785): its rule 0 gains the build's 'cast_time'
--    condition, so only Shadow spells with a cast time of their own (channels do not) grant a stack (275964, up to
--    5). Each stack makes the next Drain Life channel 10% shorter (the spell_dbc row turns its cast time modifier into
--    a duration modifier, since a cast time modifier does not shorten a channel) and tick 10% faster, so it deals the
--    same ticks sooner; the proc row uses every stack up when Drain Life lands. The spell_dbc row for 275962 gives it a
--    second effect, and rule 200 (same condition) grants the Drain Soul stack with each one (275975, up to 5): 15%
--    less time between the next Drain Soul's ticks per stack; its proc row uses them up when Drain Soul lands. With
--    the build, spell_wcme_b45f_harvested_essence keeps Drained (275961: Drain Life heals you 80% less) on you while
--    you hold the Drain Life stacks, and through the Drain Life channel that uses them up.
-- 5. Teachings of Arugal (talent 36816, 275798, also Mystic Enchant 1692772): the spell_dbc row gives it a second
--    effect that grants Arugal's Fury (275804) and moves its 30% roll from the proc row into rule 0, so the roll only
--    gates Missile Barrage. Both rules need the build's 'cast_time' condition (Shadow spells with a cast time). With
--    the build each grant adds one charge, up to 10; the proc row uses one charge per Arcane Missiles bolt that hits.
-- Lead: 000-reset must put back the three core rules this file changes in place:
--    UPDATE coa_mystic_enchant_proc SET spells = '116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071
--    27072 38697 42841 42842', conditions = '', consume_aura = '', trigger_spells = '' WHERE enchant_spell = 277465
--    AND effect = 0 AND rule = 0; SET conditions = '' WHERE enchant_spell = 275962 AND effect = 0 AND rule = 0;
--    SET conditions = '', chance = 100 WHERE enchant_spell = 275798 AND effect = 0 AND rule = 0. The 984622 binding
--    is listed in wcme_owned as core_script (the reset's list already names spell_ascension_mystic_enchant_proc); the
--    new rules' comments start WCME:, and the spell_dbc, spell_proc and spell_bonus_data rows are listed in
--    wcme_owned (the core has none for these ids).
-- Until the build: Harvest Essence and Teachings of Arugal do nothing (the core logs the unknown 'cast_time'
-- condition and skips those rules), Frozen Mind's proc works but forms do not end it, and Fulmination still hits one
-- target (its coefficients work at once). Safe to run again: this file deletes its own rows before inserting. Not
-- tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 277468), ('spell_dbc', 275964),
    ('spell_dbc', 275962), ('spell_proc', 275975), ('spell_dbc', 275798), ('spell_dbc', 997321),
    ('spell_dbc', 1586048), ('spell_proc', 984622),
    ('spell_proc', 984625), ('spell_proc', 283934), ('spell_proc', 978702), ('spell_proc', 1586047),
    ('spell_proc', 275964), ('spell_proc', 275804), ('spell_bonus_data', 984624), ('spell_bonus_data', 278020),
    ('spell_bonus_data', 278274), ('spell_bonus_data', 278275), ('spell_bonus_data', 278276),
    ('spell_bonus_data', 278277), ('spell_bonus_data', 278278), ('spell_bonus_data', 278279),
    ('spell_bonus_data', 278280), ('spell_bonus_data', 278281), ('spell_bonus_data', 278282),
    ('core_script', 984622);

DELETE FROM `spell_dbc` WHERE `ID` IN (277468, 275964, 275962, 275798, 997321, 1586048);
INSERT INTO `spell_dbc` VALUES
(277468, 0, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 524288,
0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 339, 5, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 107, 107, 0, 0, 0, 0, 0.0, 0.0,
0.0, 0, 0, 0, 0, 0, 0, 10, 17, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 32, 0, 0, 32, 0, 0, 0, 0, 0, 0, 0, 5283, 0, 10,
'Frosty Frost Frostbolt', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0,
0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(275964, 0, 0, 0, 2147483664, 0, 0, 67108864, 0, 512, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1,
0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -11, -11, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 4, 0, 0, 0,
0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 19, 1, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 8, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 25171,
25168, 5, 'Harvested Essence', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0,
0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(275962, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0,
6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 275964, 275975, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25171, 0, 0,
'Harvest Essence', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0,
0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(275798, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6,
6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 44401, 275804, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7674, 2983, 0,
'Teachings of Arugal', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 512, 0, 0, 0,
0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(997321, 0, 1, 0, 150994944, 1160, 0, 131072, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0,
0, 0, 0, 101, 0, 0, 30, 30, 27, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1,
0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -201, -201, -1, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 52, 71, 0, 0, 0, 0, 0.0,
0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 675, 0, 2722, 0, 50,
'Iced', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '',
'', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0,
0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1586048, 0, 1, 0, 150994944, 1160, 0, 131072, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0,
0, 0, 0, 101, 0, 0, 30, 30, 27, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1,
0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -201, -201, -1, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 52, 71, 0, 0, 0, 0, 0.0,
0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 675, 0, 2722, 0, 50,
'Iced', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '',
'', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0,
0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (984622, 984625, 283934, 978702, 1586047, 275964, 275975, 275804);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(984622, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x1, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(984625, 0, 3, 0x20, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x8, 0x4, 0, 100, 0, 1),
(283934, 1, 0, 0x0, 0x0, 0x0, 0x2A8, 0x1, 0x0, 0x2, 0x0, 0x0, 0, 20, 15000, 0),
(978702, 1, 0, 0x0, 0x0, 0x0, 0x2A8, 0x1, 0x0, 0x2, 0x0, 0x0, 0, 20, 15000, 0),
(1586047, 1, 0, 0x0, 0x0, 0x0, 0x2A8, 0x1, 0x0, 0x2, 0x0, 0x0, 0, 20, 15000, 0),
(275964, 0, 5, 0x8, 0x0, 0x0, 0x10000, 0x0, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 1),
(275975, 0, 5, 0x4000, 0x0, 0x0, 0x10000, 0x0, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 1),
(275804, 0, 3, 0x200000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 1);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (984624, 278020, 278274, 278275, 278276, 278277, 278278, 278279, 278280,
    278281, 278282);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(984624, 0.435, 0, 0.28, 0, 'Frosty Frost Frostbolt (Epic): extra Frost damage'),
(278020, 0.28, 0, 0.18, 0, 'Fulmination rank 1'),
(278274, 0.38, 0, 0.245, 0, 'Fulmination rank 2'),
(278275, 0.38, 0, 0.245, 0, 'Fulmination rank 3'),
(278276, 0.38, 0, 0.245, 0, 'Fulmination rank 4'),
(278277, 0.38, 0, 0.245, 0, 'Fulmination rank 5'),
(278278, 0.38, 0, 0.245, 0, 'Fulmination rank 6'),
(278279, 0.38, 0, 0.245, 0, 'Fulmination rank 7'),
(278280, 0.38, 0, 0.245, 0, 'Fulmination rank 8'),
(278281, 0.38, 0, 0.245, 0, 'Fulmination rank 9'),
(278282, 0.38, 0, 0.245, 0, 'Fulmination rank 10');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` = 969250;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES (969250, 278021, 4294689276);

DELETE FROM `spell_script_names` WHERE `spell_id` = 984622 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(984622, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (283934, 978702, 1586047, 278020, 278274, 278275, 278276, 278277,
    278278, 278279, 278280, 278281, 278282, 275804, 275964) AND `ScriptName` IN ('spell_wcme_b45f_frozen_mind',
    'spell_wcme_b45f_fulmination', 'spell_wcme_b45f_arugals_fury', 'spell_wcme_b45f_harvested_essence');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283934, 'spell_wcme_b45f_frozen_mind'),
(978702, 'spell_wcme_b45f_frozen_mind'),
(1586047, 'spell_wcme_b45f_frozen_mind'),
(278020, 'spell_wcme_b45f_fulmination'),
(278274, 'spell_wcme_b45f_fulmination'),
(278275, 'spell_wcme_b45f_fulmination'),
(278276, 'spell_wcme_b45f_fulmination'),
(278277, 'spell_wcme_b45f_fulmination'),
(278278, 'spell_wcme_b45f_fulmination'),
(278279, 'spell_wcme_b45f_fulmination'),
(278280, 'spell_wcme_b45f_fulmination'),
(278281, 'spell_wcme_b45f_fulmination'),
(278282, 'spell_wcme_b45f_fulmination'),
(275804, 'spell_wcme_b45f_arugals_fury'),
(275964, 'spell_wcme_b45f_harvested_essence');

UPDATE `coa_mystic_enchant_proc` SET
    `spells` = '116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842 '
    '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 1138697 '
    '1142841 1142842',
    `conditions` = 'stacks:277466>=1', `consume_aura` = '277466', `trigger_spells` = '277468'
    WHERE `enchant_spell` = 277465 AND `effect` = 0 AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'cast_time' WHERE `enchant_spell` = 275962 AND `effect` = 0 AND
    `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'cast_time', `chance` = 30 WHERE `enchant_spell` = 275798 AND
    `effect` = 0 AND `rule` = 0;

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND
    ((`enchant_spell` = 277465 AND `rule` IN (200, 201))
    OR (`enchant_spell` = 984622 AND `rule` IN (200, 201, 202)) OR (`enchant_spell` = 275798 AND `rule` = 200)
    OR (`enchant_spell` = 275962 AND `rule` = 200));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(277465, 0, 200, 'cast', 0,
    '116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842 '
    '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 '
    '1138697 1142841 1142842', 100, 0, '277468', '', '', '277468', '277468', 0, 0,
    'WCME: Frosty Frost Frostbolt, the empowered Frostbolt uses the empowerment up'),
(277465, 0, 201, 'cast', 0,
    '116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842 '
    '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 '
    '1138697 1142841 1142842', 100, 0, '', '', '', '', '277466', 0, 0,
    'WCME: Frosty Frost Frostbolt, other Frostbolts add a Chills stack'),
(984622, 0, 200, 'cast', 0,
    '116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842 '
    '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 '
    '1138697 1142841 1142842', 100, 0, '984625', '', '', '', '984656', 0, 0,
    'WCME: Frosty Frost Frostbolt (Epic), the empowered Frostbolt raises the Brain Freeze and Fingers of Frost chance'),
(984622, 0, 201, 'cast', 0,
    '116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842 '
    '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 '
    '1138697 1142841 1142842', 100, 0, '', '', 'stacks:984623>=1', '984623', '984625', 0, 0,
    'WCME: Frosty Frost Frostbolt (Epic), the second Frostbolt empowers the next'),
(984622, 0, 202, 'cast', 0,
    '116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842 '
    '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 '
    '1138697 1142841 1142842', 100, 0, '', '', '', '', '984623', 0, 0,
    'WCME: Frosty Frost Frostbolt (Epic), Frostbolts add a Chills stack'),
(275798, 1, 200, 'cast', 32, '', 100, 0, '', '', 'cast_time', '', '275804', 0, 0,
    'WCME: Teachings of Arugal, Shadow spells with a cast time grant Arugal''s Fury'),
(275962, 1, 200, 'cast', 32, '', 100, 0, '', '', 'cast_time', '', '275975', 0, 0,
    'WCME: Harvest Essence, Shadow spells with a cast time also grant the Drain Soul stack');
