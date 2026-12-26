-- Bone Arrow (284879, ranks 286188 to 286194): each tick of its bleed has a 20% chance to trigger your Rapid Killing talent,
-- at most once every 6 sec (James, 27 Dec 2026; the tooltip gave no chance). The client has a passive for it (284878), one
-- effect for each rank of the talent; every rank of Bone Arrow now holds it (`wcme_spell_companion`), and it does nothing
-- without the talent. The later copies of the talent give their own buff.
-- Safe to run again. No build needed. Measured on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 284878),
    ('core_script', 284878);

DELETE FROM `wcme_spell_companion` WHERE `passive_spell` = 284878;
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(284879, 284878, 0, 'Bone Arrow rank 1: its bleed can trigger Rapid Killing'),
(286188, 284878, 0, 'Bone Arrow rank 2: its bleed can trigger Rapid Killing'),
(286189, 284878, 0, 'Bone Arrow rank 3: its bleed can trigger Rapid Killing'),
(286190, 284878, 0, 'Bone Arrow rank 4: its bleed can trigger Rapid Killing'),
(286191, 284878, 0, 'Bone Arrow rank 5: its bleed can trigger Rapid Killing'),
(286192, 284878, 0, 'Bone Arrow rank 6: its bleed can trigger Rapid Killing'),
(286193, 284878, 0, 'Bone Arrow rank 7: its bleed can trigger Rapid Killing'),
(286194, 284878, 0, 'Bone Arrow rank 8: its bleed can trigger Rapid Killing');

DELETE FROM `spell_script_names` WHERE `spell_id` = 284878 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(284878, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_proc` WHERE `SpellId` = 284878;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(284878, 0, 0, 0, 0, 0, 262144, 1, 2, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 284878 AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(284878, 0, 0, 'periodic_damage', 0, '284881 286181 286182 286183 286184 286185 286186 286187', 20,
    6000, '34948', '', '', '', '35098', 0, 0, 'WCME: Bone Arrow: a bleed tick gives Rapid Killing'),
(284878, 0, 1, 'periodic_damage', 0, '284881 286181 286182 286183 286184 286185 286186 286187', 20,
    6000, '1134948', '', '', '', '1135098', 0, 0, 'WCME: Bone Arrow: a bleed tick gives Rapid Killing'),
(284878, 1, 0, 'periodic_damage', 0, '284881 286181 286182 286183 286184 286185 286186 286187', 20,
    6000, '34949', '', '', '', '35099', 0, 0, 'WCME: Bone Arrow: a bleed tick gives Rapid Killing'),
(284878, 1, 1, 'periodic_damage', 0, '284881 286181 286182 286183 286184 286185 286186 286187', 20,
    6000, '1134949 1334949', '', '', '', '1135099', 0, 0, 'WCME: Bone Arrow: a bleed tick gives Rapid Killing'),
(284878, 1, 2, 'periodic_damage', 0, '284881 286181 286182 286183 286184 286185 286186 286187', 20,
    6000, '834949', '', '', '', '835099', 0, 0, 'WCME: Bone Arrow: a bleed tick gives Rapid Killing');
