-- Two Mystic Enchants that did not do what their text says (round 4 check, 27 December 2026).
-- 1. Demonic Influence, the Legendary (965313): the pet buff 965314 never came, because the trigger waits for a harmful
--    spell and Metamorphosis is a helpful one. It now follows the rule of the talent 272728: your hits in Metamorphosis
--    give it to your demon and your Wild Imps. The spell row has its trigger first, where the scripts look for it.
--    Metamorphosis lost 10 points of its damage bonus in every fight; now only against players (120% less 8% is 110%).
--    The drawbacks its text names (armor 90%, not 130%; no shorter stuns and snares, no lower chance to be critically
--    hit) are in patches/K1-war-mage-enchant.ps1.
-- 2. War Mage (81408): Blink sets off the explosion in patches/K1-war-mage-enchant.ps1, which also shortens Blink. The
--    rows that gave 5 sec for every Arcane Explosion, without a limit, left files 007 and 435.
-- Safe to run again: 000-reset restores the owned rows. Tried on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('core_script', 47241), ('core_script', 54817), ('core_script', 54879), ('core_script', 965313), ('core_script',
    980638), ('spell_dbc', 965313), ('spell_proc', 965313);

DELETE FROM `spell_dbc` WHERE `ID` IN
    (965313);
INSERT INTO `spell_dbc` VALUES
(965313, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 65536, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 9, -51, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 42, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 0, 965314, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 8192, 0, 0, 0, 0, 0, 6251, 0, 0, 'Demonic Influence', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 1.0, 0.0, 0, 0);

DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN
    (965313) AND `rule` BETWEEN 0 AND 1;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(965313, 0, 0, 'damage', '', 0, 0, '47241 980638 1147241 1247241', '', '', 0, '',
    -8, 1, 'WCME: Demonic Influence: Metamorphosis gives 10 points less damage against players'),
(965313, 0, 1, 'damage', '', 0, 0, '47241 980638 1147241 1247241', '', '', 0, 'target_monster',
    8, 1, 'WCME: Demonic Influence: and all of it against monsters');

-- Metamorphosis (47241, 980638) and its two always-on parts (54817, 54879): what the enchant takes away (patch K1).
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_demonic_influence_form';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(47241, 'spell_wcme_demonic_influence_form'),
(980638, 'spell_wcme_demonic_influence_form'),
(54817, 'spell_wcme_demonic_influence_form'),
(54879, 'spell_wcme_demonic_influence_form');

-- The pet buff comes with your hits while in Metamorphosis, as for the talent 272728 and the enchant 1570974 (file 242).
-- Its own trigger row: the core would otherwise ask for a Metamorphosis spell, which the cooldown part names.
DELETE FROM `spell_proc` WHERE `SpellId` = 965313;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`,
    `Chance`, `Cooldown`, `Charges`) VALUES
(965313, 0, 0, 0, 0, 0, 65536, 1, 2, 0, 0, 0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` = 965313
    AND `ScriptName` IN ('spell_ascension_mystic_enchant_proc', 'spell_wcme_demonic_influence_imps');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(965313, 'spell_ascension_mystic_enchant_proc'),
(965313, 'spell_wcme_demonic_influence_imps');
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 965313;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) SELECT 965313, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`, `requires_aura`,
    `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    'WCME: Demonic Influence (Legendary): only while in Metamorphosis'
    FROM (SELECT * FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 272728 AND `rule` = 200) `talent`;
