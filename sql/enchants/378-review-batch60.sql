-- Ability review batch 60 (21 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 60 group A section); until then their bindings are only logged.
-- 1. Earthquake (ability 41993, 954524 and its 7 ranks; the 1954524 and 2304570 chains, Mystic Enchant 1398203): the
--    stun (954527 and the copies 1954527 and 2304527) lasts 3 sec as the tooltip says (was 2.5), and the two copies'
--    stuns now take away their own Trembling (1954526, 2304526) rather than the first chain's (live after a restart).
--    With the build a tick stuns only at 3 Trembling stacks from you and while no Earthquake stun lockout (954528,
--    1954528, 2304528) is on the target, so at most once every 10 sec (spell_wcme_b60a_earthquake_tremor on every
--    rank and copy of the tick spell). Until then the stun still lands on every tick, as today.
-- 2. Petrification Totem (ability 42036, 956046 and the copy 2306046; Mystic Enchant 1398229): the totem (903581) now
--    carries a passive (1190671, new, server only, built like Earthbind Totem's) that slows enemies within 8 yards by
--    40% (1190672, new, server only: Earthbind's slow with the 8 yard radius of the tooltip) on summon and every
--    2.5 sec while it stands (live after a restart); the petrify after 3 sec was already live (core summon effects).
-- 3. Empowered Stormstrike (talent 40731, 30798 and 830798): Electrified (965986) gets a proc row on your auto attacks
--    with its effect switched off, and Shock (965987) gets 4% of spell power plus 1.25% of attack power; rank 2 loses
--    its +100% modifier on the Fire and Frost strikes (965988, 965989), which made them 50% weapon damage against the
--    tooltip's 25%. With the build only the main-hand Stormstrike hit rolls the talent (the core row's family flags
--    also catch the off-hand hit, Wind Strike, Voltaic Bite and Lightning Blade), the strike adds the Fire part with a
--    Flametongue imbue and the Frost part with a Frostbrand imbue on either weapon, and each auto attack while
--    Electrified lasts casts Shock at the target. Before the build nothing here changes what a player sees.
--    Rank 2 gets its own proc row (830798, the core row's values) in case the core's rank chain from 30798 does not
--    reach it. The Shock and the Fire, Frost and strike helpers (965987, 965988, 965989, 966034) always hit, as they
--    add damage to a hit that already landed; Electrified's row has no spell phase (auto attacks need none).
-- 4. Rockbiter Weapon (ability 42047, 8017 and its 6 ranks): with the build the enchants' attack power (29, 6, 1, 503,
--    3032, 505, 506) is doubled on a two-handed weapon and cut to 33% under the Intellect or Healing path (no SQL).
--    The 1108017 copies say neither, and keep their own enchants (10029, 10006, 10001, 10503) unchanged.
-- 5. Blood Horror (ability 41959, 954516 and its 4 ranks; the 2304516 chain, Mystic Enchant 1398197): new proc rows
--    let non-periodic damage from an enemy proc the drain and horror (954517 and its copies; their own range already
--    limits which attackers it reaches), and while you channel a linked helper (1190673, new, server only) makes you
--    immune to stuns, silences and interrupts. The 2304584 copy now triggers its own drain (2304585) as its text
--    names, not the rank below's (live after a restart).
-- Lead: 000-reset must remove creature_template_spell (903581, 0, 1190671); the core has no creature spell for 903581.
-- Every other row is listed in wcme_owned (the core has none for these ids), linked rows are marked WCME: and the
-- bindings are spell_wcme_ names. Safe to run again: this file deletes its own rows before inserting. Not tested in
-- game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 954527), ('spell_dbc', 1954527),
    ('spell_dbc', 2304527), ('spell_dbc', 1190671), ('spell_dbc', 1190672), ('spell_dbc', 830798),
    ('spell_dbc', 2304584), ('spell_dbc', 1190673), ('spell_proc', 965986), ('spell_proc', 954516),
    ('spell_proc', 954562), ('spell_proc', 954564), ('spell_proc', 954566), ('spell_proc', 2304516),
    ('spell_proc', 2304562), ('spell_proc', 2304564), ('spell_proc', 2304566), ('spell_proc', 2304584),
    ('spell_bonus_data', 965987), ('spell_proc', 830798), ('spell_dbc', 965987), ('spell_dbc', 965988),
    ('spell_dbc', 965989), ('spell_dbc', 966034);

