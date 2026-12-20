-- Ability review batch 39 (20 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 39 group A section) for its main clause, except Battle Cultist: Firebrand.
-- 1. Astral Realm (talent 36486, 271625): fixed in group A2 below, with the Unrelenting Storm capstone it needs.
-- 2. Bathe in Blood (talent 36820, 275860; Mystic Enchant 1692776; rogue enchant copy 1575790, Mystic Enchant
--    1235557): the talent's own row now also reaches Saber Slash (its text names it; Dispatch shares the flag), so
--    Eviscerate, Envenom and Saber Slash roll its 20% per combo point. spell_wcme_b39a_bathe_in_blood on the dummies
--    (275864, 1575792) adds a stack of Bathe in Blood (275862, copy 1575791) per bleed of yours on the target, up to
--    30, and does not refresh it at 30. spell_wcme_b39a_bathe_in_blood_mods sets the buffs' first modifier to zero:
--    the build's bleed hook gives every bleed you own (bleed mechanic, any class) the 10% (copy 4%) per stack instead
--    of Crimson Tempest alone (or, for the copy, every rogue damage over time). The copy's second value (Eviscerate
--    and Dispatch +2% per stack) is the client's modifier and stays.
-- 3. Battle Cultist: Firebrand (talent 37140, 281515; Mystic Enchant 1693046; Mystic Enchant 577's rank 4, 81189;
--    CoA copy 1580177, Mystic Enchant 1235803): the core's rule already refreshes Immolate and Shadowflame on melee
--    ability crits. Helper 1190098 (hidden, linked to the talent) fires the same refresh (281516) on auto attack crits.
--    81189 and 1580177 had no proc at all: their rows now fire on critical melee hits, auto attacks included, and
--    1580177 now fires 986188 (your Immolate, every rank) in place of 1580178 (rank 1 only, anyone's).
--    spell_wcme_b39a_firebrand_refresh keeps 986188 off Elemental Immolation, as 81189's text says (needs the build).
-- 4. Battle Fatigue (talent 36594, 272854): C++ only, no rows here. File 145 already applies the debuff from shouts,
--    banners and Warcry, with its 30 sec limit and capped extension; the build makes the debuff count for every
--    physical hit of yours (abilities of any class and auto attacks), not only warrior spells.
-- 5. Battle Glaive (talent 36975, 277555; Mystic Enchant 1693418): a proc row (warrior spells that deal damage, on hit)
--    and spell_wcme_b39a_battle_glaive count warrior damaging abilities, once per cast and not "on next swing" ones;
--    the third within 6 sec casts Battle Glaive Ready! (277557: +40% to the next Glaive Toss for 10 sec) and resets
--    Glaive Toss. spell_wcme_b39a_glaive_toss on every Glaive Toss rank (and copy 2304821) uses the buff up once both
--    glaives are thrown.
-- Lead: no 000-reset change. Every binding is spell_wcme_, the link is WCME:, and the spell_dbc and spell_proc rows
-- are listed in wcme_owned. Until the build the bindings name unknown scripts (logged), Battle Glaive's proc row
-- fires nothing useful (the talent's triggers have no counter), Bathe in Blood stays as before (plus Saber Slash's
-- roll, which still grants nothing), and Firebrand's three copies already refresh on auto attack crits (81189 and
-- 1580177 still also refresh Elemental Immolation until then). Safe to run again: this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 275860), ('spell_dbc', 1580177),
    ('spell_dbc', 1190098), ('spell_proc', 1190098), ('spell_proc', 81189), ('spell_proc', 1580177),
    ('spell_proc', 277555);

