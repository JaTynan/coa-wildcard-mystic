-- Ability review batch 157 (25 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 157, group A (25 Dec 2026): Healing Wave to Nature's Blessing (Shaman, Restoration). Paraphrased;
-- no tooltip text.
-- 1. Healing Wave (40021) and Lesser Healing Wave (40200): both versions heal as their data says. The CoA versions did not
--    get the effects of Tidal Force (55198); they are bound to its script now (it is in the server already). The CoA texts
--    gave a wrong share of bonus healing (spell_texts.py). Mystic Enchant Tides of Restoration (1180920) counted the CoA
--    Lesser Healing Wave and Chain Heal only, and its buff (1180921) was not used up by the next Healing Wave. Mystic
--    Enchant Elemental Harmony (1181210) counted CoA Shaman heals only, although its text takes any heal that brings an
--    ally to full health; heals on an ally who was at full health already kept its buff up. Its buff (1181211) never
--    used a charge. The CoA texts of Chain Heal and Riptide gave a wrong share of bonus healing too (spell_texts.py).
-- 2. Healing Way (40700): the talent is right. Its Mystic Enchant (929206) had a third bonus without a class mask, so it
--    also raised the first effect of every Shaman spell by 2 percent, damage included, and named heals twice.
-- 3. Improved Reincarnation (40481): right on its own, but the CoA Reincarnation was never offered (build).
-- 4. Mana Spring Totem (42084): works in 50 yards like the other totems; its text named 30 (spell_texts.py).
-- 5. Mana Tide Totem (40482): in the build (the CoA totem's health; mana for a Hero in a form). The CoA text named 5
--    percent, the totem gives 6 (spell_texts.py).
-- Improved Chain Heal (40737), Improved Healing Wave (40478), Natural Focus (40479) and Nature's Blessing (40736) were right.
-- Live at the next start: everything in this file. Not tested in game: unverified.
-- Safe to run again: 000-reset removes the owned rows, the WCME rules and the spell_wcme_ bindings; this file deletes its
-- own rows first.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 929206), ('spell_proc', 1180921), ('spell_proc', 1181211);

-- 1. Tidal Force's part of Healing Wave and Lesser Healing Wave, CoA ranks (file 348 binds the stock ones).
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b29b_tidal_force_heal' AND `spell_id` IN (
    1100331, 1100332, 1100547, 1100913, 1100939, 1100959, 1108005, 1110395, 1110396, 1125357, 1125391, 1125396,
    1149272, 1149273, 1108004, 1108008, 1108010, 1110466, 1110467, 1110468, 1125420, 1149275, 1149276);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1100331, 'spell_wcme_b29b_tidal_force_heal'),
(1100332, 'spell_wcme_b29b_tidal_force_heal'),
(1100547, 'spell_wcme_b29b_tidal_force_heal'),
(1100913, 'spell_wcme_b29b_tidal_force_heal'),
(1100939, 'spell_wcme_b29b_tidal_force_heal'),
(1100959, 'spell_wcme_b29b_tidal_force_heal'),
(1108005, 'spell_wcme_b29b_tidal_force_heal'),
(1110395, 'spell_wcme_b29b_tidal_force_heal'),
(1110396, 'spell_wcme_b29b_tidal_force_heal'),
(1125357, 'spell_wcme_b29b_tidal_force_heal'),
(1125391, 'spell_wcme_b29b_tidal_force_heal'),
(1125396, 'spell_wcme_b29b_tidal_force_heal'),
(1149272, 'spell_wcme_b29b_tidal_force_heal'),
(1149273, 'spell_wcme_b29b_tidal_force_heal'),
(1108004, 'spell_wcme_b29b_tidal_force_heal'),
(1108008, 'spell_wcme_b29b_tidal_force_heal'),
(1108010, 'spell_wcme_b29b_tidal_force_heal'),
(1110466, 'spell_wcme_b29b_tidal_force_heal'),
(1110467, 'spell_wcme_b29b_tidal_force_heal'),
(1110468, 'spell_wcme_b29b_tidal_force_heal'),
(1125420, 'spell_wcme_b29b_tidal_force_heal'),
(1149275, 'spell_wcme_b29b_tidal_force_heal'),
(1149276, 'spell_wcme_b29b_tidal_force_heal');

-- 1. The versions the two core rules leave out: stock Lesser Healing Wave and Chain Heal; every heal of any class.
--    Elemental Harmony counts a heal only if the ally was not at full health before it (000-reset puts rule 0 back).
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (1180920, 1181210) AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1180920, 0, 200, 'cast', 0,
    '1064 8004 8008 8010 10466 10467 10468 10622 10623 25420 25422 25423 49275 49276 55458 55459',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Tides of Restoration: stock Lesser Healing Wave and Chain Heal'),
(1181210, 0, 200, 'heal', 0, '', 100, 0, '', '', 'target_health>=100 target_health_before<100', '', '', 0, 0,
    'WCME: Elemental Harmony: any heal that brings an ally to full health');
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_health>=100 target_health_before<100'
    WHERE `enchant_spell` = 1181210 AND `effect` = 0 AND `rule` = 0;

