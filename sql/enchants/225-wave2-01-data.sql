-- Fix wave 2, batch 01 (4 Dec 2026): the data half of eight General talents that did nothing (ledger rows 36600,
-- 36606, 36811, 36903, 37022, 37109, 37117, 37138). James: broken to working, ballpark balance, every clause of the
-- tooltip. Sources: our client spell data (Spell.dbc, each spell's own tooltip and values) and the ability ledger
-- (docs/audits/ability-ledger.csv). The scripts these rows feed are in patches/55-talent-fixes.ps1, section "Fix wave
-- 2, batch 01", and are bound in file 226.
--
-- Proc rules (none of these spells had proc flags or a row, so nothing fired):
--   Goldrinn's Guile talent 275743 and CoA copy 1575540: any finishing move (melee, ranged or no damage class), on the
--     cast, while the combo points are still held. The script rolls the chance per combo point.
--   Goldrinn's Guile buffs 275755 and CoA 1575542: Mind Blast and Vampiric Touch (the class flags their own effects
--     name), on the hit, one charge: the next one uses the buff up. Their data's proc then gives the combo points
--     (and, for 275755, the 40 energy).
--   Goremaw's Bite talent 277924: melee or ranged finishers on the hit (the script keeps damaging Rogue finishers
--     and rolls 3% per combo point). Its buff 277923: the same events, one charge (the data says 3; the tooltip says
--     the next finisher, so one). Outlier for James.
--   Swashbuckling Duelist talents 276668, 276667 and CoA 1577694, 1577714: melee abilities on the hit (the script
--     keeps Sinister Strike while Swashbuckling). Buffs 997054 and CoA 1577715: the same, one charge (the script
--     keeps Mongoose Bite); their data's proc fires Pirate's Flurry.
--
-- Goremaw's Bite's Shadow lash 277925: spell power and attack power 0.4 each, from the buff's tooltip (the lash's own
--   description says 0.7 and 0.45; the talent shows the buff's numbers). Only where the core has no row.
--
-- The rows are read at start-up; the scripts that use them need the build with this version of patch 55. Until it
-- is installed the procs fire with no script: the two Goldrinn's Guile buffs work from data alone (except the
-- Vampiric Touch bonus); the talents' own rows do nothing without their script (dummy effects). The two Goremaw's
-- Bite and Swashbuckling Duelist buffs are never given before the build. Safe to run again: 000-reset removes every
-- owned spell_proc and spell_bonus_data row first. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 275743), ('spell_proc', 1575540),
    ('spell_proc', 275755), ('spell_proc', 1575542), ('spell_proc', 277924), ('spell_proc', 277923),
    ('spell_proc', 276668), ('spell_proc', 276667), ('spell_proc', 1577694), ('spell_proc', 1577714),
    ('spell_proc', 997054), ('spell_proc', 1577715);
DELETE FROM `spell_proc` WHERE `SpellId` IN (275743, 1575540, 275755, 1575542, 277924, 277923, 276668, 276667, 1577694,
    1577714, 997054, 1577715);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(275743, 0, 0, 0, 0, 0, 5392, 7, 1, 0, 0, 0, 0, 100, 0, 0),
(1575540, 0, 0, 0, 0, 0, 5392, 7, 1, 0, 0, 0, 0, 100, 0, 0),
(275755, 0, 6, 8192, 1024, 0, 65536, 7, 2, 0, 0, 0, 0, 100, 0, 1),
(1575542, 0, 6, 8192, 1024, 0, 65536, 7, 2, 0, 0, 0, 0, 100, 0, 1),
(277924, 0, 0, 0, 0, 0, 272, 7, 2, 0, 0, 0, 0, 100, 0, 0),
(277923, 0, 0, 0, 0, 0, 272, 7, 2, 0, 0, 0, 0, 100, 0, 1),
(276668, 0, 0, 0, 0, 0, 16, 7, 2, 0, 0, 0, 0, 100, 0, 0),
(276667, 0, 0, 0, 0, 0, 16, 7, 2, 0, 0, 0, 0, 100, 0, 0),
(1577694, 0, 0, 0, 0, 0, 16, 7, 2, 0, 0, 0, 0, 100, 0, 0),
(1577714, 0, 0, 0, 0, 0, 16, 7, 2, 0, 0, 0, 0, 100, 0, 0),
(997054, 0, 0, 0, 0, 0, 16, 7, 2, 0, 0, 0, 0, 100, 0, 1),
(1577715, 0, 0, 0, 0, 0, 16, 7, 2, 0, 0, 0, 0, 100, 0, 1);

-- Coefficient, only where the core has no row of its own.
CREATE TEMPORARY TABLE `wcme_new_bonus` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `direct_bonus` FLOAT NOT NULL,
    `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255));
INSERT INTO `wcme_new_bonus` VALUES
(277925, 0.4, 0, 0.4, 0, 'WCME: Goremaw''s Bite lash');
DELETE FROM `wcme_new_bonus` WHERE `entry` IN (SELECT `entry` FROM `spell_bonus_data`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_bonus_data', `entry` FROM `wcme_new_bonus`;
INSERT IGNORE INTO `spell_bonus_data` SELECT * FROM `wcme_new_bonus`;
DROP TEMPORARY TABLE `wcme_new_bonus`;
