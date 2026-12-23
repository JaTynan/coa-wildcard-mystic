-- Phaseblade Vanguard (Legendary Mystic Enchant, card 1725442, spell 9990086; James, 16 Dec 2026): turns Mana-forged
-- Barrier into a melee tank stance for any weapons: half-strength mana absorb (30% damage penalty kept), plus Overcharged Ward,
-- which fires below 75% health like an automatic Mana Shield (20% of maximum mana in, 15% out as a shield that fades over 10 sec, Mana Shield's bonuses). The card teaches Phase Lunge, Twin Strikes,
-- Phase Swap and Disrupting Pulse. Design: https://claude.ai/artifact/Koeuj9EDrS66tWJhG3ezGR
-- Needs the build with patches/D2-phaseblade-vanguard.ps1 and the next client patch (spells in
-- client-patch/custom_spells.py, file 150; card in custom_cards.py, file 184). Safe to run again: 000-reset removes
-- the rows listed in wcme_owned first, and so does this file for its own rows. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 9990086), ('spell_proc', 9990109), ('spell_threat', 9990091),
    ('spell_threat', 9990092), ('spell_threat', 9990095), ('spell_threat', 9990104),
    ('spell_threat', 9990106), ('spell_threat', 9990110);
-- The card's proc (20 = melee auto attacks 4 + melee spells 16; the script keeps only triggered weapon strikes such as
-- Windfury, James 17 Dec): each auto attack or extra attack, landed or missed (HitMask 9335: hit, crit, miss, dodge, parry, block, absorb, full block; James 18 Dec), takes 75% of that weapon's speed off Ward Drained (150% with one weapon) and can trigger Power Surge.
DELETE FROM `spell_proc` WHERE `SpellId` IN (9990086, 9990109);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`,
    `Chance`, `Cooldown`, `Charges`) VALUES
(9990086, 0, 0, 0, 0, 0, 20, 1, 2, 9335, 0, 2, 0, 100, 0, 0),
-- Phase Mark (9990109, James 19 Dec): its owner's direct Arcane damage pops it (school 64; taken melee, ranged, none
-- and magic class spells 0x22220; damage, on hit, hit or crit; triggered spells pass here so the script can let
-- channels such as Arcane Missiles count). The script skips procs that fire on their own, the kit's own blasts
-- (9990104, 9990110), a hit that sets off Twin Strikes, and other players' damage.
(9990109, 64, 0, 0, 0, 0, 139808, 1, 2, 3, 2, 0, 0, 100, 0, 0);
-- Phase Lunge's and Twin Strikes' strikes (9990091, 9990092, 9990106) cause 100% extra threat (9990095 now deals no damage,
-- so its old row is removed and not re-added); Disrupting Pulse's small blast (9990104, James 18 Dec:
-- "more for tagging mobs and threat") causes three times its damage as threat.
-- Popping a Phase Mark (9990110, James 19 Dec) causes double its damage as threat.
DELETE FROM `spell_threat` WHERE `entry` IN (9990091, 9990092, 9990095, 9990104, 9990106, 9990110);
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES (9990091, 0, 2, 0), (9990092, 0, 2, 0),
    (9990104, 0, 3, 0), (9990106, 0, 2, 0), (9990110, 0, 2, 0);
-- The card teaches Phase Lunge through the enchant system; the patch's script teaches the other three while the card is on.
DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 9990086;
INSERT INTO `wcme_enchant_teach` (`enchant_spell`, `taught_spell`, `comment`) VALUES
(9990086, 9990090, 'Phaseblade Vanguard teaches Phase Lunge (patches/D2-phaseblade-vanguard.ps1)');
-- The ward's old refund script is gone (James 19 Dec: the ward is now an automatic Mana Shield).
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_overcharged_ward';
