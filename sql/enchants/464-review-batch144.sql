-- Ability review batch 144 (25 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 144, group A (25 Dec 2026): Concentration Aura to Holy Light (Paladin, Holy). Paraphrased; no tooltip text.
-- 1. Consecration (40247; 26573, CoA 1126573): the CoA Rank 9 (1148839) had no attack power share. The hits of the version
--    that follows you had the core's stand-in share of spell power and none of attack power. Sacred Rites (81395), Not on
--    Holy Ground (982097), Flagellation (982098) and Sanctified Shadows (982100) did nothing: more damage on a target in your
--    Consecration, the version that follows you included (not for Flagellation, whose text leaves it out). Emanating Light
--    (926573, Epic) never gave its buff (926590), and that buff raised the physical damage you take in place of lowering it.
--    Build: the enchant gives the rank that fits your level and swaps the CoA Consecration too; ranks learned at a low level
--    keep their full spell power share, as written.
-- 2. Divine Favor (40655; 20216): its 50 percent is for healing; it raised the damage of Holy Shock, Exorcism and Holy Wrath
--    too. Build: it covers any next Holy spell a Hero knows, and Exorcist's Slash does not use it up for nothing.
-- 3. Divine Illumination (40780; 31842, CoA 1131842): Lengthy Divine Illumination (975818) also made Divine Plea longer and
--    missed the CoA spell. Build: the 20 percent critical chance is for every Holy heal and no damage, the CoA spell lowers mana costs
--    only, and Divine Order (1567749) raises the mana from Illumination. Divine Order's 20 percent critical chance with
--    all spells knew the CoA Divine Illumination only.
-- 4. Divine Plea (40290; 54428): Divine Reprieve (1180910) knew the CoA spell only.
-- 5. Flash of Light (40231) and Holy Light (40047): right. Synergistic Light (1180310) knew the CoA Flash of Light only and
--    Holy Light did not shorten Holy Shock's cooldown; its critical chance (1180312) was a share of yours, not 15 percent,
--    and stayed for more than one Holy Light. Righteous Verdict (1180710) knew the CoA Judgements only, and its buff (1180711)
--    stayed too. The texts of the CoA ranks are corrected in client-patch/spell_texts.py.
--    Sacred Unity (1585291, Epic) borrowed the 5 second bond of another enchant (965411) from any Holy Light and never made
--    the Beacon of Light last longer. It has its own effects back, on your Beacon target only (file 004 drops the link).
--    The bond of the other Sacred Unity (965411) took pets and creatures too; it is for players, as written.
-- 6. Healing Light (40660): the Mystic Enchant (1320239) missed Holy Shock's damage. Healing Light (920237) and Sanctified
--    Light (920359), both Rare, also raised the first effect of every Paladin spell by 2 percent, which no text names.
-- Concentration Aura (42055), Divine Intellect (40662) and Enlightened Judgements (40994) were right.
-- Live at the next start: everything above but the parts marked build.
-- Safe to run again: 000-reset removes the owned rows and puts back the core's; this file deletes its own rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 20216), ('spell_dbc', 920237), ('spell_dbc', 920359), ('spell_dbc', 926590),
('spell_dbc', 975818), ('spell_dbc', 982097), ('spell_dbc', 1180312), ('spell_dbc', 1194680),
('spell_dbc', 1320239), ('spell_dbc', 1194681), ('spell_dbc', 1585291), ('spell_dbc', 1585292), ('spell_dbc', 965410),
('spell_dbc', 1194682), ('spell_bonus_data', 1148839), ('spell_bonus_data', 283261),
('spell_bonus_data', 283262), ('spell_bonus_data', 283263), ('spell_bonus_data', 283264),
('spell_bonus_data', 283265), ('spell_bonus_data', 283266), ('spell_bonus_data', 283267),
('spell_bonus_data', 283268), ('spell_bonus_data', 283270), ('spell_bonus_data', 283271),
('spell_bonus_data', 926575), ('spell_bonus_data', 926577), ('spell_bonus_data', 926579),
('spell_bonus_data', 926581), ('spell_bonus_data', 926583), ('spell_bonus_data', 926585),
('spell_bonus_data', 926587), ('spell_bonus_data', 926589), ('spell_bonus_data', 1584052),
('spell_bonus_data', 1584053), ('spell_bonus_data', 1584054), ('spell_bonus_data', 1584055),
('spell_bonus_data', 1584056), ('spell_bonus_data', 1584057), ('spell_bonus_data', 1584058),
('spell_bonus_data', 1584059), ('spell_proc', 926573), ('spell_proc', 1180312), ('spell_proc', 1180711),
('spell_proc', 1585291), ('core_script', 926573), ('core_script', 1585291);

-- 1, 2, 3, 5 and 6: whole client rows with only the named change. 1194680 is a copy of Synergetic Light's Flash of Light
-- helper (285819) for 1 second; 1194681 is Sacred Unity's bond spell with its Beacon part alone;
-- 965410 is the bond of the other Sacred Unity (965411), for players only; 1194682 marks a target of the Consecration that
-- follows you.
DELETE FROM `spell_dbc` WHERE `ID` IN (926590, 982097, 1320239, 920237, 920359, 1180312, 975818, 20216, 1194680,
    1585291, 1585292, 1194681, 965410, 1194682);
INSERT INTO `spell_dbc` VALUES
(926590, 0, 1, 0, 0, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -2, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 79, 87, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 51, 0, 0, 'Emanating Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(982097, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 6, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 112, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 982097, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 313, 0, 0, 'Not on Holy Ground', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(1320239, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 45, 45, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 3223322624, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 70, 0, 0, 'Healing Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(920237, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 3223322624, 65536, 536903680, 0, 0, 0, 0, 0, 0, 0, 0, 70, 0, 0, 'Healing Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(920359, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 1, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 3223322624, 65536, 32768, 0, 0, 0, 0, 0, 0, 0, 0, 299, 0, 0, 'Sanctified Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1180312, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 14, -16, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 107, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7, 14, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2147483648, 0, 0, 2147483648, 0, 0, 0, 0, 0, 0, 0, 24356, 0, 0, 'Synergistic Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(975818, 0, 0, 0, 2147484096, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 16384, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 1999, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2138, 0, 0, 'Lengthy Divine Illumination', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(20216, 0, 1, 0, 168099840, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 536870912, 0, 0, 100, 0, 0, 22, 22, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 99, -101, 49, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 107, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 7, 7, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 3223322624, 2162690, 32768, 0, 0, 0, 3221225472, 65536, 32768, 7424, 0, 104, 0, 0, 'Divine Favor', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 256, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1194680, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 165, 165, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1001, -1001, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 20473, 1120473, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Synergetic Light Flash CDR', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(1585291, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 16384, 100, 0, 0, 60, 60, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 59999, 9, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 42, 42, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1585292, 1194681, 0.0, 0.0, 0.0, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3022, 0, 0, 'Sacred Unity', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1585292, 0, 1, 0, 327680, 131072, 0, 256, 16384, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 699048, 100, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 4, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 0, 0, 81, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 299, 0, 3022, 0, 0, 'Sacred Unity', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1194681, 0, 1, 0, 327680, 131072, 0, 0, 16384, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 177, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 10000, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 53563, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3022, 0, 0, 'Sacred Unity Beacon', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(965410, 1186, 1, 0, 327680, 655360, 0, 256, 16384, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 699048, 100, 0, 0, 0, 0, 28, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 4, 0, 0, 0, 0, 0, 21, 21, 0, 0, 0, 0, 0, 0, 0, 81, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 299, 0, 3022, 0, 0, 'Sacred Unity', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1194682, 0, 0, 0, 536871360, 1024, 0, 196736, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 65, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 51, 0, 0, 'Consecration (Emanate) marker', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 1: shares of spell power and attack power. Assumed for 926575 to 1584059, whose text names none: the CoA Consecration's.
DELETE FROM `spell_bonus_data` WHERE `entry` IN (1148839, 283261, 283262, 283263, 283264, 283265, 283266, 283267,
    283268, 283270, 283271, 926575, 926577, 926579, 926581, 926583,
    926585, 926587, 926589, 1584052, 1584053, 1584054, 1584055, 1584056,
    1584057, 1584058, 1584059);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1148839, 0, 0.04, 0, 0.04, 'WCME: CoA Consecration Rank 9, as its other ranks'),
(283261, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(283262, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(283263, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(283264, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(283265, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(283266, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(283267, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(283268, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(283270, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(283271, 0.032, 0, 0.032, 0, 'WCME: Emanating Consecration hit'),
(926575, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(926577, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(926579, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(926581, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(926583, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(926585, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(926587, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(926589, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(1584052, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(1584053, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(1584054, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(1584055, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(1584056, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(1584057, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(1584058, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit'),
(1584059, 0.04, 0, 0.04, 0, 'WCME: Emanating Light hit');

-- 1: Emanating Light's buff comes from the hits. 5: one Holy Light uses the buffs up, with Divine Favor's own values.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (926573, 1585291) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(926573, 'spell_ascension_mystic_enchant_proc'),
(1585291, 'spell_ascension_mystic_enchant_proc');
DELETE FROM `spell_proc` WHERE `SpellId` IN (926573, 1180312, 1180711, 1585291);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(926573, 0, 0, 0x0, 0x0, 0x0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(1180312, 0, 0, 0x0, 0x0, 0x0, 87312, 7, 4, 0, 8, 0, 0, 100, 0, 1),
(1180711, 0, 0, 0x0, 0x0, 0x0, 87312, 7, 4, 0, 8, 0, 0, 100, 0, 1),
(1585291, 0, 0, 0x0, 0x0, 0x0, 16384, 0, 2, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE (`enchant_spell`, `effect`, `rule`) IN ((926573, 1, 240), (1180310, 0, 240),
    (1180310, 0, 241), (1180710, 0, 240), (1585291, 1, 240), (1585291, 2, 240));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(926573, 1, 240, 'direct_damage', 0,
    '926575 926577 926579 926581 926583 926585 926587 926589',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Emanating Light: the damage of the Consecration that follows you'),
(1180310, 0, 240, 'cast', 0,
    '19750 19939 19940 19941 19942 19943 27137 48784 48785',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Synergistic Light: the stock Flash of Light'),
(1180310, 0, 241, 'cast', 0,
    '635 639 647 1026 1042 3472 10328 10329 25292 27135 27136 48781 48782 1100635 1100639 1100647 1101026 1101042 '
    '1103472 1110328 1110329 1125292 1127135 1127136 1148781 1148782 276961 276972 276973 276974 276975 276976 '
    '276977 276978 276979 276980 276981 276982 276983 286025 286174 286175 286176 286177 286178 286179 286180 '
    '300084 300085 300086 300087 300088 300089 300090 300091 300092 300093 300094 300095 300096 354355 355259 '
    '355280 992704 1578324 1578325 1578326 1578327 1578328 1578329 1578330 1578331 1578332 1578333 1578334 '
    '1578335 1578336 1578358 1578359 1578360 1578361 1578362 1578363 1578364 1578365 1578366 1578367 1578368 '
    '1578369 1578370 1589552',
    100, 0, '', '', '', '', '1194680', 0, 0,
    'WCME: Synergistic Light: Holy Light cuts Holy Shock by 1 sec'),
(1180710, 0, 240, 'cast', 0,
    '20271 53407 53408 992964',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Righteous Verdict: the stock Judgements'),
(1585291, 1, 240, 'hit', 0,
    '635 639 647 1026 1042 3472 10328 10329 25292 27135 27136 48781 48782 1100635 1100639 1100647 1101026 1101042 '
    '1103472 1110328 1110329 1125292 1127135 1127136 1148781 1148782 276961 276972 276973 276974 276975 276976 '
    '276977 276978 276979 276980 276981 276982 276983 286025 286174 286175 286176 286177 286178 286179 286180 '
    '300084 300085 300086 300087 300088 300089 300090 300091 300092 300093 300094 300095 300096 354355 355259 '
    '355280 992704 1578324 1578325 1578326 1578327 1578328 1578329 1578330 1578331 1578332 1578333 1578334 '
    '1578335 1578336 1578358 1578359 1578360 1578361 1578362 1578363 1578364 1578365 1578366 1578367 1578368 '
    '1578369 1578370 1589552',
    100, 0, '', '53563 1153563', '', '', '', 0, 0,
    'WCME: Sacred Unity: Holy Light on your Beacon of Light target forms the bond (players only)'),
(1585291, 2, 240, 'hit', 0,
    '635 639 647 1026 1042 3472 10328 10329 25292 27135 27136 48781 48782 1100635 1100639 1100647 1101026 1101042 '
    '1103472 1110328 1110329 1125292 1127135 1127136 1148781 1148782 276961 276972 276973 276974 276975 276976 '
    '276977 276978 276979 276980 276981 276982 276983 286025 286174 286175 286176 286177 286178 286179 286180 '
    '300084 300085 300086 300087 300088 300089 300090 300091 300092 300093 300094 300095 300096 354355 355259 '
    '355280 992704 1578324 1578325 1578326 1578327 1578328 1578329 1578330 1578331 1578332 1578333 1578334 '
    '1578335 1578336 1578358 1578359 1578360 1578361 1578362 1578363 1578364 1578365 1578366 1578367 1578368 '
    '1578369 1578370 1589552',
    100, 0, '', '53563 1153563', '', '', '', 0, 0,
    'WCME: Sacred Unity: and makes your Beacon of Light last 10 sec longer');

-- 1: the hits of the version that follows you leave no aura, so every hit puts a hidden marker (1194682, 1.5 seconds) of the
-- caster on its target. Sacred Rites, Not on Holy Ground, Sanctified Shadows and Consecrating Cleaves (file 430) take it as
-- your Consecration; Flagellation's text leaves this version out.
DELETE FROM `spell_linked_spell` WHERE `spell_effect` = 1194682 AND `type` = 1 AND `spell_trigger` IN (
    283261, 283262, 283263, 283264, 283265, 283266, 283267, 283268, 283270, 283271, 926575, 926577, 926579,
    926581, 926583, 926585, 926587, 926589, 1584052, 1584053, 1584054, 1584055, 1584056, 1584057, 1584058,
    1584059);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(283261, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(283262, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(283263, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(283264, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(283265, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(283266, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(283267, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(283268, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(283270, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(283271, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(926575, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(926577, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(926579, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(926581, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(926583, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(926585, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(926587, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(926589, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(1584052, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(1584053, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(1584054, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(1584055, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(1584056, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(1584057, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(1584058, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits'),
(1584059, 1194682, 1, 'WCME: Consecration that follows you: marks what it hits');

-- 1: more damage on a target in your Consecration (the same list as Consecrating Cleaves, 982099).
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` IN (81395, 982097, 982098, 982100) AND `effect` = 0 AND
    `rule` = 240;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(81395, 0, 240, 'damage', '', 2, 0, '',
    '20116 20922 20923 20924 26573 26620 26621 27173 48818 48819 84759 270768 920116 920922 920923 920924 '
    '1120116 1120922 1120923 1120924 1126573 1127173 1148818 1148819 1148839 1568016 1194682',
    '', 0, '', 0, 1,
    'WCME: Sacred Rites: Holy damage on a target in your Consecration'),
(982097, 0, 240, 'damage', '', 0, 1, '',
    '20116 20922 20923 20924 26573 26620 26621 27173 48818 48819 84759 270768 920116 920922 920923 920924 '
    '1120116 1120922 1120923 1120924 1126573 1127173 1148818 1148819 1148839 1568016 1194682',
    '', 0, '', 0, 1,
    'WCME: Not on Holy Ground: Corruption on a target in your Consecration'),
(982098, 0, 240, 'damage', '', 0, 1, '',
    '20116 20922 20923 20924 26573 26620 26621 27173 48818 48819 84759 270768 920116 920922 920923 920924 '
    '1120116 1120922 1120923 1120924 1126573 1127173 1148818 1148819 1148839 1568016',
    '', 0, '', 0, 1,
    'WCME: Flagellation: Searing Pain on a target in your Consecration'),
(982100, 0, 240, 'damage', '', 0, 1, '',
    '20116 20922 20923 20924 26573 26620 26621 27173 48818 48819 84759 270768 920116 920922 920923 920924 '
    '1120116 1120922 1120923 1120924 1126573 1127173 1148818 1148819 1148839 1568016 1194682',
    '', 0, '', 0, 1,
    'WCME: Sanctified Shadows: Shadow Bolt on a target in your Consecration');

-- 3: Lengthy Divine Illumination names its two spells now; its family mask is empty above. Divine Order's 20 percent critical
-- chance reaches the stock Divine Illumination too (the client's own row names the CoA one, 1131842).
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (999480, 999481, 999482);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(999480, 975818, 31842),
(999481, 975818, 1131842),
(999482, 1567749, 31842);

-- 4: Divine Reprieve with the stock Divine Plea (000-reset puts the core's list back).
UPDATE `coa_mystic_enchant_aura_link` SET `aura` = '54428 1154428' WHERE `enchant_spell` = 1180910 AND
    `grant_spell` = 1180911;

-- Part B
-- Ability review batch 144, group B (25 Dec 2026): Holy Power to Seals of the Pure (Paladin). Paraphrased; no tooltip text.
-- 1. Improved Lay on Hands (40659; Mystic Enchant 1320235): the Crossover enchant had no proc row and no script, so any heal
--    or hit of yours gave the 20 percent less physical damage. Only Lay on Hands does now, as with the talent (-1120234).
-- 2. Light's Grace (40778; buffs 31834 and CoA 1131834): the Holy Light that used the buff up also renewed it, and the core
--    took the charge after the renewal, so every second Holy Light was slow. The charge is taken at the cast now.
--    Gift of Light (Mystic Enchant 1277670): its extra 0.25 seconds came with its own renewals only. Every Light's Grace
--    has it now, from 1194710, and the renewal gives the plain buff (file 027 keeps its proc row and script).
-- 3. Seal of Wisdom (42102; mana 20168, CoA 1120168): a Hero in Cat, Bear and other rage or energy forms got no mana from
--    it. The attribute that lets a spell restore a hidden mana bar is set (AttributesEx7 0x10000).
-- Purifying Power (40776) and Sacred Cleansing (40993): only the texts change (client-patch/spell_texts.py).
-- Holy Power (40681), Improved Blessing of Wisdom (40661), Purify (40089), Redemption (40198) and Seals of the Pure
-- (40665) were right.
-- Live at the next start: everything. Nothing here needs the build.
-- Safe to run again: 000-reset removes the owned rows; this file deletes its own rows first. No core row is replaced.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 20168), ('spell_dbc', 1120168), ('spell_dbc', 1277670), ('spell_dbc', 1194710),
('spell_proc', 31834), ('spell_proc', 1131834), ('spell_proc', 1320235),
('core_script', 1320235), ('aura_link', 1277670);

-- 2 and 3: whole client rows with only the named change. 1194710 is ours: 0.25 seconds off Holy Light.
DELETE FROM `spell_dbc` WHERE `ID` IN (20168, 1120168, 1277670, 1194710);
INSERT INTO `spell_dbc` VALUES
(20168, 0, 0, 0, 262144, 0, 536870912, 33554432, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 38, 38, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 137, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5560, 0, 206, 0, 0, 'Seal of Wisdom', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 262144, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(1120168, 0, 0, 0, 262144, 0, 536870912, 33554432, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 38, 38, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 137, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5560, 0, 206, 0, 0, 'Seal of Wisdom', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 10, 262144, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(1277670, 0, 0, 0, 2147484096, 0, 0, 0, 0, 1536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 42, 42, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -501, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 227, 23, 23, 14950, 14950, 14950, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1131834, 1277671, 1277674, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 62855, 0, 0, 'Gift of Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194710, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -251, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2141, 0, 0, 'Gift of Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

-- 2: the extra cut lasts as long as either Light's Grace does.
DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 1277670;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(1277670, '31834 1131834', 1194710, 'WCME: Gift of Light: every Light''s Grace cuts another 0.25 sec');

-- 1: as the talent's row. 2: used up in the cast phase (1) by the spell whose cast time it cut (attribute 8).
DELETE FROM `spell_proc` WHERE `SpellId` IN (31834, 1131834, 1320235);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(31834, 0, 10, 0x80000000, 0, 0, 0x15400, 0, 1, 0, 8, 0, 0, 0, 0, 1),
(1131834, 0, 10, 0x80000000, 0, 0, 0x15400, 0, 1, 0, 8, 0, 0, 0, 0, 1),
(1320235, 0, 10, 0x8000, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0);

-- 1: the talent's core script gives the buff to the target of Lay on Hands.
DELETE FROM `spell_script_names` WHERE `spell_id` = 1320235 AND `ScriptName` = 'spell_pal_improved_lay_of_hands';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1320235, 'spell_pal_improved_lay_of_hands');
