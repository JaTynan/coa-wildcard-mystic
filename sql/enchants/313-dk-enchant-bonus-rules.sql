-- Death Knight enchant fixes, data (James chose "fix broken DK enchants", 12 Dec 2026; ability-auditor batch of 22).
-- Two enchants whose bonus effects were dummies nothing read. Mystic Enchant bonus rules (as file 237 does for
-- Gravebound Assault):
-- 1. Lichplague (850110, teaches 280500-280505): the disease deals 20% more damage for each of your diseases on the
--    enemy (James's rule: all your diseases count). Counted: Blood Plague and Frost Fever with their Hero/CoA copies,
--    Plague Swarm (276431, 276443-276449, 1577100) and Lichplague itself, every rank. The rule moved to file 336
--    (review batch 18), which also lists the enchant in its own spells so every Hero who knows Lichplague gets it.
-- 2. Blighted Edge (288987): effect 0 (+15% Scourge Strike) had an empty class mask (it matched every Death Knight
--    spell; file 492 switches that off); effect 1
--    (+25% Shadow damage against your Unholy Blight) was a dummy. Scourge Strike's physical hit, every rank and copy,
--    gets effect 0; its Shadow part (70890, 1170890) is made from that hit, so it rises with it, and gets effect 1 on a
--    target with your Unholy Blight (50536, 1150536).
-- Data only; read at server start. Safe to run again: 000-reset empties WCME: bonus rules. Not tested in game.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` IN (850110, 288987) AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(288987, 0, 0, 'damage', '55090 55265 55270 55271 55354 55355 55356 71488 1155090 1155265 1155270 1155271 1171488 1255090', 0, 0, '', '', '', 0, '', 0, 1, 'WCME: Blighted Edge: Scourge Strike +15%'),
(288987, 1, 1, 'damage', '70890 1170890', 0, 0, '', '50536 1150536', '', 0, '', 0, 1, 'WCME: Blighted Edge: Scourge Strike Shadow part +25% against your Unholy Blight');