-- 1. One Healing Wave uses up Tides of Restoration, whatever its stacks; a Lightning Bolt or Chain Lightning that was made
--    free uses one of Elemental Harmony's 3 charges.
DELETE FROM `spell_proc` WHERE `SpellId` IN (1180921, 1181211);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1180921, 0, 11, 64, 0, 0, 16384, 7, 4, 0, 8, 0, 0, 100, 0, 1),
(1181211, 0, 11, 3, 0, 0, 65536, 7, 4, 0, 8, 0, 0, 100, 0, 3);

-- 2. The whole client row without its third effect.
DELETE FROM `spell_dbc` WHERE `ID` = 929206;
INSERT INTO `spell_dbc` VALUES
(929206, 0, 0, 0, 2147484096, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 320, 1024, 67108880, 0, 0, 16, 0, 0, 0, 0, 0, 1929, 0, 0, 'Healing Way', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0);

-- Part B
-- Ability review batch 157, group B (25 Dec 2026): Amplify Curse to Water Shield (Shaman, Warlock). Paraphrased; no
-- tooltip text.
-- 1. Tidal Focus (40485; 16179, 16214, 16215; CoA 1116179, 1116214-1116217; Mystic Enchants 916179 and 1316217): the
--    text says Shaman healing spells, but Downpour (285269 chain, and 983524 from a Mystic Enchant) kept its full cost.
--    Its class flag joins the list. Totems are not counted as healing spells.
-- 2. Curse of Doom (40044; 603 chain, CoA 1100603 chain): the spell is right. Taunting and Subtle Curse of Doom (87173,
--    100507) changed Corruption's threat and not Curse of Doom's. Doomcaller's Wrath (1180490) gave Eradication for the
--    CoA version only. Six rebuilt Mystic Enchants (87180 to 87194) changed every Warlock spell: see file 009.
-- 3. Curse of Tongues (40105; 1714, CoA 1101714, 1111719): the spell is right. The two rebuilt Mystic Enchants (89187,
--    89199) changed every Warlock spell: see file 009.
-- 4. Water Shield (40284; 52127 chain, CoA 1152127 chain): the spell is right. Hardy Water Shield (95654) changed every
--    Shaman spell: see file 009. Resurgent Waves (1180560) gave its charge to the CoA version only, and its mana was
--    lost when a Hero's bar shows rage or energy (build).
-- 5. Water Elemental Totem (41878; 2896): the Greater Water Elemental (300182) only hit in melee. With the build it casts
--    Water Bolt (37054) every 3 sec, as the Greater Air Elemental does Lightning Bolt (James, 7 Dec 2026; file 255), with
--    the same 42.85% of the owner's spell power. Both elementals now go on to the enemy you have selected when their
--    target dies, also without an auto attack (build).
-- 6. Totemic Recall (40273; 36936, CoA 1136936): the mana was lost when a Hero's bar shows rage or energy, such as in a
--    form (build).
-- 7. Amplify Curse (40576; 18288, 1118288, Mystic Enchant 1318288): right; its text now names the 1 sec floor
--    (spell_texts.py).
-- 8. Curse of Agony (40074; 980 chain, CoA 1100980 chain): the curse is right. Mystic Enchant Darkened Touch (990006)
--    did nothing: Mind Flay damage on a target with your Curse of Agony now has its 10 percent chance to deal the Shadow
--    damage (990008), with Mind Shock for a Hero who knows Darkness; without the talent the helper 1195490 deals the
--    damage alone. Its shorter Mind Flay (990007) used a modifier that channels ignore; it shortens the channel and its
--    ticks alike now, once. It is granted by the build.
-- Tremor Totem (40207) and Contagion (40718) were right.
-- Live at the next start: 1 to 4 but Resurgent Waves, and 8 but the shorter Mind Flay. Needs the build: those, the
-- elementals' next target, Water Bolt and Totemic Recall; until then
-- they stay as they were (the Water Bolt row below changes nothing on its own).
-- Safe to run again: 000-reset removes the owned rows; this file deletes its own rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 16179), ('spell_dbc', 16214), ('spell_dbc', 16215), ('spell_dbc', 916179), ('spell_dbc', 1116179),
('spell_dbc', 1116214), ('spell_dbc', 1116215), ('spell_dbc', 1116216), ('spell_dbc', 1116217), ('spell_dbc', 1316217),
('spell_dbc', 87173), ('spell_dbc', 100507), ('spell_bonus_data', 37054),
('spell_dbc', 990007), ('spell_dbc', 1195490), ('spell_proc', 990006), ('spell_proc', 990007), ('core_script', 990006);

-- 1 and 2: whole client rows with only the class flags changed.
DELETE FROM `spell_dbc` WHERE `ID` IN (16179, 16214, 16215, 916179, 1116179, 1116214, 1116215, 1116216, 1116217, 1316217,
    87173, 100507);
