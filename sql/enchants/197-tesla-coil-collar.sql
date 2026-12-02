-- Tesla Coil Collar (talent 286285; pet audit group 6, 2 Dec 2026). The talent's own proc rule, made by the core from
-- the spell data, only took melee-class spells with Lightning Bolt's class mask, so no Nature spell ever counted. This
-- replaces it with a rule that sends every damaging spell cast of the player (melee, ranged, none and magic damage
-- classes; Nature school; cast phase, so once per cast and never for periodic ticks or triggered spells) to the
-- talent's script, which adds a stack of Charged (286286) or, on Earth Shock at 5 stacks, gives the pet the collar
-- (286287). The pulse (286290) is bound to the script that adds the pet's weapon damage.
-- The scripts are in the build with patches/27-tesla-coil-collar.ps1; on an older build the bindings name scripts the
-- server does not have (it logs that once at start and ignores them) and the talent then gives a Charged stack on each
-- Nature cast through its own data, without the collar.
-- Safe to run again: 000-reset removes the spell_proc row (listed in wcme_owned) and every spell_wcme_ binding first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 286285);
DELETE FROM `spell_proc` WHERE `SpellId` = 286285;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`,
    `Chance`, `Cooldown`, `Charges`) VALUES
(286285, 8, 0, 0, 0, 0, 69904, 0, 1, 0, 0, 0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (286285, 286290) AND `ScriptName` IN ('spell_wcme_tesla_coil_collar', 'spell_wcme_tesla_coil_pulse');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(286285, 'spell_wcme_tesla_coil_collar'),
(286290, 'spell_wcme_tesla_coil_pulse');
