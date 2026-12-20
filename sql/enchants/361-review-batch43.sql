-- Ability review batch 43 (20 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 43 group A section) for its main clause.
-- 1. Draining Strikes (talent 36608, 273092; Mystic Enchant 1692621 teaches the same spell; Mystic Enchant 1235424,
--    1571556): the proc rows give the heal a 3 sec cooldown and fire it only on landed hits of player-cast spells and
--    abilities; spell_wcme_b43a_draining_strikes keeps it to single-target ones (no area, no chain). The heals
--    (273091, 1571536) get their text's 0.12 of spell power and 0.12 of attack power (they had none).
-- 2. Drakhacrisp (General ability 37001, 277775; Mystic Enchant 852293 teaches it): spell_wcme_b43a_drakhacrisp makes
--    each pulse of the flight breathe the fire hit (277777) on enemies within 7 yards of the ground under the caster;
--    the hit takes its text's 0.04 of spell power and 0.026 of attack power and keeps Dragon's Breath's class flag, so
--    Dragon's Breath modifiers apply. The flight is the leap the spell already makes; the Take Flight aura (277780) is
--    an empty marker and stays unused.
-- 3. Duality of Sin (37086, 278555; Mystic Enchant 852312 teaches it): while the spell is known its two hidden
--    accumulators are held (C++). The proc rows: a landed direct Holy spell hit adds a stack of Holy Ascend (278558),
--    every time; a Shadow damage tick adds Unholy Descend (278559) one time in five (the client data's chances); the
--    accumulators' second effect, which granted the enabler on every proc, is kept from firing. At 42 stacks the
--    enabler (278560) makes the spell usable, and the cast enters the matching form (Angel of Light first when both are
--    full) and leaves the caster sated for 2 min (278565), which blocks the next cast. Angel of Light (278561): each
--    landed direct Smite or Holy Fire hit sends Divine Way (278563) forward for 100% of the hit; Angel of Death
--    (278562): each Shadow damage tick sends Dark Vengeance (278564) at the target for 80% of the tick.
-- 4. Dusk Till Dawn (talent 37305, 283093; Mystic Enchant 1692954 teaches the same spell): the core's rule grants the
--    buff (283096) on any magic cast; spell_wcme_b43a_dusk_till_dawn lets only non-triggered damaging spells with a
--    cast time through. The proc row below uses up the buff when the next Shadowburn finishes (stock and CoA ranks
--    share the class flag), after its damage took the bonus, and at 5 stacks spell_wcme_b43a_dusk_till_dawn_buff adds
--    283099, whose jump-target modifier makes that Shadowburn hit 5 more enemies (the build gives every Shadowburn copy
--    a one-target chain count, so the CoA copies get all 5 too). The other two Dusk Till Dawn enchants (414494,
--    1583583) are separate abilities with their own text and helpers; this file does not touch them.
-- 5. Ebbing Tides Totem (37586, 285234; Mystic Enchant 852407 teaches it; same totem 983481; CoA copy 1589309, Mystic
--    Enchant 1235303): spell_wcme_b43a_ebbing_tides makes the totem's 3 sec pulse (983483) an aura of its owner on each
--    ally within 15 yards, so it stacks to 3 and counts the owner's heals (983481's totem keeps its 4 sec stacks); the
--    C++ healing code now reads it, and the CoA copy's pulse (1589311), for heals by the aura's caster only. The Epic
--    Mystic Enchant Ebbing Tides (983480) already puts 983481 in place of Healing Stream Totem (the core's enchant
--    transform); the build gives 983481 that card's 60 sec cooldown.
-- Lead: no 000-reset change. Every binding is spell_wcme_, and the spell_proc and spell_bonus_data rows are listed in
-- wcme_owned (the core has none for these ids).
-- Until the build the bindings name unknown scripts (logged): Draining Strikes heals at most every 3 sec from any hit
-- with its coefficient; Drakhacrisp still only summons its anchor; Duality of Sin stays unusable (nothing grants the
-- accumulators); Dusk Till Dawn's stacks are used up by Shadowburn (after its damage) but still come from any magic
-- cast, without the 5-stack spread; Ebbing Tides is unchanged. The coefficient rows work at once.
-- Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 273092), ('spell_proc', 1571556),
    ('spell_proc', 278556), ('spell_proc', 278557), ('spell_proc', 278561), ('spell_proc', 278562),
    ('spell_proc', 283096), ('spell_bonus_data', 273091), ('spell_bonus_data', 1571536),
    ('spell_bonus_data', 277777);