INSERT INTO `spell_dbc` VALUES
(16179, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(16214, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -9, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(16215, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -13, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 108, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 52025, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(916179, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1116179, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1116214, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1116215, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1116216, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -9, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1116217, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1316217, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 45, 45, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 448, 1024, 67633168, 0, 0, 0, 0, 0, 0, 0, 0, 36, 0, 0, 'Tidal Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(87173, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 9, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 91, 0, 0, 'Taunting Curse of Doom', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(100507, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -11, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 91, 0, 0, 'Subtle Curse of Doom', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 2: Doomcaller's Wrath: the stock Curse of Doom ranks too (the core's rule 0 lists the CoA ones).
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 1180490 AND `effect` = 1 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1180490, 1, 200, 'cast', 0, '603 618 619 30910 47867', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Doomcaller''s Wrath: the stock Curse of Doom grants Eradication too');

-- 5: the Greater Water Elemental's Water Bolt takes its owner's spell power.
DELETE FROM `spell_bonus_data` WHERE `entry` = 37054;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(37054, 0.4285, 0, 0, 0, 'WCME: Greater Water Elemental Water Bolt (owner spell power)');

-- 8: Darkened Touch. 990007: a quarter off the channel and off the time between its ticks, so no damage is lost.
-- 1195490 is 990008 without Mind Shock, for a Hero without Darkness.
DELETE FROM `spell_dbc` WHERE `ID` IN (990007, 1195490);
INSERT INTO `spell_dbc` VALUES
(990007, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -26, -26, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 19, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 64, 0, 0, 64, 0, 0, 0, 0, 0, 27423, 0, 0, 'Darkened Touch', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(1195490, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 5, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1, 0, 0, 5.0, 0.0, 0.0, 4, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 27423, 0, 0, 'Darkened Touch', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);
DELETE FROM `spell_proc` WHERE `SpellId` IN (990006, 990007);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(990006, 0, 0, 0, 0, 0, 349520, 0, 2, 0, 2, 0, 0, 100, 0, 0),
(990007, 0, 6, 0, 0, 64, 69632, 7, 4, 0, 8, 0, 0, 100, 0, 1);
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 990006 AND `effect` = 0 AND `rule` IN (200, 201);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(990006, 0, 200, 'damage', 0,
    '15407 16568 17165 17311 17312 17313 17314 18807 22919 25387 26143 28310 29570 32417 35507 37276 37330 '
    '38243 40842 42396 43512 48155 48156 52586 57941 58381 59367 59974 60472 81388 85220 281900 351020 815407 '
    '984536 992851 1007016 1115407 1116568 1117165 1117311 1117312 1117313 1117314 1118807 1122919 1123953 '
    '1125387 1126044 1126143 1128310 1129570 1132417 1135507 1137276 1137330 1137621 1138243 1140842 1142396 '
    '1143512 1148155 1148156 1152586 1157941 1158381 1159367 1159974 1160472 1215407 1258381 1367311 1367312 '
    '1367313 1367314 1368807 1375387 1398155 1398156 1408381 1465407 1467311 1467312 1467313 1467314 1468807 '
    '1475387 1498155 1498156 1508381 1581166 1581167 1581168 1581169 1581170 1581171 1581172 1581173 1581174 '
    '1581175 1581185 1581214',
    10, 0,
    '15259 15307 15308 15309 15310 915259 915307 915308 915309 915310 1209186 1209187 1209188 1209189 1209190 '
    '1215259 1215307 1215308 1215309 1215310 1315310',
    '980 981 1014 6217 11711 11712 11713 27218 47863 47864 1100980 1101014 1106217 1111711 1111712 1111713 1127218 '
    '1147863 1147864',
    'stacks:982806=0', '', '990008', 0, 0, 'WCME: Darkened Touch: damage and Mind Shock with Darkness known'),
(990006, 0, 201, 'damage', 0,
    '15407 16568 17165 17311 17312 17313 17314 18807 22919 25387 26143 28310 29570 32417 35507 37276 37330 '
    '38243 40842 42396 43512 48155 48156 52586 57941 58381 59367 59974 60472 81388 85220 281900 351020 815407 '
    '984536 992851 1007016 1115407 1116568 1117165 1117311 1117312 1117313 1117314 1118807 1122919 1123953 '
    '1125387 1126044 1126143 1128310 1129570 1132417 1135507 1137276 1137330 1137621 1138243 1140842 1142396 '
    '1143512 1148155 1148156 1152586 1157941 1158381 1159367 1159974 1160472 1215407 1258381 1367311 1367312 '
    '1367313 1367314 1368807 1375387 1398155 1398156 1408381 1465407 1467311 1467312 1467313 1467314 1468807 '
    '1475387 1498155 1498156 1508381 1581166 1581167 1581168 1581169 1581170 1581171 1581172 1581173 1581174 '
    '1581175 1581185 1581214',
    10, 0, '',
    '980 981 1014 6217 11711 11712 11713 27218 47863 47864 1100980 1101014 1106217 1111711 1111712 1111713 1127218 '
    '1147863 1147864',
    'stacks:982806=0', '', '1195490', 0, 0, 'WCME: Darkened Touch: damage only');
DELETE FROM `spell_script_names` WHERE `spell_id` = 990006 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (990006, 'spell_ascension_mystic_enchant_proc');
