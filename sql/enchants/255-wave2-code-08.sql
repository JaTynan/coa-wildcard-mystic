-- Fix wave 2, code batch 08 (7 Dec 2026): James's six decisions of 7 Dec. Switches on the scripts in
-- patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 08", and the data they need:
--   Elemental Immolate (274734 and its ranks): the tooltip's scaling, growing with the square of the combo points, except
--     that 1 point gives half of what 2 points give (James: an exception to the tooltip rule). The data's 150% spell power
--     on each part is replaced: the rows below set the table coefficients to 0 and the scripts add the tooltip's spell
--     power and attack power shares (0.9% / 0.6% per unit on the hit, 0.45% / 0.3% per unit on each tick).
--   Stealth (1784) and Mass Invisibility (760052): using them removes your own invulnerabilities (Divine Shield, Ice Block,
--     Hand of Protection and the like).
--   Guardian Spirit (47788 and every spell on the core's script): the save stops at most 15% of the target's maximum health
--     of the killing blow; the rest lands after its 50% heal (healing reductions do not shrink it), and it saves only if
--     the target then survives (core script edit, no rows).
--   Stormborn (274078): the cone fires once per Stormstrike cast, not once per weapon hit. The core's rule 0 gets the same
--     500 ms cooldown as our rule 200 (file 178), so the second hand's hit cannot fire it again.
--   Duelist (281341): your Taunt on a player plants a dueling flag where they stand (281342, 15 sec). If they move more than
--     15 yards from it they are slowed (Cowardice, 128) until the flag ends. No visible flag object is placed.
--   Air Elemental Totem (2897): the greater air elemental (300183) casts Lightning Bolt (20824) every 3 sec (core table edit)
--     and Chain Lightning (12058) at most every 9 sec, both with 42.85% of your spell power, the stock Fire Elemental's
--     Fire Blast share.
--
-- Needs the build with this version of patches/55-talent-fixes.ps1. Until it is installed Elemental Immolate gets no spell
-- power at all (the rows below are live, the scripts are not), so merge this together with its build. Safe to run again:
-- 000-reset removes every spell_wcme_ binding and owned spell_bonus_data row, and puts the core's Stormborn rule back.
-- Not tested in game: unverified.
CREATE TEMPORARY TABLE `wcme_new_bonus` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `direct_bonus` FLOAT NOT NULL,
    `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255));
INSERT INTO `wcme_new_bonus` VALUES
(274734, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 1 (combo scaling in patch 55)'),
(274756, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 2 (combo scaling in patch 55)'),
(274757, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 3 (combo scaling in patch 55)'),
(274758, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 4 (combo scaling in patch 55)'),
(274759, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 5 (combo scaling in patch 55)'),
(274760, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 6 (combo scaling in patch 55)'),
(274761, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 7 (combo scaling in patch 55)'),
(274762, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 8 (combo scaling in patch 55)'),
(274763, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 9 (combo scaling in patch 55)'),
(274764, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 10 (combo scaling in patch 55)'),
(274765, 0, 0, 0, 0, 'WCME: Elemental Immolate rank 11 (combo scaling in patch 55)'),
(20824, 0.4285, 0, 0, 0, 'WCME: Greater Air Elemental Lightning Bolt (owner spell power)'),
(12058, 0.4285, 0, 0, 0, 'WCME: Greater Air Elemental Chain Lightning (owner spell power)');
DELETE FROM `wcme_new_bonus` WHERE `entry` IN (SELECT `entry` FROM `spell_bonus_data`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_bonus_data', `entry` FROM `wcme_new_bonus`;
INSERT IGNORE INTO `spell_bonus_data` SELECT * FROM `wcme_new_bonus`;
DROP TEMPORARY TABLE `wcme_new_bonus`;

UPDATE `coa_mystic_enchant_proc` SET `cooldown_ms` = 500 WHERE `enchant_spell` = 274078 AND `effect` = 0 AND `rule` = 0;

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_elemental_immolate_hit', 'spell_wcme_elemental_immolate_tick',
    'spell_wcme_strip_invulnerability', 'spell_wcme_duelist_taunt', 'spell_wcme_dueling_flag', 'spell_wcme_air_elemental_bolt');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(274734, 'spell_wcme_elemental_immolate_hit'), (274756, 'spell_wcme_elemental_immolate_hit'),
(274757, 'spell_wcme_elemental_immolate_hit'), (274758, 'spell_wcme_elemental_immolate_hit'),
(274759, 'spell_wcme_elemental_immolate_hit'), (274760, 'spell_wcme_elemental_immolate_hit'),
(274761, 'spell_wcme_elemental_immolate_hit'), (274762, 'spell_wcme_elemental_immolate_hit'),
(274763, 'spell_wcme_elemental_immolate_hit'), (274764, 'spell_wcme_elemental_immolate_hit'),
(274765, 'spell_wcme_elemental_immolate_hit'),
(274734, 'spell_wcme_elemental_immolate_tick'), (274756, 'spell_wcme_elemental_immolate_tick'),
(274757, 'spell_wcme_elemental_immolate_tick'), (274758, 'spell_wcme_elemental_immolate_tick'),
(274759, 'spell_wcme_elemental_immolate_tick'), (274760, 'spell_wcme_elemental_immolate_tick'),
(274761, 'spell_wcme_elemental_immolate_tick'), (274762, 'spell_wcme_elemental_immolate_tick'),
(274763, 'spell_wcme_elemental_immolate_tick'), (274764, 'spell_wcme_elemental_immolate_tick'),
(274765, 'spell_wcme_elemental_immolate_tick'),
(1784, 'spell_wcme_strip_invulnerability'), (760052, 'spell_wcme_strip_invulnerability'),
(355, 'spell_wcme_duelist_taunt'), (277421, 'spell_wcme_duelist_taunt'), (1100355, 'spell_wcme_duelist_taunt'),
(281342, 'spell_wcme_dueling_flag'),
(20824, 'spell_wcme_air_elemental_bolt');
