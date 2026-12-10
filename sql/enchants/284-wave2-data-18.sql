-- Fix wave 2, data batch 18 (9 Dec 2026): coefficients, threat, custom attributes, a link, an aura link and spell-affect rows for 25 talents and
-- abilities the audit found half working. Data only: every table here is read at server start (no build). Rebuilt and new spell rows are in file 285.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's code and migrations; the triage notes were only a start.
--  1. Nature's Splendor (41022): file 285 gives the talent the tooltip's numbers (3 s Moonfire and Rejuvenation, 6 s Regrowth, 2 s the rest) and a
--     helper (1190067, linked to the talent) that adds the 2 s to Flourish (stock ranks, Reborn ranks and the heal aura of both). The CoA copy and
--     the enchant copies have their own text (no Efflorescence, no Flourish) and are not touched.
--  2. Frozen Orb (41284): the damage spell of each rank takes 0.0714 SP and 0.0464 AP. Reborn ranks: their own 0.2 SP.
--  3. Divine Star (41285): the heal of each rank takes 0.156 bonus healing. The Reborn copy has no numbers in its text and is not touched.
--  4. Meteor (41286): the payload of each rank takes the tooltip's SP and AP terms (hit and burn tick); file 285 makes the timers of ranks 2-7
--     (stock and Reborn) last 3 s like rank 1. The Reborn payloads have no numbers in their text and are not touched.
--  5. Dual Wield Mastery (41906): skipped. James (10 Dec): a stock talent and its CoA twin may both count, so nothing stops them stacking.
--  6. Mind Sear (41914): file 285 drops the effect that cast Twilight Torment on every tick (7 ranks). Paragon of Darkness still casts it.
--  7. Heroic Leap (41947): file 285 turns its self aura into the engine's crowd-control immunity (stun, root, fear, sleep, charm, horror, polymorph,
--     disorient, freeze, sap and slows), plus the grip immunity it had. The jump damage has no figure in the text: not changed.
--  8. Blinding Light (41950): file 285 removes the effect that cast Cleric's Light for everyone (a triggered cast ignores its caster aura rule).
--  9. Windwalk Totem (41958): file 285 sets the speed floor to 100 percent and the aura radius to 10 yards (rulebook 7 Dec: the tooltip wins).
-- 10. Efflorescence (41965): file 285 makes the 18 percent a healing-received aura of the caster (the core reads aura 271 for damage only).
--     Partly: the aura checks the spell family, so only druid heals get it; other classes' heals a Hero casts do not.
-- 11. Raging Blow (42017): file 285 makes the cast need an off-hand weapon (the Reborn copies already did).
-- 12. Divine Blast (42122): ranks 275433 and 275471-275477 take 0.3213 SP and 0.208845 AP (the triage named 275433-275477, which are other spells too).
-- 13. Divine Barrage (42123): ranks 275465 and 275467-275470 take 0.3213 SP and 0.208845 AP.
-- 14. Empowering Smite (42128): file 285 takes the single charge off the buff 81038, so it lasts and stacks to 5 (the enchant copies use the same buff).
-- 15. Fragmented Glacier (42406): file 285 gives the damage helper 953314 its 20 percent, and an aura link grants it while Fingers of Frost is up
--     (stock 74396 and CoA 1144544).
-- 16. Versatile Power (42431): file 285 empties the modifier's mask; spell-affect rows name Expose Weakness (34501, 34504, 34505). The CoA and
--     Reborn Expose Weakness (1134501, 1234501) have no third effect to change and are not covered.
-- 17. Ray of Frost (43025): file 285 makes the slow negative (it was a speed boost) and ties the ramp to Ray of Frost's own damage spell. NOT done: the
--     damage coefficients (the tooltip's figures do not say whether they are per tick or per channel; James question).
-- 18. Sanguine Pressure (43119): file 285 turns the buff into the damage-done-versus-bleeding aura and makes it Physical.
-- 19-22. Dusk, Dawn, Flame and Storm Rake (50007-50011): all 8 ranks take 0.01 SP and AP on the hit and 0.06 AP per tick.
-- 23-24. Snowshred (50016) and Stormshred (50017): all 10 ranks get the behind-the-target custom attribute (as stock Shred has).
-- 25. Light Maul (50020): all 10 ranks take 40 percent extra threat (rulebook 7 Dec: a promised threat gain with no number is 40 percent).
-- Safe to run again: 000-reset removes every owned spell_bonus_data, spell_threat and spell_custom_attr row, every WCME: link, the aura link and
-- the spell-affect table. No core row is replaced. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 760016),
('spell_bonus_data', 760026),
('spell_bonus_data', 760027),
('spell_bonus_data', 760028),
('spell_bonus_data', 760029),
('spell_bonus_data', 760030),
('spell_bonus_data', 760031),
('spell_bonus_data', 760032),
('spell_bonus_data', 2110016),
('spell_bonus_data', 2110026),
('spell_bonus_data', 2110027),
('spell_bonus_data', 2110028),
('spell_bonus_data', 2110029),
('spell_bonus_data', 2110030),
('spell_bonus_data', 2110031),
('spell_bonus_data', 2110032),
('spell_bonus_data', 760062),
('spell_bonus_data', 760070),
('spell_bonus_data', 760071),
('spell_bonus_data', 760072),
('spell_bonus_data', 760073),
('spell_bonus_data', 760074),
('spell_bonus_data', 760075),
('spell_bonus_data', 760076),
('spell_bonus_data', 760042),
('spell_bonus_data', 760168),
('spell_bonus_data', 760169),
('spell_bonus_data', 760170),
('spell_bonus_data', 760171),
('spell_bonus_data', 760172),
('spell_bonus_data', 760173),
('spell_bonus_data', 275433),
('spell_bonus_data', 275471),
('spell_bonus_data', 275472),
('spell_bonus_data', 275473),
('spell_bonus_data', 275474),
('spell_bonus_data', 275475),
('spell_bonus_data', 275476),
('spell_bonus_data', 275477),
('spell_bonus_data', 275465),
('spell_bonus_data', 275467),
('spell_bonus_data', 275468),
('spell_bonus_data', 275469),
('spell_bonus_data', 275470),
('spell_bonus_data', 904140),
('spell_bonus_data', 904141),
('spell_bonus_data', 904142),
('spell_bonus_data', 904143),
('spell_bonus_data', 904144),
('spell_bonus_data', 904145),
('spell_bonus_data', 904146),
('spell_bonus_data', 904147),
('spell_bonus_data', 904160),
('spell_bonus_data', 904161),
('spell_bonus_data', 904162),
('spell_bonus_data', 904163),
('spell_bonus_data', 904164),
('spell_bonus_data', 904165),
('spell_bonus_data', 904166),
('spell_bonus_data', 904167),
('spell_bonus_data', 904180),
('spell_bonus_data', 904181),
('spell_bonus_data', 904182),
('spell_bonus_data', 904183),
('spell_bonus_data', 904184),
('spell_bonus_data', 904185),
('spell_bonus_data', 904186),
('spell_bonus_data', 904187),
('spell_bonus_data', 904220),
('spell_bonus_data', 904221),
('spell_bonus_data', 904222),
('spell_bonus_data', 904223),
('spell_bonus_data', 904224),
('spell_bonus_data', 904225),
('spell_bonus_data', 904226),
('spell_bonus_data', 904227),
('spell_custom_attr', 904320),
('spell_custom_attr', 904321),
('spell_custom_attr', 904322),
('spell_custom_attr', 904323),
('spell_custom_attr', 904324),
('spell_custom_attr', 904325),
('spell_custom_attr', 904326),
('spell_custom_attr', 904327),
('spell_custom_attr', 904328),
('spell_custom_attr', 904329),
('spell_custom_attr', 904340),
('spell_custom_attr', 904341),
('spell_custom_attr', 904342),
('spell_custom_attr', 904343),
('spell_custom_attr', 904344),
('spell_custom_attr', 904345),
('spell_custom_attr', 904346),
('spell_custom_attr', 904347),
('spell_custom_attr', 904348),
('spell_custom_attr', 904349),
('aura_link', 953315);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (857866);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(857866, 1190067, 2, 'WCME: Nature''s Splendor holds its Flourish duration helper');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` IN (953315);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(953315, '74396 1144544', 953314, 'WCME: Fragmented Glacier: Arcane and Fire damage while Fingers of Frost is up');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (760016, 760026, 760027, 760028, 760029, 760030, 760031, 760032, 2110016, 2110026, 2110027, 2110028, 2110029, 2110030, 2110031, 2110032, 760062, 760070, 760071, 760072, 760073, 760074, 760075, 760076, 760042, 760168, 760169, 760170, 760171, 760172, 760173, 275433, 275471, 275472, 275473, 275474, 275475, 275476, 275477, 275465, 275467, 275468, 275469, 275470, 904140, 904141, 904142, 904143, 904144, 904145, 904146, 904147, 904160, 904161, 904162, 904163, 904164, 904165, 904166, 904167, 904180, 904181, 904182, 904183, 904184, 904185, 904186, 904187, 904220, 904221, 904222, 904223, 904224, 904225, 904226, 904227);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(760016, 0.0714, 0, 0.0464, 0, 'WCME: Frozen Orb damage (tooltip: 0.0714 SP, 0.0464 AP)'),
(760026, 0.0714, 0, 0.0464, 0, 'WCME: Frozen Orb damage (tooltip: 0.0714 SP, 0.0464 AP)'),
(760027, 0.0714, 0, 0.0464, 0, 'WCME: Frozen Orb damage (tooltip: 0.0714 SP, 0.0464 AP)'),
(760028, 0.0714, 0, 0.0464, 0, 'WCME: Frozen Orb damage (tooltip: 0.0714 SP, 0.0464 AP)'),
(760029, 0.0714, 0, 0.0464, 0, 'WCME: Frozen Orb damage (tooltip: 0.0714 SP, 0.0464 AP)'),
(760030, 0.0714, 0, 0.0464, 0, 'WCME: Frozen Orb damage (tooltip: 0.0714 SP, 0.0464 AP)'),
(760031, 0.0714, 0, 0.0464, 0, 'WCME: Frozen Orb damage (tooltip: 0.0714 SP, 0.0464 AP)'),
(760032, 0.0714, 0, 0.0464, 0, 'WCME: Frozen Orb damage (tooltip: 0.0714 SP, 0.0464 AP)'),
(2110016, 0.2, 0, 0, 0, 'WCME: Frozen Orb, Reborn copy (its own text: 0.2 SP)'),
(2110026, 0.2, 0, 0, 0, 'WCME: Frozen Orb, Reborn copy (its own text: 0.2 SP)'),
(2110027, 0.2, 0, 0, 0, 'WCME: Frozen Orb, Reborn copy (its own text: 0.2 SP)'),
(2110028, 0.2, 0, 0, 0, 'WCME: Frozen Orb, Reborn copy (its own text: 0.2 SP)'),
(2110029, 0.2, 0, 0, 0, 'WCME: Frozen Orb, Reborn copy (its own text: 0.2 SP)'),
(2110030, 0.2, 0, 0, 0, 'WCME: Frozen Orb, Reborn copy (its own text: 0.2 SP)'),
(2110031, 0.2, 0, 0, 0, 'WCME: Frozen Orb, Reborn copy (its own text: 0.2 SP)'),
(2110032, 0.2, 0, 0, 0, 'WCME: Frozen Orb, Reborn copy (its own text: 0.2 SP)'),
(760062, 0.156, 0, 0, 0, 'WCME: Divine Star heal (tooltip: 0.156 bonus healing)'),
(760070, 0.156, 0, 0, 0, 'WCME: Divine Star heal (tooltip: 0.156 bonus healing)'),
(760071, 0.156, 0, 0, 0, 'WCME: Divine Star heal (tooltip: 0.156 bonus healing)'),
(760072, 0.156, 0, 0, 0, 'WCME: Divine Star heal (tooltip: 0.156 bonus healing)'),
(760073, 0.156, 0, 0, 0, 'WCME: Divine Star heal (tooltip: 0.156 bonus healing)'),
(760074, 0.156, 0, 0, 0, 'WCME: Divine Star heal (tooltip: 0.156 bonus healing)'),
(760075, 0.156, 0, 0, 0, 'WCME: Divine Star heal (tooltip: 0.156 bonus healing)'),
(760076, 0.156, 0, 0, 0, 'WCME: Divine Star heal (tooltip: 0.156 bonus healing)'),
(760042, 0.06755, 0.0225, 0.0439, 0.01463, 'WCME: Meteor payload (tooltip: 0.06755 SP and 0.0439 AP on the hit, 0.0225 SP and 0.01463 AP per burn tick)'),
(760168, 0.06755, 0.0225, 0.0439, 0.01463, 'WCME: Meteor payload (tooltip: 0.06755 SP and 0.0439 AP on the hit, 0.0225 SP and 0.01463 AP per burn tick)'),
(760169, 0.06755, 0.0225, 0.0439, 0.01463, 'WCME: Meteor payload (tooltip: 0.06755 SP and 0.0439 AP on the hit, 0.0225 SP and 0.01463 AP per burn tick)'),
(760170, 0.06755, 0.0225, 0.0439, 0.01463, 'WCME: Meteor payload (tooltip: 0.06755 SP and 0.0439 AP on the hit, 0.0225 SP and 0.01463 AP per burn tick)'),
(760171, 0.06755, 0.0225, 0.0439, 0.01463, 'WCME: Meteor payload (tooltip: 0.06755 SP and 0.0439 AP on the hit, 0.0225 SP and 0.01463 AP per burn tick)'),
(760172, 0.06755, 0.0225, 0.0439, 0.01463, 'WCME: Meteor payload (tooltip: 0.06755 SP and 0.0439 AP on the hit, 0.0225 SP and 0.01463 AP per burn tick)'),
(760173, 0.06755, 0.0225, 0.0439, 0.01463, 'WCME: Meteor payload (tooltip: 0.06755 SP and 0.0439 AP on the hit, 0.0225 SP and 0.01463 AP per burn tick)'),
(275433, 0.3213, 0, 0.208845, 0, 'WCME: Divine Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(275471, 0.3213, 0, 0.208845, 0, 'WCME: Divine Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(275472, 0.3213, 0, 0.208845, 0, 'WCME: Divine Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(275473, 0.3213, 0, 0.208845, 0, 'WCME: Divine Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(275474, 0.3213, 0, 0.208845, 0, 'WCME: Divine Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(275475, 0.3213, 0, 0.208845, 0, 'WCME: Divine Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(275476, 0.3213, 0, 0.208845, 0, 'WCME: Divine Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(275477, 0.3213, 0, 0.208845, 0, 'WCME: Divine Blast (tooltip: 0.3213 SP, 0.208845 AP)'),
(275465, 0.3213, 0, 0.208845, 0, 'WCME: Divine Barrage (tooltip: 0.3213 SP, 0.208845 AP)'),
(275467, 0.3213, 0, 0.208845, 0, 'WCME: Divine Barrage (tooltip: 0.3213 SP, 0.208845 AP)'),
(275468, 0.3213, 0, 0.208845, 0, 'WCME: Divine Barrage (tooltip: 0.3213 SP, 0.208845 AP)'),
(275469, 0.3213, 0, 0.208845, 0, 'WCME: Divine Barrage (tooltip: 0.3213 SP, 0.208845 AP)'),
(275470, 0.3213, 0, 0.208845, 0, 'WCME: Divine Barrage (tooltip: 0.3213 SP, 0.208845 AP)'),
(904140, 0.01, 0, 0.01, 0.06, 'WCME: Dusk Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904141, 0.01, 0, 0.01, 0.06, 'WCME: Dusk Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904142, 0.01, 0, 0.01, 0.06, 'WCME: Dusk Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904143, 0.01, 0, 0.01, 0.06, 'WCME: Dusk Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904144, 0.01, 0, 0.01, 0.06, 'WCME: Dusk Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904145, 0.01, 0, 0.01, 0.06, 'WCME: Dusk Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904146, 0.01, 0, 0.01, 0.06, 'WCME: Dusk Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904147, 0.01, 0, 0.01, 0.06, 'WCME: Dusk Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904160, 0.01, 0, 0.01, 0.06, 'WCME: Dawn Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904161, 0.01, 0, 0.01, 0.06, 'WCME: Dawn Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904162, 0.01, 0, 0.01, 0.06, 'WCME: Dawn Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904163, 0.01, 0, 0.01, 0.06, 'WCME: Dawn Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904164, 0.01, 0, 0.01, 0.06, 'WCME: Dawn Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904165, 0.01, 0, 0.01, 0.06, 'WCME: Dawn Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904166, 0.01, 0, 0.01, 0.06, 'WCME: Dawn Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904167, 0.01, 0, 0.01, 0.06, 'WCME: Dawn Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904180, 0.01, 0, 0.01, 0.06, 'WCME: Flame Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904181, 0.01, 0, 0.01, 0.06, 'WCME: Flame Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904182, 0.01, 0, 0.01, 0.06, 'WCME: Flame Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904183, 0.01, 0, 0.01, 0.06, 'WCME: Flame Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904184, 0.01, 0, 0.01, 0.06, 'WCME: Flame Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904185, 0.01, 0, 0.01, 0.06, 'WCME: Flame Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904186, 0.01, 0, 0.01, 0.06, 'WCME: Flame Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904187, 0.01, 0, 0.01, 0.06, 'WCME: Flame Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904220, 0.01, 0, 0.01, 0.06, 'WCME: Storm Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904221, 0.01, 0, 0.01, 0.06, 'WCME: Storm Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904222, 0.01, 0, 0.01, 0.06, 'WCME: Storm Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904223, 0.01, 0, 0.01, 0.06, 'WCME: Storm Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904224, 0.01, 0, 0.01, 0.06, 'WCME: Storm Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904225, 0.01, 0, 0.01, 0.06, 'WCME: Storm Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904226, 0.01, 0, 0.01, 0.06, 'WCME: Storm Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)'),
(904227, 0.01, 0, 0.01, 0.06, 'WCME: Storm Rake (tooltip: 0.01 SP and AP on the hit, 0.06 AP per tick)');

-- Light Maul: 40 percent extra threat on every rank, only where the core has no row of its own.
CREATE TEMPORARY TABLE `wcme_new_threat` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `flatMod` INT, `pctMod` FLOAT NOT NULL,
    `apPctMod` FLOAT NOT NULL);
INSERT INTO `wcme_new_threat` VALUES
(904400, 0, 1.4, 0), (904401, 0, 1.4, 0), (904402, 0, 1.4, 0), (904403, 0, 1.4, 0), (904404, 0, 1.4, 0), (904405, 0, 1.4, 0), (904406, 0, 1.4, 0), (904407, 0, 1.4, 0), (904408, 0, 1.4, 0), (904409, 0, 1.4, 0);
DELETE FROM `wcme_new_threat` WHERE `entry` IN (SELECT `entry` FROM `spell_threat`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_threat', `entry` FROM `wcme_new_threat`;
INSERT IGNORE INTO `spell_threat` SELECT * FROM `wcme_new_threat`;
DROP TEMPORARY TABLE `wcme_new_threat`;

-- Snowshred and Stormshred: must be behind the target, as stock Shred (custom attribute 131072).
DELETE FROM `spell_custom_attr` WHERE `spell_id` IN (904320, 904321, 904322, 904323, 904324, 904325, 904326, 904327, 904328, 904329, 904340, 904341, 904342, 904343, 904344, 904345, 904346, 904347, 904348, 904349);
INSERT INTO `spell_custom_attr` (`spell_id`, `attributes`) VALUES
(904320, 131072), (904321, 131072), (904322, 131072), (904323, 131072), (904324, 131072), (904325, 131072), (904326, 131072), (904327, 131072), (904328, 131072), (904329, 131072), (904340, 131072), (904341, 131072), (904342, 131072), (904343, 131072), (904344, 131072), (904345, 131072), (904346, 131072), (904347, 131072), (904348, 131072), (904349, 131072);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 960469 AND 960493;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(960469, 1190067, 760107),
(960470, 1190067, 760176),
(960471, 1190067, 760177),
(960472, 1190067, 760178),
(960473, 1190067, 760179),
(960474, 1190067, 760180),
(960475, 1190067, 760181),
(960476, 1190067, 760182),
(960477, 1190067, 760183),
(960478, 1190067, 760184),
(960479, 1190067, 760174),
(960480, 1190067, 2110107),
(960481, 1190067, 2110176),
(960482, 1190067, 2110177),
(960483, 1190067, 2110178),
(960484, 1190067, 2110179),
(960485, 1190067, 2110180),
(960486, 1190067, 2110181),
(960487, 1190067, 2110182),
(960488, 1190067, 2110183),
(960489, 1190067, 2110184),
(960490, 1190067, 2110174),
(960491, 979711, 34501),
(960492, 979711, 34504),
(960493, 979711, 34505);
