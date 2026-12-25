-- Spell power counted twice, or where the text gives none (25 Dec 2026, found by the combat sim). Paraphrased.
-- The client's spell data gives each spell below a spell power share its text does not have, and the core uses that
-- share whenever a spell has no row here. A row of zeros switches it off. A row on a first rank covers every rank,
-- and a row on a stock spell covers its CoA twin (1123881, 1112721), so neither is listed again.
-- 1. Bloodthirst (ability 40387, 23881) and its copies Flamethirst, Hailthirst, Stormthirst, Duskthirst, Dawnthirst
--    and Manathirst (abilities 138000-138005, 910300-910400): the text gives a share of attack power only, which
--    spell_warr_bloodthirst works out; each hit also added all of the caster's spell power. Hailthirst is a frost
--    spell, so the frost rule (Wildcard.FrostHybridAttackPowerRate) turned the same share into 65% more attack power;
--    that goes too. The six copies also spend Bloodsurge now, as Bloodthirst does: they were free and ignored armor
--    for as long as it lasted. Desperation counts them with the build (patch F1).
-- 2. Shield Bash (ability 40005, 72): the text gives no scaling; each hit added all of the caster's spell power.
-- 3. Saber Slash (ability 37507, 284511 chain; Reborn copy 1587522, taught by Mystic Enchants 982348 and 852370): the
--    scripts of review batch 19 add the text's spell power for each combo point; the flat share came on top.
-- 4. Deep Wounds (talent 40349; bleed 12721, and Umbral Wounds 299001 in Shadowform): the bleed is a share of weapon
--    damage; every tick also added all of the caster's spell power. The text also starts it from melee critical
--    strikes only, but ranged and spell ones started it too: the talent's own row now names melee swings and melee
--    abilities. Thunder Clap, Shockwave and Intercept are not melee abilities in the client's data and stop too. The
--    CoA talent (1112834) says any critical strike and keeps its own row.
-- 5. Inferno (talent 37544 and the Mystic Enchant, 1588250; explosion 1588255): the explosion is half of the Hellfire
--    hit, which already holds its spell power; the explosion added its own 14.3% again. With the build (patch
--    F1) it is half before the enemy's resistance: damage bonuses and a critical strike no longer count on it twice.
-- Checked and already right, no rows here: Eviscerate, Crimson Tempest, Arcane, Blazing, Freezing, Ghostly, Holy and
-- Shocking Finish (rows on their first ranks, files 415 and 426), Blind Revenge, Solar Strike and Venomous Fury
-- (code).
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 72), ('spell_bonus_data', 12721), ('spell_bonus_data', 23881),
    ('spell_bonus_data', 284511), ('spell_bonus_data', 299001), ('spell_bonus_data', 910300),
    ('spell_bonus_data', 910320), ('spell_bonus_data', 910340), ('spell_bonus_data', 910360),
    ('spell_bonus_data', 910380), ('spell_bonus_data', 910400), ('spell_bonus_data', 1587522),
    ('spell_bonus_data', 1588255), ('spell_proc', -12834);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (72, 12721, 23881, 284511, 299001, 910300, 910320, 910340, 910360,
    910380, 910400, 1587522, 1588255);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(72, 0, 0, 0, 0, 'WCME: Warrior - Shield Bash (no scaling in its text)'),
(12721, 0, 0, 0, 0, 'WCME: Warrior - Deep Wounds bleed (a share of weapon damage)'),
(23881, 0, 0, 0, 0, 'WCME: Warrior - Bloodthirst (attack power only, in its script)'),
(284511, 0, 0, 0, 0, 'WCME: Saber Slash (spell power is in its script)'),
(299001, 0, 0, 0, 0, 'WCME: Umbral Wounds (a share of weapon damage)'),
(910300, 0, 0, 0, 0, 'WCME: Flamethirst (attack power only, in its script)'),
(910320, 0, 0, 0, 0, 'WCME: Hailthirst (attack power only, in its script)'),
(910340, 0, 0, 0, 0, 'WCME: Stormthirst (attack power only, in its script)'),
(910360, 0, 0, 0, 0, 'WCME: Duskthirst (attack power only, in its script)'),
(910380, 0, 0, 0, 0, 'WCME: Dawnthirst (attack power only, in its script)'),
(910400, 0, 0, 0, 0, 'WCME: Manathirst (attack power only, in its script)'),
(1587522, 0, 0, 0, 0, 'WCME: Saber Slash, Reborn (spell power is in its script)'),
(1588255, 0, 0, 0, 0, 'WCME: Inferno explosion (half of the Hellfire hit, spell power included)');

DELETE FROM `spell_proc` WHERE `SpellId` = -12834;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-12834, 0, 0, 0, 0, 0, 0x14, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0);

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('core_script', 910300), ('core_script', 910320), ('core_script', 910340), ('core_script', 910360),
    ('core_script', 910380), ('core_script', 910400);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (910300, 910320, 910340, 910360, 910380, 910400)
    AND `ScriptName` = 'spell_hero_warrior_bloodsurge_bloodthirst';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(910300, 'spell_hero_warrior_bloodsurge_bloodthirst'),
(910320, 'spell_hero_warrior_bloodsurge_bloodthirst'),
(910340, 'spell_hero_warrior_bloodsurge_bloodthirst'),
(910360, 'spell_hero_warrior_bloodsurge_bloodthirst'),
(910380, 'spell_hero_warrior_bloodsurge_bloodthirst'),
(910400, 'spell_hero_warrior_bloodsurge_bloodthirst');
