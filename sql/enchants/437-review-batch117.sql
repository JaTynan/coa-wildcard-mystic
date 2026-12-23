-- Ability review batch 117 (23 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 117, group A (23 Dec 2026): Clarity of the Mind to Compound Speed. Paraphrased; no tooltip text.
-- 1. Clear Mind, enchant 1585573: it only knew the Reborn copy of Elemental Clearcasting. The stock one (16246), which
--    Elemental Focus gives, and 1216246 now get its extra charge and spell haste too. Live at the next start.
-- 2. Cleric's Light (285309, also taught by enchant 852409): it took nothing from spell power or attack power. It now
--    adds 26.6% of spell power and 12% of attack power, and its flat part follows its text (100, plus 2.25 per level
--    above 34, in place of 100 to 121 plus 1.8 per level). Live at the next start. It keeps its need for Righteous
--    Fury, which the client itself shows and checks.
-- 3. Cleric's Light, Epic enchant 983590: it only taught its twin's spell. It now does its own text: Blinding Light
--    turns into its own Cleric's Light (983591, already swapped by the core), and each ally healed takes 3 sec off
--    Light's Hammer and, with rank 3 of Holy Guidance, gets Guiding Heal. Its row in 006-teach-twins.sql and its line
--    in the addon's TooltipData.lua are removed. The proc is live at the next start; the check for Holy Guidance needs the
--    build (until then every healed ally gets Guiding Heal).
-- 4. Cold Seeking Missiles (982085): Water Bolt, Hydricles and three more Frostbolts count as Frostbolt. Live at the
--    next start.
-- 5. Collective Conscious, Epic enchant 81468: it had no proc row and did nothing. Tranquility now gives mana to every
--    ally it heals (its own spell 81469). Live at the next start; with the build only Tranquility itself counts, not
--    Flow of Life, and the mana (the talent's too) also reaches a Hero in a form or stance without a mana bar.
-- 6. Combat Medic, Epic enchant 977941: it had no proc row and did nothing. Each bandage tick now raises the later ones
--    by 10%. Needs the build; until then the proc only puts an unused hidden buff on the healer.
-- Clean Pass is C++ only (patch 55). Safe to run again: 000-reset removes the owned rows, every WCME: rule,
-- wcme_spellaffect_dbc and the spell_wcme_ script bindings first; this file deletes its own rows before inserting. No
-- core row is replaced. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 285309),
('spell_bonus_data', 285309),
('spell_proc', 81468),
('spell_proc', 977941),
('spell_proc', 983590);

-- Clear Mind, enchant 1585573: the stock Elemental Clearcasting and its third copy
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (983280, 983281);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(983280, 1585573, 16246),
(983281, 1585573, 1216246);

-- Cleric's Light: the flat part and the shares of spell power and attack power in its text
DELETE FROM `spell_dbc` WHERE `ID` = 285309;
INSERT INTO `spell_dbc` VALUES
(285309, 1187, 0, 0, 1114112, 524424, 0, 0, 0, 0, 0, 0, 8388608, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 30000, 15, 4718594, 0, 0, 101, 0, 80, 34, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 0, 0, 2.25, 0.0, 0.0, 99, 0, 0, 0, 0, 0, 31, 0, 0, 0, 0, 0, 217, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 123117, 0, 2176, 0, 0, 'Cleric''s Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 8, 133, 1500, 0, 10, 0, 0, 0, 5, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
DELETE FROM `spell_bonus_data` WHERE `entry` = 285309;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(285309, 0.2660125, 0, 0.12, 0, 'WCME: Cleric''s Light');

-- 983590: direct heals with Blinding Light's class flag. 81468: heals and heal ticks with Tranquility's class flag,
-- triggered ones too. 977941: like the talent 283949.
DELETE FROM `spell_proc` WHERE `SpellId` IN (81468, 977941, 983590);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(81468, 0, 7, 0x80, 0, 0, 0x44400, 0x2, 0x2, 0, 0x2, 0, 0, 100, 0, 0),
(977941, 0, 0, 0, 0, 0, 0x44400, 0x7, 0x2, 0, 0x2, 0, 0, 100, 0, 0),
(983590, 0, 10, 0, 0, 0x8000000, 0x4000, 0x2, 0x2, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b117a_clerics_light',
    'spell_wcme_b117a_collective_conscious', 'spell_wcme_b117a_combat_medic');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983590, 'spell_wcme_b117a_clerics_light'),
(81468, 'spell_wcme_b117a_collective_conscious'),
(977941, 'spell_wcme_b117a_combat_medic');

-- Cold Seeking Missiles: the spells that count as Frostbolt and three more Frostbolts
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 982085 AND `effect` = 0 AND `rule` = 253;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `spells`, `chance`,
    `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `comment`) VALUES
(982085, 0, 253, 'damage',
    '272028 272037 272038 272039 272040 272041 272042 272043 272044 272045 272046 272047 272048 272049 272050 272051 277467 284211 284854 284856 284857 284858 284859 284860 284861 284862 284863 284864 284865 284866 284867 284868 284869 284870 954360 954361 954362 954363 954364 954365 954366 954367 954368 954369 954370 954371 954372 954373 954374 954375 979182',
    100, '', '', '', '', 'WCME: Cold Seeking Missiles: Water Bolt, Hydricles and more Frostbolts');

-- Part B
-- Ability review batch 117, group B (23 Dec 2026): ten General abilities and enchants. Paraphrased; no tooltip text.
-- 1. Consecrated Weapon (36565, enchant 852216; 200809 to 200817): the Holy damage only counted paladin abilities and
--    main-hand swings. With the build (patch 55) any melee ability of any class counts, on the hand that carries the
--    imbue. The proc rows here let the separate strikes of abilities such as Mutilate count; live at the next start for
--    paladin abilities. The enchant of the same name (1570582) also answers the stock Consecrations and Emanating Light
--    (283252 to 283259, 1584044, and 926574, which the enchant 926573 puts in place of Consecration): next start.
-- 2. Consecrated Zeal (37327): 283251 works, for Emanating Light with the build. The Epic enchant (1584023) only answered
--    an enemy being burnt and renewed its 8 second ground on every tick. Now one ground per Consecration cast, enemies
--    or not, and a bonus that moves with you for Emanating Light (hidden helper 1193090): next start.
--    Until the build allies in the ground still get the bonus too; after it only the enchant's owner does.
-- 3. Conservation (37158): 281632 also answered heals on full health; now only heals that restore health. The Epic
--    enchant (81253) and 1580457 had no trigger at all and work now. Next start.
-- 4. Controlled Blast (37402; 283714 to 283726, 1585464 to 1585472): the base spells were right. Fire Arsenal (278093)
--    and Blazing Flame (1181400) now answer them, and Blazing Flame the stock Blast Wave and Dragon's Breath. Next
--    start. The enchants 977724 and 283713 stop Blast Wave's knock back only with the build.
-- 5. Controlled Burn (36409): 270423 already works. The Legendary enchant (81407) never raised Immolate's damage or
--    duration, and Heating Up! only raised warlock spells; next start. Chaos Bolt refreshing every rank of Immolate,
--    and the spells with other names that use Chaos Bolt, Scorch or Searing Pain modifiers, need the build (270423 too).
-- 6. Corrupted Shiv (37685): 285943 already works. The Epic enchant (997285) had no trigger; works at the next start.
--    Applying Corruption only when it is learned needs the build. Assumed: one Shadow spell uses the bonus up.
-- 7. Crackling Thunder (37384; 283571): the extra threat was missing on all three copies; 40% assumed. The Epic enchant
--    965319 never triggered, and Grounded raised damage taken instead of lowering it. The Epic enchant 1585080 answered
--    only the CoA Thunder Clap and took no attack power. Assumed: 965320 takes the talent's 7% of each power. Next start.
-- 8. Crimson Ward (43123; 288950): the 5 second limit also stopped Rune Strike. It is now on parries alone (assumed from
--    where the text puts it). The CoA Vampiric Blood (1155233) is reduced too. Next start.
-- Crippling Shot (138332) and Critical Serration (36988) already work.
-- Rules changed in place (281632, 288950), the core's proc row and script of 1584023 are put back by 000-reset.
-- Safe to run again: 000-reset removes owned rows, WCME: rules and the spell_wcme_ bindings first; this file deletes its
-- own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 200819),
('spell_proc', 200820),
('spell_proc', 200821),
('spell_proc', 200822),
('spell_proc', 200823),
('spell_proc', 200824),
('spell_proc', 200825),
('spell_proc', 200826),
('spell_proc', 200827),
('spell_proc', 1584023),
('spell_proc', 81253),
('spell_proc', 1580457),
('spell_proc', 997285),
('spell_proc', 997286),
('spell_proc', 965319),
('core_script', 1584023),
('core_script', 81253),
('core_script', 1580457),
('core_script', 997285),
('core_script', 965319),
('aura_link', 81407),
('spell_bonus_data', 965320),
('spell_bonus_data', 1585081),
('spell_threat', 283572),
('spell_threat', 965320),
('spell_threat', 1585081),
('spell_dbc', 901161),
('spell_dbc', 954715),
('spell_dbc', 288950),
('spell_dbc', 288951),
('spell_dbc', 1193090);

-- Trigger rules
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (1570582, 1584023, 81253, 1580457, 278093, 1181400,
    997285, 965319, 1585080, 288950) AND `rule` IN (253, 254);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1570582, 0, 253, 'cast', 0,
    '26573 26620 26621 20116 20922 20923 20924 27173 48818 48819 688220 688221 688222 688223 '
    '283252 283253 283254 283255 283256 283257 283258 283259 283277 283278 1584044 1584045 1584046 '
    '1584047 1584048 1584049 1584050 1584051 926574 926576 926578 926580 926582 926584 926586 926588',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Consecrated Weapon (enchant): the stock Consecrations and Emanating Light'),
(1584023, 0, 254, 'cast', 0,
    '283252 283253 283254 283255 283256 283257 283258 283259 283277 283278 1584044 1584045 1584046 '
    '1584047 1584048 1584049 1584050 1584051 926574 926576 926578 926580 926582 926584 926586 926588',
    100, 0, '', '', '', '', '1193090', 0, 0, 'WCME: Consecrated Zeal (Epic): Emanating Light moves with you, so the bonus does too'),
(1584023, 0, 253, 'cast', 0,
    '26573 26620 26621 20116 20922 20923 20924 27173 48818 48819 688220 688221 688222 688223 1120116 '
    '1120922 1120923 1120924 1126573 1127173 1148818 1148819 1148839',
    100, 0, '', '', '', '', '1584024', 0, 0, 'WCME: Consecrated Zeal (Epic): the holy ground, once per Consecration'),
(81253, 0, 253, 'direct_heal', 0,
    '',
    100, 0, '', '', 'target_health_before<100', '', '', 0, 0, 'WCME: Conservation (Epic): heals that restore health'),
(1580457, 0, 253, 'direct_heal', 0,
    '',
    100, 0, '', '', 'target_health_before<100', '', '', 0, 0, 'WCME: Conservation: heals that restore health'),
(278093, 0, 253, 'cast', 0,
    '283714 283715 283716 283717 283720 283721 283722 283723 283726 1585464 1585465 1585466 1585467 '
    '1585468 1585469 1585470 1585471 1585472 1111113 1113018 1113019 1113020 1113021 1127133 1133933 '
    '1142944 1142945',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Fire Arsenal: Controlled Blast and the CoA Blast Wave'),
(278093, 1, 253, 'cast', 0,
    '283714 283715 283716 283717 283720 283721 283722 283723 283726 1585464 1585465 1585466 1585467 '
    '1585468 1585469 1585470 1585471 1585472 1111113 1113018 1113019 1113020 1113021 1127133 1133933 '
    '1142944 1142945',
    100, 0, '', '', '', '', '278096 278097 278098 278099 278100 278101', 0, 0, 'WCME: Fire Arsenal: Controlled Blast and the CoA Blast Wave, one empowerment at random'),
(1181400, 0, 253, 'cast', 0,
    '11113 11114 13018 13019 13020 13021 27133 33933 42944 42945 31661 33041 33042 33043 42949 42950 '
    '283714 283715 283716 283717 283720 283721 283722 283723 283726 1585464 1585465 1585466 1585467 '
    '1585468 1585469 1585470 1585471 1585472',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Blazing Flame: stock Blast Wave and Dragon breath, and Controlled Blast'),
(997285, 0, 253, 'damage', 0,
    '5938 5940 979086 1105938 1105940',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Corrupted Shiv (Epic): Corruption'),
(997285, 1, 253, 'damage', 0,
    '5938 5940 979086 1105938 1105940',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Corrupted Shiv (Epic): the Shadow damage bonus'),
(965319, 1, 253, 'cast', 0,
    '6343 8198 8204 8205 11580 11581 25264 47501 47502 1106343 1108198 1108204 1108205 1111580 1111581 '
    '1125264 1147501 1147502 907380 907381 907382 907383 907384 907385 907386 907387 907388 907400 907401 '
    '907402 907403 907404 907405 907406 907407 907408 907420 907421 907422 907423 907424 907425 907426 '
    '907427 907428 907440 907441 907442 907443 907444 907445 907446 907447 907448 907460 907461 907462 '
    '907463 907464 907465 907466 907467 907468 907480 907481 907482 907483 907484 907485 907486 907487 '
    '907488 1578542 1578543 1578544 1578545 1578546 1578547 1578548 1578549 1578550',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Crackling Thunder (Epic): the ground effect'),
(965319, 2, 253, 'cast', 0,
    '6343 8198 8204 8205 11580 11581 25264 47501 47502 1106343 1108198 1108204 1108205 1111580 1111581 '
    '1125264 1147501 1147502 907380 907381 907382 907383 907384 907385 907386 907387 907388 907400 907401 '
    '907402 907403 907404 907405 907406 907407 907408 907420 907421 907422 907423 907424 907425 907426 '
    '907427 907428 907440 907441 907442 907443 907444 907445 907446 907447 907448 907460 907461 907462 '
    '907463 907464 907465 907466 907467 907468 907480 907481 907482 907483 907484 907485 907486 907487 '
    '907488 1578542 1578543 1578544 1578545 1578546 1578547 1578548 1578549 1578550',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Crackling Thunder (Epic): Grounded'),
(1585080, 0, 253, 'cast', 0,
    '6343 8198 8204 8205 11580 11581 25264 47501 47502 907380 907381 907382 907383 907384 907385 907386 '
    '907387 907388 907400 907401 907402 907403 907404 907405 907406 907407 907408 907420 907421 907422 '
    '907423 907424 907425 907426 907427 907428 907440 907441 907442 907443 907444 907445 907446 907447 '
    '907448 907460 907461 907462 907463 907464 907465 907466 907467 907468 907480 907481 907482 907483 '
    '907484 907485 907486 907487 907488 1578542 1578543 1578544 1578545 1578546 1578547 1578548 1578549 '
    '1578550',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Crackling Thunder (Epic): the stock Thunder Claps and the Smashes'),
(288950, 1, 253, 'parry', 0,
    '',
    100, 5000, '', '', '', '', '', 0, 0, 'WCME: Crimson Ward: parries, once every 5 seconds');
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_health_before<100' WHERE `enchant_spell` = 281632 AND
    `effect` = 0 AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 0 WHERE `enchant_spell` = 288950 AND `effect` = 0 AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `chance` = 0 WHERE `enchant_spell` = 288950 AND `effect` = 0 AND `rule` = 1;

DELETE FROM `spell_proc` WHERE `SpellId` IN (200819, 200820, 200821, 200822, 200823, 200824, 200825, 200826, 200827,
    1584023, 81253, 1580457, 997285, 997286, 965319);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(200819, 0, 0, 0, 0, 0, 20, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(200820, 0, 0, 0, 0, 0, 20, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(200821, 0, 0, 0, 0, 0, 20, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(200822, 0, 0, 0, 0, 0, 20, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(200823, 0, 0, 0, 0, 0, 20, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(200824, 0, 0, 0, 0, 0, 20, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(200825, 0, 0, 0, 0, 0, 20, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(200826, 0, 0, 0, 0, 0, 20, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(200827, 0, 0, 0, 0, 0, 20, 1, 2, 0, 2, 0, 0, 100, 0, 0),
(1584023, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(81253, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(1580457, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(965319, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(997285, 0, 0, 0, 0, 0, 349520, 0, 3, 0, 2, 4, 0, 0, 0, 0),
(997286, 32, 0, 0, 0, 0, 69904, 5, 2, 0, 0, 0, 0, 100, 0, 1);

DELETE FROM `spell_script_names` WHERE `spell_id` = 1584023 AND
    `ScriptName` = 'spell_ascension_mystic_consecrated_zeal';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (1584023, 81253, 1580457, 997285, 965319) AND
    `ScriptName` IN ('spell_ascension_mystic_enchant_proc', 'spell_ascension_mystic_apply_corruption');
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b117b_consecrated_zeal_ground';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1584023, 'spell_ascension_mystic_enchant_proc'),
(81253, 'spell_ascension_mystic_enchant_proc'),
(1580457, 'spell_ascension_mystic_enchant_proc'),
(997285, 'spell_ascension_mystic_enchant_proc'),
(965319, 'spell_ascension_mystic_enchant_proc'),
(997285, 'spell_ascension_mystic_apply_corruption'),
(1584024, 'spell_wcme_b117b_consecrated_zeal_ground');

-- Controlled Burn (Legendary): Immolate 25% on monsters, 5% on players, and 3 seconds longer
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 81407 AND `rule` = 253;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(81407, 1, 253, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 0, 0.8,
    'WCME: Controlled Burn: Immolate +20% more on monsters (25% with the 5% for every target)'),
(81407, 2, 253, 'damage', '', 0, 1, '', '', '', 0, '', 0, 1, 'WCME: Controlled Burn: Immolate +5% on every target');
DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 81407 AND `grant_spell` = 881407;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(81407, '81407', 881407, 'WCME: Controlled Burn: Immolate lasts 3 seconds longer');

-- Crackling Thunder
DELETE FROM `spell_bonus_data` WHERE `entry` IN (965320, 1585081);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(965320, 0, 0.07, 0, 0.07, 'WCME: Crackling Thunder (Epic 965319)'),
(1585081, 0, 0, 0, 0.02, 'WCME: Crackling Thunder (Epic 1585080)');
DELETE FROM `spell_threat` WHERE `entry` IN (283572, 965320, 1585081);
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES
(283572, 0, 1.4, 0),
(965320, 0, 1.4, 0),
(1585081, 0, 1.4, 0);

-- Blazing Flame has two scripts and both must agree: the trigger rule above and a row here. File 020's row has the
-- Blast Waves and Dragon's Breaths but not Controlled Blast.
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 1181400 AND `rule` = 253;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(1181400, 253,
    '283714 283715 283716 283717 283720 283721 283722 283723 283726 1585464 1585465 1585466 1585467 '
    '1585468 1585469 1585470 1585471 1585472',
    0, '', '', 100, 0, 'cast_self', '1181401', 0, 'WCME: Blazing Flame: Controlled Blast grants Blazing Speed');

-- Grounded, Heating Up!, Crimson Ward and its cooldown helper, and the hidden Consecrated Zeal helper
DELETE FROM `spell_dbc` WHERE `ID` IN (901161, 954715, 288950, 288951, 1193090);
INSERT INTO `spell_dbc` VALUES
(901161, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 29, 0, 0, 0, 0, 0, 1, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -2, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 87, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25757, 0, 0, 'Grounded', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(954715, 0, 1, 0, 2147483664, 0, 0, 67108992, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 5, 0.0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 3, -1, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 271, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 51173, 0, 0, 'Heating Up!', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288950, 0, 0, 0, 2147549632, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 16, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 288951, 288951, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 83515, 0, 0, 'Crimson Ward', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288951, 1269, 1, 19, 384, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6788, 1, 0, 0, 8, 0, 0, 0, 101, 0, 11, 6, 10, 0, 0, 0, 0, 0, 0, 5, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 165, 165, 0, 1, 1, 0, 0.0, 0.0, 0.0, -2001, -2001, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 55233, 1155233, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 50, 'Crimson Ward cooldown', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0),
(1193090, 0, 0, 0, 448, 0, 0, 67108864, 0, 512, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 31, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 0, 0, 1, 0.0, 0.0, 0.0, 0, 0, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 23, 0, 0, 1000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1584025, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 51, 0, 0, 'Consecrated Zeal', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 32, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
