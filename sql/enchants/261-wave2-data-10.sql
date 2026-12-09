-- Fix wave 2, data batch 10 (9 Dec 2026): linked spells, aura links, pet auras, companions, one proc row, spell-affect rows, cast
-- conditions and attack power coefficients for 25 talents and abilities the audit found broken or half working. Data only: every table
-- here is read at server start (no build), except the spell-affect rows, which the build with the spell-affect loader reads. Rebuilt
-- and new spell rows are in file 262. Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's
-- migrations; the triage notes were only a start. Entries 9 and 21 need no change; 13, 15, 18 and 22 are skipped (not data).
--  1. Totem Master: Fire (281999): the world server's hook that gives the Fire totem 15% of your health looks for the enchant's aura
--     81445, which the talent never had. The talent now holds a hidden helper (1181445, file 262) that carries only that health
--     effect and none of the enchant's modifiers (linking the enchant itself would double the mana cost and Magma duration changes).
--     The lookup for 81445 also finds the helper. Not covered: the Reborn twin 1581586 already has its own hook.
--  2. Unstoppable Force (283222): the Slam hook looks for the enchant's aura 911167, which is an identical empty aura, so the talent
--     holds it while it is learned (type 2 link, no doubling).
--  3. High Winds (283355): same pattern, the Cyclone hook looks for 954126 (identical empty aura).
--  4. Void Teleportation (283417): same pattern, the Void Shift hook looks for 954626.
--  5. Timed Charge (283434): same pattern, the Alter Time hook looks for 954636.
--     (2-5: an enchant copy of the same spell id is covered too. The class-restricted enchant copies 1583897, 1584318, 1584524 and
--     1584586 keep their own, unhooked state; no Hero can roll them.)
--  6. Inferno (284833): the talent now holds the twin enchant 1588250, which the core scripts (20% chance of an extra Hellfire
--     explosion for half the damage). That twin's rule listed only the CoA Hellfire damage ids, so a second rule adds the stock
--     ones (this also fixes the stock enchant 81145, which file 003 already links to the twin).
--  7. Hammerstorm (285444-285458): Hammer of Wrath now works on any target while the ability is up (file 262). The ability still needs
--     the stock Righteous Fury form; the CoA Righteous Fury has no form and cannot cast it (not data). The other "Hammerstorm"
--     (1589810) is a different design and is left alone.
--  8. Quick Draw (285612, 286042-286048): the hidden passive 285610 that restores a charge when you cast Mongoose Bite or
--     Counterattack was never given to anyone. Each rank now holds it (companion rows, build with the companion code) and its proc
--     row fires on casts of those two abilities (every rank and CoA copy; the class flags are unique to them, Raptor Strike shares
--     only the first one and is excluded). The enchant twin 997010 (another ability with the same tooltip) is not covered.
--  9. Defensive Mindset (101436): no change. Nothing in the data or the core ever applies the stance-exit debuff 800071, so the talent's
--     text (leaving Defensive Stance no longer applies it) is already true.
-- 10. Swift Shadows (272814): its cooldown reset needs a Shadow Mark on the target, which only the legendary Assuaging Shadows enchant
--     (965334) applied. The talent Assuaging Shadows (272809) releases its Shadow Nova through a rule that casts 272810, so that cast
--     now also applies the mark (cast link). This goes beyond the talent's own text; it is the only way the two talents work
--     together. Marks carry the 5 charges of the spell (players get 3 from the enchant's script); the talent's script does not spend
--     them, so the mark lasts its 8 sec.
-- 11. Blurred Blade (277030, rank 2): rank 2 now applies the parry follow-up and damage-taken companion rank 1 already applies.
-- 12. Sniper (281475): the stand-still script is bound to the enchant's aura 81166 and tests that id; the talent holds that aura.
-- 13. Demonic Circle: Summon (48018): skipped. The Teleport half is a separate spell that nothing teaches; the teach table works for
--     Mystic Enchants only and the ability is not one (a spell_learn_spell row is not covered by the reset).
-- 14. Master Demonologist (23785 and ranks): Enslaved Demons (any pet that is not one of the five families) get the 92629-92633
--     damage and damage taken auras, like the CoA copies already have in the core. These ranks also give the same aura to every
--     other pet of yours (hunter pets, elementals); the table cannot name only enslaved demons. The core rows of these five spells
--     are put back by 000-reset (the reset removes every row of an owned spell).
-- 15. Blessed Hands (53660/53661/853661): skipped. The capstone (healing done to the Hand target) is not in the companions
--     853662-853665; those are an unrelated mana cost and cooldown design. A per-target healing bonus needs code.
-- 16. Improved Icy Touch (49175, 50031, 51456): Frost Fever (55095) never carried its slow (a separate spell, 55139, which the talent
--     modifies). The disease now applies and removes it with itself. The CoA Frost Fever (1155095) has the slow built in.
-- 17. Perforating Shots (853236-853238): the tooltip requires the Strength stat (300035). The armor-piercing spells the core script
--     casts (853239-853241) are now cast only for a caster with that aura or Path of Strength (84864), the way file 144 gates Careful
--     Aim. Hunters on the Agility path lose the effect, as the tooltip says.
-- 18. Enslave Demon (890): skipped, same reason as 13.
-- 19. Summoner's Armor (701521): the armor's two marker effects now hand the pet a new aura (701531, file 262) with the same
--     numbers: critical strike chance with spells and abilities, and spell damage done. The Reborn copy has its own row.
-- 20. Threatening Presence (901227): the damage reduction its text states now exists (file 262). The enchant copy follows.
-- 21. Twilight Shieldtoss (289130-289136): no change. Neither this tooltip nor the Cultist copy's mentions a slow; the slow is a
--     Cultist class mechanic in the core, so adding it would invent a bonus.
-- 22. Mending Tide (272657): skipped. Mending Chains must only follow heals of the Mending Tide aura, and the one-target limit is not
--     a data setting; the proc tables cannot tell those heals from any other.
-- 23. Arcane Shelling (274593): the buff had a mage class mask, so Aimed Shot was never boosted. The buff has no class mask now and
--     names Arcane Barrage and Aimed Shot (every rank and CoA copy) in the spell-affect table, so one buff with its three stacks does both.
-- 24. Fel Core (276068): Chaos Bolt's boost (276071) is now held while any Molten Core buff of yours is up (aura link, every Molten
--     Core buff of the stock and CoA ranks); Fel Core's proc chance bonus now reaches rank 3 of Molten Core and the CoA ranks too
--     (spell-affect rows).
-- 25. Entropy (277900, 277913-277915): the shadow haste and critical buff 277902 is cast with the ability, and the damage gets the
--     attack power (0.338) and spell power (0.52) shares the text gives.
-- Safe to run again: 000-reset removes every owned spell_proc, spell_bonus_data and spell_pet_auras row, the owned aura link, the
-- emptied companion and spell-affect tables, every WCME: link, rule and condition. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 285610),
('spell_bonus_data', 277900),
('spell_bonus_data', 277913),
('spell_bonus_data', 277914),
('spell_bonus_data', 277915),
('spell_pet_auras', 23785),
('spell_pet_auras', 23822),
('spell_pet_auras', 23823),
('spell_pet_auras', 23824),
('spell_pet_auras', 23825),
('spell_pet_auras', 701521),
('aura_link', 276068);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (281999, 283222, 283355, 283417, 283434, 284833, 272810, 277030, 281475, 55095, 277900, 277913, 277914, 277915);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(281999, 1181445, 2, 'WCME: Totem Master: Fire talent holds the health-only helper the Fire totem hook looks for'),
(283222, 911167, 2, 'WCME: Unstoppable Force talent holds the enchant aura the Slam hook looks for'),
(283355, 954126, 2, 'WCME: High Winds talent holds the enchant aura the Cyclone hook looks for'),
(283417, 954626, 2, 'WCME: Void Teleportation talent holds the enchant aura the Void Shift hook looks for'),
(283434, 954636, 2, 'WCME: Timed Charge talent holds the enchant aura the Alter Time hook looks for'),
(284833, 1588250, 2, 'WCME: Inferno talent holds the scripted twin enchant'),
(272810, 832713, 0, 'WCME: Assuaging Shadows talent: its Shadow Nova also puts Shadow Mark on nearby enemies (Swift Shadows)'),
(277030, 277043, 2, 'WCME: Blurred Blade rank 2 applies its parry follow-up and damage-taken companion'),
(281475, 81166, 2, 'WCME: Sniper talent holds the enchant aura the stand-still script is bound to'),
(55095, 55139, 2, 'WCME: Frost Fever applies its attack speed slow (Improved Icy Touch)'),
(277900, 277902, 0, 'WCME: Entropy rank 1 grants its haste and Shadow critical buff'),
(277913, 277902, 0, 'WCME: Entropy rank 2 grants its haste and Shadow critical buff'),
(277914, 277902, 0, 'WCME: Entropy rank 3 grants its haste and Shadow critical buff'),
(277915, 277902, 0, 'WCME: Entropy rank 4 grants its haste and Shadow critical buff');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 1588250 AND `rule` = 1;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(1588250, 0, 1, 'damage', 0, '5857 11681 11682 27214 30860 47822', 20, 0, '', '', '', '', '1588255', 50, 0, 'WCME: Inferno: stock Hellfire hits also have the 20% chance of an extra explosion for 50% of the damage');

