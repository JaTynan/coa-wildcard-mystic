-- Fix wave 2, data batch 12 (9 Dec 2026): linked spells, aura links, proc rows, companions and spell-affect rows for 23 talents and
-- abilities the audit found broken or half working (the last DATA-LINK entries and three carry-overs). Data only: every table here is
-- read at server start (no build), except the spell-affect rows, which the build with the spell-affect loader reads. New and rebuilt
-- spell rows are in file 268. Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's
-- migrations; the triage notes were only a start. Entries 41097 and 41921 and 40657 need no change here; 40720 and 41506 are done
-- with their own helpers, not by linking the shared Dark Apotheosis helper.
--  1. Holy Water Tonic (289266): the damage buff against Undead and Demons (289267) is now cast with it (file 268 removes its creature
--     type limit, which only fits the stun).
--  2. Hand of Protection (1022): holds the silence and interrupt immunity (1023) and the stun removal (1024) on its target.
--     Not covered: the Reborn copies 1101022, 1105599, 1110278.
--  3. Holy Wrath (2812-48817, all 8 ranks): casts the stun helper 965672 (no damage of its own, Undead and Demons only).
--  4. Molten Shields (11094, 13043): each rank holds a cooldown cut on Shadow Ward (file 268; named targets, Shadow Ward ranks and copies only).
--     Not covered: the Reborn copies 1111094, 1113043 and the enchant ranks.
--  5. Improved Revenge (12797, 12799): each rank holds its Devastate follow-up. Not covered: Reborn 1112797, 1112799.
--  6. Camouflage (13975, 14062, 14063): each rank holds a Prowl copy of the speed and cooldown cuts (file 268).
--  7. Improved Ghost Wolf (16262-16288): Ghost Wolf (2645) holds its damage reduction helper 2646, which the talent's modifier raises.
--     Not covered: the Reborn Ghost Wolf 1102645.
--  8. Insect Swarm (all 8 ranks): hold the hit chance reduction (file 268 copy without its own length). Reborn ranks carry it already.
--  9. Improved Aspect of the Monkey and Aspect of the Dragonhawk (61864): rank 2 now holds the dodge helper 61848 (ranks 1 and 3 had it).
--     Not done: Savage Blade shares the talent's class flag and still gains weapon damage. Not covered: Reborn 1161846, 1161847.
-- 10. Elemental Warding (28996-28998): the pet aura 828996 holds the threat helper 828997 (file 268), which the talent's modifier raises.
-- 11. Demonic Aegis (30143-30145): while Dark Apotheosis is up, each rank holds the armour effect of the form helper (a copy, 1190012).
-- 12. Sanctified Retribution (31869): holds the party damage aura 731869. Not done: rank 2 (831869) and the Reborn copy 1131869.
-- 13. Firestarter (44442, 44443): the Flamestrike buff 54741 holds the damage bonus 854741 (file 268 gives it no length of its own).
-- 14. Strength of Arms (46865, 46866): both ranks hold the rank 1 follow-up their tooltips quote; the proc rows are generated from the spell data.
--     Not covered: Reborn 1146865, 1146866.
-- 15. Primal Precision (48410, rank 2): holds the cooldown capstone 48413 with a proc row on finishing moves (Rip, Ferocious Bite, Maim,
--     Savage Roar); the cooldown cut helper 48414 loses the cut on a spell the tooltip does not name (file 268).
-- 16. Shadow Dance (51713): also holds a Druid copy of its stealth-limit effect for Pounce and Ravage. Not covered: Reborn 1151713.
-- 17. Heavy Arms (285377): holds the 1 second lockout cutter for Bloodthirst and Whirlwind (285378) and for Counterattack and Mongoose
--     Bite (a Hunter copy, 1190020), each with a proc row on hitting with them.
-- 18. Starburst (284221-284232): every rank now holds the extension passive 284219 (damaging casts) and the ramp passive 284218 (its own
--     ticks), each with a proc row; each channel starts without the previous ramp and uses up the stored extension. The ramp's modifier is repaired in file 268.
--     Not covered: the twin 979139.
-- 19. Demon Hide (915929-915931): while Dark Apotheosis is up, each rank holds the health effect of the form helper (a copy, 1190011).
-- Safe to run again: 000-reset removes every owned spell_proc row and aura link, the emptied companion and spell-affect tables, and every
-- WCME: link. No core row is replaced. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 284218),
('spell_proc', 284219),
('spell_proc', 285378),
('spell_proc', 1190020),
('spell_proc', 48413),
('aura_link', 915929),
('aura_link', 915930),
('aura_link', 915931),
('aura_link', 30143),
('aura_link', 30144),
('aura_link', 30145);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (1022, 2645, 2812, 2813, 2814, 2815, 5570, 5571, 10318, 11094, 12797, 12799, 13043, 13975, 14062, 14063, 24974, 24975, 24976, 24977, 27013, 27139, 31869, 46865, 46866, 48410, 48468, 48816, 48817, 51713, 54741, 61864, 284221, 284224, 284225, 284226, 284227, 284228, 284229, 284230, 284231, 284232, 285377, 289266, 828996);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(289266, 289267, 0, 'WCME: Holy Water Tonic also gives its damage buff against Undead and Demons'),
(1022, 1023, 2, 'WCME: Hand of Protection holds its silence and interrupt immunity'),
(1022, 1024, 2, 'WCME: Hand of Protection removes stuns on use'),
(2812, 965672, 0, 'WCME: Holy Wrath stuns Undead and Demons around you'),
(2813, 965672, 0, 'WCME: Holy Wrath stuns Undead and Demons around you'),
(2814, 965672, 0, 'WCME: Holy Wrath stuns Undead and Demons around you'),
(2815, 965672, 0, 'WCME: Holy Wrath stuns Undead and Demons around you'),
(10318, 965672, 0, 'WCME: Holy Wrath stuns Undead and Demons around you'),
(27139, 965672, 0, 'WCME: Holy Wrath stuns Undead and Demons around you'),
(48816, 965672, 0, 'WCME: Holy Wrath stuns Undead and Demons around you'),
(48817, 965672, 0, 'WCME: Holy Wrath stuns Undead and Demons around you'),
(12797, 965846, 2, 'WCME: Improved Revenge rank 1 holds its Devastate follow-up'),
(12799, 965847, 2, 'WCME: Improved Revenge rank 2 holds its Devastate follow-up'),
(2645, 2646, 2, 'WCME: Ghost Wolf holds its damage reduction (Improved Ghost Wolf modifies it)'),
(5570, 1190013, 2, 'WCME: Insect Swarm holds its hit chance reduction'),
(5571, 1190013, 2, 'WCME: Insect Swarm holds its hit chance reduction'),
(24974, 1190013, 2, 'WCME: Insect Swarm holds its hit chance reduction'),
(24975, 1190013, 2, 'WCME: Insect Swarm holds its hit chance reduction'),
(24976, 1190013, 2, 'WCME: Insect Swarm holds its hit chance reduction'),
(24977, 1190013, 2, 'WCME: Insect Swarm holds its hit chance reduction'),
(27013, 1190013, 2, 'WCME: Insect Swarm holds its hit chance reduction'),
(48468, 1190013, 2, 'WCME: Insect Swarm holds its hit chance reduction'),
(61864, 61848, 2, 'WCME: Aspect of the Dragonhawk rank 2 holds its dodge helper'),
(828996, 828997, 2, 'WCME: Elemental Warding holds the threat helper on the pet'),
(31869, 731869, 2, 'WCME: Sanctified Retribution holds its party damage aura'),
(54741, 854741, 2, 'WCME: Firestarter buff holds its Flamestrike damage bonus'),
(46865, 965689, 2, 'WCME: Strength of Arms rank 1 holds its Mortal Strike follow-up'),
(46866, 965689, 2, 'WCME: Strength of Arms rank 2 holds the same follow-up as rank 1 (its tooltip quotes rank 1)'),
(48410, 48413, 2, 'WCME: Primal Precision rank 2 holds its cooldown capstone'),
(51713, 1190017, 2, 'WCME: Shadow Dance also lifts the stealth limit on Pounce and Ravage'),
(13975, 1190014, 2, 'WCME: Camouflage holds its Prowl half'),
(14062, 1190015, 2, 'WCME: Camouflage holds its Prowl half'),
(14063, 1190016, 2, 'WCME: Camouflage holds its Prowl half'),
(11094, 1190018, 2, 'WCME: Molten Shields rank 1 holds its Shadow Ward cooldown cut'),
(13043, 1190019, 2, 'WCME: Molten Shields rank 2 holds its Shadow Ward cooldown cut'),
(285377, 285378, 2, 'WCME: Heavy Arms holds the lockout cutter for Warrior abilities'),
(285377, 1190020, 2, 'WCME: Heavy Arms holds the lockout cutter for Hunter abilities'),
(284221, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284221, -284220, 0, 'WCME: Starburst uses up its stored extension'),
(284224, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284224, -284220, 0, 'WCME: Starburst uses up its stored extension'),
(284225, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284225, -284220, 0, 'WCME: Starburst uses up its stored extension'),
(284226, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284226, -284220, 0, 'WCME: Starburst uses up its stored extension'),
(284227, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284227, -284220, 0, 'WCME: Starburst uses up its stored extension'),
(284228, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284228, -284220, 0, 'WCME: Starburst uses up its stored extension'),
(284229, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284229, -284220, 0, 'WCME: Starburst uses up its stored extension'),
(284230, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284230, -284220, 0, 'WCME: Starburst uses up its stored extension'),
(284231, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284231, -284220, 0, 'WCME: Starburst uses up its stored extension'),
(284232, -284217, 0, 'WCME: Starburst starts each channel without the previous ramp'),
(284232, -284220, 0, 'WCME: Starburst uses up its stored extension');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` IN (915929, 915930, 915931, 30143, 30144, 30145);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(915929, '275585', 1190011, 'WCME: Demon Hide rank 1: health bonus while Dark Apotheosis is up'),
(915930, '275585', 1190011, 'WCME: Demon Hide rank 2: health bonus while Dark Apotheosis is up'),
(915931, '275585', 1190011, 'WCME: Demon Hide rank 3: health bonus while Dark Apotheosis is up'),
(30143, '275585', 1190012, 'WCME: Demonic Aegis rank 1: armour bonus while Dark Apotheosis is up'),
(30144, '275585', 1190012, 'WCME: Demonic Aegis rank 2: armour bonus while Dark Apotheosis is up'),
(30145, '275585', 1190012, 'WCME: Demonic Aegis rank 3: armour bonus while Dark Apotheosis is up');

DELETE FROM `spell_proc` WHERE `SpellId` IN (284218, 284219, 285378, 1190020, 48413);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(284218, 0, 3, 0x1000, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 250, 0),
(284219, 0, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 100, 0),
(285378, 0, 4, 0x0, 0x404, 0x0, 0x10, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(1190020, 0, 9, 0x0, 0x80000, 0x2000000, 0x10, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(48413, 0, 7, 0x800000, 0x10000080, 0x0, 0x1410, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `wcme_spell_companion` WHERE `passive_spell` IN (284218, 284219);
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(284221, 284218, 0, 'Starburst rank 1: ramp per tick'),
(284221, 284219, 0, 'Starburst rank 1: channel extension'),
(284224, 284218, 0, 'Starburst rank 2: ramp per tick'),
(284224, 284219, 0, 'Starburst rank 2: channel extension'),
(284225, 284218, 0, 'Starburst rank 3: ramp per tick'),
(284225, 284219, 0, 'Starburst rank 3: channel extension'),
(284226, 284218, 0, 'Starburst rank 4: ramp per tick'),
(284226, 284219, 0, 'Starburst rank 4: channel extension'),
(284227, 284218, 0, 'Starburst rank 5: ramp per tick'),
(284227, 284219, 0, 'Starburst rank 5: channel extension'),
(284228, 284218, 0, 'Starburst rank 6: ramp per tick'),
(284228, 284219, 0, 'Starburst rank 6: channel extension'),
(284229, 284218, 0, 'Starburst rank 7: ramp per tick'),
(284229, 284219, 0, 'Starburst rank 7: channel extension'),
(284230, 284218, 0, 'Starburst rank 8: ramp per tick'),
(284230, 284219, 0, 'Starburst rank 8: channel extension'),
(284231, 284218, 0, 'Starburst rank 9: ramp per tick'),
(284231, 284219, 0, 'Starburst rank 9: channel extension'),
(284232, 284218, 0, 'Starburst rank 10: ramp per tick'),
(284232, 284219, 0, 'Starburst rank 10: channel extension');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 960250 AND 960279;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(960250, 915929, 1190011),
(960251, 915930, 1190011),
(960252, 915931, 1190011),
(960253, 30143, 1190012),
(960254, 30144, 1190012),
(960255, 30145, 1190012),
(960256, 1190018, 6229),
(960257, 1190018, 11739),
(960258, 1190018, 11740),
(960259, 1190018, 28610),
(960260, 1190018, 47890),
(960261, 1190018, 47891),
(960262, 1190018, 1106229),
(960263, 1190018, 1111739),
(960264, 1190018, 1111740),
(960265, 1190018, 1128610),
(960266, 1190018, 1147890),
(960267, 1190018, 1147891),
(960268, 1190019, 6229),
(960269, 1190019, 11739),
(960270, 1190019, 11740),
(960271, 1190019, 28610),
(960272, 1190019, 47890),
(960273, 1190019, 47891),
(960274, 1190019, 1106229),
(960275, 1190019, 1111739),
(960276, 1190019, 1111740),
(960277, 1190019, 1128610),
(960278, 1190019, 1147890),
(960279, 1190019, 1147891);
