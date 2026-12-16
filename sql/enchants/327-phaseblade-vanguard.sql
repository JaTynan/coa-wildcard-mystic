-- Phaseblade Vanguard (Legendary Mystic Enchant, card 1725442, spell 9990086; James, 16 Dec 2026): turns Mana-forged
-- Barrier into a dual wield tank stance. Its mana absorb is replaced by Overcharged Ward, paid up front with 25% of
-- maximum mana and fired below 75% health to stop all damage for 4 sec. The card teaches Phase Lunge, Twin Strikes,
-- Phase Swap, Disrupting Pulse and Purging Beam. Design: https://claude.ai/artifact/Koeuj9EDrS66tWJhG3ezGR
-- Needs the build with patches/D2-phaseblade-vanguard.ps1 and the next client patch (spells in
-- client-patch/custom_spells.py, file 150; card in custom_cards.py, file 184). Safe to run again: 000-reset removes
-- the rows listed in wcme_owned first, and so does this file for its own rows. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 9990086), ('spell_bonus_data', 9990100),
    ('spell_threat', 9990091), ('spell_threat', 9990092);
-- The card's proc: each auto attack you land (normal or critical) takes 2 sec off Ward Drained and can trigger Power Surge.
DELETE FROM `spell_proc` WHERE `SpellId` = 9990086;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`,
    `Chance`, `Cooldown`, `Charges`) VALUES
(9990086, 0, 0, 0, 0, 0, 4, 1, 2, 3, 0, 2, 0, 100, 0, 0);
-- Purging Beam: 12% of attack power per tick, 8 ticks (about 1x attack power in all). Balance review sets the final number.
DELETE FROM `spell_bonus_data` WHERE `entry` = 9990100;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(9990100, 0, 0, 0, 0.12, 'Phaseblade Vanguard - Purging Beam');
-- Phase Lunge's strikes cause 100% extra threat.
DELETE FROM `spell_threat` WHERE `entry` IN (9990091, 9990092);
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES (9990091, 0, 2, 0), (9990092, 0, 2, 0);
-- The card teaches Phase Lunge through the enchant system; the patch's script teaches the other four while the card is on.
DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 9990086;
INSERT INTO `wcme_enchant_teach` (`enchant_spell`, `taught_spell`, `comment`) VALUES
(9990086, 9990090, 'Phaseblade Vanguard teaches Phase Lunge (patches/D2-phaseblade-vanguard.ps1)');
