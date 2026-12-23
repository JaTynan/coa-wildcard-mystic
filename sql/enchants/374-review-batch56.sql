-- Ability review batch 56 (21 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named
-- spell_wcme_b56a_* come with the next server build (patch 55's batch 56 group A section); until then their bindings
-- are only logged and change nothing.
-- 1. Tides of Battle (talent 37446, 284048 and Mystic Enchant 1693250; Mystic Enchant 3812, 978744): with the build a
--    Sinister Strike you use (any copy, by name) grants Ebb when your energy before its cost is at least 90% of your
--    maximum and Flow when it is lower, and removes the other one, so the two are never up together (284050/284051 for
--    the talent, 978746/978747 for the 3812 copy; with both, the talent's pair). The passives no longer grant Ebb on
--    every melee ability (their own proc is blocked by the script), and Ebb drains its share of maximum energy every
--    second, per stack (the 284050 drain spell never worked: a negative value skips it). Until the build Ebb keeps
--    coming from every melee ability, as today.
-- 2. Time Warp (ability 36539, 272171): with the build, while you know it, each Blink (every spell carrying Blink's
--    class flag: Blink, Faerie Blink, Unchained Blink, Shimmer and their copies; not Faerie Volley, which shares it)
--    marks where it started and gives you the Temporal Anomaly (272180, 3 sec) that Time Warp needs; Time Warp then
--    takes you back to that spot (same map, within 100 yards). The spot is kept on your character, not in a shared
--    list. The anomaly's visual creature and object do not exist in this core, so only the mark is used.
-- 3. Titan's Fury (talent 36645, 273662 and Mystic Enchant 1692655): the core rule's 12 sec limit (cooldown_ms on the
--    core's own row, put back to 0 by 000-reset); live after a restart. With the build each burn tick also keeps every
--    rune from coming back before Titan's Fury (273680) ends, so runes are locked for its 4 sec only (273679, the rune
--    part, was a dummy with no code).
-- 4. Titanic Mutilate (ability 36503, 271779 and ranks 271797-271802; Mystic Enchant 4534 teaches it; the Legendary
--    Mystic Enchant 3507 teaches the second chain, 954064 and ranks 954451-954458): both chains are bound to the
--    core's Mutilate script, so Cold Blood is used up by them as by Mutilate (live after a restart; before, Cold Blood
--    stayed up). With the build their hits deal 20% more against bleeding targets instead of poisoned ones.
-- 5. Touchy Topic (talent 36518, 271940 and Mystic Enchant 1692545): with the build a Water Elemental Freeze (33395,
--    the Reborn 1133395 and the other pet copies 833395 and 802200) that deals damage grants its owner Fingers of Frost
--    (74396, two charges, 8 sec), once per cast.
-- Lead: 000-reset puts the core's Titan's Fury rule back (cooldown_ms 0 on enchant_spell 273662, effect 0, rule 0) and
-- its core_script list gains 'spell_rog_mutilate' (wcme_owned lists -271779 and -954064). No other core row is
-- changed. Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('core_script', -271779), ('core_script', -954064);

UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 12000
    WHERE `enchant_spell` = 273662 AND `effect` = 0 AND `rule` = 0;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (-271779, -954064) AND `ScriptName` = 'spell_rog_mutilate';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-271779, 'spell_rog_mutilate'), (-954064, 'spell_rog_mutilate');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b56a_tides_of_battle', 'spell_wcme_b56a_ebb_drain',
    'spell_wcme_b56a_time_warp', 'spell_wcme_b56a_titans_fury_runes', 'spell_wcme_b56a_touchy_topic');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(284048, 'spell_wcme_b56a_tides_of_battle'), (978744, 'spell_wcme_b56a_tides_of_battle'),
(284050, 'spell_wcme_b56a_ebb_drain'), (978746, 'spell_wcme_b56a_ebb_drain'),
(272171, 'spell_wcme_b56a_time_warp'),
(273679, 'spell_wcme_b56a_titans_fury_runes'),
(33395, 'spell_wcme_b56a_touchy_topic'), (1133395, 'spell_wcme_b56a_touchy_topic'),
(833395, 'spell_wcme_b56a_touchy_topic'), (802200, 'spell_wcme_b56a_touchy_topic');