DELETE FROM `spell_dbc` WHERE `ID` IN (954527, 1954527, 2304527, 1190671, 1190672, 830798, 2304584, 1190673,
    965987, 965988, 965989, 966034);
INSERT INTO `spell_dbc` VALUES
(954527, 0, 1, 12, 0, 0, 4, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 64,
164, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 12, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 954528, 954526, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21891, 0, 66, 0, 0,
'Earthquake Stun', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190,
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0,
1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1954527, 0, 1, 12, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 64,
164, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 12, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 954528, 1954526, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21891, 0, 66, 0, 0,
'Earthquake Stun', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190,
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0,
1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(2304527, 0, 1, 12, 0, 0, 4, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 64,
164, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 12, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2304528, 2304526, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21891, 0, 66, 0, 0,
'Earthquake Stun', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190,
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0,
1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190671, 0, 0, 0, 320, 0, 0, 0, 0, 512, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0,
101, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0,
0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 23, 0, 0, 2500, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 1190672, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6205, 0, 0,
'Petrification Totem', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190672, 0, 1, 11, 0, 136, 268435456, 131073, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0,
0, 0, 0, 101, 0, 0, 6, 6, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0,
0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -41, 0, 0, 0, 0, 0, 22, 0, 0, 15, 0, 0, 14, 0, 0, 33, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 68, 0, 6205, 0, 0,
'Petrification Totem', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(830798, 0, 0, 0, 464, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0,
100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6,
0, 1, 1, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 965986, 966034, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2603, 0, 0,
'Empowered Stormstrike', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0,
0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(2304584, 1256, 0, 0, 0, 4, 524288, 67108864, 0, 0, 33554432, 64, 2097152, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
1, 0, 40000, 15, 0, 3084, 0, 100, 0, 0, 80, 80, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 42, 0, 87, 0,
0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 2304585, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
130693, 0, 4902, 0, 0, 'Blood Horror', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 5',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 8, 133, 1500, 0, 5,
0, 0, 1073741824, 0, 0, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190673, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6,
6, 6, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 77, 77, 37, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0,
0, 0, 0, 12, 9, 68, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4902, 0, 0, 'Blood Horror', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0,
32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(965987, 0, 0, 0, 0, 0, 0, 262144, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2,
0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 62, 0, 0, 'Shock', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0,
0.0, 0.0, 0.0, 0, 0),
(965988, 0, 0, 0, 0, 0, 0, 328704, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0,
101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 2,
0, 1, 1, 0, 0.0, 0.0, 0.0, 24, 0, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1137, 0, 0, 'Empowered Stormstrike',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0,
0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(965989, 0, 0, 0, 0, 0, 0, 328704, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0,
101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 31, 2,
0, 1, 1, 0, 0.0, 0.0, 0.0, 24, 0, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 976, 0, 0, 'Empowered Stormstrike',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0,
0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(966034, 0, 0, 0, 0, 0, 0, 1074003968, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0,
0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0,
3, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3059, 0, 0,
'Empowered Stormstrike', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (965986, 954516, 954562, 954564, 954566, 2304516, 2304562, 2304564, 2304566,
    2304584, 830798);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(965986, 0, 0, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x2, 0, 100, 0, 0),
(830798, 0, 11, 0x0, 0x1000010, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 0, 0, 0),
(954516, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(954562, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(954564, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(954566, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(2304516, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(2304562, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(2304564, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(2304566, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(2304584, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 965987;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(965987, 0.04, 0, 0.0125, 0, 'WCME: Empowered Stormstrike - Shock');

DELETE FROM `spell_linked_spell` WHERE `spell_effect` = 1190673 AND `type` = 2
    AND `spell_trigger` IN (954516, 954562, 954564, 954566, 2304516, 2304562, 2304564, 2304566, 2304584);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(954516, 1190673, 2, 'WCME: Blood Horror: immune to stuns, silences and interrupts while channelling'),
(954562, 1190673, 2, 'WCME: Blood Horror: immune to stuns, silences and interrupts while channelling'),
(954564, 1190673, 2, 'WCME: Blood Horror: immune to stuns, silences and interrupts while channelling'),
(954566, 1190673, 2, 'WCME: Blood Horror: immune to stuns, silences and interrupts while channelling'),
(2304516, 1190673, 2, 'WCME: Blood Horror: immune to stuns, silences and interrupts while channelling'),
(2304562, 1190673, 2, 'WCME: Blood Horror: immune to stuns, silences and interrupts while channelling'),
(2304564, 1190673, 2, 'WCME: Blood Horror: immune to stuns, silences and interrupts while channelling'),
(2304566, 1190673, 2, 'WCME: Blood Horror: immune to stuns, silences and interrupts while channelling'),
(2304584, 1190673, 2, 'WCME: Blood Horror: immune to stuns, silences and interrupts while channelling');

DELETE FROM `creature_template_spell` WHERE `CreatureID` = 903581 AND `Index` = 0;
INSERT INTO `creature_template_spell` (`CreatureID`, `Index`, `Spell`, `VerifiedBuild`) VALUES
(903581, 0, 1190671, 12340);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b60a_earthquake_tremor',
    'spell_wcme_b60a_empowered_stormstrike', 'spell_wcme_b60a_imbued_strike', 'spell_wcme_b60a_electrified');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(954525, 'spell_wcme_b60a_earthquake_tremor'), (954576, 'spell_wcme_b60a_earthquake_tremor'),
(954577, 'spell_wcme_b60a_earthquake_tremor'), (954578, 'spell_wcme_b60a_earthquake_tremor'),
(954579, 'spell_wcme_b60a_earthquake_tremor'), (954580, 'spell_wcme_b60a_earthquake_tremor'),
(954581, 'spell_wcme_b60a_earthquake_tremor'), (1954525, 'spell_wcme_b60a_earthquake_tremor'),
(1954576, 'spell_wcme_b60a_earthquake_tremor'), (1954577, 'spell_wcme_b60a_earthquake_tremor'),
(1954578, 'spell_wcme_b60a_earthquake_tremor'), (1954579, 'spell_wcme_b60a_earthquake_tremor'),
(1954580, 'spell_wcme_b60a_earthquake_tremor'), (1954581, 'spell_wcme_b60a_earthquake_tremor'),
(2304576, 'spell_wcme_b60a_earthquake_tremor'), (2304577, 'spell_wcme_b60a_earthquake_tremor'),
(2304578, 'spell_wcme_b60a_earthquake_tremor'), (2304579, 'spell_wcme_b60a_earthquake_tremor'),
(2304580, 'spell_wcme_b60a_earthquake_tremor'), (2304581, 'spell_wcme_b60a_earthquake_tremor'),
(30798, 'spell_wcme_b60a_empowered_stormstrike'), (830798, 'spell_wcme_b60a_empowered_stormstrike'),
(966034, 'spell_wcme_b60a_imbued_strike'), (965986, 'spell_wcme_b60a_electrified');

-- Ability review batch 60 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 60 group B section); until then their bindings are only logged.
-- 1. Demoralizing Banner (ability 42029, 955062 and 2305062): the two banner auras (954805, 2304805) no longer stack
--    with each other (spell group 2190275; one banner's aura already did not stack across casters). With the build
--    the banner can be selected, so its owner can Intervene to it.
-- 2. Dance of Death (talent 41044, 954192-954194): the rank 3 proc row listens for kills and for melee ability casts
--    of the Siegebreaker family flag, at most once every 5 sec; its heal (954204) gets 40% of attack power. With the
--    build only experience or honor kills and Siegebreaker casts count, the Intercept cooldown is reset, and the crit
--    buff (954205) below 75% health raises spell crit as well as melee and ranged crit.
-- 3. Raging Berserker (talent 40671, 20500, 20501, 820501): each rank gets its own proc row that also sees Heroic
--    Fury, so Heroic Fury grants the rage too (live after a restart). The rows stop the life drain buff (818501) from
--    being applied by the data; with the build the script applies it only below 17, 33 or 50% health. The buff's
--    proc row lets your melee abilities trigger the drain (818502), which gets 10% of attack power (assumed; the
--    text only says it scales with attack power).
-- 4. Barkskin (ability 40242, 22812 and 1122812): the copy 1122812 has no pushback effect of its own, so a linked
--    helper (1190674, new, server only, hidden) gives it the same no-cast-delay effect as 22812 while it lasts (live
--    after a restart). Usable while incapacitated comes with the build (C++ only).
-- 5. Faerie Fire (40062; Faerie Fire (Feral) 16857, ledger 40225): C++ only, no rows here.
-- Lead: 000-reset must put the core's Raging Berserker chain row back (-20500, family 4, mask 0x10000000, phase 0x2)
-- and drop spell group 2190275 and its stack rule. Every other row is listed in wcme_owned (the core has none for
-- these ids) and bindings are spell_wcme_ names. Safe to run again: this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 20500), ('spell_proc', 20501),
    ('spell_proc', 820501), ('spell_proc', 818501), ('spell_proc', 954194), ('spell_bonus_data', 818502),
    ('spell_bonus_data', 954204), ('spell_dbc', 1190674);

DELETE FROM `spell_proc` WHERE `SpellId` IN (-20500, 20500, 20501, 820501, 818501, 954194);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(20500, 0, 4, 0x10000000, 0x4000000, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0x4, 0, 100, 0, 0),
(20501, 0, 4, 0x10000000, 0x4000000, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0x4, 0, 100, 0, 0),
(820501, 0, 4, 0x10000000, 0x4000000, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0x4, 0, 100, 0, 0),
(818501, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(954194, 0, 4, 0x0, 0x0, 0x1000000, 0x12, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 5000, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (818502, 954204);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(818502, 0, 0, 0.1, 0, 'WCME: Raging Berserker: life drain, assumed 10% of attack power'),
(954204, 0, 0, 0.4, 0, 'WCME: Dance of Death: capstone heal, 40% of attack power');

DELETE FROM `spell_dbc` WHERE `ID` = 1190674;
INSERT INTO `spell_dbc` VALUES
(1190674, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0,
0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6,
0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 99, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 149, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0,
0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 689, 0, 0, 'Barkskin', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8,
0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 1122812 AND `spell_effect` = 1190674 AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(1122812, 1190674, 2, 'WCME: Barkskin copy: no spellcasting delays while it lasts');

DELETE FROM `spell_group` WHERE `id` = 2190275;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190275, 954805),
(2190275, 2304805);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2190275;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190275, 1, 'Demoralizing Banner copies do not stack');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b60b_dance_of_death',
    'spell_wcme_b60b_raging_berserker');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(954192, 'spell_wcme_b60b_dance_of_death'), (954193, 'spell_wcme_b60b_dance_of_death'),
(954194, 'spell_wcme_b60b_dance_of_death'),
(20500, 'spell_wcme_b60b_raging_berserker'), (20501, 'spell_wcme_b60b_raging_berserker'),
(820501, 'spell_wcme_b60b_raging_berserker');
