-- Ability review batch 137 (25 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 137, group A (25 Dec 2026): Aspect of the Beast to Catlike Reflexes (Hunter). Paraphrased; no tooltip
-- text.
-- 1. Catlike Reflexes (40827): each stack of the Rare enchant (934462) gave the pet 2% dodge, its text says 1%. Helper 1194260 is
--    the pet dodge passive for every pet that is not a beast; it is worth nothing until the talent raises it (needs the build).
-- 2. Beast Mastery (40979): the talent and its CoA copy are right. The Legendary enchant (1134987) reached beasts only; helper
--    1194261 gives other pets the same 8% damage and 5% critical chance (needs the build).
-- 3. Bestial Wrath (40632): the stock spell and its CoA copy (1119574) could both raise one pet's damage, though the text says it
--    does not stack with similar effects. Both join the core's group for temporary damage increases (1107): the
--    strongest counts. Unrelenting Wrath (965288) lengthens the CoA copy too. Full control immunity of the CoA copy, ending
--    control already on the pet and the cooldown cuts for the CoA copy need the build.
--    Bloodmage's Beast Shot, Blood Hunting: their Kill Command cut (983040) reaches the CoA Kill Command (1134026) too.
-- 4. Aspect of the Beast (42052) for a pet that comes out later, and Aspect of the Fox as an aspect like the others: the
--    build only (patches/55-talent-fixes.ps1).
-- Aspects of the Cheetah, Hawk, Monkey, Pack and Wild and Call Stabled Pet: right in themselves, no rows here.
-- Live at the next start: the enchant's 1%, the no-stack rule, the Kill Command cut and Unrelenting Wrath's longer CoA
-- Bestial Wrath. The new
-- binding on 1134987 is unknown to an older build, which only logs it; the enchant's beast half keeps working.
-- 000-reset takes the two rows in group 1107 out again. Safe to run again. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 1194260),
('spell_dbc', 1194261),
('spell_dbc', 934462),
('spell_dbc', 983040);

DELETE FROM `spell_dbc` WHERE `ID` IN (1194260, 1194261, 934462, 983040);
INSERT INTO `spell_dbc` VALUES
(1194260, 0, 0, 0, 262608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1510, 0, 0, 'Catlike Reflexes', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712172, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 8, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1194261, 0, 0, 0, 262608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 7, 4, 4, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 79, 52, 57, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1510, 0, 0, 'Beast Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(934462, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 1, 0, -1001, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 49, 107, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 8, 11, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 67108864, 0, 0, 0, 8, 0, 0, 2048, 0, 0, 0, 2224, 0, 0, 'Catlike Reflexes', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(983040, 0, 0, 0, 384, 0, 0, 67305472, 128, 0, 64, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 80, 80, 80, 407, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 165, 6, 165, 1, 1, 1, 0.0, 0.0, 0.0, -3001, -1, -3001, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 34026, 0, 1134026, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 63739, 0, 0, 'Beast Shot CDR - Kill Command', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_group` WHERE `id` = 1107 AND `spell_id` IN (19574, 1119574);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(1107, 19574),
(1107, 1119574);

DELETE FROM `spell_script_names` WHERE (`spell_id` = 1119574 AND `ScriptName` = 'spell_wcme_unrelenting_beast_within')
    OR (`spell_id` = 1134987 AND `ScriptName` = 'spell_wcme_b137a_beast_mastery');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1119574, 'spell_wcme_unrelenting_beast_within'),
(1134987, 'spell_wcme_b137a_beast_mastery');

