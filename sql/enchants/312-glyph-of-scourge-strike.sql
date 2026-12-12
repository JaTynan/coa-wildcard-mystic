-- Glyph of Scourge Strike Mystic Enchant (118595, James 12 Dec 2026): a copy of the stock glyph (58642) whose own
-- effect is a placeholder, so it did nothing. While it is on, the stock glyph is too (twin link, as file 237 does for
-- Glyph of Disease), so Scourge Strike extends your diseases on the target by 3 sec, up to 9 sec past their normal
-- duration. patches/C2-disease-pull-rework.ps1 widens the stock glyph to every disease of yours. -- Known (as in file 237): with both the stock glyph and this card, taking the card off also removes the glyph's
-- aura until the next log-in. Data only; read at
-- server start. Safe to run again: 000-reset removes WCME: links first. Not tested in game: unverified.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 118595 AND `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(118595, 58642, 2, 'WCME: Glyph of Scourge Strike uses the stock glyph 58642 (Scourge Strike proc script)');
