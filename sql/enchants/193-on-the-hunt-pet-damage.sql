-- On the Hunt (Wildcard talent 282164; pet audit group 6, 2 Dec 2026): Mend Pet now raises your pet's damage by 15%,
-- as the tooltip says. Only the longer Mend Pet worked: the damage part (effect 0, trigger 282165, a 4-second buff on
-- the pet) had no proc flags and no spell_proc row, so it never fired. It now fires through spell_wcme_enchant_action
-- when Mend Pet lands and on each of its heal ticks (every 3 sec), so the buff stays up while Mend Pet is on the pet.
-- 282165 targets the caster's pet with no creature type limit, so it reaches every pet kind. Data only (the action
-- script is in every build since build6). Safe to run again; 000-reset removes these rows first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 282164);
DELETE FROM `spell_proc` WHERE `SpellId` = 282164;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(282164, 0, 0, 0, 0, 0, 0x44400, 7, 2, 0, 0, 0, 0, 100, 0, 0);
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 282164;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(282164, 0,
    '136 3111 3661 3662 13542 13543 13544 27046 33976 48989 48990 818058 1100136 1103111 1103661 1103662 1113542 1113543 1113544 1127046 1133976 1148989 1148990 2090022', 0, '', '', 100, 0, 'cast_self', '282165', 0,
    'On the Hunt: Mend Pet (landing and each tick) gives the pet +15% damage for 4 sec');
DELETE FROM `spell_script_names` WHERE `spell_id` = 282164 AND `ScriptName` = 'spell_wcme_enchant_action';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (282164, 'spell_wcme_enchant_action');