-- Part B
-- Ability review batch 137, group 137B (25 Dec 2026): Improved Revive Pet, Longevity, Mend Pet, Pathfinding, Scare Beast,
-- Serpent's Swiftness, The Beast Within, Thick Hide, Arcane Shot and Barrage.
-- Live at the next server start (this file, plus file 001 and 000-reset):
-- 1. Mend Pet: both On the Hunt enchants (84368, 1582190) raise the pet's damage, as the talent does since file 193.
-- 2. The Beast Within: only mana costs are halved, as the texts say (rage costs were too in the stock version, every
--    resource in the CoA and the lesser one). Disciple of Rexxar lengthens the CoA version as it does the stock one.
-- 3. Arcane Shot: Beastmaster's Gambit answers the stock Arcane Shot and either Barbed Shot; Arcane Infusion (81265) counts
--    Arcane Shot only and spends its third stack; Infused Arcane Shot and Ready, Burn and Shoot did nothing; Glyph of Arcane
--    Shot (118475) follows its own text, not the stock glyph's (file 001 no longer links it). Clearcasting (1586519) is spent
--    by the next cast that costs something, not by the Arcane Shot that gave it.
--    Arc Aim Concentration (979100) gave Clearcasting from every damaging magic spell and nothing else: Arcane Shot gives it
--    now, 30% of the time; Arcane spells add 15% to the next Arcane Shot on a monster (983817 gives 983816, up to 5).
-- 4. Barrage: raises Powershot (1133044) too, as the texts say. The class mask hid the listed target, so a third effect
--    without a mask carries it, limited to Powershot by the target list.
-- Needs the build: The Beast Within from the CoA Bestial Wrath and from Unrelenting Wrath and its full control immunity, Longevity
-- and Thick Hide for tames that are not beasts, Beastmaster's Gambit's wound on Barbed Shot 984828, Arcane Aiming (979102)
-- from a Clearcasting used up with Arc Aim Concentration.
-- Improved Revive Pet, Pathfinding, Scare Beast and Serpent's Swiftness were right.
-- Not tested in game: unverified.
-- Safe to run again: 000-reset removes every owned row first, and each insert deletes its own row.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 34471), ('spell_dbc', 1134471), ('spell_dbc', 984416), ('spell_dbc', 19461), ('spell_dbc', 19462),
('spell_dbc', 24691), ('spell_dbc', 1119461), ('spell_dbc', 1119462), ('spell_dbc', 1124691),
('spell_proc', 84368), ('spell_proc', 1582190), ('spell_proc', 81265), ('spell_proc', 1586540), ('spell_proc', 1586519),
('spell_proc', 118475), ('core_script', 81265), ('core_script', 1586540), ('core_script', 118475),
('spell_proc', 979100), ('spell_proc', 979102), ('spell_proc', 983816), ('spell_proc', 983817), ('core_script', 979100);

