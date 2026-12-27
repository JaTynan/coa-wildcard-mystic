-- Ability review batch 55 (21 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 55 group A section); until then their bindings are only logged.
-- 1. Stellar Amplification (talent 37047, 278130; Mystic Enchant 1693460): no rows here. The core rule already puts
--    278131 (45%, 5 charges) on the Starsurge target; with the build each of that caster's Balance Druid periodic
--    damage ticks on the target (druid Arcane or Nature periodic damage, not other classes' copies) deals 45% more and
--    uses one charge.
-- 2. Stormbringer (talent 36605, 273056; Mystic Enchant 1692618): the lightning bolt (273057) gets the text's 4.8%
--    of spell power and of attack power and the electrified ground (273058) 1.2% of each per tick (8% and 2% before the
--    balance cut of 27 Dec 2026; live after a restart).
--    Both are rebuilt server side (full copies of our client rows, names only) with the text's base: the bolt 1.2 per
--    level from level 0 over its own 1-5 (it had 3.2 per level), the ground tick 10 plus 2.2 per level from level 0
--    (it had 3 plus 2 per level over 10). File 496 then lowers both for balance: 0.72 per level, and 6 plus 1.32.
--    The slow (273060) already needed Electrified Grasp (spell_wcme_electrified_grasp_gate, file 226) and the proc row
--    (direct damage only) is the core's. The Legendary enchant copy (965500) is its own design (always slows, no
--    numbers in its text) and keeps file 015's row.
-- 3. Sun Down (ability 138306, 289100-289109; Mystic Enchant 850188 teaches it): each rank's hit gets the share its own
--    rank's text gives (rank 1: 40% of spell power and 20% of attack power; ranks 2-6: 130% of spell power) and every
--    Solar Flare rank 26% of spell power (live after a restart). With the build each hit lays its rank's scorched
--    ground (289102, 289125-289129) where it landed, which strikes enemies inside with that rank's Solar Flare.
-- 4. Sunder Soul (ability 37408, 283764 and its 8 ranks; Mystic Enchant 852352 teaches it): no rows here. With the
--    build a two-handed weapon in the main hand lowers its weapon damage percent to 80% of the base (65% to 52%), in
--    a shapeshift form too.
-- 5. Swift Favor (talent 37627, 285504; Mystic Enchant 1693012): with the build each direct Holy heal (the core rule
--    still picks them) shortens Divine Favor by 1 sec (285508), and by 2 sec more (285505) when it healed something.
--    Until then the core's 2 sec on every direct Holy heal stays.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 273057), ('spell_dbc', 273058),
    ('spell_bonus_data', 273057), ('spell_bonus_data', 273058),
    ('spell_bonus_data', 289101), ('spell_bonus_data', 289112), ('spell_bonus_data', 289113),
    ('spell_bonus_data', 289114), ('spell_bonus_data', 289115), ('spell_bonus_data', 289116),
    ('spell_bonus_data', 289103), ('spell_bonus_data', 289175), ('spell_bonus_data', 289176),
    ('spell_bonus_data', 289177), ('spell_bonus_data', 289178), ('spell_bonus_data', 289179);