DELETE FROM `spell_dbc` WHERE `ID` IN (275860, 1580177, 1190098);
INSERT INTO `spell_dbc` VALUES
(275860, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0,
0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 109, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 275864, 0, 0, 20.0, 0.0, 0.0, 131072, 8, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 63746, 0, 0,
'Bathe in Blood', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0,
1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1580177, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0,
0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 6, 1, 0, 0, 0, 0, 0, 0, 0, 42, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0,
0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 986188, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 5742, 24736, 0,
'Battle Cultist: Firebrand', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190098, 0, 0, 0, 2147484112, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0,
0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
0, 6, 0, 0, 1, 0, 1, 0.0, 0.0, 0.0, 0, 0, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 281516, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5742, 24736, 0,
'Battle Cultist: Firebrand', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 281515 AND `spell_effect` = 1190098 AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(281515, 1190098, 2, 'WCME: Battle Cultist: Firebrand refreshes on auto attack crits too (helper)');

DELETE FROM `spell_proc` WHERE `SpellId` IN (1190098, 81189, 1580177, 277555);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1190098, 0, 0, 0x0, 0x0, 0x0, 0x4, 0x1, 0x2, 0x2, 0x0, 0x0, 0, 100, 0, 0),
(81189, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x2, 0x0, 0x2, 0, 100, 0, 0),
(1580177, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x2, 0x0, 0x2, 0, 100, 0, 0),
(277555, 0, 4, 0x0, 0x0, 0x0, 0x110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (275864, 1575792, 275862, 1575791, 986188, 277555, 954821,
    955253, 955254, 955255, 955256, 955257, 955258, 2304821) AND `ScriptName` IN ('spell_wcme_b39a_bathe_in_blood',
    'spell_wcme_b39a_bathe_in_blood_mods', 'spell_wcme_b39a_firebrand_refresh', 'spell_wcme_b39a_battle_glaive',
    'spell_wcme_b39a_glaive_toss');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(275864, 'spell_wcme_b39a_bathe_in_blood'),
(1575792, 'spell_wcme_b39a_bathe_in_blood'),
(275862, 'spell_wcme_b39a_bathe_in_blood_mods'),
(1575791, 'spell_wcme_b39a_bathe_in_blood_mods'),
(986188, 'spell_wcme_b39a_firebrand_refresh'),
(277555, 'spell_wcme_b39a_battle_glaive'),
(954821, 'spell_wcme_b39a_glaive_toss'),
(955253, 'spell_wcme_b39a_glaive_toss'),
(955254, 'spell_wcme_b39a_glaive_toss'),
(955255, 'spell_wcme_b39a_glaive_toss'),
(955256, 'spell_wcme_b39a_glaive_toss'),
(955257, 'spell_wcme_b39a_glaive_toss'),
(955258, 'spell_wcme_b39a_glaive_toss'),
(2304821, 'spell_wcme_b39a_glaive_toss');

-- Ability review batch 39 (20 Dec 2026), group A2: Astral Realm and the capstone of Unrelenting Storm it depends on.
-- Paraphrased; no tooltip text. Both need the next server build (patch 55's batch 39 group A2
-- section) for their main clause; the rows below bind its scripts.
-- 1. Unrelenting Storm (Shaman talent 40727; rank 3 is 30666; its haste buffs 412000-412002 already work through the
--    core's proc row -30664): the capstone now works. spell_wcme_b39a2_unrelenting_storm on the rank 3 buff (412002)
--    keeps Unleash The Storm (412003) on you while the buff has three stacks, for the buff's time left. 412003's own
--    proc row (spell hits that deal damage, its 0% spell modifier left out) and spell_wcme_b39a2_unleash_the_storm let
--    only Chain Lightning (every copy and rank, by name: stock, CoA, skill line 6000 and the instant CoA copies) put
--    Unleashed Storm (412004: +13% spell damage taken for 12 sec) on each enemy it damages. Assumed: every target the
--    Chain Lightning damages, and only casts you make (triggered copies such as Lightning Overload's are skipped by the
--    script). The debuff does not
--    stack with similar effects: group 2190020 holds it and sits inside the core's spell damage taken group 1101
--    (Curse of the Elements, Earth and Moon, Ebon Plague; same effect, strongest counts). Ranks 1 and 2 show the
--    capstone greyed out: rank 3 only. The other "Unrelenting Storm" spells (930664-930666, 1130664-1130666) are a
--    different talent (mana regeneration) with no capstone.
-- 2. Astral Realm (General talent 36486, 271625; Mystic Enchant 1692526 teaches the same spell): its row keeps the
--    client's except that the effect is now a dummy aura with no trigger and no Thunderstorm class mask, so before the
--    build it does nothing instead of shifting every Thunderstorm target, monsters included, into the dimension
--    (271627 -> 271629). Its proc row (spell hits that deal damage) and spell_wcme_b39a2_astral_realm take only
--    Thunderstorm damage (every copy and rank, by name): once per cast it restores 10% of your maximum mana (271631);
--    an enemy player carrying your own Unleashed Storm (412004, from item 1) is sent with you into the Astral Realm
--    for 8 sec (271629 on it, 271633 on you). The aura link 271629 -> 271634 gives that target -20% damage and
--    healing for as long as it is in the dimension. The dimension is the client's own pair of auras on 271629 and
--    271633 (invisibility type 10 and its detection); whether a shifted player can still attack players outside it
--    needs an in-game test. The Mystic Enchant copy 1568981 (card 1235334, class mask 0) is not Hero-obtainable and
--    is unchanged.
-- 3. Astral Storm (Legendary 832617, its own core script spell_wcme_astral_storm): its player clause looked for 412000
--    (your own haste buff) on the enemy, so it could never fire. Patch 55's group A2 section makes it look for your
--    Unleashed Storm (412004) instead, as item 2 does. No rows here; needs the build.
-- Lead: 000-reset needs one line for group 2190020 and its row inside core group 1101 (reset-lines.sql). Every binding
-- is spell_wcme_, the link is WCME:, and the spell_dbc and spell_proc rows are listed in wcme_owned. Until the build
-- the bindings name unknown scripts (logged), Astral Realm does nothing, 412003 is never applied, and the link and
-- group have nothing to act on. Safe to run again: this file deletes its own rows before inserting. Not tested in
-- game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 271625), ('spell_proc', 271625),
    ('spell_proc', 412003);

DELETE FROM `spell_dbc` WHERE `ID` = 271625;
INSERT INTO `spell_dbc` VALUES
(271625, 0, 0, 0, 2147484096, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
65536, 100, 0, 0, 40, 40, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1,
0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0,
0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22528, 0, 0,
'Astral Realm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190,
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0,
1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (271625, 412003);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(271625, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(412003, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x1, 0, 100, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 271629 AND `spell_effect` = 271634 AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(271629, 271634, 2, 'WCME: Astral Realm: the shifted target deals and heals 20% less while in the dimension');

DELETE FROM `spell_group` WHERE `id` = 2190020 OR (`id` = 1101 AND `spell_id` = -2190020);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190020, 412004),
(1101, -2190020);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (271625, 412002, 412003) AND `ScriptName` IN
    ('spell_wcme_b39a2_astral_realm', 'spell_wcme_b39a2_unrelenting_storm', 'spell_wcme_b39a2_unleash_the_storm');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(271625, 'spell_wcme_b39a2_astral_realm'),
(412002, 'spell_wcme_b39a2_unrelenting_storm'),
(412003, 'spell_wcme_b39a2_unleash_the_storm');

-- Ability review batch 39 (20 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 39 group B section) for its main clause.
-- 1. Blademaster (talent 36619, 273318; Mystic Enchant 1692633 is the same spell): its proc row makes a parried attack
--    (auto attack or melee ability, triggered included) fire spell_wcme_b39b_blademaster, which, while Blademaster
--    (273308, 10 sec) is not up, gives Blademaster and the two modifiers 273315 (Death Strike hits 4 more targets) and
--    273325 (Riposte's attack speed slow 10% stronger). Their spell_dbc rows drop the client's proc flags and single
--    charge, so they apply to every Death Strike and Riposte for the 10 sec, as "empowered for 10 sec" reads.
--    273308's proc row sends each Devastate and Riposte hit to spell_wcme_b39b_blademaster_empowered: Devastate hits
--    the other enemies within 5 yards (Shatter's radius) for 100% of its unmitigated damage (273311's value) and cuts
--    their armor and the target's by 10% (Shatter, 273312); Riposte adds 2 combo points (273319's value) to its
--    target. The first effect (273311, whose data doubled Devastate's own damage, which the text does not promise) is
--    switched off in the proc row. With 273315 Death Strike hits up to 5 targets, and the core's spell_dk_death_strike
--    heals once per target hit; Death Strike now heals once per cast, for the first target it hits.
--    spell_wcme_b39b_death_strike_once on every copy that script handles (ranks -49998 and -1149998, the Siphon
--    strikes 913192-913251) counts the hits, and spell_wcme_b39b_death_strike_heal on the heal (45470) drops the
--    repeats. The core's binding stays, so Death Strike keeps healing as before until the build.
-- 2. Blazing Barrier (283392, 954323 and 1584463; Mystic Enchants 4678, 3521 and 1235211 teach them): when damage
--    uses the shield up, spell_wcme_b39b_blazing_barrier casts Blast Nova (1190099, new, server only): enemies within
--    10 yards are slowed by 50% for 3 sec (assumed: 50% and 10 yards; the text gives neither). 954323's text also
--    has Playing with Fire cut its cooldown: spell_wcme_b39b_playing_with_fire_barrier on Playing with Fire (31638,
--    31639) takes 1 sec (2 sec on a critical strike, at most 15 sec per cooldown, as for Combustion; the count starts
--    again with each new cooldown) off it. No
--    pushback while it holds and the shared Ice Barrier cooldown (category 471) were already live.
-- 3. Blink and you'll miss it! (talent 36541, 272185; Mystic Enchant 1692562 is the same spell): the core's rule now
--    counts damaging spells of every school against targets that are not players (the text says creatures only), and
--    spell_wcme_b39b_blink_and_miss keeps only spells cast with a cast time and also cuts the Blink copies 272182 does
--    not name (CoA, Mystic Enchant, the second rank set, Faerie and Unchained Blink) by the same 1 sec.
-- 4. Blood Venom (talent 36709, 274438; Mystic Enchant 1693386 is the same spell): its proc row and
--    spell_wcme_b39b_blood_venom make only Bloodthirst (every copy) give 274445; 274445's proc row spends it on the
--    next Envenom (one charge), and spell_wcme_b39b_blood_venom_envenom gives back up to 2 of the spent combo points
--    (274446's value) on the target once the finisher has cleared them; the row's second effect gives Toxic Strikes
--    (274447: Warrior abilities deal 20% more for 8 sec). Assumed: one Envenom per Bloodthirst.
-- 5. Bloody Claws (talent 36649, 273705, and 1572419; Mystic Enchants 1692658 and 1235460): every Claw rank (chains
--    1082 and 1101082) is bound to spell_wcme_b39b_bloody_claws, which adds the talent's second value (20%; 25% for
--    1572419; both count when both are held) of attack power to Claw's damage. The energy cut was already live.
-- Lead: 000-reset gains the line that puts the core's Blink and you'll miss it! rule back (school 126, no condition).
-- Until the build the bindings name unknown scripts (logged): every parry gives the two modifiers (no Blademaster
-- buff, no Devastate or Riposte bonus; Death Strike under 273315 still heals once per target), the barrier releases
-- nothing, Playing with Fire cuts nothing more, Blink counts every damaging spell or ability against creatures, any
-- melee ability gives 274445 and Envenom spends it for Toxic Strikes only, and Claw gets no bonus. Safe to run
-- again: 000-reset removes owned spell_proc and spell_dbc rows and every spell_wcme_ binding, and puts the rule
-- back; this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 273318), ('spell_proc', 273308),
    ('spell_proc', 274438), ('spell_proc', 274445), ('spell_dbc', 273315), ('spell_dbc', 273325),
    ('spell_dbc', 1190099);

DELETE FROM `spell_proc` WHERE `SpellId` IN (273318, 273308, 274438, 274445);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(273318, 0, 0, 0x0, 0x0, 0x0, 0x28, 0x0, 0x0, 0x20, 0x2, 0x1, 0, 100, 0, 0),
(273308, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(274438, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(274445, 0, 8, 0x0, 0x8, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 1);

DELETE FROM `spell_dbc` WHERE `ID` IN (273315, 273325, 1190099);
INSERT INTO `spell_dbc` VALUES
(273315, 0, 1, 0, 2147549568, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0,
0, 0, 0, 100, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0,
0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1799, 0, 0,
'Empowered Blademaster', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(273325, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0,
0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1,
1, 0.0, 0.0, 0.0, -1, -11, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0,
0, 12, 0, 0, 0, 0, 273319, 0, 0, 0.0, 0.0, 0.0, 0, 256, 0, 0, 256, 0, 0, 0, 0, 0, 0, 1, 0, 0,
'Blademaster Riposte Proc', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190099, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0,
0, 0, 0, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0,
0, 0.0, 0.0, 0.0, -51, 0, 0, 11, 0, 0, 22, 0, 0, 15, 0, 0, 13, 0, 0, 33, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8160, 0, 12, 0, 0, 'Blast Nova', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0,
0.0, 0.0, 0.0, 0, 0);

UPDATE `coa_mystic_enchant_proc` SET `school_mask` = 0, `conditions` = 'target_not_player' WHERE
    `enchant_spell` = 272185 AND `effect` = 1 AND `rule` = 0;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b39b_blademaster',
    'spell_wcme_b39b_blademaster_empowered', 'spell_wcme_b39b_death_strike_once', 'spell_wcme_b39b_death_strike_heal',
    'spell_wcme_b39b_blazing_barrier',
    'spell_wcme_b39b_playing_with_fire_barrier', 'spell_wcme_b39b_blink_and_miss', 'spell_wcme_b39b_blood_venom',
    'spell_wcme_b39b_blood_venom_envenom', 'spell_wcme_b39b_bloody_claws');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(273318, 'spell_wcme_b39b_blademaster'),
(273308, 'spell_wcme_b39b_blademaster_empowered'),
(-49998, 'spell_wcme_b39b_death_strike_once'),
(-1149998, 'spell_wcme_b39b_death_strike_once'),
(913192, 'spell_wcme_b39b_death_strike_once'),
(913193, 'spell_wcme_b39b_death_strike_once'),
(913194, 'spell_wcme_b39b_death_strike_once'),
(913195, 'spell_wcme_b39b_death_strike_once'),
(913196, 'spell_wcme_b39b_death_strike_once'),
(913197, 'spell_wcme_b39b_death_strike_once'),
(913198, 'spell_wcme_b39b_death_strike_once'),
(913199, 'spell_wcme_b39b_death_strike_once'),
(913200, 'spell_wcme_b39b_death_strike_once'),
(913201, 'spell_wcme_b39b_death_strike_once'),
(913202, 'spell_wcme_b39b_death_strike_once'),
(913203, 'spell_wcme_b39b_death_strike_once'),
(913204, 'spell_wcme_b39b_death_strike_once'),
(913205, 'spell_wcme_b39b_death_strike_once'),
(913206, 'spell_wcme_b39b_death_strike_once'),
(913207, 'spell_wcme_b39b_death_strike_once'),
(913208, 'spell_wcme_b39b_death_strike_once'),
(913209, 'spell_wcme_b39b_death_strike_once'),
(913210, 'spell_wcme_b39b_death_strike_once'),
(913211, 'spell_wcme_b39b_death_strike_once'),
(913212, 'spell_wcme_b39b_death_strike_once'),
(913213, 'spell_wcme_b39b_death_strike_once'),
(913214, 'spell_wcme_b39b_death_strike_once'),
(913215, 'spell_wcme_b39b_death_strike_once'),
(913216, 'spell_wcme_b39b_death_strike_once'),
(913217, 'spell_wcme_b39b_death_strike_once'),
(913218, 'spell_wcme_b39b_death_strike_once'),
(913219, 'spell_wcme_b39b_death_strike_once'),
(913220, 'spell_wcme_b39b_death_strike_once'),
(913221, 'spell_wcme_b39b_death_strike_once'),
(913222, 'spell_wcme_b39b_death_strike_once'),
(913223, 'spell_wcme_b39b_death_strike_once'),
(913224, 'spell_wcme_b39b_death_strike_once'),
(913225, 'spell_wcme_b39b_death_strike_once'),
(913226, 'spell_wcme_b39b_death_strike_once'),
(913227, 'spell_wcme_b39b_death_strike_once'),
(913228, 'spell_wcme_b39b_death_strike_once'),
(913229, 'spell_wcme_b39b_death_strike_once'),
(913230, 'spell_wcme_b39b_death_strike_once'),
(913231, 'spell_wcme_b39b_death_strike_once'),
(913232, 'spell_wcme_b39b_death_strike_once'),
(913233, 'spell_wcme_b39b_death_strike_once'),
(913234, 'spell_wcme_b39b_death_strike_once'),
(913235, 'spell_wcme_b39b_death_strike_once'),
(913236, 'spell_wcme_b39b_death_strike_once'),
(913237, 'spell_wcme_b39b_death_strike_once'),
(913238, 'spell_wcme_b39b_death_strike_once'),
(913239, 'spell_wcme_b39b_death_strike_once'),
(913240, 'spell_wcme_b39b_death_strike_once'),
(913241, 'spell_wcme_b39b_death_strike_once'),
(913242, 'spell_wcme_b39b_death_strike_once'),
(913243, 'spell_wcme_b39b_death_strike_once'),
(913244, 'spell_wcme_b39b_death_strike_once'),
(913245, 'spell_wcme_b39b_death_strike_once'),
(913246, 'spell_wcme_b39b_death_strike_once'),
(913247, 'spell_wcme_b39b_death_strike_once'),
(913248, 'spell_wcme_b39b_death_strike_once'),
(913249, 'spell_wcme_b39b_death_strike_once'),
(913250, 'spell_wcme_b39b_death_strike_once'),
(913251, 'spell_wcme_b39b_death_strike_once'),
(45470, 'spell_wcme_b39b_death_strike_heal'),
(283392, 'spell_wcme_b39b_blazing_barrier'),
(954323, 'spell_wcme_b39b_blazing_barrier'),
(1584463, 'spell_wcme_b39b_blazing_barrier'),
(31638, 'spell_wcme_b39b_playing_with_fire_barrier'),
(31639, 'spell_wcme_b39b_playing_with_fire_barrier'),
(272185, 'spell_wcme_b39b_blink_and_miss'),
(274438, 'spell_wcme_b39b_blood_venom'),
(274445, 'spell_wcme_b39b_blood_venom_envenom'),
(1082, 'spell_wcme_b39b_bloody_claws'),
(1083, 'spell_wcme_b39b_bloody_claws'),
(1084, 'spell_wcme_b39b_bloody_claws'),
(3029, 'spell_wcme_b39b_bloody_claws'),
(5201, 'spell_wcme_b39b_bloody_claws'),
(9849, 'spell_wcme_b39b_bloody_claws'),
(9850, 'spell_wcme_b39b_bloody_claws'),
(27000, 'spell_wcme_b39b_bloody_claws'),
(48569, 'spell_wcme_b39b_bloody_claws'),
(48570, 'spell_wcme_b39b_bloody_claws'),
(1101082, 'spell_wcme_b39b_bloody_claws'),
(1103029, 'spell_wcme_b39b_bloody_claws'),
(1105201, 'spell_wcme_b39b_bloody_claws'),
(1109849, 'spell_wcme_b39b_bloody_claws'),
(1109850, 'spell_wcme_b39b_bloody_claws'),
(1127000, 'spell_wcme_b39b_bloody_claws'),
(1148569, 'spell_wcme_b39b_bloody_claws'),
(1148570, 'spell_wcme_b39b_bloody_claws');
