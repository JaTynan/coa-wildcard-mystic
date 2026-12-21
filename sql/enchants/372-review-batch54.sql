-- Ability review batch 54 (21 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 54 group A section); until then their bindings are only logged.
-- 1. Sindragosa's Ire (talent 43134, 289210; Mystic Enchant 1725426 is the same spell): with the build each Obliterate,
--    Frost Strike or Howling Blast hit that the core rule rewards adds one charge of the buff (289211) up to its 10,
--    instead of refilling all 10 charges each time (spell_wcme_b54a_one_charge_grant).
-- 2. Solar Fury (talent 37102, 278725; Mystic Enchant 1693530 is the same spell): with the build each Starfire or
--    Starsurge cast during Eclipse (Lunar) adds one charge of the buff (278726) up to its 5, and a Wrath you cast
--    during Eclipse (Solar) uses one charge for 50% more damage (the helper 278727's value) and 1 sec off Eclipse
--    Blast's cooldown (the helper 278728) (spell_wcme_b54a_solar_fury_wrath on every Wrath rank). The buff has no
--    proc data of its own, so nothing here fires before the build.
-- 3. Solar Nova (ability 138263, 280940-280942; Mystic Enchant 1725293 teaches it): its damage now adds 90% of spell
--    power and about 5% of attack power, the text's shares (spell_bonus_data on the first rank covers the chain; live
--    after a restart). With the build it always strikes critically against Undead and Demons.
-- 4. Solar Strike (ability 36715, 274515 chain; Mystic Enchant 4568 teaches it): with the build spell power and
--    attack power each add 4.725% per combo point, in place of the full spell power share it took whatever the
--    points and the 7% attack power per point it took as an Eviscerate copy; Eviscerate's other modifiers still
--    apply. Solar Burn's shares were already live in the core.
-- 5. Soulbender (talent 37132, 281467, which Mystic Enchant 1693370 also offers; Mystic Enchant 568, 81161): new proc
--    rows (all effects switched off, so the empty triggers never fire) let the scripts see Drain Soul damage, Life Tap
--    casts and Shadowburn hits. With the build Drain Soul damage or a Life Tap you cast adds a Soul Energy stack
--    (281468; 81162 for the enchant), and your next Shadowburn hit uses every stack: your party within 10 yards is
--    healed for the stacks' first value and you gain Soul Mending (281470; 881162) for 2% more healing done per stack.
--    The enchant's 0.5 sec Shadowburn cooldown cut per stack is its own modifier, live once stacks exist.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 280940), ('spell_proc', 281467),
    ('spell_proc', 81161), ('spell_proc', 281468), ('spell_proc', 81162);

DELETE FROM `spell_bonus_data` WHERE `entry` = 280940;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280940, 0.9, 0, 0.050575, 0, 'Solar Nova: the text''s spell power and attack power shares for every rank');

