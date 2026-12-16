-- Ability review batch 12 (16 Dec 2026; the last #410 rows, then the first priority-1 code rows). Paraphrased; no
-- tooltip text. The other changes of this batch are C++ (patch 55, review batch 12): Celestial Bane, Aether Mangle.
-- 1. Adrenaline Junkie (285279, the Uncommon talent): its flags fired on every melee hit and did nothing. Finishers now
--    have 4% per combo point (the talent's own number) to take 6 sec off Adrenaline Rush, through the same script as the
--    Epic (1589466, file 048), with its row: cast phase, the Epic's flags. The script's case for 285279 needs the build;
--    until then the binding rolls 20% per combo point and does nothing when it fires.
-- Safe to run again: 000-reset removes every owned spell_proc row and every spell_wcme_ script binding.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 285279);
DELETE FROM `spell_proc` WHERE `SpellId` IN (285279);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(285279, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 285279 AND `ScriptName` = 'spell_wcme_finisher_combo';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (285279, 'spell_wcme_finisher_combo');