DELETE FROM `spell_dbc` WHERE `ID` IN (34471, 1134471, 984416, 19461, 19462, 24691, 1119461, 1119462, 1124691);
INSERT INTO `spell_dbc` VALUES
(34471, 0, 9, 31, 0, 164864, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 50, 50, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -51, 14, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 365, 79, 147, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 127, 1734, 127, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7278, 0, 2229, 0, 0, 'The Beast Within', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 9, 0, 134217728, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1134471, 0, 0, 0, 65536, 164864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 50, 50, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -51, 9, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 365, 79, 77, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 127, 12, 127, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7278, 0, 2229, 0, 0, 'The Beast Within', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712172, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 9, 0, 134217728, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(984416, 0, 9, 31, 65536, 164864, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 50, 50, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, -51, 14, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 365, 79, 77, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 127, 12, 127, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7278, 0, 2229, 0, 0, 'The Beast Within', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 9, 0, 134217728, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 1.0, 0, 0),
(19461, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 3, 3, 3, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 143360, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 85, 0, 0, 'Barrage', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(19462, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 7, 7, 7, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 143360, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 85, 0, 0, 'Barrage', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(24691, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 11, 11, 11, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 143360, 0, 0, 8192, 0, 0, 0, 0, 0, 0, 0, 85, 0, 0, 'Barrage', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1119461, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 3, 3, 3, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 143360, 0, 134220801, 8192, 0, 0, 0, 0, 0, 0, 0, 85, 0, 0, 'Barrage', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1119462, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 7, 7, 7, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 143360, 0, 134220801, 8192, 0, 0, 0, 0, 0, 0, 0, 85, 0, 0, 'Barrage', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0),
(1124691, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 11, 11, 11, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 143360, 0, 134220801, 8192, 0, 0, 0, 0, 0, 0, 0, 85, 0, 0, 'Barrage', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0);

-- Barrage's third effect: Powershot only (the CoA ranks' own list names it already).
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 995580 AND 995582;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(995580, 19461, 1133044),
(995581, 19462, 1133044),
(995582, 24691, 1133044);

-- 118475: the stock glyph's row (56841). 1586519: spent by a cast with a cost.
DELETE FROM `spell_proc` WHERE `SpellId` IN (84368, 1582190, 81265, 1586540, 1586519, 118475, 979100, 979102, 983816,
    983817);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(84368, 0, 0, 0, 0, 0, 0x44400, 7, 2, 0, 0, 0, 0, 100, 0, 0),
(1582190, 0, 0, 0, 0, 0, 0x44400, 7, 2, 0, 0, 0, 0, 100, 0, 0),
(81265, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(1586540, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 100, 0, 0),
(1586519, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 0),
(118475, 0, 9, 2048, 0, 0, 256, 0, 2, 0, 0, 0, 0, 100, 0, 0),
-- Arc Aim Concentration: its rule below; three hunter shots spend Arcane Aiming; the next Arcane Shot spends the damage
-- stacks; a cast Arcane spell (not a shot) adds one, at most every half second.
(979100, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 100, 0, 0),
(979102, 0, 9, 0, 0, 0, 0x100, 0, 1, 0, 0, 0, 0, 100, 0, 0),
(983816, 0, 9, 2048, 0, 0, 0x100, 0, 4, 0, 0, 0, 0, 100, 0, 1),
(983817, 64, 0, 0, 0, 0, 0x15400, 7, 1, 0, 0, 0, 0, 100, 500, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 979100 AND `spell_effect` = 983817 AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(979100, 983817, 2, 'WCME: Arc Aim Concentration: Arcane spells raise the next Arcane Shot');

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (84368, 1582190);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(84368, 0, '136 3111 3661 3662 13542 13543 13544 27046 33976 48989 48990 818058 1100136 1103111 1103661 1103662 1113542 1113543 1113544 1127046 1133976 1148989 1148990 2090022',
    0, '', '', 100, 0, 'cast_self', '84369', 0, 'On the Hunt: Mend Pet raises the pet''s damage'),
(1582190, 0, '136 3111 3661 3662 13542 13543 13544 27046 33976 48989 48990 818058 1100136 1103111 1103661 1103662 1113542 1113543 1113544 1127046 1133976 1148989 1148990 2090022',
    0, '', '', 100, 0, 'cast_self', '1582191', 0, 'On the Hunt: Mend Pet raises the pet''s damage');

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (81265, 979100, 1180510, 1586540) AND `effect` = 0 AND
    `rule` IN (200, 201);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(81265, 0, 200, 'cast', 0, '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045',
    100, 0, '', '', 'stacks:983814<2', '', '', 0, 0, 'WCME: Arcane Infusion: Arcane Shot adds a stack'),
(81265, 0, 201, 'cast', 0, '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045',
    100, 0, '', '', 'stacks:983814>=2', '983814', '44401', 0, 0, 'WCME: Arcane Infusion: third stack, Missile Barrage'),
(1180510, 0, 200, 'damage', 0, '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045',
    100, 0, '', '2304587 984828', '', '', '1180512', 0, 20, 'WCME: Beastmaster''s Gambit: both Arcane Shots, both Barbed Shots'),
(1586540, 0, 200, 'cast', 0, '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045',
    30, 0, '', '', '', '', '', 0, 0, 'WCME: Infused Arcane Shot: Clearcasting'),
(979100, 0, 200, 'cast', 0, '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045',
    30, 0, '', '', '', '', '', 0, 0, 'WCME: Arc Aim Concentration: Arcane Shot, Clearcasting');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` IN (982009, 983816) AND `effect` = 0 AND `rule` = 240;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(982009, 0, 240, 'damage', '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045',
    0, 0, '', '8921 8924 8925 8926 8927 8928 8929 9833 9834 9835 15798 20690 21669 22206 23380 24957 26987 26988 27737 31401 32415 37328 43545 45900 47072 48462 48463 52502 57647 59987 65856 67944 67945 67946 75329 102914 202914 254124 256721 256739 355665 365181 1108921 1108924 1108925 1108926 1108927 1108928 1108929 1109833 1109834 1109835 1120690 1121669 1126987 1126988 1148462 1148463 1175329 1409427 2101614 2101615 2101616 2101617 2102223 2102224 2102225 2102226 2104036 2125272 2125273 2125274 2125275 2140059 2140060 2140061 2140062',
    '', 0, '', 0, 1, 'WCME: Ready, Burn and Shoot: Arcane Shot on a target with your Moonfire'),
(983816, 0, 240, 'damage', '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045',
    0, 0, '', '', '', 0, 'target_monster', 0, 1, 'WCME: Arc Aim Shot: Arcane Shot on a monster, per stack');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (84368, 1582190) AND `ScriptName` = 'spell_wcme_enchant_action';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (1119574, 1134471) AND
    `ScriptName` = 'spell_wcme_unrelenting_beast_within';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (81265, 979100, 1586540) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `spell_id` = 118475 AND `ScriptName` = 'spell_hun_glyph_of_arcane_shot';
DELETE FROM `spell_script_names` WHERE `spell_id` = 979102 AND `ScriptName` = 'spell_wcme_arcane_aiming';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(979100, 'spell_ascension_mystic_enchant_proc'),
(979102, 'spell_wcme_arcane_aiming'),
(84368, 'spell_wcme_enchant_action'),
(1582190, 'spell_wcme_enchant_action'),
(1119574, 'spell_wcme_unrelenting_beast_within'),
(1134471, 'spell_wcme_unrelenting_beast_within'),
(81265, 'spell_ascension_mystic_enchant_proc'),
(1586540, 'spell_ascension_mystic_enchant_proc'),
(118475, 'spell_hun_glyph_of_arcane_shot');
