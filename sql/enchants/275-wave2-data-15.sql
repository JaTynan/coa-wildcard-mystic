-- Fix wave 2, data batch 15 (9 Dec 2026): data fixes for 25 talents and abilities the audit found broken or half working (the next
-- DATA-MODIFIER entries). Data only: every table here is read at server start (no build). Rebuilt and new spell rows are in file 276.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's code; the triage notes were only a start.
-- Parts that need C++ are named below and left for the code PR.
--  1. Fire Watch (36712): the bonus hit 274476 takes 0.31 of spell power and attack power (the shaman copy casts the same spell).
--  2. Explosive Charges (36713): the splash 274478 takes 0.36 SP and 0.36 AP. The 3 s tick 274477 is not in the tooltip and keeps its data.
--  3. Energy Bolt (36736): 14 ranks take the tooltip's 0.2856 SP and 0.18564 AP (the data climbed to twice the SP term).
--     Raised by half on 27 Dec 2026, with the damage in file 496: 0.4284 SP and 0.27846 AP.
--  4. Overloaded Blade (36760): file 276 gives the damage part of Storm Blade the Stormstrike flag.
--  5. Puncture (36808): 8 ranks take 0.012 SP and AP (hit) and 0.072 each tick (poison).
--  6. Ripping Tempest (36819): file 276 puts the Crimson Tempest flag on the two 40% parts.
--  7. Endless Flames (36887): file 276 adds the effect the client's Pyroclasm rows read; three rows name the CoA Pyroclasm ranks.
--  8. Widowmaker (36984): file 276 limits Widowhail's damage-taken part to Black Arrow and Black Widow Strike.
--  9. Rejuvenating Swiftness (36991): file 276 makes the +40% a Rejuvenation modifier.
-- 10. Flourishing Tranquility (36994): a second helper (1190060, file 276) for Wild Growth, Riptide and Earthliving, linked to the first.
-- 11. Inevitable Vengeance (36997): file 276 narrows the haste and crit parts to the Holy Vengeance flag and gives the CoA Holy Vengeance
--     spells the damage-taken effect.
-- 12. Agonizing Coil (37018): file 276 adds the +200% Death Coil modifier. NOT done: the +25% against players (code).
-- 13. Zandalari Glaive (37037): file 276 sets ranks 2-7 helpers to 150% like rank 1.
-- 14. Grove Shot (37063): 8 ranks take 0.13 bonus healing and 0.26 ranged AP.
-- 15. Tyr's Deliverance (37066): the burst heal takes 0.2 SP and each pulse 0.1 SP. NOT done: the stacking healing buff described only in
--     a hidden helper's text (the spellbook text does not promise it).
-- 16. Redeeming Verdict (37084): file 276 makes Stay of Execution's second effect the healing-received aura (7 ranks).
-- 17. Perforation (37146): file 276 makes the helper add a second to Garrote.
-- 18. Everlasting Fire (37149): file 276 makes the helper add instead of set. The proc row limiting it to the five named abilities is
--     in the paired code PR (their flags also cover Hammer of the Righteous and others, so it needs a check by spell).
-- 19. Ice Age (37169): the hit takes 0.0965 SP and 0.0627 AP; file 276 sets the freeze to 4 s.
-- 20. Mass Hysteria (37171): file 276 gives ranks 2 and 3 (and the Reborn copies) the radius of rank 1.
-- 21. Healing Garden (37196): file 276 makes the helper add to the three heal-over-time durations, on allies.
-- 22. Field Surgery (37202): the tick takes 0.04125 SP and 0.01 AP (the row replaces the client's own factor of 1.0).
-- 23. Pious Strikes (37214): the explosion takes 0.0848 SP and 0.0551 AP (damage and healing) and causes no threat
--     (spell_threat row), as its text says.
-- 24. Consuming Flames (37235): file 276 sets the Fire crit penalty to 5% and adds a 15% modifier on Ignite's damage over time, named
--     in wcme_spellaffect_dbc below; the Mystic Enchant copies 81519 and 1582064 get the same. It reaches CoA Ignite only: stock
--     Ignite ignores caster modifiers, so the paired code PR adds it.
-- 25. Burst of Thorns (37247): skipped. Thornscale already scales with level (22 armor and 1.5 mana regeneration per level).
-- Safe to run again: 000-reset removes every owned spell_proc row and spell_bonus_data row, every WCME: link and all of
-- wcme_spellaffect_dbc. No core row is replaced. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_threat', 282013),
('spell_bonus_data', 274476),
('spell_bonus_data', 274478),
('spell_bonus_data', 274732),
('spell_bonus_data', 274743),
('spell_bonus_data', 274744),
('spell_bonus_data', 274745),
('spell_bonus_data', 274746),
('spell_bonus_data', 274747),
('spell_bonus_data', 274748),
('spell_bonus_data', 274749),
('spell_bonus_data', 274750),
('spell_bonus_data', 274751),
('spell_bonus_data', 274752),
('spell_bonus_data', 274753),
('spell_bonus_data', 274754),
('spell_bonus_data', 274755),
('spell_bonus_data', 275662),
('spell_bonus_data', 275706),
('spell_bonus_data', 275699),
('spell_bonus_data', 275700),
('spell_bonus_data', 275701),
('spell_bonus_data', 275702),
('spell_bonus_data', 275703),
('spell_bonus_data', 275704),
('spell_bonus_data', 278240),
('spell_bonus_data', 278266),
('spell_bonus_data', 278267),
('spell_bonus_data', 278268),
('spell_bonus_data', 278269),
('spell_bonus_data', 278270),
('spell_bonus_data', 278271),
('spell_bonus_data', 278272),
('spell_bonus_data', 278342),
('spell_bonus_data', 278341),
('spell_bonus_data', 281696),
('spell_bonus_data', 281951),
('spell_bonus_data', 282013);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (277711);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(277711, 1190060, 0, 'WCME: Flourishing Tranquility: the first helper also casts the one for Wild Growth, Riptide and Earthliving');

DELETE FROM `spell_threat` WHERE `entry` IN (282013);
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES
(282013, 0, 0, 0);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 960290 AND 960298;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(960290, 282113, 12654),
(960291, 282113, 1112654),
(960292, 276545, 1118093),
(960293, 276545, 1163243),
(960294, 276545, 1163244),
(960295, 81519, 12654),
(960296, 81519, 1112654),
(960297, 1582064, 12654),
(960298, 1582064, 1112654);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (274476, 274478, 274732, 274743, 274744, 274745, 274746, 274747, 274748, 274749, 274750, 274751, 274752, 274753, 274754, 274755, 275662, 275706, 275699, 275700, 275701, 275702, 275703, 275704, 278240, 278266, 278267, 278268, 278269, 278270, 278271, 278272, 278342, 278341, 281696, 281951, 282013);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(274476, 0.31, 0, 0.31, 0, 'WCME: Fire Watch bonus hit (tooltip: 0.31 of SP and AP)'),
(274478, 0.36, 0, 0.36, 0, 'WCME: Explosive Charges splash (tooltip: 0.36 SP, 0.36 AP)'),
(274732, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274743, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274744, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274745, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274746, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274747, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274748, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274749, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274750, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274751, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274752, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274753, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274754, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(274755, 0.4284, 0, 0.27846, 0, 'WCME: Energy Bolt (50% more, 27 Dec 2026: 0.4284 SP, 0.27846 AP)'),
(275662, 0.012, 0.072, 0.012, 0.072, 'WCME: Puncture (tooltip: 0.012 SP and AP direct, 0.072 per 3 s tick)'),
(275706, 0.012, 0.072, 0.012, 0.072, 'WCME: Puncture (tooltip: 0.012 SP and AP direct, 0.072 per 3 s tick)'),
(275699, 0.012, 0.072, 0.012, 0.072, 'WCME: Puncture (tooltip: 0.012 SP and AP direct, 0.072 per 3 s tick)'),
(275700, 0.012, 0.072, 0.012, 0.072, 'WCME: Puncture (tooltip: 0.012 SP and AP direct, 0.072 per 3 s tick)'),
(275701, 0.012, 0.072, 0.012, 0.072, 'WCME: Puncture (tooltip: 0.012 SP and AP direct, 0.072 per 3 s tick)'),
(275702, 0.012, 0.072, 0.012, 0.072, 'WCME: Puncture (tooltip: 0.012 SP and AP direct, 0.072 per 3 s tick)'),
(275703, 0.012, 0.072, 0.012, 0.072, 'WCME: Puncture (tooltip: 0.012 SP and AP direct, 0.072 per 3 s tick)'),
(275704, 0.012, 0.072, 0.012, 0.072, 'WCME: Puncture (tooltip: 0.012 SP and AP direct, 0.072 per 3 s tick)'),
(278240, 0.13, 0, 0.26, 0, 'WCME: Grove Shot (tooltip: 0.13 bonus healing, 0.26 ranged AP)'),
(278266, 0.13, 0, 0.26, 0, 'WCME: Grove Shot (tooltip: 0.13 bonus healing, 0.26 ranged AP)'),
(278267, 0.13, 0, 0.26, 0, 'WCME: Grove Shot (tooltip: 0.13 bonus healing, 0.26 ranged AP)'),
(278268, 0.13, 0, 0.26, 0, 'WCME: Grove Shot (tooltip: 0.13 bonus healing, 0.26 ranged AP)'),
(278269, 0.13, 0, 0.26, 0, 'WCME: Grove Shot (tooltip: 0.13 bonus healing, 0.26 ranged AP)'),
(278270, 0.13, 0, 0.26, 0, 'WCME: Grove Shot (tooltip: 0.13 bonus healing, 0.26 ranged AP)'),
(278271, 0.13, 0, 0.26, 0, 'WCME: Grove Shot (tooltip: 0.13 bonus healing, 0.26 ranged AP)'),
(278272, 0.13, 0, 0.26, 0, 'WCME: Grove Shot (tooltip: 0.13 bonus healing, 0.26 ranged AP)'),
(278342, 0.2, 0, 0, 0, 'WCME: Tyr''s Deliverance burst heal (tooltip: 0.2 SP)'),
(278341, 0.1, 0, 0, 0, 'WCME: Tyr''s Deliverance pulse (tooltip: 0.1 SP)'),
(281696, 0.0965, 0, 0.0627, 0, 'WCME: Ice Age (tooltip: 0.0965 SP, 0.0627 AP)'),
(281951, 0, 0.04125, 0, 0.01, 'WCME: Field Surgery tick (tooltip: 0.04125 SP and 0.01 AP each second)'),
(282013, 0.0848, 0, 0.0551, 0, 'WCME: Pious Strikes damage and healing (tooltip: 0.0848 SP, 0.0551 AP)');
