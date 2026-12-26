-- Faults found by casting the 559 abilities that had nothing to measure and comparing them with their texts
-- (27 Dec 2026): Hand of Protection lost its protection at once, Gaze of Ysera woke its target with its own hit,
-- Crimson Champion burned on ordinary hits instead of blocks, Controlled Explosion cut the main hit, Seal of Fervor's
-- judgement dealt far more than its text, Arcane Synergy gave one stack a cast, Clad in Frost missed the Reborn Ice
-- Barrier. Glyph of Steady Shot, Beacon of Shadow and part of Controlled Explosion need patches/I6-silent-abilities.ps1.
-- Safe to run again. Tried on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 1572102), ('spell_dbc', 1023), ('spell_dbc', 272096), ('spell_dbc', 977763), ('spell_proc',
    289438), ('spell_proc', 1572102);

DELETE FROM `spell_proc` WHERE `SpellId` IN
    (289438, 1572102);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(289438, 0, 0, 0x0, 0x0, 0x0, 0x222a8, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(1572102, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0, 0, 0, 1000, 0);

-- The client's rows with the named columns changed (strings blanked but the name).
DELETE FROM `spell_dbc` WHERE `ID` IN
    (1023, 272096, 977763);
INSERT INTO `spell_dbc` VALUES
(1023, 0, 1, 0, 262544, 0, 1073741824, 67108864, 1, 8, 8388608, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 21, 21, 1, 0, 0, 0, 0, 0, 0, 77, 77, 87, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 9, 26, 126, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 303, 0, 0, 'Hand of Protection SLS', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(272096, 0, 0, 0, 2424832, 0, 1073741828, 1107558528, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 80, 1, 0, 27, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 1, 0.0, 0.0, 0.0, 0, 0, -1, 0, 0, 0, 6, 6, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 1000, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21877, 0, 63859, 0, 0, 'Judgement of Fervor', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 8389632, 0, 0, 0, 2, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(977763, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 0, 0.0, 0.0, 0.0, 9, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4722, 0, 0, 'Controlled Explosion', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

-- Controlled Explosion: 10% more for the hit on the main target (its mask cut that hit by 15%). Aimed Explosive
-- Shot's blasts (84444) included. The splash, a share of the hit, is set in C++ (patch I6). Its row above drops a flat
-- modifier that only a marker spell used.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 1010910 AND 1010912;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(1010910, 977763, 53352),
(1010911, 977763, 1153352),
(1010912, 977763, 84444);

-- Crimson Champion: the shares its text gives.
DELETE FROM `spell_bonus_data` WHERE `entry` = 1572102;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(1572102, 0.045, 0, 0.045, 0, 'WCME: Crimson Champion: a block burns the attacker');

-- Arcane Synergy (282080): a stack for every missile that hits, not one for each cast.
UPDATE `coa_mystic_enchant_proc` SET `event` = 'damage', `spells` = '7268 7269 7270 7271 8418 8419 10273 10274 25346 27076 38700 38703 42844 42845 1107268 1107269 1107270 1108418 1108419 1110273 1110274 1125346 1127076 1138700 1138703 1142844 1142845'
WHERE `enchant_spell` = 282080 AND `effect` = 0 AND `rule` = 0;

-- Clad in Frost (276006): a Frost cast brings every Ice Barrier back sooner, the Reborn ones too.
UPDATE `wcme_enchant_action` SET `action` = 'reduce_cooldown', `action_spells` =
    '11426 11427 13031 13032 13033 27134 33405 43038 43039 892273 1111426 1113031 1113032 1113033 1127134 1133405 '
    '1143038 1143039 1187675 1211426 9666672', `amount` = 1000
WHERE `enchant_spell` = 276006 AND `rule` = 2;

-- Wind Slam (Epic): Seal of Fervor's judgement is a burn now, so it uses the buff up when it lands.
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 979188 AND `effect` = 1 AND `rule` = 201;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(979188, 1, 201, 'hit', 0, '272096', 100, 0, '', '', '', '979188', '', 0, 0,
    'WCME: Wind Slam (Epic): the Judgement of Fervor uses the buff up: slam without the slow');
