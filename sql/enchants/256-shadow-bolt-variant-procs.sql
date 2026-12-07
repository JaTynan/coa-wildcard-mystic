-- Shadow Waste Bolt and the other Shadow Bolt versions now count for Pure Shadow and Gul'dan's Chosen (player report
-- relayed by James, 7 Dec 2026: Shadow Waste Bolt gave neither). Shadow Waste Bolt is a weaker Shadow Bolt with a
-- damage over time effect, and its tooltip says it uses Shadow Bolt's modifiers: every copy carries Shadow Bolt's class
-- flag (Warlock family, mask 0x1). Three copies can be learned (284492-284504, 982331-982343 and 1587489, the one the
-- Epic enchant teaches). The core's rule engine (spell_ascension_mystic_enchant_proc) matches spells by id, not by
-- class flag, and the core's rules list only Shadow Bolt's own ids, so these two enchants never fired from it.
-- 1. Gul'dan's Chosen (277150): a rule of our own (rule 201; file 170 has rule 200 for the CoA copies) listing every
--    Shadow Waste Bolt, with the core rule's chance, event and condition (no new buff while the buff is up). The proc
--    chance stays the talent's own (12%).
-- 2. Pure Shadow, Epic (273453): the core rule lists only the stock ranks of Shadow Bolt, Shadowburn, Shadow Word:
--    Death and Chaos Bolt. Rule 200 adds every CoA copy of those four (same gap file 170 closed for other talents) and
--    every Shadow Waste Bolt.
-- 3. Pure Shadow, Legendary (977713): its trigger aura had no proc row and no rule, so it never stacked and its Shadow
--    Crash (the core's AscensionShadowfuryShadowCrash.cpp, which needs full stacks) could never fire. It gets the
--    Epic's proc row, the core's rule script and a rule listing every Shadow Bolt, Shadowburn and Shadow Word: Death a
--    player can learn, stock and CoA, and every Shadow Waste Bolt. Its tooltip leaves out Chaos Bolt, so the rule does
--    too. Its third promise (Shadowburn damage shortens Shadowfury's cooldown) is not part of this file. Ids from our
--    client spell data: every spell of those names a player can learn (CharacterAdvancement or SkillLineAbility); the
--    priest-class copies of Shadow Word: Death 688212-688215 (no class family) and the non-warlock Shadow Bolt 93822
--    are left out. Data only; read at server start, no build. Safe to run again: 000-reset removes every WCME: rule,
--    owned proc rows and owned core script bindings. Not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 977713), ('core_script', 977713);
DELETE FROM `spell_proc` WHERE `SpellId` IN (977713);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(977713, 0, 0, 0, 0, 0, 0x15550, 0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (977713) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (977713, 'spell_ascension_mystic_enchant_proc');
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%'
    AND (`enchant_spell`, `rule`) IN ((277150, 201), (273453, 200), (977713, 200));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(277150, 0, 201, 'cast', 0, '284492 284493 284494 284495 284496 284497 284498 284499 284500 284501 284502 284503 284504 982331 982332 982333 982334 982335 982336 982337 982338 982339 982340 982341 982342 982343 1587489', 100, 0, '', '', 'stacks:277151=0', '', '', 0, 0, 'WCME: Gul''dan''s Chosen: every Shadow Waste Bolt (uses Shadow Bolt modifiers; core rule 0/0 lists Shadow Bolt only)'),
(273453, 0, 200, 'cast', 0, '1100686 1100695 1100705 1101088 1101106 1107641 1111659 1111660 1111661 1125307 1127209 1147808 1147809 1117877 1118867 1118868 1118869 1118870 1118871 1127263 1130546 1147826 1147827 1467877 1468867 1468868 1468869 1468870 1468871 1477263 1480546 1497826 1497827 1132379 1132996 1148157 1148158 1148163 1150796 1159170 1159171 1159172 284492 284493 284494 284495 284496 284497 284498 284499 284500 284501 284502 284503 284504 982331 982332 982333 982334 982335 982336 982337 982338 982339 982340 982341 982342 982343 1587489', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Pure Shadow (Epic): CoA copies of its four abilities and every Shadow Waste Bolt (core rule 0/0 lists stock ranks only)'),
(977713, 0, 200, 'cast', 0, '686 695 705 1088 1106 7641 11659 11660 11661 25307 27209 47808 47809 1100686 1100695 1100705 1101088 1101106 1107641 1111659 1111660 1111661 1125307 1127209 1147808 1147809 284492 284493 284494 284495 284496 284497 284498 284499 284500 284501 284502 284503 284504 982331 982332 982333 982334 982335 982336 982337 982338 982339 982340 982341 982342 982343 1587489 17877 17888 18867 18868 18869 18870 18871 27263 30546 47826 47827 1117877 1118867 1118868 1118869 1118870 1118871 1127263 1130546 1147826 1147827 1467877 1468867 1468868 1468869 1468870 1468871 1477263 1480546 1497826 1497827 32379 32434 32435 32996 48157 48158 1132379 1132996 1148157 1148158 1148163', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Pure Shadow (Legendary): Shadow Bolt, Shadowburn, Shadow Word: Death and Shadow Waste Bolt, every version (no core rule)');
