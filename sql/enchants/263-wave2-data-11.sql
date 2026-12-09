-- Fix wave 2, data batch 11 (9 Dec 2026): linked spells, aura links, proc rows, companions, rule rows, spell-affect rows, cast conditions
-- and coefficients for 25 talents and abilities the audit found broken or half working. Data only: every table here is read at server start
-- (no build), except the spell-affect rows (entry 11), which the build with the spell-affect loader reads. New and rebuilt spell rows are
-- in file 264, the rule engine binding in file 265. Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the
-- core's migrations; the triage notes were only a start. Entries 5, 15, 19, 21 and 22 are skipped (not data); 3, 6, 9, 10, 13, 24 are partly done.
--  1. Volcanic Shamanism (278027): the Lava Burst bonus (760003) now exists while Flame Ascendance (760000) is up (aura link watching the
--     buff, removed with it; the bonus lost its own 10 s length in file 264). The Reborn Flame Ascendance (2110000) is not covered.
--  2. Mana Leech (281766, enchant rank 81303): the "less damage" clause is a hidden passive (1190001, file 264) held with the talent, a
--     30% cut of Mana Burn's mana-to-damage value. The Priest-only enchant copy 1580883 is left alone.
--  3. Faerie Blink (282949, 1583151, 92426): casting it now also casts the volley helper (the delayed 282951 / 1583153, the direct 92427).
--     NOT done: the 2 s (and 3 s) refund per target hit. It needs the cast spell's own hits to act on the caster, which a link cannot do.
--  4. Ward of Light (283904, enchant rank 977900): the Divine Storm clause (periodic magic damage taken cut) never started because its
--     listener (283906 / 977903) was never held and had no proc row. Both are now linked to the talent and fire on casting Divine Storm.
--  5. Starburst: skipped. The ramp and extension passives name Starfire with melee flags (built for another ability); a design call.
--  6. Molten Mind (284429, 978700, 1587280): the spell crit damage helper (284430 / 978706 / 1587281) is now held with the ability.
--     NOT done: the threat clause. The threat spell is a positive amount (it would raise threat), and no number is given in the text.
--  7. "Stealth" (284579, 1587655, 982477): the crate is now rooted by a hidden helper (1190002, file 264) held with the form.
--  8. Poison Rain (rank 1-7 hit spells 284631-284637): every hit now applies Catalyst (284624) to its target (hit link), and the damage
--     takes the tooltip's 0.16 spell power and 0.12 attack power shares. The Rogue-style twin (982507, Catalyst 983910) is not covered.
--  9. Bone Arrow (284879, 286188-286194): its restore-a-charge passive (284877) is now held by every rank (companion rows) with a proc row
--     for Hunter melee and ranged ability casts (33%). NOT done: Rapid Killing (284878); what triggers it is not in the data.
-- 10. Heavy Arms (285377): the Slam lockout was started by any warrior melee ability; now only by the Slam class flag (a proc row).
--     NOT done: the 1 s cut per Bloodthirst, Counterattack, Mongoose Bite or Whirlwind (two families; needs a rule per ability list).
-- 11. Ursoc's Rage (285453): Enrage (5229, 1105229) now grants the Ironfur cost buff (285454) while it is up. That buff has no class mask, so
--     the spell-affect rows name Ironfur (760100, 2110100) as the only spells it changes. NOT done: the Enrage cooldown cut for the
--     other Enrage copies (code).
-- 12. Shield Finesse (285548): the Shield Wall half: the talent holds its helper (285549), which has a proc row, a rule (Shield Wall
--     871 and 1100871) and the rule engine binding (file 265). The helper's trigger resets Shield Block as the text says.
-- 13. Mechanical Arm (285647-285660): each cast now casts the Maelstrom Weapon helper (285648), only for a caster who knows Maelstrom Weapon
--     (cast condition, every rank of the stock and CoA talent). Coefficients 0.135 spell power and attack power per the tooltip.
-- 14. Lunar Aspiration (285802-285816, twin 997154-997167): each cast now also casts the existing combo point helper (285803 / 997153).
--     Rank 1-14 of the first get the tooltip's four coefficients; the twin's text has none, so it only gets the combo point.
-- 15. Divine Infusion: skipped. The knock-up helper (286268) is centred on its caster, but the buff sits on the friendly target.
-- 16. Demon Hide (915929-915931): the form's own helper 275586 (the Demon Hide, Dark Apotheosis and other talents modify it through the
--     spell-affect table) was never applied; the form now holds it (base values are zero, so only the talents' numbers show).
-- 17. Shadowflame Claws (915932-915934): while Dark Apotheosis is up, each rank holds a clean Shadowflame-only helper (1190003-1190005).
-- 18. Avatar (886380, stock 86380): immune to roots (1190006). The fixed 80% speed (aura 305 is only a floor) is not covered (code).
-- 19. From Life Comes Death (280200): skipped. The Venomancer twin is class-gated in code (a Hero never gets mushrooms), and the
--     creature (280206) is missing.
-- 20. Cavalry Charge (280255): the raid gets root and slow immunity (1190007, file 264, an area copy of the same radius and length).
-- 21. Mirage (280451): skipped (the Witch Doctor twin 501136 has class-gated scripts, and creature 280452 is missing).
-- 22. Frost Wyrm (280740): skipped (the Necromancer twin 805428 has a class-gated summon script; creature 280741 is missing).
-- 23. Slither (280800): its hit-chance helper (280802) is now held with it, and a helper (1190009) removes roots and slows from you on cast.
-- 24. Ancient of Lore (281260): the movement slow (281262) is now held with the form. NOT done: the Ancient Weariness lockout on party
--     members (needs code). Ancient of War (281261) has the same gap and is not touched.
-- 25. Voidborne (289040): stun immunity (1190008) is held while it is up.
-- Safe to run again: 000-reset removes every owned spell_proc, spell_bonus_data row and aura link, the emptied companion and spell-affect
-- tables, every WCME: link, rule and condition. No core row is replaced. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 285377),
('spell_proc', 284877),
('spell_proc', 285549),
('spell_proc', 283906),
('spell_proc', 977903),
('aura_link', 278027),
('aura_link', 285453),
('aura_link', 915932),
('aura_link', 915933),
('aura_link', 915934),
('spell_bonus_data', 284631),
('spell_bonus_data', 284632),
('spell_bonus_data', 284633),
('spell_bonus_data', 284634),
('spell_bonus_data', 284635),
('spell_bonus_data', 284636),
('spell_bonus_data', 284637),
('spell_bonus_data', 285647),
('spell_bonus_data', 285652),
('spell_bonus_data', 285653),
('spell_bonus_data', 285654),
('spell_bonus_data', 285655),
('spell_bonus_data', 285656),
('spell_bonus_data', 285657),
('spell_bonus_data', 285658),
('spell_bonus_data', 285659),
('spell_bonus_data', 285660),
('spell_bonus_data', 285802),
('spell_bonus_data', 285804),
('spell_bonus_data', 285805),
('spell_bonus_data', 285806),
('spell_bonus_data', 285807),
('spell_bonus_data', 285808),
('spell_bonus_data', 285809),
('spell_bonus_data', 285810),
('spell_bonus_data', 285811),
('spell_bonus_data', 285812),
('spell_bonus_data', 285813),
('spell_bonus_data', 285814),
('spell_bonus_data', 285815),
('spell_bonus_data', 285816);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (81303, 86380, 92426, 275585, 280255, 280800, 281260, 281766, 282949, 283904, 284429, 284579, 284631, 284632, 284633, 284634, 284635, 284636, 284637, 285548, 285647, 285652, 285653, 285654, 285655, 285656, 285657, 285658, 285659, 285660, 285802, 285804, 285805, 285806, 285807, 285808, 285809, 285810, 285811, 285812, 285813, 285814, 285815, 285816, 289040, 886380, 977900, 978700, 982477, 997154, 997155, 997156, 997157, 997158, 997159, 997160, 997161, 997162, 997163, 997164, 997165, 997166, 997167, 1583151, 1587280, 1587655);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(281766, 1190001, 2, 'WCME: Mana Leech talent holds the Mana Burn damage cut'),
(81303, 1190001, 2, 'WCME: Mana Leech enchant rank holds the Mana Burn damage cut'),
(282949, 282951, 0, 'WCME: Faerie Blink casts its Faerie Volley helper'),
(1583151, 1583153, 0, 'WCME: Faerie Blink (CoA copy) casts its Faerie Volley helper'),
(92426, 92427, 0, 'WCME: Faerie Blink (stock copy) casts its Faerie Volley helper'),
(283904, 283906, 2, 'WCME: Ward of Light talent holds its Divine Storm listener'),
(977900, 977903, 2, 'WCME: Ward of Light enchant rank holds its Divine Storm listener'),
(284429, 284430, 2, 'WCME: Molten Mind holds its spell crit damage helper'),
(978700, 978706, 2, 'WCME: Molten Mind (copy) holds its spell crit damage helper'),
(1587280, 1587281, 2, 'WCME: Molten Mind (CoA copy) holds its spell crit damage helper'),
(284579, 1190002, 2, 'WCME: Stealth crate is rooted'),
(1587655, 1190002, 2, 'WCME: Stealth crate is rooted'),
(982477, 1190002, 2, 'WCME: Stealth crate is rooted'),
(284631, 284624, 1, 'WCME: Poison Rain hit applies Catalyst'),
(284632, 284624, 1, 'WCME: Poison Rain hit applies Catalyst'),
(284633, 284624, 1, 'WCME: Poison Rain hit applies Catalyst'),
(284634, 284624, 1, 'WCME: Poison Rain hit applies Catalyst'),
(284635, 284624, 1, 'WCME: Poison Rain hit applies Catalyst'),
(284636, 284624, 1, 'WCME: Poison Rain hit applies Catalyst'),
(284637, 284624, 1, 'WCME: Poison Rain hit applies Catalyst'),
(285647, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285652, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285653, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285654, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285655, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285656, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285657, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285658, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285659, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285660, 285648, 0, 'WCME: Mechanical Arm casts the Maelstrom Weapon helper'),
(285802, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285804, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285805, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285806, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285807, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285808, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285809, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285810, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285811, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285812, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285813, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285814, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285815, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(285816, 285803, 0, 'WCME: Lunar Aspiration awards a combo point'),
(997154, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997155, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997156, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997157, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997158, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997159, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997160, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997161, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997162, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997163, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997164, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997165, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997166, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(997167, 997153, 0, 'WCME: Lunar Aspiration (twin) awards a combo point'),
(275585, 275586, 2, 'WCME: Dark Apotheosis holds its talent modifier helper'),
(886380, 1190006, 2, 'WCME: Avatar is immune to roots'),
(86380, 1190006, 2, 'WCME: Avatar (stock) is immune to roots'),
(280255, 1190007, 0, 'WCME: Cavalry Charge also gives the raid root and slow immunity'),
(280800, 280802, 2, 'WCME: Slither holds its hit chance helper'),
(280800, 1190009, 0, 'WCME: Slither removes roots and slows on cast'),
(281260, 281262, 2, 'WCME: Ancient of Lore holds its movement slow'),
(289040, 1190008, 2, 'WCME: Voidborne grants stun immunity'),
(285548, 285549, 2, 'WCME: Shield Finesse holds its Shield Wall helper');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` IN (278027, 285453, 915932, 915933, 915934);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(278027, '760000', 760003, 'WCME: Volcanic Shamanism: Lava Burst bonus while Flame Ascendance is up'),
(285453, '5229 1105229', 285454, 'WCME: Ursoc\'s Rage: Ironfur cost buff while Enrage is up'),
(915932, '275585', 1190003, 'WCME: Shadowflame Claws rank 1: Shadowflame bonus while Dark Apotheosis is up'),
(915933, '275585', 1190004, 'WCME: Shadowflame Claws rank 2: Shadowflame bonus while Dark Apotheosis is up'),
(915934, '275585', 1190005, 'WCME: Shadowflame Claws rank 3: Shadowflame bonus while Dark Apotheosis is up');

DELETE FROM `spell_proc` WHERE `SpellId` IN (285377, 284877, 285549, 283906, 977903);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(285377, 0, 4, 0x200000, 0x0, 0x0, 0x10, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(284877, 0, 9, 0x0, 0x0, 0x0, 0x110, 0x0, 0x1, 0x0, 0x0, 0, 0, 33, 0, 0),
(285549, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(283906, 0, 10, 0x0, 0x20000, 0x0, 0x10, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(977903, 0, 10, 0x0, 0x20000, 0x0, 0x10, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 285549;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(285549, 0, 0, 'cast', 0, '871 1100871', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Shield Finesse: casting Shield Wall (both learnable versions) resets Shield Block');

DELETE FROM `wcme_spell_companion` WHERE `passive_spell` = 284877;
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(284879, 284877, 0, 'Bone Arrow rank 1: ability casts have a chance to restore a charge'),
(286188, 284877, 0, 'Bone Arrow rank 2: ability casts have a chance to restore a charge'),
(286189, 284877, 0, 'Bone Arrow rank 3: ability casts have a chance to restore a charge'),
(286190, 284877, 0, 'Bone Arrow rank 4: ability casts have a chance to restore a charge'),
(286191, 284877, 0, 'Bone Arrow rank 5: ability casts have a chance to restore a charge'),
(286192, 284877, 0, 'Bone Arrow rank 6: ability casts have a chance to restore a charge'),
(286193, 284877, 0, 'Bone Arrow rank 7: ability casts have a chance to restore a charge'),
(286194, 284877, 0, 'Bone Arrow rank 8: ability casts have a chance to restore a charge');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (960300, 960301);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(960300, 285454, 760100),
(960301, 285454, 2110100);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 285648 AND `Comment` LIKE 'WCME:%';
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
  `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
  `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 285648, 0, 0, 25, 0, 51528, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it'),
(17, 0, 285648, 0, 1, 25, 0, 51529, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it'),
(17, 0, 285648, 0, 2, 25, 0, 51530, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it'),
(17, 0, 285648, 0, 3, 25, 0, 51531, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it'),
(17, 0, 285648, 0, 4, 25, 0, 51532, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it'),
(17, 0, 285648, 0, 5, 25, 0, 1151528, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it'),
(17, 0, 285648, 0, 6, 25, 0, 1151529, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it'),
(17, 0, 285648, 0, 7, 25, 0, 1151530, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it'),
(17, 0, 285648, 0, 8, 25, 0, 1151531, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it'),
(17, 0, 285648, 0, 9, 25, 0, 1151532, 0, 0, 0, 0, 0, '', 'WCME: Mechanical Arm grants Maelstrom Weapon only to a caster who knows it');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (284631, 284632, 284633, 284634, 284635, 284636, 284637, 285647, 285652, 285653, 285654, 285655, 285656, 285657, 285658, 285659, 285660, 285802, 285804, 285805, 285806, 285807, 285808, 285809, 285810, 285811, 285812, 285813, 285814, 285815, 285816);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(284631, 0.16, 0, 0.12, 0, 'WCME: Poison Rain (tooltip: 0.16 SP, 0.12 AP)'),
(284632, 0.16, 0, 0.12, 0, 'WCME: Poison Rain (tooltip: 0.16 SP, 0.12 AP)'),
(284633, 0.16, 0, 0.12, 0, 'WCME: Poison Rain (tooltip: 0.16 SP, 0.12 AP)'),
(284634, 0.16, 0, 0.12, 0, 'WCME: Poison Rain (tooltip: 0.16 SP, 0.12 AP)'),
(284635, 0.16, 0, 0.12, 0, 'WCME: Poison Rain (tooltip: 0.16 SP, 0.12 AP)'),
(284636, 0.16, 0, 0.12, 0, 'WCME: Poison Rain (tooltip: 0.16 SP, 0.12 AP)'),
(284637, 0.16, 0, 0.12, 0, 'WCME: Poison Rain (tooltip: 0.16 SP, 0.12 AP)'),
(285647, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285652, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285653, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285654, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285655, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285656, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285657, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285658, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285659, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285660, 0.135, 0, 0.135, 0, 'WCME: Mechanical Arm (tooltip: 0.135 SP, 0.135 AP)'),
(285802, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285804, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285805, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285806, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285807, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285808, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285809, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285810, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285811, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285812, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285813, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285814, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285815, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)'),
(285816, 0.0525, 0.0455, 0.034, 0.03, 'WCME: Lunar Aspiration (tooltip: 0.0525 SP and 0.034 AP direct, 0.0455 SP and 0.03 AP over time)');
