-- Ability review batch 93 (22 Dec 2026). Paraphrased; no tooltip text.
-- Pestilence, the Mystic Enchant (81182): it had no trigger, so Sinister Strike never spread Corruption. A Sinister Strike that
--    lands now casts its own spread spell (983921) at the target: your Corruption (and Jadefire Corruption, the version that spell also
--    names) goes to up to 6 enemies (the spell's own limit). The spread reached 8 yards and could jump to totems;
--    its text says 10 yards and no totems, and crowd controlled targets were already left out by the spell.
--    Same data the core gives the matching talent (Corrupted Blade, 281493). Live at the next start.
-- Dancing Rune Weapon (49028) and Frost Presence (48263) are code only (patch 55, batch 93; patch C6). Bladed Armor, Butchery,
-- Hysteria, Improved Blood Presence, Pestilence (50842), Strangulate, Sudden Doom and Howling Blast: no change.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 983921), ('spell_proc', 81182), ('core_script', 81182);

DELETE FROM `spell_dbc` WHERE `ID` = 983921;
INSERT INTO `spell_dbc` VALUES
(983921, 0, 0, 0, 2147484048, 0, 0, 65536, 0, 0, 256, 0, 0, 0, 0, 0, 0, 4294966271, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 35, 3, 0, 0, 0, 0, 5, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 169, 169, 0, 1, 1, 1, 0.0, 0.0, 0.0, 4, 4, -1, 0, 0, 0, 6, 6, 0, 0, 0, 0, 13, 13, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 172, 997103, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 63255, 0, 0, 'Pestilence Prolif', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 6, 0, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` = 81182;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(81182, 0, 0, 0, 0, 0, 16, 1, 2, 0, 2, 0, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 81182 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`,
    `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `comment`) VALUES
(81182, 1, 200, 'damage', 0, '1752 1757 1758 1759 1760 8621 11293 11294 14873 15581 15667 19472 26861 26862 46558 48637 48638 57640 59409 60195 69920 71145 83057 83531 92026 93017 93038 102890 120074 156942 157736 202890 340106 354987 355181 355249 355436 365069 365105 384293 385087 688016 688017 688018 688019 760346 992875 992876 992957 1007112 1007114 1101752 1101757 1101758 1101759 1101760 1108621 1111293 1111294 1114873 1115581 1115667 1119472 1126861 1126862 1148637 1148638 1157640 1159409 1160195 1402258 1411794 2100169 2102521 2116574 2118250 2118251 2142213 2142621 2144924 2148902 2572050 5011027 10015667', 100, 0, '', '', '', '', 'WCME: Pestilence enchant (81182): Sinister Strike spreads your Corruption');

DELETE FROM `spell_script_names` WHERE `spell_id` = 81182 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81182, 'spell_ascension_mystic_enchant_proc');
