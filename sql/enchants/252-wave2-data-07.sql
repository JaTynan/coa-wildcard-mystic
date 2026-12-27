-- Fix wave 2, data batch 7 (6 Dec 2026): proc rows, rule-table rows, cast links and spell power coefficients for 25 talents and
-- abilities the audit found broken or half working. Data only: every table here is read at server start (no build). Rebuilt spell rows
-- are in file 253, script bindings in file 254.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc); the triage notes were only a start.
--  1. The Shattering (284612, Rank 4 copy 982505): only Shattering Throw (both versions share its class flag) sets off the Earthquake,
--     not every melee ability.
--  2. Fiery Bash (284690): Shield Slam and Shield of Righteousness damage (every rank and CoA copy) now count, as does a Shield Bash
--     that lands (rule engine, two families). The helpers get the spell power and attack power parts their text gives (284689,
--     1587892). Not done: Shield Bash counts on any landed hit, not only an interrupt. The copies 982539 and 1587912 name Shield Bash
--     only, which their automatic rows already do.
--  3. Shield of the Emperor (284794 and copies 982670, 1588133): only Shield Slam and Shield of Righteousness damage can proc it (rule
--     engine; each copy keeps its own chance). The stacking buff (284793) is used up by your next Avatar, after its duration bonus.
--  4. Stormgarde (284979 and copies 982875, 1588604): only the listed shield strikes (the copies add Slam) while Lightning Shield is up,
--     at most once every 2 sec. The charge part still adds 10 charges with no cap: see the report.
--  5. Piercing Cleaver (all 9 ranks, Rank 4 copies 982966/983152-983158 and 1588796): the Weakness debuff (285038, 982967, 1588797)
--     is used up by your next Execute on that target (the triggered damage spell, so the row allows triggered spells), and the damage
--     gets its spell power and attack power parts.
--  6. Blood Hunting (285068): the core's rule casts an empty dummy. The talent gets a second effect (file 253) whose rule casts one of
--     the three cooldown cuts at random; CoA Piercing Shots already counts (the core's aura check matches the CoA copy). The copy
--     1588872 had no proc data at all and gets the same rule.
--  7. Explosive Entrance (285076 and copies 983043, 1588914): had no proc flags, so it never fired; casting Blink now sets it off. The
--     explosion gets its spell power and attack power parts (285079, 1588917).
--  8. Dreadnaught (285275 and copies 983532, 1589445): at most once every 4 sec. 285275's core proc row is replaced (restored by
--     000-reset); 983532 is limited to Overpower and Slam. The wave gets its coefficients (285276, 1589446).
--  9. Elemental Energy (285298): only Earth, Flame and Frost Shock grant the energy.
-- 10. Second Sunrise (285400): heal-over-time crits no longer count (direct heals only). Replaces the core's proc row (restored by
--     000-reset). The copy 1589742 (direct Nature or Holy heals) had no proc data and gets a rule.
-- 11. Melting Core (285427): procs from periodic Fire damage (its own 3%), not from melee abilities.
-- 12. Prayers of the Penitent (285632 buff 285633, Rank 4 copy 997031 buff 997032): the next Prayer of Healing releases the bolt and
--     uses the buff up. The Rank 4 copy had no proc data and gets the core's Penance rule, CoA Penance included.
-- 13. Growing Earth (285727 buff 285729): the next Healing Wave uses the buff up (cast phase, after its cast time cut); at 3 stacks it
--     also casts Earthen Restoration on the target. The druid version (285733) and the Rank 4 copy (997116) are not done.
-- 14. Veil of Shadows (5 ranks and the 1590499 ranks): every target it hits gets Corrupting Shadows, and the damage over time gets
--     its spell power and attack power parts.
-- 15. Tidewaters (286316 and Rank 4 copy 984376): only casting Renew, Rejuvenation or Riptide grants the stack, at most once per ally
--     every 8 sec (the ally carries the unused marker spell, which the rule checks). Not done: the in-combat requirement.
-- 16. Ethereal Echostrike (286325 and Rank 4 copy 984380): only Unfair Advantage damage, once every 6 sec. The Riposte buff (286328) is
--     now granted with the reset, raises Riposte damage (file 253 swaps an unknown modifier for a damage modifier) and is used up by
--     the next Riposte. Same for 984382.
-- 17. The Art of War (53486, 53488): any direct Holy or Physical damage, its own 50%, at most once every 6 sec. Replaces the base proc
--     row -53486 (restored by 000-reset).
-- 18. Juggernaut (64976 ranks): Heroic Leap now counts as well as Charge. Replaces the core's row -64976 (restored by 000-reset).
--     Not done: the next Mortal Strike applying Rend needs code.
-- 19. Spellblade (812575-812577): melee auto attacks and melee abilities, each rank with its own chance; ranks 2 and 3 never fired.
-- 20. Improved Consecration (410000-410002): one burst per Consecration cast instead of one per tick per enemy. Replaces the core's
--     rows (restored by 000-reset). Its burst (410003) causes 40% more threat (James, 7 Dec; the text gives no number).
-- 21. Bloodbath (954814 and ranks 2-5, copies 1901024-1901027): every rank now procs (the core's rank 1 row becomes a rank chain,
--     restored by 000-reset), and the rank 2-5 bleeds get the core's spreading script (file 254) and the same 2.6% attack power part.
-- 22. Courage of Elune (965215): Swipe (Bear) counts as well as Maul and Mangle (Bear).
-- 23. Elemental Boon (all 5 ranks): Lava Burst counts as well as Lightning Bolt and Chain Lightning.
-- 24. Rimebound Shadow (288832): no change; file 237 already uses the buff up on Grave Coil and gives the burst its coefficient.
-- 25. Black Ice Arsenal (288838): the Black Ice debuff (288839) is used up by your next Frostbolt or Frostfire Bolt on that target.
-- Safe to run again: 000-reset removes every owned spell_proc and spell_bonus_data row (restoring the core and base rows this file
-- replaces) and every WCME: rule and link. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 284612),
('spell_proc', 982505),
('spell_proc', 284690),
('spell_proc', 284794),
('spell_proc', 982670),
('spell_proc', 1588133),
('spell_proc', 284793),
('spell_proc', 284979),
('spell_proc', 982875),
('spell_proc', 1588604),
('spell_proc', 285038),
('spell_proc', 982967),
('spell_proc', 1588797),
('spell_proc', 1588872),
('spell_proc', 285076),
('spell_proc', 983043),
('spell_proc', 1588914),
('spell_proc', 285275),
('spell_proc', 983532),
('spell_proc', 1589445),
('spell_proc', 285298),
('spell_proc', 285400),
('spell_proc', 1589742),
('spell_proc', 285427),
('spell_proc', 285633),
('spell_proc', 997032),
('spell_proc', 997031),
('spell_proc', 285729),
('spell_proc', 286316),
('spell_proc', 984376),
('spell_proc', 286325),
('spell_proc', 984380),
('spell_proc', 286328),
('spell_proc', 984382),
('spell_proc', -53486),
('spell_proc', -64976),
('spell_proc', 812575),
('spell_proc', 812576),
('spell_proc', 812577),
('spell_proc', 410000),
('spell_proc', 410001),
('spell_proc', 410002),
('spell_proc', -954814),
('spell_proc', 1901024),
('spell_proc', 1901025),
('spell_proc', 1901026),
('spell_proc', 1901027),
('spell_proc', 965215),
('spell_proc', -965240),
('spell_proc', 288839),
('spell_bonus_data', 284689),
('spell_bonus_data', 1587892),
('spell_bonus_data', 285037),
('spell_bonus_data', 286434),
('spell_bonus_data', 286435),
('spell_bonus_data', 286436),
('spell_bonus_data', 286437),
('spell_bonus_data', 286438),
('spell_bonus_data', 286439),
('spell_bonus_data', 286440),
('spell_bonus_data', 286441),
('spell_bonus_data', 982966),
('spell_bonus_data', 983152),
('spell_bonus_data', 983153),
('spell_bonus_data', 983154),
('spell_bonus_data', 983155),
('spell_bonus_data', 983156),
('spell_bonus_data', 983157),
('spell_bonus_data', 983158),
('spell_bonus_data', 1588796),
('spell_bonus_data', 285079),
('spell_bonus_data', 1588917),
('spell_bonus_data', 285276),
('spell_bonus_data', 1589446),
('spell_bonus_data', 285822),
('spell_bonus_data', 285825),
('spell_bonus_data', 285826),
('spell_bonus_data', 285827),
('spell_bonus_data', 285828),
('spell_bonus_data', 1590499),
('spell_bonus_data', 1590501),
('spell_bonus_data', 1590502),
('spell_bonus_data', 1590503),
('spell_bonus_data', 1590504),
('spell_bonus_data', 901020),
('spell_bonus_data', 901021),
('spell_bonus_data', 901022),
('spell_bonus_data', 901023);
DELETE FROM `spell_proc` WHERE `SpellId` IN (284612, 982505, 284690, 284794, 982670, 1588133, 284793, 284979, 982875, 1588604, 285038, 982967, 1588797, 1588872, 285076, 983043, 1588914, 285275, 983532, 1589445, 285298, 285400, 1589742, 285427, 285633, 997032, 997031, 285729, 286316, 984376, 286325, 984380, 286328, 984382, -53486, -64976, 812575, 812576, 812577, 410000, 410001, 410002, -954814, 1901024, 1901025, 1901026, 1901027, 965215, -965240, 288839, 954814);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(284612, 0, 4, 0x0, 0x400000, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(982505, 0, 4, 0x0, 0x400000, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(284690, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(284794, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(982670, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(1588133, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(284793, 0, 4, 0x0, 0x0, 0x200000, 0x400, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(284979, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(982875, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(1588604, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(285038, 0, 4, 0x20000000, 0x0, 0x0, 0x20, 0x1, 0x0, 0x0, 0x2, 0, 0, 100, 0, 1),
(982967, 0, 4, 0x20000000, 0x0, 0x0, 0x20, 0x1, 0x0, 0x0, 0x2, 0, 0, 100, 0, 1),
(1588797, 0, 4, 0x20000000, 0x0, 0x0, 0x20, 0x1, 0x0, 0x0, 0x2, 0, 0, 100, 0, 1),
(1588872, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(285076, 0, 3, 0x10000, 0x0, 0x0, 0x15400, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(983043, 0, 3, 0x10000, 0x0, 0x0, 0x15400, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(1588914, 0, 3, 0x10000, 0x0, 0x0, 0x15400, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(285275, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 4000, 0),
(983532, 0, 4, 0x200004, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 4000, 0),
(1589445, 0, 4, 0x200004, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 4000, 0),
(285298, 0, 11, 0x90100000, 0x0, 0x0, 0x10000, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(285400, 0, 0, 0x0, 0x0, 0x0, 0x4400, 0x2, 0x2, 0x0, 0x2, 0, 0, 0, 0, 0),
(1589742, 0, 0, 0x0, 0x0, 0x0, 0x4400, 0x2, 0x2, 0x0, 0x2, 0, 0, 0, 0, 0),
(285427, 4, 0, 0x0, 0x0, 0x0, 0x40000, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(285633, 0, 6, 0x200, 0x0, 0x0, 0x4400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 1),
(997032, 0, 6, 0x200, 0x0, 0x0, 0x4400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 1),
(997031, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(285729, 0, 11, 0x40, 0x0, 0x0, 0x4400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 1),
(286316, 0, 0, 0x0, 0x0, 0x0, 0x4400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(984376, 0, 0, 0x0, 0x0, 0x0, 0x4400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(286325, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 6000, 0),
(984380, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 6000, 0),
(286328, 0, 8, 0x0, 0x100, 0x0, 0x10, 0x1, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(984382, 0, 8, 0x0, 0x100, 0x0, 0x10, 0x1, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(-53486, 3, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x2, 0, 0, 0, 6000, 0),
(-64976, 0, 4, 0x1, 0x0, 0x400000, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(812575, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(812576, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(812577, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(410000, 0, 10, 0x20, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(410001, 0, 10, 0x20, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(410002, 0, 10, 0x20, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(-954814, 1, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x3, 0x0, 0, 0, 100, 0, 0),
(1901024, 1, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x3, 0x0, 0, 0, 100, 0, 0),
(1901025, 1, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x3, 0x0, 0, 0, 100, 0, 0),
(1901026, 1, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x3, 0x0, 0, 0, 100, 0, 0),
(1901027, 1, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x3, 0x0, 0, 0, 100, 0, 0),
(965215, 0, 7, 0x800, 0x100040, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-965240, 0, 11, 0x3, 0x1000, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(288839, 0, 3, 0x20, 0x1000, 0x0, 0x20000, 0x1, 0x0, 0x0, 0x0, 0, 0, 100, 0, 1);
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (284690, 284794, 284979, 285068, 285729, 286316, 286325, 982670, 982875, 984376, 984380, 997031, 1588133, 1588604, 1588872, 1589742);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(284690, 0, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Fiery Bash: Shield Slam or Shield of Righteousness damage unleashes Fiery Bash'),
(284690, 0, 201, 'hit', 0, '72 29704 1100072', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Fiery Bash: a Shield Bash that lands unleashes Fiery Bash'),
(284794, 0, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Shield of the Emperor (284794): only Shield Slam and Shield of Righteousness damage can proc it'),
(284794, 1, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Shield of the Emperor (284794): only Shield Slam and Shield of Righteousness damage can proc it'),
(982670, 0, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Shield of the Emperor (982670): only Shield Slam and Shield of Righteousness damage can proc it'),
(982670, 1, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Shield of the Emperor (982670): only Shield Slam and Shield of Righteousness damage can proc it'),
(1588133, 0, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Shield of the Emperor (1588133): only Shield Slam and Shield of Righteousness damage can proc it'),
(284979, 0, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411', 100, 2000, '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281', '', '', '', '', 0, 0, 'WCME: Stormgarde (284979): listed shield strikes while Lightning Shield is up, once every 2 sec'),
(284979, 1, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411', 100, 2000, '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281', '', '', '', '', 0, 0, 'WCME: Stormgarde (284979): listed shield strikes while Lightning Shield is up, once every 2 sec'),
(982875, 0, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411 1464 1465 1466 8820 11604 11605 25241 25242 47474 47475 1101464 1101465 1101466 1101467 1108820 1111604 1111605 1125241 1125242', 100, 2000, '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281', '', '', '', '', 0, 0, 'WCME: Stormgarde (982875): listed shield strikes while Lightning Shield is up, once every 2 sec'),
(982875, 1, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411 1464 1465 1466 8820 11604 11605 25241 25242 47474 47475 1101464 1101465 1101466 1101467 1108820 1111604 1111605 1125241 1125242', 100, 2000, '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281', '', '', '', '', 0, 0, 'WCME: Stormgarde (982875): listed shield strikes while Lightning Shield is up, once every 2 sec'),
(1588604, 0, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411 1464 1465 1466 8820 11604 11605 25241 25242 47474 47475 1101464 1101465 1101466 1101467 1108820 1111604 1111605 1125241 1125242', 100, 2000, '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281', '', '', '', '', 0, 0, 'WCME: Stormgarde (1588604): listed shield strikes while Lightning Shield is up, once every 2 sec'),
(1588604, 1, 200, 'direct_damage', 0, '23922 23923 23924 23925 25258 30356 47487 47488 53600 61411 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488 1153600 1161411 1464 1465 1466 8820 11604 11605 25241 25242 47474 47475 1101464 1101465 1101466 1101467 1108820 1111604 1111605 1125241 1125242', 100, 2000, '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281', '', '', '', '', 0, 0, 'WCME: Stormgarde (1588604): listed shield strikes while Lightning Shield is up, once every 2 sec'),
(285068, 1, 200, 'critical_damage', 0, '2643 3044 3674 3675 14281 14282 14283 14284 14285 14286 14287 14288 14289 14290 19434 20900 20901 20902 20903 20904 25294 27019 27021 27065 27632 28751 30614 31623 34120 34490 34829 35401 36293 36609 36623 38370 38807 38861 41084 42671 44271 48871 49044 49045 49047 49048 49049 49050 49051 49052 51742 52718 53209 53301 53319 53320 53351 53352 54615 56298 56641 57306 57307 57308 57309 59243 60051 60052 60053 61005 61006 63668 63669 63670 63671 63672 103334 254235 284130 286270 286388 340012 800259 831623 834490 834491 856641 856642 901705 911705 954968 954969 954970 954971 965696 982140 982166 982177 982183 982184 982187 992814 1102643 1103044 1103674 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1114288 1114289 1114290 1119434 1120900 1120901 1120902 1120903 1120904 1125294 1127019 1127021 1127065 1127632 1128751 1130614 1131623 1134490 1134829 1135401 1136293 1136609 1136623 1138370 1138807 1138861 1141084 1142671 1144271 1148871 1149044 1149045 1149047 1149048 1149049 1149050 1151742 1152718 1153209 1153301 1153351 1153352 1154615 1156298 1156641 1156644 1156645 1156646 1156647 1159243 1160051 1160052 1160053 1161005 1161006 1163668 1163669 1163670 1163671 1163672 1203674 1219434 1234490 1253209 1253301 1398248 1449548 1469434 1470900 1470901 1470902 1470903 1470904 1477065 1499049 1499050 1590876', 100, 0, '', '63468', '', '', '983038 983039 983040', 0, 0, 'WCME: Blood Hunting: hunter crits on a target with your Piercing Shots cut a random cooldown (second effect, file 253)'),
(1588872, 0, 200, 'critical_damage', 0, '2643 3044 3674 3675 14281 14282 14283 14284 14285 14286 14287 14288 14289 14290 19434 20900 20901 20902 20903 20904 25294 27019 27021 27065 27632 28751 30614 31623 34120 34490 34829 35401 36293 36609 36623 38370 38807 38861 41084 42671 44271 48871 49044 49045 49047 49048 49049 49050 49051 49052 51742 52718 53209 53301 53319 53320 53351 53352 54615 56298 56641 57306 57307 57308 57309 59243 60051 60052 60053 61005 61006 63668 63669 63670 63671 63672 103334 254235 284130 286270 286388 340012 800259 831623 834490 834491 856641 856642 901705 911705 954968 954969 954970 954971 965696 982140 982166 982177 982183 982184 982187 992814 1102643 1103044 1103674 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1114288 1114289 1114290 1119434 1120900 1120901 1120902 1120903 1120904 1125294 1127019 1127021 1127065 1127632 1128751 1130614 1131623 1134490 1134829 1135401 1136293 1136609 1136623 1138370 1138807 1138861 1141084 1142671 1144271 1148871 1149044 1149045 1149047 1149048 1149049 1149050 1151742 1152718 1153209 1153301 1153351 1153352 1154615 1156298 1156641 1156644 1156645 1156646 1156647 1159243 1160051 1160052 1160053 1161005 1161006 1163668 1163669 1163670 1163671 1163672 1203674 1219434 1234490 1253209 1253301 1398248 1449548 1469434 1470900 1470901 1470902 1470903 1470904 1477065 1499049 1499050 1590876', 100, 0, '', '63468', '', '', '983038 983039 983040', 0, 0, 'WCME: Blood Hunting (1588872): hunter crits on a target with your Piercing Shots cut a random cooldown'),
(1589742, 0, 200, 'critical_heal', 10, '', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Second Sunrise (1589742): direct Nature or Holy critical heals cut Light of Dawn'),
(997031, 0, 200, 'cast', 0, '47540 47549 53005 53006 53007 302000 302001 302002 302003 1147540 1153005 1153006 1153007', 100, 6000, '', '', '', '', '', 0, 0, 'WCME: Prayers of the Penitent (997031): casting Penance grants the buff, once every 6 sec'),
(285729, 0, 200, 'cast', 0, '331 332 547 913 939 959 8005 10395 10396 25357 25391 25396 49272 49273 1100331 1100332 1100547 1100913 1100939 1100959 1108005 1110395 1110396 1125357 1125391 1125396 1149272 1149273', 100, 0, '', '', 'stacks:285729>=3', '', '285730', 0, 0, 'WCME: Growing Earth: a Healing Wave at 3 stacks heals over time and boosts Lifebloom and Rejuvenation on the target'),
(286316, 0, 200, 'cast', 0, '139 6074 6075 6076 6077 6078 10927 10928 10929 25221 25222 25315 48067 48068 1100139 1106074 1106075 1106076 1106077 1106078 1110927 1110928 1110929 1125221 1125222 1125315 1148067 1148068 774 1058 1430 2090 2091 3627 8910 9839 9840 9841 25299 26981 26982 48440 48441 64801 1100774 1101058 1101430 1102090 1102091 1103627 1108910 1109839 1109840 1109841 1125299 1126981 1126982 1148440 1148441 1164801 61295 61299 61300 61301 61310 300910 300911 300912 300913 300914 1161295 1161299 1161300 1161301', 100, 0, '', '', 'target_stacks:286320<1', '', '286320', 0, 0, 'WCME: Tidewaters (286316): Renew, Rejuvenation or Riptide marks the ally for 8 sec'),
(286316, 1, 200, 'cast', 0, '139 6074 6075 6076 6077 6078 10927 10928 10929 25221 25222 25315 48067 48068 1100139 1106074 1106075 1106076 1106077 1106078 1110927 1110928 1110929 1125221 1125222 1125315 1148067 1148068 774 1058 1430 2090 2091 3627 8910 9839 9840 9841 25299 26981 26982 48440 48441 64801 1100774 1101058 1101430 1102090 1102091 1103627 1108910 1109839 1109840 1109841 1125299 1126981 1126982 1148440 1148441 1164801 61295 61299 61300 61301 61310 300910 300911 300912 300913 300914 1161295 1161299 1161300 1161301', 100, 0, '', '', 'target_stacks:286320<1', '', '286317', 0, 0, 'WCME: Tidewaters (286316): Renew, Rejuvenation or Riptide on an unmarked ally grants a stack'),
(984376, 0, 200, 'cast', 0, '139 6074 6075 6076 6077 6078 10927 10928 10929 25221 25222 25315 48067 48068 1100139 1106074 1106075 1106076 1106077 1106078 1110927 1110928 1110929 1125221 1125222 1125315 1148067 1148068 774 1058 1430 2090 2091 3627 8910 9839 9840 9841 25299 26981 26982 48440 48441 64801 1100774 1101058 1101430 1102090 1102091 1103627 1108910 1109839 1109840 1109841 1125299 1126981 1126982 1148440 1148441 1164801 61295 61299 61300 61301 61310 300910 300911 300912 300913 300914 1161295 1161299 1161300 1161301', 100, 0, '', '', 'target_stacks:984402<1', '', '984402', 0, 0, 'WCME: Tidewaters (984376): Renew, Rejuvenation or Riptide marks the ally for 8 sec'),
(984376, 1, 200, 'cast', 0, '139 6074 6075 6076 6077 6078 10927 10928 10929 25221 25222 25315 48067 48068 1100139 1106074 1106075 1106076 1106077 1106078 1110927 1110928 1110929 1125221 1125222 1125315 1148067 1148068 774 1058 1430 2090 2091 3627 8910 9839 9840 9841 25299 26981 26982 48440 48441 64801 1100774 1101058 1101430 1102090 1102091 1103627 1108910 1109839 1109840 1109841 1125299 1126981 1126982 1148440 1148441 1164801 61295 61299 61300 61301 61310 300910 300911 300912 300913 300914 1161295 1161299 1161300 1161301', 100, 0, '', '', 'target_stacks:984402<1', '', '984377', 0, 0, 'WCME: Tidewaters (984376): Renew, Rejuvenation or Riptide on an unmarked ally grants a stack'),
(286325, 0, 200, 'damage', 0, '51675 51677 1151675 1151677', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Ethereal Echostrike: only Unfair Advantage damage resets Riposte'),
(984380, 0, 200, 'damage', 0, '51675 51677 1151675 1151677', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Ethereal Echostrike (984380): only Unfair Advantage damage resets Riposte and grants the buff'),
(984380, 1, 200, 'damage', 0, '51675 51677 1151675 1151677', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Ethereal Echostrike (984380): only Unfair Advantage damage resets Riposte and grants the buff');
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (285822, 285825, 285826, 285827, 285828) AND `spell_effect` = 285824 AND `type` = 1;
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (286327) AND `spell_effect` = 286328 AND `type` = 0;
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (1590499, 1590501, 1590502, 1590503, 1590504) AND `spell_effect` = 1590500 AND `type` = 1;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(285822, 285824, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(285825, 285824, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(285826, 285824, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(285827, 285824, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(285828, 285824, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(1590499, 1590500, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(1590501, 1590500, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(1590502, 1590500, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(1590503, 1590500, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(1590504, 1590500, 1, 'WCME: Veil of Shadows applies Corrupting Shadows'),
(286327, 286328, 0, 'WCME: Ethereal Echostrike grants its Riposte buff with the Riposte reset');
DELETE FROM `spell_bonus_data` WHERE `entry` IN (284689, 1587892, 285037, 286434, 286435, 286436, 286437, 286438, 286439, 286440, 286441, 982966, 983152, 983153, 983154, 983155, 983156, 983157, 983158, 1588796, 285079, 1588917, 285276, 1589446, 285822, 285825, 285826, 285827, 285828, 1590499, 1590501, 1590502, 1590503, 1590504, 901020, 901021, 901022, 901023);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(284689, 0.2125, 0.053125, 0.2125, 0.053125, 'WCME: Fiery Bash (tooltip: 21.25% SP and AP, burn 5.3125% SP and AP)'),
(1587892, 0.2, 0.05, 0.2, 0.05, 'WCME: Fiery Bash (tooltip: 20% SP and AP, burn 5% SP and AP)'),
(285037, 0.12, 0, 0.12, 0, 'WCME: Piercing Cleaver (tooltip: 12% SP and AP)'),
(286434, 0.12, 0, 0.12, 0, 'WCME: Piercing Cleaver (tooltip: 12% SP and AP)'),
(286435, 0.12, 0, 0.12, 0, 'WCME: Piercing Cleaver (tooltip: 12% SP and AP)'),
(286436, 0.12, 0, 0.12, 0, 'WCME: Piercing Cleaver (tooltip: 12% SP and AP)'),
(286437, 0.12, 0, 0.12, 0, 'WCME: Piercing Cleaver (tooltip: 12% SP and AP)'),
(286438, 0.12, 0, 0.12, 0, 'WCME: Piercing Cleaver (tooltip: 12% SP and AP)'),
(286439, 0.12, 0, 0.12, 0, 'WCME: Piercing Cleaver (tooltip: 12% SP and AP)'),
(286440, 0.12, 0, 0.12, 0, 'WCME: Piercing Cleaver (tooltip: 12% SP and AP)'),
(286441, 0.12, 0, 0.12, 0, 'WCME: Piercing Cleaver (tooltip: 12% SP and AP)'),
(982966, 0.5, 0, 0.5, 0, 'WCME: Piercing Cleaver (tooltip: 50% SP and AP)'),
(983152, 0.5, 0, 0.5, 0, 'WCME: Piercing Cleaver (tooltip: 50% SP and AP)'),
(983153, 0.5, 0, 0.5, 0, 'WCME: Piercing Cleaver (tooltip: 50% SP and AP)'),
(983154, 0.5, 0, 0.5, 0, 'WCME: Piercing Cleaver (tooltip: 50% SP and AP)'),
(983155, 0.5, 0, 0.5, 0, 'WCME: Piercing Cleaver (tooltip: 50% SP and AP)'),
(983156, 0.5, 0, 0.5, 0, 'WCME: Piercing Cleaver (tooltip: 50% SP and AP)'),
(983157, 0.5, 0, 0.5, 0, 'WCME: Piercing Cleaver (tooltip: 50% SP and AP)'),
(983158, 0.5, 0, 0.5, 0, 'WCME: Piercing Cleaver (tooltip: 50% SP and AP)'),
(1588796, 0.5, 0, 0.5, 0, 'WCME: Piercing Cleaver (tooltip: 50% SP and AP)'),
(285079, 0.16, 0, 0.104, 0, 'WCME: Explosive Entrance (tooltip: 16% SP, 10.4% AP)'),
(1588917, 0.16, 0, 0.104, 0, 'WCME: Explosive Entrance (tooltip: 16% SP, 10.4% AP)'),
(285276, 0.25, 0, 0.25, 0, 'WCME: Dreadnaught (tooltip: 25% SP and AP)'),
(1589446, 0.25, 0, 0.25, 0, 'WCME: Dreadnaught (tooltip: 25% SP and AP)'),
(285822, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(285825, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(285826, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(285827, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(285828, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(1590499, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(1590501, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(1590502, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(1590503, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(1590504, 0, 0.11, 0, 0.0715, 'WCME: Veil of Shadows (tooltip: 11% SP, 7.15% AP per tick)'),
(901020, 0, 0, 0, 0.026, 'WCME: Bloodbath ranks 2-5: total bleed before division across ticks, as rank 1'),
(901021, 0, 0, 0, 0.026, 'WCME: Bloodbath ranks 2-5: total bleed before division across ticks, as rank 1'),
(901022, 0, 0, 0, 0.026, 'WCME: Bloodbath ranks 2-5: total bleed before division across ticks, as rank 1'),
(901023, 0, 0, 0, 0.026, 'WCME: Bloodbath ranks 2-5: total bleed before division across ticks, as rank 1');
-- Improved Consecration's burst (410003) causes 40% more threat (James, 7 Dec: the text names extra threat with no number),
-- only where the core has no row of its own.
CREATE TEMPORARY TABLE `wcme_new_threat` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `flatMod` INT, `pctMod` FLOAT NOT NULL,
    `apPctMod` FLOAT NOT NULL);
INSERT INTO `wcme_new_threat` VALUES (410003, 0, 1.4, 0);
DELETE FROM `wcme_new_threat` WHERE `entry` IN (SELECT `entry` FROM `spell_threat`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_threat', `entry` FROM `wcme_new_threat`;
INSERT IGNORE INTO `spell_threat` SELECT * FROM `wcme_new_threat`;
DROP TEMPORARY TABLE `wcme_new_threat`;