DELETE FROM `spell_proc` WHERE `SpellId` IN (281467, 81161, 281468, 81162);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281467, 0, 0, 0x0, 0x0, 0x0, 0x54000, 0x7, 0x6, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(81161, 0, 0, 0x0, 0x0, 0x0, 0x54000, 0x7, 0x6, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(281468, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x3, 0, 100, 0, 0),
(81162, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x7, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b54a_one_charge_grant',
    'spell_wcme_b54a_solar_fury_wrath', 'spell_wcme_b54a_solar_strike', 'spell_wcme_b54a_soulbender',
    'spell_wcme_b54a_soul_energy');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(289211, 'spell_wcme_b54a_one_charge_grant'), (278726, 'spell_wcme_b54a_one_charge_grant'),
(5176, 'spell_wcme_b54a_solar_fury_wrath'), (5177, 'spell_wcme_b54a_solar_fury_wrath'),
(5178, 'spell_wcme_b54a_solar_fury_wrath'), (5179, 'spell_wcme_b54a_solar_fury_wrath'),
(5180, 'spell_wcme_b54a_solar_fury_wrath'), (6780, 'spell_wcme_b54a_solar_fury_wrath'),
(8905, 'spell_wcme_b54a_solar_fury_wrath'), (9912, 'spell_wcme_b54a_solar_fury_wrath'),
(26984, 'spell_wcme_b54a_solar_fury_wrath'), (26985, 'spell_wcme_b54a_solar_fury_wrath'),
(48459, 'spell_wcme_b54a_solar_fury_wrath'), (48461, 'spell_wcme_b54a_solar_fury_wrath'),
(274515, 'spell_wcme_b54a_solar_strike'), (274544, 'spell_wcme_b54a_solar_strike'),
(274545, 'spell_wcme_b54a_solar_strike'), (274546, 'spell_wcme_b54a_solar_strike'),
(274547, 'spell_wcme_b54a_solar_strike'), (274548, 'spell_wcme_b54a_solar_strike'),
(274549, 'spell_wcme_b54a_solar_strike'), (274550, 'spell_wcme_b54a_solar_strike'),
(274551, 'spell_wcme_b54a_solar_strike'), (274552, 'spell_wcme_b54a_solar_strike'),
(274553, 'spell_wcme_b54a_solar_strike'), (274554, 'spell_wcme_b54a_solar_strike'),
(281467, 'spell_wcme_b54a_soulbender'), (81161, 'spell_wcme_b54a_soulbender'), (281468, 'spell_wcme_b54a_soul_energy'),
(81162, 'spell_wcme_b54a_soul_energy');

-- Ability review batch 54 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 54 group B section); until then their bindings are only logged.
-- 1. Southpaw Strike (talent 36641, 273597; Mystic Enchant 1692652 is the same spell): with the build Southpaw (273600)
--    gives twice its off-hand damage bonus while Single-Minded Fury is in effect (one-handed, non-dagger weapons in
--    both hands: its state aura 988258, or 1988257 for the other copy). The strike, the 16 sec cooldown and the
--    exclusion with Dominant were already live (core rule on 273597, Ambidextrous' check in the skillcard code).
-- 2. Spirit of the Forest (ability 37414, 283800; Mystic Enchant 4683 teaches it): with the build, while the buff is
--    up, a Lifebloom you cast lands with all 3 stacks and a Rejuvenation you cast also heals its target at once
--    through 1190561 (new, server only: a copy of the client's Rejuvenation heal 64801 without its class flags, so the
--    Druid T8 bonus that casts 64801 keeps its own numbers): level + 1 plus 22.5% of spell power and 4.5% of attack
--    power. The doubled Wild Growth target count was already live (spell_dru_wild_growth reads the modifier).
-- 3. Spreading Tides (talent 36408, 270395; Mystic Enchant 1692866 is the same spell): with the build a critical
--    Healing Wave (either Hero rank chain) that heals for more than 0 on a target carrying your Riptide casts that
--    Riptide on the party or raid member or pet (never a totem) with the lowest health share within 15 yards of the
--    healed target (the healed target counts, which refreshes its Riptide).
--    The script replaces the core rule's trigger (270392, a 2 point heal and a dummy that never cast Riptide); before
--    the build that trigger keeps firing as today.
-- 4. Stampede (ability 41883, 290060; Mystic Enchant 4781 teaches it): the herd, its mark, its slow, the hit cap and
--    the Bestial Wrath bonus have been live since patch 28 and sql/enchants/198-stampede.sql. With the build the
--    Longevity talent (53262, 53263, 53264; Mystic Enchant copy 953262) shortens its cooldown as it does Bestial
--    Wrath's. No SQL here.
-- 5. Steed of Glory (talent 41881, 291022; Mystic Enchant 1693466 is the same spell): while Divine Steed (291021) is
--    up, the aura link grants Unstoppable Steed (291024: immune to roots and snares, live after a restart). Its pulse
--    (291025) marks enemies within 5 yards with 291019. Both are copied here so that they pull no monster (and not
--    you) into combat, cannot miss and trigger no procs; the mark also loses its second effect (which granted a stack
--    on every pulse) and lasts 10 sec, longer than the steed. With the build the first mark on an enemy per steed
--    grants one stack of 291018 (half a second more on your next Avenging Wrath, up to 20 stacks: 10 sec), and casting
--    Avenging Wrath uses the stacks up. The extra 3 sec of Divine Steed was live.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190561), ('spell_dbc', 291019),
    ('spell_dbc', 291025), ('spell_bonus_data', 1190561), ('aura_link', 291022);

DELETE FROM `spell_dbc` WHERE `ID` IN (1190561, 291019, 291025);
INSERT INTO `spell_dbc` VALUES
(1190561, 0, 0, 0, 0, 0, 536870912, 1107296256, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0,
0, 0, 0, 0, 0, 101, 0, 80, 1, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
-1, 0, 0, 10, 0, 0, 1, 1, 0, 1.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0,
0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0,
'Rejuvenation', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0,
0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.188, 0.0, 0.0, 0, 0),
(291019, 0, 0, 0, 384, 1024, 0, 458752, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 191, 0, 0, 0, 0, 0,
0, 101, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6,
0, 0, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Steed of Glory ', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1,
0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(291025, 0, 0, 0, 384, 1024, 0, 458752, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 191, 0, 0, 0, 0, 0,
0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0,
64, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 22, 0, 0, 15, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 291019, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0,
'Steed of Glory ', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190,
'', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0,
1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 1190561;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1190561, 0.225, 0, 0.045, 0, 'Spirit of the Forest: instant Rejuvenation heal, the text''s spell power and AP shares');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 291022;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(291022, '291021', 291024, 'WCME: Steed of Glory: Divine Steed makes you immune to roots and snares');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b54b_southpaw', 'spell_wcme_b54b_forest_lifebloom',
    'spell_wcme_b54b_forest_rejuvenation', 'spell_wcme_b54b_spreading_tides', 'spell_wcme_b54b_steed_mark',
    'spell_wcme_b54b_glory_wrath');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(273600, 'spell_wcme_b54b_southpaw'), (-33763, 'spell_wcme_b54b_forest_lifebloom'),
(-774, 'spell_wcme_b54b_forest_rejuvenation'), (270395, 'spell_wcme_b54b_spreading_tides'),
(291019, 'spell_wcme_b54b_steed_mark'), (31884, 'spell_wcme_b54b_glory_wrath'),
(1131884, 'spell_wcme_b54b_glory_wrath'), (631884, 'spell_wcme_b54b_glory_wrath'),
(984325, 'spell_wcme_b54b_glory_wrath'), (992391, 'spell_wcme_b54b_glory_wrath');
