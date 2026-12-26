-- Storm of Swords (983675): Whirlwind takes 0.5 sec off Slam for each enemy it hits, 1 sec with a single two-handed
-- weapon (26 Dec 2026). The script comes with patches/H1-cooldowns-from-enchants.ps1, which also gives Slam the 14 sec
-- cooldown of the same enchant; on an older server the script name is unknown and nothing changes.
-- Bloodletting (977994): its area strike never went off, because its trigger named no event. Rupture sets it off now,
-- on an enemy with your Rend; the strike puts Rend on everyone it hits. Its conditions are in the same patch.
-- Sacred Light (1180370): the target of your Sacred Shield takes 10% more healing from you; nothing read that share. Its
-- cooldown named only the Reborn copy of Sacred Shield; it reaches the four ranks a hero learns now.
-- Read at server start. Safe to run again. Replayed on the test server, not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 983675), ('spell_proc', 977994);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (983675, 977994, 977996);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(983675, 'spell_wcme_storm_of_swords'),
(977994, 'spell_wcme_bloodletting'),
(977996, 'spell_wcme_bloodletting_strike');

DELETE FROM `spell_proc` WHERE `SpellId` IN (983675, 977994);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(983675, 0, 4, 0, 0, 0, 0x10, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(977994, 0, 8, 0x100000, 0, 0, 0x10, 7, 2, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 1180370;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(1180370, 0, 250, 'healing', '', 0, 0, '', '53601 53674 53675 53676 1153601', '', 0, '', 0, 1,
    'WCME: Sacred Light: 10 percent more healing on the target of your Sacred Shield');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 1010825 AND 1010828;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(1010825, 1180370, 53601),
(1010826, 1180370, 53674),
(1010827, 1180370, 53675),
(1010828, 1180370, 53676);
