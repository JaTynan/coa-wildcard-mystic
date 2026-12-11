-- Sudden Doom and Unholy Blight uplift (James, 11 Dec 2026): free Grave Coils come more often, and Unholy Blight now
-- out-damages the Grave Coil that starts it, so the disease build's engine runs without pressing Coil by hand.
-- Data only; every table here is read at server start (no build). The client patch carries the same numbers
-- (client-patch/racials.py VALUES), so both tooltips show them.
-- 1. Sudden Doom ranks 1-3 (49018, 49529, 49530): 7, 14 and 20 percent (were 3, 6 and 9). The trigger is the one file
--    237 gave the whole chain: direct damage from melee, ranged and spell abilities, on a hit; auto attacks do not
--    count. One row per rank, since a chain row (-49018) takes one chance for every rank.
-- 2. Unholy Blight (49194): the swarm deals 120 percent of the Grave Coil's damage over its 10 sec (was 50). The core
--    script reads the talent's first effect, so this rebuilt row (a full copy of our client spell data, name only)
--    changes only its base points (119). The stock Glyph of Unholy Blight (63332) adds its 40% through the script.
-- 3. Glyph of Unholy Blight, the Mystic Enchant (118818): its +75% to Unholy Blight did nothing, because the swarm's
--    damage (50536) ignores the caster's damage modifiers. A bonus rule now adds the enchant's own amount to each
--    tick, so it stacks with the stock glyph: Blight reaches up to 1.2 x 1.4 x 1.75, about 2.9 times the Coil (James,
--    11 Dec 2026: the two are meant to work together so Blight is stronger than the Coil).
-- Not changed: the CoA copies 1149018-1149530 and 1149194/1249194 (their own Death Coil texts and numbers).
-- Safe to run again: rows are registered in wcme_owned and 000-reset removes them first. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', -49018), ('spell_proc', 49018), ('spell_proc', 49529), ('spell_proc', 49530);
DELETE FROM `spell_proc` WHERE `SpellId` IN (-49018, 49018, 49529, 49530);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(49018, 0, 0, 0, 0, 0, 0x11110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 7, 0, 0),
(49529, 0, 0, 0, 0, 0, 0x11110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 14, 0, 0),
(49530, 0, 0, 0, 0, 0, 0x11110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 20, 0, 0);

CREATE TEMPORARY TABLE `wcme_new_spell` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_spell` VALUES (49194);
DELETE FROM `wcme_new_spell` WHERE `id` IN (SELECT `ID` FROM `spell_dbc`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_dbc', `id` FROM `wcme_new_spell`;
DROP TEMPORARY TABLE `wcme_new_spell`;
INSERT IGNORE INTO `spell_dbc` VALUES
(49194, 0, 0, 0, 192, 0, 0, 67108864, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 65536, 100, 0, 0, 12, 12, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 119, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1494, 0, 0, 'Unholy Blight', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 118818 AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(118818, 0, 0, 'damage', '50536', 0, 0, '', '', '', 0, '', 0, 1, 'WCME: Glyph of Unholy Blight enchant: Unholy Blight ticks +75%');