DELETE FROM `wcme_spell_companion` WHERE `passive_spell` = 285610;
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(285612, 285610, 0, 'Quick Draw rank 1: casting Mongoose Bite or Counterattack restores a charge'),
(286042, 285610, 0, 'Quick Draw rank 2: casting Mongoose Bite or Counterattack restores a charge'),
(286043, 285610, 0, 'Quick Draw rank 3: casting Mongoose Bite or Counterattack restores a charge'),
(286044, 285610, 0, 'Quick Draw rank 4: casting Mongoose Bite or Counterattack restores a charge'),
(286045, 285610, 0, 'Quick Draw rank 5: casting Mongoose Bite or Counterattack restores a charge'),
(286046, 285610, 0, 'Quick Draw rank 6: casting Mongoose Bite or Counterattack restores a charge'),
(286047, 285610, 0, 'Quick Draw rank 7: casting Mongoose Bite or Counterattack restores a charge'),
(286048, 285610, 0, 'Quick Draw rank 8: casting Mongoose Bite or Counterattack restores a charge');

DELETE FROM `spell_proc` WHERE `SpellId` IN (285610);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(285610, 0, 9, 0x0, 0x80000, 0x2000000, 0x10, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `spell_pet_auras` WHERE `spell` IN (23785, 23822, 23823, 23824, 23825, 701521) AND `pet` = 0;
INSERT INTO `spell_pet_auras` (`spell`, `effectId`, `pet`, `aura`) VALUES
(23785, 0, 0, 92629),
(23822, 0, 0, 92630),
(23823, 0, 0, 92631),
(23824, 0, 0, 92632),
(23825, 0, 0, 92633),
(701521, 0, 0, 701531);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` IN (853239, 853240, 853241) AND `Comment` LIKE 'WCME:%';
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
  `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
  `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 853239, 0, 0, 1, 0, 300035, 0, 0, 0, 0, 0, '', 'WCME: Perforating Shots armor piercing only with the Strength stat'),
(17, 0, 853239, 0, 1, 1, 0, 84864, 0, 0, 0, 0, 0, '', 'WCME: Perforating Shots armor piercing only on the Strength path'),
(17, 0, 853240, 0, 0, 1, 0, 300035, 0, 0, 0, 0, 0, '', 'WCME: Perforating Shots armor piercing only with the Strength stat'),
(17, 0, 853240, 0, 1, 1, 0, 84864, 0, 0, 0, 0, 0, '', 'WCME: Perforating Shots armor piercing only on the Strength path'),
(17, 0, 853241, 0, 0, 1, 0, 300035, 0, 0, 0, 0, 0, '', 'WCME: Perforating Shots armor piercing only with the Strength stat'),
(17, 0, 853241, 0, 1, 1, 0, 84864, 0, 0, 0, 0, 0, '', 'WCME: Perforating Shots armor piercing only on the Strength path');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` IN (276068);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(276068, '47383 71162 71165 1147383 1171162 1171165', 276071, 'WCME: Fel Core: Chaos Bolt boost while a Molten Core buff is up');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 960200 AND 960243;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(960200, 274589, 44425),
(960201, 274589, 44495),
(960202, 274589, 44496),
(960203, 274589, 44780),
(960204, 274589, 44781),
(960205, 274589, 1144425),
(960206, 274589, 1144780),
(960207, 274589, 1144781),
(960208, 274589, 19434),
(960209, 274589, 20900),
(960210, 274589, 20901),
(960211, 274589, 20902),
(960212, 274589, 20903),
(960213, 274589, 20904),
(960214, 274589, 27065),
(960215, 274589, 49049),
(960216, 274589, 49050),
(960217, 274589, 1119434),
(960218, 274589, 1120900),
(960219, 274589, 1120901),
(960220, 274589, 1120902),
(960221, 274589, 1120903),
(960222, 274589, 1120904),
(960223, 274589, 1127065),
(960224, 274589, 1149049),
(960225, 274589, 1149050),
(960226, 274589, 1398248),
(960227, 274589, 1469434),
(960228, 274589, 1470900),
(960229, 274589, 1470901),
(960230, 274589, 1470902),
(960231, 274589, 1470903),
(960232, 274589, 1470904),
(960233, 274589, 1477065),
(960234, 274589, 1499049),
(960235, 274589, 1499050),
(960240, 276078, 47247),
(960241, 276078, 1147245),
(960242, 276078, 1147246),
(960243, 276078, 1147247);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (277900, 277913, 277914, 277915);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(277900, 0.52, 0, 0.338, 0, 'WCME: Entropy rank 1 (tooltip: 0.338 AP, 0.52 SP)'),
(277913, 0.52, 0, 0.338, 0, 'WCME: Entropy rank 2 (tooltip: 0.338 AP, 0.52 SP)'),
(277914, 0.52, 0, 0.338, 0, 'WCME: Entropy rank 3 (tooltip: 0.338 AP, 0.52 SP)'),
(277915, 0.52, 0, 0.338, 0, 'WCME: Entropy rank 4 (tooltip: 0.338 AP, 0.52 SP)');
