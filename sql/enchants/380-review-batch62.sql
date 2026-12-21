-- Ability review batch 62 (21 Dec 2026), group A: CODE-NEW rows (Hunter). Paraphrased; no tooltip text. The scripts
-- named here come with the next server build (patch 55's batch 62 group A section); until then their bindings are
-- only logged.
-- 1. Aspect of the Viper (ability 42064, 34074; Reborn copy 1134074): with the build the healing done penalty of
--    34074 applies again, as large as the damage penalty, so Aspect Mastery shrinks both
--    (spell_wcme_b62a_viper_healing_penalty); the mana on hit moves to the first effect, which also gives 1134074 its
--    mana on hit. No data change.
-- 2. Ferocity (talent 40637, 19598-19600; Reborn 1119598-1119602; Mystic Enchant 1319602) and Frenzy (talent 40640,
--    19621-19623; Reborn 1119621-1119625): bound to spell_wcme_b62a_pet_kin_share. While Wildcard.PetTalentsAllKinds
--    is 1, a summoned demon or ghoul pet that lacks the pet passive the talent raises (its crit passive for Ferocity,
--    its Frenzy passive for Frenzy) gets helper 1190711 (Ferocity: melee and spell crit, 15 sec, hidden; family flags
--    of the beast crit passive, so Ferocity's own modifier sets the amount) or helper 1190712 (Frenzy: a hidden 15 sec
--    aura that casts Frenzy Effect 19615 on a critical hit; family flags of the beast Frenzy passive, so its chance is
--    0 plus Frenzy's modifier; proc row copied from the beast passive 20784: damage, on hit, crits only). At 0 no pet
--    gets a helper and existing ones are taken back. Tamed beasts, demons, undead, dragonkin and elementals already
--    get both talents through patch 22 and 190-pet-frenzy-crit-only.sql; warlock demons already get Ferocity through
--    their crit passive 35695 (patch 22). With the build patch 22 also lets Mystic Enchant 1319602 reach every pet
--    passive the stock Ferocity reaches (it reached beasts only).
-- 3. Bestial Discipline (40636): no change (already reaches every tamed kind through patch 22). Endurance Training
--    (40635): with the build patch 23 lets Mystic Enchant 1319587 raise the health passive of tamed demons, undead,
--    elementals and dragonkin, like the stock ranks (it reached beasts only). No row here.
-- Until the build the bindings spell_wcme_b62a_* do not exist: the core logs them at start and these spells behave as
-- before; helpers 1190711 and 1190712 are unused, so nothing changes before the build. Safe to run again: 000-reset
-- removes owned spell_dbc and spell_proc rows and every spell_wcme_ binding first; this file deletes its own rows
-- before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190711), ('spell_dbc', 1190712),
    ('spell_proc', 1190712);

DELETE FROM `spell_dbc` WHERE `ID` IN (1190711, 1190712);
INSERT INTO `spell_dbc` VALUES
(1190711, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 52, 57, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Ferocity', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 1073741824, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190712, 0, 0, 0, 384, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 69972, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19615, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Frenzy', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 2147483648, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` = 1190712;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1190712, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x2, 0x0, 0x0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b62a_viper_healing_penalty',
    'spell_wcme_b62a_pet_kin_share');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(34074, 'spell_wcme_b62a_viper_healing_penalty'),
(19598, 'spell_wcme_b62a_pet_kin_share'),
(19599, 'spell_wcme_b62a_pet_kin_share'),
(19600, 'spell_wcme_b62a_pet_kin_share'),
(1119598, 'spell_wcme_b62a_pet_kin_share'),
(1119599, 'spell_wcme_b62a_pet_kin_share'),
(1119600, 'spell_wcme_b62a_pet_kin_share'),
(1119601, 'spell_wcme_b62a_pet_kin_share'),
(1119602, 'spell_wcme_b62a_pet_kin_share'),
(1319602, 'spell_wcme_b62a_pet_kin_share'),
(19621, 'spell_wcme_b62a_pet_kin_share'),
(19622, 'spell_wcme_b62a_pet_kin_share'),
(19623, 'spell_wcme_b62a_pet_kin_share'),
(1119621, 'spell_wcme_b62a_pet_kin_share'),
(1119622, 'spell_wcme_b62a_pet_kin_share'),
(1119623, 'spell_wcme_b62a_pet_kin_share'),
(1119624, 'spell_wcme_b62a_pet_kin_share'),
(1119625, 'spell_wcme_b62a_pet_kin_share');

-- Ability review batch 62 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 62 group B section); until then their bindings are only logged.
-- 1. Unleashed Fury (talent 40639, 19616-19620; Mystic Enchants 919616 and 1319620; CoA 1119616-1119620): code only.
--    With the build the pet damage part of every copy raises the damage passive of every pet kind: beasts, summoned
--    and tamed demons, undead (the ghoul's kind), elementals, dragonkin, treants and mechanicals. Patch 22 already
--    gave the stock ranks and 919616 the kinds the text names; the CoA copies and 1319620 reached beasts only.
-- 2. Improved Stings (talent 40622, 19464-19466; Mystic Enchants 919464 and 1319466; CoA 1119464-1119466): with the
--    build Viper Sting (3034, 1103034) also drains the talent's extra share of the target's mana (its percent bonus
--    was rounded away; rank 3's bonus used a modifier drains skip). Rank 3's capstone: when your Serpent Sting (any
--    rank, stock or CoA) is dispelled the target gets your Serpent's Kiss (851978, 5 sec); your Chimera Shot (53209,
--    1153209, 1253209) on a target with it uses it up, deals Serpent's Kiss (851979, its own Nature damage) and applies
--    your best known Serpent Sting.
-- 3. Freezing Trap (ability 42075, 1499, 14310, 14311): ranks 2 and 3 freeze for up to 10 sec, as their text says
--    (14308 and 14309 kept 15 and 20 sec), live after a restart. With the build every rank's freeze lasts at most
--    8 sec against players (rank 1's text; the core gave 10).
-- 4. Killer Instinct (talent 40612, 19370, 19371, 19373): new proc rows on melee and ranged abilities you use
--    (Mongoose Bite, Explosive Shot and Glaive Toss class bits). Every effect is disabled, so the rows do nothing
--    until the build. With the build the script's proc check lets only those three open Counterattack (965722) at
--    the talent's 33/66/100% chance, and each opening puts Killer Instinct (ICD) (983792, 6 sec) on you, which
--    blocks the next one.
-- 5. Savage Retaliation (talent 40610, 19295, 19297, 19298): no row here. Its capstone (core row 19298, 983791) cuts
--    983792 by 2 sec on a Mongoose Bite or Raptor Strike crit, once every 4 sec; with the build 983792 exists to cut.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 14308), ('spell_dbc', 14309),
    ('spell_proc', 19370), ('spell_proc', 19371), ('spell_proc', 19373);

DELETE FROM `spell_dbc` WHERE `ID` IN (14308, 14309);
INSERT INTO `spell_dbc` VALUES
(14308, 0, 1, 13, 1073741824, 262144, 1073741828, 1048576, 536872960, 4, 8388608, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 4718594, 0, 0, 101, 0, 0, 40, 40, 1, 0, 0, 0, 0, 0, 7, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0,
0, 12, 330, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 4499, 0, 180, 0, 0, 'Freezing Trap Effect', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, 'Rank 2', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190,
0, 0, 0, 0, 9, 8, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(14309, 0, 1, 13, 1073741824, 262144, 1073741828, 1048576, 536872960, 4, 8388608, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 4718594, 0, 0, 101, 0, 0, 60, 60, 1, 0, 0, 0, 0, 0, 7, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0,
0, 12, 330, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 4499, 0, 180, 0, 0, 'Freezing Trap Effect', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190,
0, 0, 0, 0, 9, 8, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (19370, 19371, 19373);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(19370, 0, 9, 0x0, 0x80000000, 0x3000000, 0x110, 0x7, 0x2, 0x0, 0x0, 0x3, 0, 0, 0, 0),
(19371, 0, 9, 0x0, 0x80000000, 0x3000000, 0x110, 0x7, 0x2, 0x0, 0x0, 0x3, 0, 0, 0, 0),
(19373, 0, 9, 0x0, 0x80000000, 0x3000000, 0x110, 0x7, 0x2, 0x0, 0x0, 0x3, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b62b_viper_sting',
    'spell_wcme_b62b_serpents_kiss_dispel', 'spell_wcme_b62b_serpents_kiss_chimera',
    'spell_wcme_b62b_killer_instinct');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(3034, 'spell_wcme_b62b_viper_sting'), (1103034, 'spell_wcme_b62b_viper_sting'),
(1978, 'spell_wcme_b62b_serpents_kiss_dispel'), (13549, 'spell_wcme_b62b_serpents_kiss_dispel'),
(13550, 'spell_wcme_b62b_serpents_kiss_dispel'), (13551, 'spell_wcme_b62b_serpents_kiss_dispel'),
(13552, 'spell_wcme_b62b_serpents_kiss_dispel'), (13553, 'spell_wcme_b62b_serpents_kiss_dispel'),
(13554, 'spell_wcme_b62b_serpents_kiss_dispel'), (13555, 'spell_wcme_b62b_serpents_kiss_dispel'),
(25295, 'spell_wcme_b62b_serpents_kiss_dispel'), (27016, 'spell_wcme_b62b_serpents_kiss_dispel'),
(49000, 'spell_wcme_b62b_serpents_kiss_dispel'), (49001, 'spell_wcme_b62b_serpents_kiss_dispel'),
(1101978, 'spell_wcme_b62b_serpents_kiss_dispel'), (1113549, 'spell_wcme_b62b_serpents_kiss_dispel'),
(1113550, 'spell_wcme_b62b_serpents_kiss_dispel'), (1113551, 'spell_wcme_b62b_serpents_kiss_dispel'),
(1113552, 'spell_wcme_b62b_serpents_kiss_dispel'), (1113553, 'spell_wcme_b62b_serpents_kiss_dispel'),
(1113554, 'spell_wcme_b62b_serpents_kiss_dispel'), (1113555, 'spell_wcme_b62b_serpents_kiss_dispel'),
(1125295, 'spell_wcme_b62b_serpents_kiss_dispel'), (1127016, 'spell_wcme_b62b_serpents_kiss_dispel'),
(1149000, 'spell_wcme_b62b_serpents_kiss_dispel'), (1149001, 'spell_wcme_b62b_serpents_kiss_dispel'),
(53209, 'spell_wcme_b62b_serpents_kiss_chimera'), (1153209, 'spell_wcme_b62b_serpents_kiss_chimera'),
(1253209, 'spell_wcme_b62b_serpents_kiss_chimera'),
(19370, 'spell_wcme_b62b_killer_instinct'), (19371, 'spell_wcme_b62b_killer_instinct'),
(19373, 'spell_wcme_b62b_killer_instinct');
