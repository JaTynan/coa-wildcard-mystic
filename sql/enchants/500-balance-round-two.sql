-- Balance round two (26 Dec 2026, from the combat sim; James approved the list). Paraphrased; no tooltip text. The numbers of
-- the spells themselves are in file 496 (client-patch/tuning_rows.py); this file holds the spell power and attack power
-- shares, two rule amounts and one cooldown. Live at the next start, once patch G2 is in the build.
-- 1. Shares that were wrong or missing: Barbed Shot's bleed took all of your spell power on every tick and now takes 15% of
--    attack power (the Legendary's 3% for each of its 5 stacks). Bone Spear, Light's Vengeance and Spider Bomb Explosion
--    had the same fault and get the shares of their texts. Healing Rain (6% of healing power a tick), Light of Dawn (15%)
--    and Halo (15%, its weaker ring 13%) had none. Shadow Nova (the talent Assuaging Shadows) had none either and gets the
--    30% its text names.
-- 2. Shares that follow a raised or lowered number: Arcane Shot and Steady Shot +25%; Arctis and Bone Toss +30%; Razorlash
--    +45%; Cleric's Light and Gaze of C'Thun +50%; Snapseed +60%; Mechanical Arm -40%; Shadow Lance (Fingers of Death)
--    and Devil's Claws doubled.
-- 3. The burns of Languish (16% of the hit) and Lava Burn (30%) are doubled in their rules.
-- 4. Southpaw Strike (273597, talent and Mystic Enchant): at most once every 8 seconds instead of 16 (James, 26 Dec, from
--    test fights at 16, 8 and no limit). The 16 seconds came with the core but only began to work with patch G1.
-- Safe to run again: 000-reset removes the rows first and puts the core's own back.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 3044), ('spell_bonus_data', 14281), ('spell_bonus_data', 14282), ('spell_bonus_data', 14283),
('spell_bonus_data', 14284), ('spell_bonus_data', 14285), ('spell_bonus_data', 14286), ('spell_bonus_data', 14287),
('spell_bonus_data', 20065), ('spell_bonus_data', 27019), ('spell_bonus_data', 34120), ('spell_bonus_data', 49044),
('spell_bonus_data', 49045), ('spell_bonus_data', 49051), ('spell_bonus_data', 49052), ('spell_bonus_data', 56641),
('spell_bonus_data', 272806), ('spell_bonus_data', 274174), ('spell_bonus_data', 274370),
('spell_bonus_data', 276743), ('spell_bonus_data', 280980), ('spell_bonus_data', 280981),
('spell_bonus_data', 284559), ('spell_bonus_data', 284920),
('spell_bonus_data', 285309), ('spell_bonus_data', 285647), ('spell_bonus_data', 285652),
('spell_bonus_data', 285653), ('spell_bonus_data', 285654), ('spell_bonus_data', 285655),
('spell_bonus_data', 285656), ('spell_bonus_data', 285657), ('spell_bonus_data', 285658),
('spell_bonus_data', 285659), ('spell_bonus_data', 285660), ('spell_bonus_data', 286054),
('spell_bonus_data', 286055), ('spell_bonus_data', 286056), ('spell_bonus_data', 286057),
('spell_bonus_data', 286058), ('spell_bonus_data', 286059), ('spell_bonus_data', 286060),
('spell_bonus_data', 286422), ('spell_bonus_data', 286423), ('spell_bonus_data', 286424),
('spell_bonus_data', 286425), ('spell_bonus_data', 286426), ('spell_bonus_data', 286427),
('spell_bonus_data', 289181), ('spell_bonus_data', 289330), ('spell_bonus_data', 289331),
('spell_bonus_data', 289332), ('spell_bonus_data', 289333), ('spell_bonus_data', 289334),
('spell_bonus_data', 289335), ('spell_bonus_data', 289336), ('spell_bonus_data', 760106),
('spell_bonus_data', 954833), ('spell_bonus_data', 954875), ('spell_bonus_data', 955004),
('spell_bonus_data', 984828), ('spell_bonus_data', 1193333), ('spell_bonus_data', 1193334),
('spell_bonus_data', 1588371), ('spell_bonus_data', 2304587);
DELETE FROM `spell_bonus_data` WHERE `entry` IN
(3044, 14281, 14282, 14283, 14284, 14285, 14286, 14287, 20065, 27019, 34120, 49044, 49045, 49051, 49052, 56641,
272806, 274174, 274370, 276743, 280980, 280981, 284559, 284920, 285309, 285647, 285652, 285653, 285654,
285655, 285656, 285657, 285658, 285659, 285660, 286054, 286055, 286056, 286057, 286058, 286059, 286060, 286422,
286423, 286424, 286425, 286426, 286427, 289181, 289330, 289331, 289332, 289333, 289334, 289335, 289336, 760106,
954833, 954875, 955004, 984828, 1193333, 1193334, 1588371, 2304587);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(3044, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(14281, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(14282, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(14283, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(14284, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(14285, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(14286, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(14287, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(20065, 0.08, 0, 0.08, 0, 'WCME: Light''s Vengeance'),
(27019, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(34120, 0, 0, 0.1875, 0, 'WCME: Steady Shot'),
(49044, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(49045, 0, 0, 0.1875, 0, 'WCME: Arcane Shot'),
(49051, 0, 0, 0.1875, 0, 'WCME: Steady Shot'),
(49052, 0, 0, 0.1875, 0, 'WCME: Steady Shot'),
(56641, 0, 0, 0.1875, 0, 'WCME: Steady Shot'),
(272806, 0.3, 0, 0.3, 0, 'WCME: Shadow Nova'),
(274174, 0.857, 0, 0.55705, 0, 'WCME: Shadow Lance'),
(274370, 0.5304, 0, 0, 0, 'WCME: Devil''s Claw'),
(276743, 0.598, 0.026, 0.3887, 0.0169, 'WCME: Arctis'),
(280980, 0.75, 0, 0.3, 0, 'WCME: Gaze of C''Thun damage'),
(280981, 0.3, 0, 0.15, 0, 'WCME: Gaze of C''Thun healing'),
(284559, 0.174, 0, 0.174, 0, 'WCME: Razorlash'),
(284920, 0.26, 0, 0.26, 0, 'WCME: Bone Toss'),
(285309, 0.39902, 0, 0.18, 0, 'WCME: Cleric''s Light'),
(285647, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(285652, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(285653, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(285654, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(285655, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(285656, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(285657, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(285658, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(285659, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(285660, 0.081, 0, 0.081, 0, 'WCME: Mechanical Arm'),
(286054, 0.174, 0, 0.174, 0, 'WCME: Razorlash'),
(286055, 0.174, 0, 0.174, 0, 'WCME: Razorlash'),
(286056, 0.174, 0, 0.174, 0, 'WCME: Razorlash'),
(286057, 0.174, 0, 0.174, 0, 'WCME: Razorlash'),
(286058, 0.174, 0, 0.174, 0, 'WCME: Razorlash'),
(286059, 0.174, 0, 0.174, 0, 'WCME: Razorlash'),
(286060, 0.174, 0, 0.174, 0, 'WCME: Razorlash'),
(286422, 0.182, 0, 0.182, 0, 'WCME: Bone Toss'),
(286423, 0.182, 0, 0.182, 0, 'WCME: Bone Toss'),
(286424, 0.182, 0, 0.182, 0, 'WCME: Bone Toss'),
(286425, 0.182, 0, 0.182, 0, 'WCME: Bone Toss'),
(286426, 0.182, 0, 0.182, 0, 'WCME: Bone Toss'),
(286427, 0.182, 0, 0.182, 0, 'WCME: Bone Toss'),
(289181, 0.15, 0, 0.2885, 0, 'WCME: Spider Bomb Explosion'),
(289330, 0, 0, 0.48, 0, 'WCME: Snapseed'),
(289331, 0, 0, 0.48, 0, 'WCME: Snapseed'),
(289332, 0, 0, 0.48, 0, 'WCME: Snapseed'),
(289333, 0, 0, 0.48, 0, 'WCME: Snapseed'),
(289334, 0, 0, 0.48, 0, 'WCME: Snapseed'),
(289335, 0, 0, 0.48, 0, 'WCME: Snapseed'),
(289336, 0, 0, 0.48, 0, 'WCME: Snapseed'),
(760106, 0.15, 0, 0, 0, 'WCME: Light of Dawn'),
(954833, 0.06, 0, 0, 0, 'WCME: Healing Rain'),
(954875, 0.13, 0, 0, 0, 'WCME: Halo'),
(955004, 0.15, 0, 0, 0, 'WCME: Halo'),
(984828, 0, 0, 0, 0.15, 'WCME: Barbed Shot'),
(1193333, 0.9375, 0, 0.375, 0, 'WCME: Gaze of C''Thun damage, rank 1'),
(1193334, 0.375, 0, 0.1875, 0, 'WCME: Gaze of C''Thun healing, rank 1'),
(1588371, 0.1, 0, 0.1, 0, 'WCME: Bone Spear'),
(2304587, 0, 0, 0, 0.03, 'WCME: Barbed Shot, the Legendary''s, for each of its 5 stacks');

-- Every rule of the three, the core's and ours.
UPDATE `coa_mystic_enchant_proc` SET `amount_pct` = 16 WHERE `enchant_spell` = 1567772 AND `effect` = 0;
UPDATE `coa_mystic_enchant_proc` SET `amount_pct` = 30 WHERE `enchant_spell` = 1567770 AND `effect` = 0;
UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 8000 WHERE `enchant_spell` = 273597;