DELETE FROM `spell_proc` WHERE `SpellId` IN (273092, 1571556, 278556, 278557, 278561, 278562, 283096);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(273092, 0, 0, 0x0, 0x0, 0x0, 0x10110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 3000, 0),
(1571556, 0, 0, 0x0, 0x0, 0x0, 0x10110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 3000, 0),
(278556, 2, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0x2, 0, 100, 0, 0),
(278557, 32, 0, 0x0, 0x0, 0x0, 0x40000, 0x1, 0x2, 0x0, 0x2, 0x2, 0, 20, 0, 0),
(278561, 0, 6, 0x100080, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(278562, 32, 0, 0x0, 0x0, 0x0, 0x40000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(283096, 0, 5, 0x80, 0x0, 0x0, 0x10000, 0x7, 0x4, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (273091, 1571536, 277777);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(273091, 0.12, 0, 0.12, 0, 'Draining Strikes: heal, spell power and attack power'),
(1571536, 0.12, 0, 0.12, 0, 'Draining Strikes (CoA): heal, spell power and attack power'),
(277777, 0.04, 0, 0.026, 0, 'Drakhacrisp: fire breath, spell power and attack power');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (273092, 1571556, 277775, 278555, 278556, 278557, 278558, 278559,
    278561, 278562, 283093, 283096, 983483) AND `ScriptName` IN ('spell_wcme_b43a_draining_strikes',
    'spell_wcme_b43a_drakhacrisp', 'spell_wcme_b43a_duality_of_sin', 'spell_wcme_b43a_duality_accumulator',
    'spell_wcme_b43a_duality_power', 'spell_wcme_b43a_angel_of_light', 'spell_wcme_b43a_angel_of_death',
    'spell_wcme_b43a_dusk_till_dawn', 'spell_wcme_b43a_dusk_till_dawn_buff', 'spell_wcme_b43a_ebbing_tides');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(273092, 'spell_wcme_b43a_draining_strikes'),
(1571556, 'spell_wcme_b43a_draining_strikes'),
(277775, 'spell_wcme_b43a_drakhacrisp'),
(278555, 'spell_wcme_b43a_duality_of_sin'),
(278556, 'spell_wcme_b43a_duality_accumulator'),
(278557, 'spell_wcme_b43a_duality_accumulator'),
(278558, 'spell_wcme_b43a_duality_power'),
(278559, 'spell_wcme_b43a_duality_power'),
(278561, 'spell_wcme_b43a_angel_of_light'),
(278562, 'spell_wcme_b43a_angel_of_death'),
(283093, 'spell_wcme_b43a_dusk_till_dawn'),
(283096, 'spell_wcme_b43a_dusk_till_dawn_buff'),
(983483, 'spell_wcme_b43a_ebbing_tides');

-- Ability review batch 43 (20 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. Echoed Incinerate is
-- data only; Eclipse Blast, Elemental Domination, Embracing Shadows and Endless Agonizer need the next server build
-- (patch 55's batch 43 group B section) for their main clauses.
-- 1. Echoed Incinerate (talent 37178, 281744; Mystic Enchant 1693103 teaches the same spell; CoA Mystic Enchant
--    1235851, 1580862): the talent had no proc flags, so it never fired. The proc rows below make each Incinerate hit
--    (every stock and CoA rank shares the class flag) fire the echo at the card's chance (30%; the CoA copy's own card
--    says 14%). The echo (281745, CoA 1580863) gains the 0.4742 spell power and 0.3082 attack power shares its text
--    gives (it had none). Its extra quarter of base damage on a target with Immolate and its Incinerate modifiers are
--    already live (the core's Incinerate branch in Spell::EffectSchoolDMG matches its flag and icon).
-- 2. Eclipse Blast (General ability 37036, ranks 278045 to 278054; Mystic Enchant 852302 teaches it): one row on the
--    first rank (the core looks the rank chain up through it) gives the 0.66 spell power and 0.429 attack power
--    shares the text gives; the client data gave 1.0 of spell power and no attack power.
--    spell_wcme_b43b_eclipse_blast adds 5% (the rank's own value) per Nature periodic damage effect the caster has on
--    the target during Eclipse (Solar), or per Arcane one during Eclipse (Lunar). Wrath modifiers already apply (it
--    carries Wrath's class flag).
-- 3. Elemental Domination (talent 36894, 276602; Mystic Enchant 1692827): no rows. The cooldown and cast time
--    modifiers are already live; the build stops Elemental Blast's script granting its buff while 276602 is up.
-- 4. Embracing Shadows (talent 37303, 283081; Mystic Enchant 1693173; same-name Mystic Enchants 414100 and 1583536):
--    the proc rows go on Shadow Dance (51713, 1151713, 1251713, 271999, 1569654), not on the talent: the talent's own
--    trigger (283082) would set Shadow Dance to 0.3 sec instead of adding it. spell_wcme_b43b_embracing_shadows makes
--    spell damage taken while Shadow Dance is up add 0.3 sec to it and heal a little, for each of the three auras the
--    dancer holds; spell_wcme_b43b_embracing_shadows_dance resets Shadowstep on Shadow Dance for the two enchants,
--    whose text promises it (the talent's card does not). 271999 and 1569654 keep their third effect (it recasts the
--    dance) out of the proc.
-- 5. Endless Agonizer (talent 36580, 272693; Mystic Enchant 1692597): the core rule grants the buff (272694) on Mind
--    Blast or Shadow Word: Death damage. Its proc row (harmful magic and non-magic spells, and periodic damage) and
--    spell_wcme_b43b_endless_agonizer make each Shadow spell cast and each Mind Flay damage tick add 1 sec to the
--    caster's Curse of Agony on that target, up to 12 sec per curse; a recast starts the count again. The buff's first effect (272696, which would set Curse of Agony rank 1 to 1 sec)
--    is kept out of the proc. The rule's second buff (272697, a 0.6 sec version no card shows) is removed as it lands
--    (spell_wcme_b43b_endless_agonizer_duplicate).
-- Lead: no 000-reset change. Every binding is spell_wcme_, and the spell_proc and spell_bonus_data rows are listed in
-- wcme_owned (the core has none for these ids). Until the build the bindings name unknown scripts (logged): Echoed
-- Incinerate and the coefficient rows work at once; the Shadow Dance and Endless Agonizer proc rows fire with nothing
-- left to do (their harmful or unwanted effects are disabled), so those two do nothing yet; 272697 still lands as an
-- inert buff. Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 281744), ('spell_proc', 1580862),
    ('spell_proc', 51713), ('spell_proc', 1151713), ('spell_proc', 1251713), ('spell_proc', 271999),
    ('spell_proc', 1569654), ('spell_proc', 272694), ('spell_bonus_data', 281745), ('spell_bonus_data', 1580863),
    ('spell_bonus_data', 278045);

DELETE FROM `spell_proc` WHERE `SpellId` IN (281744, 1580862, 51713, 1151713, 1251713, 271999, 1569654, 272694);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281744, 0, 5, 0x0, 0x40, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 30, 0, 0),
(1580862, 0, 5, 0x0, 0x40, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 14, 0, 0),
(51713, 0, 0, 0x0, 0x0, 0x0, 0x20000, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1151713, 0, 0, 0x0, 0x0, 0x0, 0x20000, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1251713, 0, 0, 0x0, 0x0, 0x0, 0x20000, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(271999, 0, 0, 0x0, 0x0, 0x0, 0x20000, 0x1, 0x0, 0x0, 0x0, 0x4, 0, 100, 0, 0),
(1569654, 0, 0, 0x0, 0x0, 0x0, 0x20000, 0x1, 0x0, 0x0, 0x0, 0x4, 0, 100, 0, 0),
(272694, 32, 0, 0x0, 0x0, 0x0, 0x51000, 0x7, 0x3, 0x0, 0x0, 0x1, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (281745, 1580863, 278045);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(281745, 0.4742, 0, 0.3082, 0, 'Echoed Incinerate: echo hit, spell power and attack power'),
(1580863, 0.4742, 0, 0.3082, 0, 'Echoed Incinerate (CoA): echo hit, spell power and attack power'),
(278045, 0.66, 0, 0.429, 0, 'Eclipse Blast (every rank through the chain): spell power and attack power');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (278045, 278046, 278047, 278048, 278049, 278050, 278051, 278052,
    278053, 278054) AND `ScriptName` = 'spell_wcme_b43b_eclipse_blast';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(278045, 'spell_wcme_b43b_eclipse_blast'),
(278046, 'spell_wcme_b43b_eclipse_blast'),
(278047, 'spell_wcme_b43b_eclipse_blast'),
(278048, 'spell_wcme_b43b_eclipse_blast'),
(278049, 'spell_wcme_b43b_eclipse_blast'),
(278050, 'spell_wcme_b43b_eclipse_blast'),
(278051, 'spell_wcme_b43b_eclipse_blast'),
(278052, 'spell_wcme_b43b_eclipse_blast'),
(278053, 'spell_wcme_b43b_eclipse_blast'),
(278054, 'spell_wcme_b43b_eclipse_blast');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (51713, 1151713, 1251713, 271999, 1569654) AND
    `ScriptName` IN ('spell_wcme_b43b_embracing_shadows', 'spell_wcme_b43b_embracing_shadows_dance');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(51713, 'spell_wcme_b43b_embracing_shadows'),
(1151713, 'spell_wcme_b43b_embracing_shadows'),
(1251713, 'spell_wcme_b43b_embracing_shadows'),
(271999, 'spell_wcme_b43b_embracing_shadows'),
(1569654, 'spell_wcme_b43b_embracing_shadows'),
(51713, 'spell_wcme_b43b_embracing_shadows_dance'),
(1151713, 'spell_wcme_b43b_embracing_shadows_dance'),
(1251713, 'spell_wcme_b43b_embracing_shadows_dance'),
(271999, 'spell_wcme_b43b_embracing_shadows_dance'),
(1569654, 'spell_wcme_b43b_embracing_shadows_dance');

DELETE FROM `spell_script_names` WHERE (`spell_id` = 272694 AND `ScriptName` = 'spell_wcme_b43b_endless_agonizer') OR
    (`spell_id` = 272697 AND `ScriptName` = 'spell_wcme_b43b_endless_agonizer_duplicate');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(272694, 'spell_wcme_b43b_endless_agonizer'),
(272697, 'spell_wcme_b43b_endless_agonizer_duplicate');