-- Ability review batch 56 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 56 group B section); until then their bindings are only logged.
-- 1. Transference of Guilt (talent 37485, 284368 and Mystic Enchant 1693271; the Epic 979755 applies 284368 through
--    its twin link): with the build, Righteous Defense (31789) on an ally hands the paladin its effect 0 share of the
--    threat that ally makes while the protection lasts (the buff ends at the ally's next hit taken, or after 10 sec):
--    20%, or 30% with the talent's +10. Nothing gave that share before, so the talent did nothing. The other learnable
--    Righteous Defense (1131789, the taunt version, with no buff) now gives the same share for 10 sec too.
-- 2. Tundra Tracker (talent 36965, 277493 and Mystic Enchant 1693451): the new proc row lets the passive see ranged
--    spells you cast instead of harmful magic spells, with its own trigger switched off; from the restart it therefore
--    stops adding its (inert) stacks on magic spells. With the build each hunter Shot you cast (a hunter spell named
--    Shot, not Auto Shot) adds one stack of 277488 and Steady Shot adds three, without refreshing its 12 sec; at 9
--    stacks the buff is used up and, if you know Fingers of Frost (44543, 44545 or the CoA 1144543, 1144545), you get
--    what that talent's own proc grants (74396, or 1144544 for the CoA ranks).
-- 3. Undaunted (talent 36770, 275136 and Mystic Enchant 1692743; the Legendary 978721, Mystic Enchant 3806): with the
--    build any Last Stand (12975, 1112975, 1212975, 1462975) you cast removes your Stagger (20232) and with it all the
--    damage it still holds. The talent's 5% smaller Last Stand was already live (its spell modifier) and is kept. With
--    978721 that Last Stand also grants Victorious (32216), so Victory Rush can be used. The 40 sec that Victory Rush
--    takes off stock Last Stand (12975) is already live through file 016's enchant action; with the build each Victory
--    Rush (34428, 1134428) takes the same 40 sec off the other Last Stand copies still cooling down.
-- 4. Twist of Faith (talent 41882, 290460 and Mystic Enchant 1693471): the seals already cost no mana. With the build,
--    casting Seal of Righteousness, Command, Vengeance (or Corruption), Fervor or Arcane Wrath (any copy) while another
--    of these is up gives you that previous seal's Echo (290461-290464, 290466, 290467) for 10 sec, one Echo at a time,
--    and every such seal cast puts that seal (all its ranks and copies) on a 10 sec cooldown that the action bar
--    shows. An Echo is no longer a seal of its own, so it neither replaces
--    nor is replaced by your seal; its proc row here lets your melee hits (main-hand auto attacks and paladin melee
--    abilities) carry the echoed seal's own melee effect, as that seal would (Echo of Arcane Wrath uses Arcane Wrath's
--    own damage). Until the build nothing grants an Echo, so these rows change nothing.
-- Held, nothing shipped: Troll Sweat (reward unspecified). Every row added here is listed in wcme_owned (the core has
-- none for these ids) or is a spell_wcme_ binding that 000-reset clears. No core row is changed. Safe to run again:
-- this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 277493), ('spell_proc', 290461),
    ('spell_proc', 290462), ('spell_proc', 290463), ('spell_proc', 290464), ('spell_proc', 290466),
    ('spell_proc', 290467);

DELETE FROM `spell_proc` WHERE `SpellId` IN (277493, 290461, 290462, 290463, 290464, 290466, 290467);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(277493, 0, 0, 0x0, 0x0, 0x0, 0x100, 0x7, 0x1, 0x0, 0x0, 0x3, 0, 100, 0, 0),
(290461, 0, 0, 0x0, 0x0, 0x0, 0x4, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 1000, 0),
(290462, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(290463, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(290464, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(290466, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(290467, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b56b_righteous_defense_threat',
    'spell_wcme_b56b_tundra_tracker', 'spell_wcme_b56b_undaunted_last_stand', 'spell_wcme_b56b_undaunted_victory_rush',
    'spell_wcme_b56b_righteous_defense_share', 'spell_wcme_b56b_twist_of_faith_echo',
    'spell_wcme_b56b_twist_of_faith_seal');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(31789, 'spell_wcme_b56b_righteous_defense_threat'), (277493, 'spell_wcme_b56b_tundra_tracker'),
(12975, 'spell_wcme_b56b_undaunted_last_stand'), (1112975, 'spell_wcme_b56b_undaunted_last_stand'),
(1212975, 'spell_wcme_b56b_undaunted_last_stand'), (1462975, 'spell_wcme_b56b_undaunted_last_stand'),
(34428, 'spell_wcme_b56b_undaunted_victory_rush'), (1134428, 'spell_wcme_b56b_undaunted_victory_rush'),
(1131789, 'spell_wcme_b56b_righteous_defense_share'),
(290461, 'spell_wcme_b56b_twist_of_faith_echo'), (290462, 'spell_wcme_b56b_twist_of_faith_echo'),
(290463, 'spell_wcme_b56b_twist_of_faith_echo'), (290464, 'spell_wcme_b56b_twist_of_faith_echo'),
(290466, 'spell_wcme_b56b_twist_of_faith_echo'), (290467, 'spell_wcme_b56b_twist_of_faith_echo'),
(20375, 'spell_wcme_b56b_twist_of_faith_seal'), (-1120375, 'spell_wcme_b56b_twist_of_faith_seal'),
(-1470375, 'spell_wcme_b56b_twist_of_faith_seal'), (21084, 'spell_wcme_b56b_twist_of_faith_seal'),
(1121084, 'spell_wcme_b56b_twist_of_faith_seal'), (31801, 'spell_wcme_b56b_twist_of_faith_seal'),
(1131801, 'spell_wcme_b56b_twist_of_faith_seal'), (53736, 'spell_wcme_b56b_twist_of_faith_seal'),
(1153736, 'spell_wcme_b56b_twist_of_faith_seal'), (272087, 'spell_wcme_b56b_twist_of_faith_seal'),
(954425, 'spell_wcme_b56b_twist_of_faith_seal'), (1569826, 'spell_wcme_b56b_twist_of_faith_seal'),
(277854, 'spell_wcme_b56b_twist_of_faith_seal'), (984284, 'spell_wcme_b56b_twist_of_faith_seal');
