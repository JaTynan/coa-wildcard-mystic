-- Ability review batch 3 (14 Dec 2026; phase 1 re-read of the wave 1 fixes): spell power and attack power
-- coefficients the tooltips give and the data lacked (no spell_bonus_data row and a zero bonus in the spell data, so
-- these healed or hit for their base amount only). Paraphrased; no tooltip text.
-- - Align (276343): its heal takes 15.432% of healing power. The CoA copy (1576837) follows its own tooltip:
--   10.72% of healing power plus 4.8% of attack power.
-- - Beam of Hatred: each tick of rank 1 (278001) deals 18.2% of spell power plus 11.83% of attack power; ranks 2-6
--   (278165-278169) 13% and 8.45%, as their own tooltips give it. Each rank needs its own row, or it would take rank 1's.
-- The code half of this batch (Dark Intent's crit hit, Booming Thunder's enchant copy) is in patches/55-talent-fixes.ps1,
-- section "Ability review, batch 3", and needs the build; it has no rows.
-- Data only: no build. Safe to run again: 000-reset removes every owned spell_bonus_data row.
-- Not tested in game: unverified until a player report or an automated test.

CREATE TEMPORARY TABLE `wcme_new_bonus` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `direct_bonus` FLOAT NOT NULL,
    `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255));
INSERT INTO `wcme_new_bonus` VALUES
(276343, 0.15432, 0, 0, 0, 'WCME: Align'),
(1576837, 0.1072, 0, 0.048, 0, 'WCME: Align (CoA copy)'),
(278001, 0.182, 0, 0.1183, 0, 'WCME: Beam of Hatred rank 1 tick'),
(278165, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 2 tick'),
(278166, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 3 tick'),
(278167, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 4 tick'),
(278168, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 5 tick'),
(278169, 0.13, 0, 0.0845, 0, 'WCME: Beam of Hatred rank 6 tick');
DELETE FROM `wcme_new_bonus` WHERE `entry` IN (SELECT `entry` FROM `spell_bonus_data`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_bonus_data', `entry` FROM `wcme_new_bonus`;
INSERT IGNORE INTO `spell_bonus_data` SELECT * FROM `wcme_new_bonus`;
DROP TEMPORARY TABLE `wcme_new_bonus`;

-- The Legendary Booming Thunder's Earth Shock buff (965306) stacks to 5, like the talent's buff 272586 (James, 14 Dec
-- 2026: "Cap at 5 as well"; the client row allowed 26). Our copy changes only the stack limit (CumulativeAura) from the
-- client's row; client-patch/racials.py makes the same change on the client.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 965306);
DELETE FROM `spell_dbc` WHERE `ID` = 965306;
INSERT INTO `spell_dbc` VALUES
(965306, 0, 1, 0, 0, 0, 1073741824, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 15, 2, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 38, 36, 15, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1048576, 0, 0, 1048576, 0, 0, 1048576, 0, 0, 0, 0, 687, 0, 0, 'Booming Thunder', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0);

-- Legendary Arcane Gunslinger (978227, James 14 Dec 2026: "resolve the legendary arcane gunslinger issue"). It used only
-- its twin, the talent 274586 (file 004): Arcane Shot gives the stacking Arcane Barrage buff 274590. Its own text adds:
-- Auto Shot gives that buff too (at most once every 2 seconds from Auto Shot, as the CoA copy 1573778 says), and Arcane
-- Shot gives Arcane Shelling (978629, 3 stacks: Arcane Barrage and Arcane Shot +20% against monsters and +5% against
-- players per stack, Arcane Bullet +33% / +8% from 978872). The buff comes with this file; its damage bonus is patch
-- 55's hook ("Ability review, batch 3"), because those modifier types are ignored by the core. Its Agility clause is
-- patch 55 too (James 14 Dec 2026: the Physical part is 25% of each missile hit), with two new hidden helpers below (not
-- in the client; names only): 1190086 shortens a Missile Barrage Arcane Missiles channel and its missile interval (the
-- hook sets both amounts, 3 sec), 1190087 is the Physical hit (no spell power, no crit, always hits).
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 978227),
('core_script', 978227);
DELETE FROM `spell_proc` WHERE `SpellId` IN (978227);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(978227, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (978227) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(978227, 'spell_ascension_mystic_enchant_proc');
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (978227);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(978227, 0, 0, 'hit', 0, '75 1100075', 100, 2000, '', '', '', '', '274590', 0, 0, 'WCME: Arcane Gunslinger (Legendary): Auto Shot gives the Arcane Gunslinger buff, once every 2 sec'),
(978227, 1, 0, 'cast', 0, '3044 14281 14282 14283 14284 14285 14286 14287 27019 49044 49045 1103044 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1127019 1149044 1149045', 100, 0, '', '', '', '', '978629', 0, 0, 'WCME: Arcane Gunslinger (Legendary): Arcane Shot gives Arcane Shelling');

CREATE TEMPORARY TABLE `wcme_new_spell` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_spell` VALUES (1190086), (1190087);
DELETE FROM `wcme_new_spell` WHERE `id` IN (SELECT `ID` FROM `spell_dbc`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_dbc', `id` FROM `wcme_new_spell`;
DROP TEMPORARY TABLE `wcme_new_spell`;
INSERT IGNORE INTO `spell_dbc` VALUES
(1190086, 0, 1, 0, 2147811712, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 107, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 19, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 2048, 0, 0, 2048, 0, 0, 0, 0, 0, 0, 0, 1, 0, 100, 'Arcane Gunslinger', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 2, 8, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190087, 0, 0, 0, 65536, 0, 1610612740, 537133568, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 8, 0, 0, 0, 101, 0, 8, 1, 1, 0, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 0, 0, 0, 0.3, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 77, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 225, 0, 50, 'Arcane Gunslinger', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.157, 0.0, 0.0, 0, 0);