DELETE FROM `spell_dbc` WHERE `ID` IN (273057, 273058);
INSERT INTO `spell_dbc` VALUES
(273057, 0, 1, 0, 65536, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 64, 64, 5, 1, 1, 1.2, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 273058, 273060, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7897, 0, 1921, 0, 0, 'Lightning Blast', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(273058, 0, 1, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 35, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 27, 0, 0, 1, 1, 0, 2.2, 0.0, 0.0, 9, -1, 0, 0, 0, 0, 53, 0, 0, 16, 0, 0, 8, 0, 0, 3, 0, 0, 1000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12286, 0, 1921, 0, 0, 'Lightning Strike', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (273057, 273058, 289101, 289112, 289113, 289114, 289115, 289116,
    289103, 289175, 289176, 289177, 289178, 289179);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(273057, 0.048, 0, 0.048, 0, 'Stormbringer: lightning bolt, the text''s spell and attack power shares'),
(273058, 0, 0.012, 0, 0.012, 'Stormbringer: electrified ground tick, the text''s spell and attack power shares'),
(289101, 0.4, 0, 0.2, 0, 'Sun Down: rank 1 hit, its rank''s spell and attack power shares'),
(289112, 1.3, 0, 0, 0, 'Sun Down: rank 2 hit, its rank''s spell power share'),
(289113, 1.3, 0, 0, 0, 'Sun Down: rank 3 hit, its rank''s spell power share'),
(289114, 1.3, 0, 0, 0, 'Sun Down: rank 4 hit, its rank''s spell power share'),
(289115, 1.3, 0, 0, 0, 'Sun Down: rank 5 hit, its rank''s spell power share'),
(289116, 1.3, 0, 0, 0, 'Sun Down: rank 6 hit, its rank''s spell power share'),
(289103, 0.26, 0, 0, 0, 'Sun Down: Solar Flare rank 1, the text''s spell power share'),
(289175, 0.26, 0, 0, 0, 'Sun Down: Solar Flare rank 2, the text''s spell power share'),
(289176, 0.26, 0, 0, 0, 'Sun Down: Solar Flare rank 3, the text''s spell power share'),
(289177, 0.26, 0, 0, 0, 'Sun Down: Solar Flare rank 4, the text''s spell power share'),
(289178, 0.26, 0, 0, 0, 'Sun Down: Solar Flare rank 5, the text''s spell power share'),
(289179, 0.26, 0, 0, 0, 'Sun Down: Solar Flare rank 6, the text''s spell power share');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b55a_sun_down_hit', 'spell_wcme_b55a_swift_favor');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(289101, 'spell_wcme_b55a_sun_down_hit'), (289112, 'spell_wcme_b55a_sun_down_hit'),
(289113, 'spell_wcme_b55a_sun_down_hit'), (289114, 'spell_wcme_b55a_sun_down_hit'),
(289115, 'spell_wcme_b55a_sun_down_hit'), (289116, 'spell_wcme_b55a_sun_down_hit'),
(285504, 'spell_wcme_b55a_swift_favor');

-- Ability review batch 55 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 55 group B section); until then their bindings are only logged.
-- 1. Temporal Blast (ability 36671, 274026 and its ranks; Mystic Enchant 4556 teaches it): every rank takes the text's
--    spell power share (0.3213) plus attack power share (0.2088) instead of the stock Arcane Blast factor (live after a
--    restart). With the build a Temporal Blast cancelled part-way stores the time already spent (Stored Time, 9990018)
--    for the next one, as Temporal Shift already did, and for a caster who knows Temporal Blast any other Arcane spell
--    that deals damage (cast, not triggered) removes the Arcane Blast stacks (36032) after it (file 257's row covers
--    only Arcane Explosion, Arcane Missiles and Arcane Barrage).
-- 2. Tesla Coil Collar (talent 37720, 286285): nothing here; patch 27 and file 197 already do what it says.
-- 3. Thunder Seer (talent 36907, 276707; Mystic Enchant 1692832 is the same spell): a new proc row makes each Arcane
--    Missiles projectile that the buff (276696) raised use one of its charges (its spell modifier alone never used
--    them, so every projectile got the bonus while it lasted; live after a restart). With the build each grant adds
--    one charge, up to its 25, instead of refilling all 25 (spell_wcme_b55b_thunder_seer).
-- 4. Thunderlord (talent 37065, 278334; Mystic Enchant 1693506 is the same spell): a new proc row lets Nature damage
--    from your spells (triggered ones too, so Thunderburst's bolt counts; not periodic ticks) grant the stacking buff
--    (278335). The buff is copied with dummy effects, so its class mask no longer reaches Stormhammer; with the build
--    Concussion Blow (12809, 612809, 1112809) deals its 10% a stack more, plus 5% a stack against monsters, and the
--    cast uses the buff up. While an Avatar (86380, 886380, 1186380, 1436380) is up, the aura link gives its hidden
--    helper (1190581-1190584 in that order, new, server only; one per Avatar since the link table keys on the helper)
--    that adds 25 to Thunderburst's (278226) proc chance through wcme_spellaffect_dbc rows 970500-970503 (live after a
--    restart: 35% becomes 60%).
-- 5. Tidecaller's Grace (talent 36507, 271820; Mystic Enchant 1692540 is the same spell): with the build each of your
--    periodic heals on a target heals 30% more for each stack of your Tidecaller's Boon (271814) on it.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 278335), ('spell_dbc', 1190581),
    ('spell_dbc', 1190582), ('spell_dbc', 1190583), ('spell_dbc', 1190584),
    ('spell_proc', 278334), ('spell_proc', 276696), ('aura_link', 278334), ('spell_bonus_data', 274026),
    ('spell_bonus_data', 274052), ('spell_bonus_data', 274053), ('spell_bonus_data', 274054),
    ('spell_bonus_data', 274055), ('spell_bonus_data', 274056), ('spell_bonus_data', 274042),
    ('spell_bonus_data', 274043);

DELETE FROM `spell_dbc` WHERE `ID` IN (278335, 1190581, 1190582, 1190583, 1190584);
INSERT INTO `spell_dbc` VALUES
(278335, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 60, 60, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 9, 4, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 4, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5977, 0, 0, 'Thunderlord', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190581, 0, 0, 0, 448, 0, 0, 1140850688, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 22, 22, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 24, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5977, 0, 0, 'Thunderlord', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190582, 0, 0, 0, 448, 0, 0, 1140850688, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 22, 22, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 24, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5977, 0, 0, 'Thunderlord', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190583, 0, 0, 0, 448, 0, 0, 1140850688, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 22, 22, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 24, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5977, 0, 0, 'Thunderlord', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190584, 0, 0, 0, 448, 0, 0, 1140850688, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 22, 22, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 24, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5977, 0, 0, 'Thunderlord', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 970500 AND 970503;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(970500, 1190581, 278226),
(970501, 1190582, 278226),
(970502, 1190583, 278226),
(970503, 1190584, 278226);

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 278334;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(278334, 86380, 1190581, 'WCME: Thunderlord: Avatar raises Thunderburst''s proc chance'),
(278334, 886380, 1190582, 'WCME: Thunderlord: Avatar raises Thunderburst''s proc chance'),
(278334, 1186380, 1190583, 'WCME: Thunderlord: Avatar raises Thunderburst''s proc chance'),
(278334, 1436380, 1190584, 'WCME: Thunderlord: Avatar raises Thunderburst''s proc chance');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (274026, 274052, 274053, 274054, 274055, 274056, 274042, 274043);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(274026, 0.3213, 0, 0.208845, 0, 'WCME: Temporal Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(274052, 0.3213, 0, 0.208845, 0, 'WCME: Temporal Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(274053, 0.3213, 0, 0.208845, 0, 'WCME: Temporal Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(274054, 0.3213, 0, 0.208845, 0, 'WCME: Temporal Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(274055, 0.3213, 0, 0.208845, 0, 'WCME: Temporal Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(274056, 0.3213, 0, 0.208845, 0, 'WCME: Temporal Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(274042, 0.3213, 0, 0.208845, 0, 'WCME: Temporal Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(274043, 0.3213, 0, 0.208845, 0, 'WCME: Temporal Blast (tooltip: 0.3213 SP, 0.208845 AP)');

DELETE FROM `spell_proc` WHERE `SpellId` IN (278334, 276696);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(278334, 8, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(276696, 0, 3, 0x200000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0xA, 0x0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b55b_thunder_seer',
    'spell_wcme_b55b_thunderlord_blow');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(276696, 'spell_wcme_b55b_thunder_seer'),
(12809, 'spell_wcme_b55b_thunderlord_blow'), (612809, 'spell_wcme_b55b_thunderlord_blow'),
(1112809, 'spell_wcme_b55b_thunderlord_blow');
