-- Fix wave 2, data batch 25 (10 Dec 2026): data fixes for the last 13 DATA-MODIFIER entries, plus Fable's ruling on crit-damage talents.
-- Data only: every table here is read at server start (no build). Rebuilt and new spell rows are in file 301.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's code and migrations; the triage notes
-- were only a start. Where the triage was wrong the line says so.
--  1. Swift Retribution (40987): file 301 gives rank 3 the raid radius ranks 1 and 2 have (it reached only the paladin).
--  2. Infusion of Light (40996): no change. The tooltip promises no critical heal bonus; the effect the triage named is not on it.
--  3. Judgements of the Pure (41002): file 301 adds Judgement of Righteousness to the damage bonus mask (ranks 1-3).
--  4. T.N.T. (41013): file 301 points rank 1's damage bonus at Explosive Trap's hit, as ranks 2 and 3 do. The CoA and enchant copies
--     already name it.
--  5. Frozen Power (41034): file 301 gives ranks 1-2 the second effect the core script reads, this file binds the script again (file
--     188 removed it to stop a crash that the second effect now prevents) and sets the tooltip's 10 second cooldown on the core proc row,
--     which now matches any Frost damage spell (the tooltip says Frost damage spells; it matched Frost Shock only; Fable ruling, 10 Dec).
--     NOT done: the Frostbrand damage clause (separate).
--  6. Subversion (41059): file 301 turns Unholy Presence's two haste effects into one (attack speed, melee and ranged) and its third
--     effect into a threat modifier like Blood Presence has, so the talent's threat cut works in both presences and no longer cuts
--     ranged haste. File 301 also clears Frenzied Unholy Presence's bonus to the old ranged haste effect, which would now add threat.
--     Known side effect (Fable accepted, balance pass): Fortified Frost Presence's third-effect bonus now adds about 3 to 5 percent threat.
--  7. Black Ice (41071): file 301 turns the missing Frost effect of ranks 2 and 3 into the Frost damage bonus (4 and 6 percent).
--  8. Merciless Combat (41075): file 301 sets the school marker the core reads and the Frost school, so only Frost damage gets the bonus.
--  9. Spell Deflection (41089): file 301 drops the stance restriction that stopped the passive being learned.
-- 10. Nerves of Cold Steel (41091): same-effect group 2190006 with Dual Wield Mastery (first ranks 49226 and 813715): only the higher
--     off-hand bonus counts. Dual Wield Specialization is not in the group (its text names only Mastery); the CoA copies have no such text.
-- 11. Medivh's Reach (41828): file 301 makes the modifier the range operation (the audit read operation 3 as range; it is the first
--     effect value) with a mask for the cast-time and channelled damage spells. NOT done: the "does not stack" clause (no other spell
--     is named; Fable ruling, 10 Dec: no group, balance pass).
-- 12. Blessing of Might (42098): no change here; Greater Blessing of Might stays as it is (tracked separately).
-- 13. Blessing of Wisdom (42099): file 301 sets the five Greater Blessing of Wisdom ranks to the class target (61, as the CoA copies).
--     The merged rank chain is left as it is (Fable ruling, 10 Dec). Might and Wisdom differ until Might's issue lands.
-- 14. Fable's ruling (rulebook, 10 Dec): file 301 raises Elemental Fury, Ruin, Spell Power, Burnout and Runic Focus to their tooltips'
--     critical damage (the earlier batches did Ice Shards, Holy Focus, Vengeance and Shadow Power); no CoA twin or enchant copy has the
--     no-stack sentence, so group 2106089 is unchanged. Not covered by a row (no client copy to raise): Runic Focus 61760-61762 and the
--     Spell Power copies 835581-835583. Accepted side effects (balance pass): rank 1 gains most per point; Frost Strike can crit near 246%.
-- Safe to run again: 000-reset removes every owned spell_proc row and restores the core proc row, and removes group 2190006. The script
-- binding is the core's own row (file 188 deletes it at every start, this file puts it back after it), so it needs no reset line.
-- Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', -63373);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (-63373) AND `ScriptName` = 'spell_sha_frozen_power';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-63373, 'spell_sha_frozen_power');

DELETE FROM `spell_proc` WHERE `SpellId` IN (-63373);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(-63373, 0x10, 0, 0x0, 0x0, 0x0, 0x10010, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 10000, 0);

DELETE FROM `spell_group` WHERE `id` IN (2190006);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190006, 49226),
(2190006, 813715);

DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190006);
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190006, 3, 'Nerves of Cold Steel and Dual Wield Mastery: the off-hand bonus does not stack');
