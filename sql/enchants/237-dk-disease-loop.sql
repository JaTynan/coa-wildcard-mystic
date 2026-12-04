-- Death knight disease loop (James, 4 Dec 2026): five links of the Grave Coil / Unholy Blight / Pestilence loop that did
-- not do what their tooltips say. Data only; every table here is read at server start (no build). Sources: each
-- spell's tooltip and data in our client spell data (Spell.dbc), the core's stock DK scripts and the audit ledger.
-- 1. Sudden Doom (-49018, every rank): procced only from Blood Strike and Heart Strike (the stock row's family mask).
--    Its tooltip says any direct damage ability or spell, so the family filter is gone: melee, ranged and spell damage
--    from abilities, on a hit. The free Grave Coil is a triggered cast, so it cannot proc Sudden Doom again.
-- 2. Rimebound Shadow's buff (288833): nothing used it, so Grave Coil never set off the burst. Now the next Grave Coil
--    (DK family flag 0x2000, every stock and hero rank) uses its one charge and fires the burst (288834), which gets
--    the 36% spell power and 36% attack power its tooltip formula names.
-- 3. Gravebound Assault (288983, talent and enchant): its +30% to Grave Coil and Scourge Strike was a placeholder. Now a
--    Mystic Enchant bonus rule on that effect, listing every Grave Coil damage spell and every Scourge Strike hit in the
--    client data. The Gargoyle mark still needs code (the mark is matched to the death knight, not the Gargoyle).
-- 4. Glyph of Disease (118824): a copy of the stock glyph (63334) that the stock Pestilence script never looks for.
--    While it is on, the stock glyph is too (twin link), so Pestilence refreshes diseases on the primary target.
-- 5. Glyph of the Ghoul (118623): the same, with the stock glyph 58686: the ghoul gets 40% more of your Strength and
--    Stamina through the stock pet scaling scripts.
-- Not here: Unholy Commander's Gargoyle's Wrath needs code (no aura marks an active Gargoyle).
-- Safe to run again: 000-reset removes owned spell_proc and spell_bonus_data rows, WCME: links and WCME: bonus rules.
-- Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', -49018), ('spell_proc', 288833), ('spell_bonus_data', 288834);
DELETE FROM `spell_proc` WHERE `SpellId` IN (-49018, 288833);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(-49018, 0, 0, 0, 0, 0, 0x11110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 0, 0, 0),
(288833, 0, 15, 0x2000, 0, 0, 0x11000, 0x7, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 1);
DELETE FROM `spell_bonus_data` WHERE `entry` = 288834;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(288834, 0.36, 0, 0.36, 0, 'WCME: Rimebound Shadow burst');
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (118824, 118623) AND `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(118824, 63334, 2, 'WCME: Glyph of Disease uses the stock glyph 63334 (Pestilence script)'),
(118623, 58686, 2, 'WCME: Glyph of the Ghoul uses the stock glyph 58686 (ghoul scaling scripts)');
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 288983 AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(288983, 1, 0, 'damage', '47632 53769 1147632 1153769 55090 55265 55270 55271 55354 55355 55356 71488 1155090 1155265 1155270 1155271 1171488 1255090', 0, 0, '', '', '', 0, '', 30, 1, 'WCME: Gravebound Assault: Grave Coil and Scourge Strike +30%');
