-- Arcane Divinity (275462, Epic) raised after the full check of every ability, talent and enchant (27 Dec 2026): while
-- Divine Illumination is up, Arcane Blast, Arcane Missiles and Arcane Barrage also deal 12% more damage. The spells are
-- the 56 of file 186 with spell_wcme_arcane_divinity, every rank and copy. The other raises are in
-- 496-balance-numbers.sql (client-patch/tuning_rows.py) and file 367.
-- Data only, read when the server starts. Safe to run again: 000-reset empties WCME: bonus rules. Not tested in game.

DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` BETWEEN 250 AND 253 AND `enchant_spell` = 275462;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(275462, 1, 250, 'damage', CONCAT(
    '7268 7269 7270 7271 8418 8419 10273 10274 25346 27076 30451 30577 30578 30579 30580 38700 38703 42844 ',
    '42845 42894 42896 42897 44425 44495 44496 44780 44781 99193 965472 992894 992956 1107268 1107269 1107270 ',
    '1108418 1108419 1110273 1110274 1125346 1127076 1130451 1130452 1130453 1130454 1138700 1138703 1142844 ',
    '1142845 1142894 1142896 1142897 1144425 1144780 1144781 1244425 1513425'), 0, 0,
    '31842 1131842 1231842 1575125', '', '', 0, '', 12, 1,
    'WCME: Arcane Divinity: 12% more damage while Divine Illumination is up');
