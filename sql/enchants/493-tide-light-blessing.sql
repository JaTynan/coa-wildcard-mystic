-- Mending Tide, One With The Light and Blessing of the Divines (25 Dec 2026, found by the combat sim). Paraphrased.
-- 1. Mending Tide: only the strongest one heals (James, 25 Dec). While the Legendary (965309) is active, the talent
--    (272657) and the Reborn enchant (1570865) do not start their own Mending Tides. Needs the build (patch F7).
-- 2. One With The Light (Legendary 979748): a Divine Storm also sets off a Holy burst around you (953385). The burst
--    hits every enemy near you, and it went off once for each enemy the Divine Storm hit: five enemies, five bursts on
--    all five. Once for each Divine Storm now: a second must pass between two bursts, as the talent has (file 215).
-- 3. Blessing of the Divines (Legendary 965476): its 35% was rolled for every ally every heal touched, ticks of other
--    talents included: about two blessings a second in a group. One a second at most now, as the Epic version's text has
--    (file 173). The text names the limit (client-patch/spell_texts.py). With the build (patch F8) its own Circle of
--    Healing no longer sets it off either. The trigger row here replaces file 018's.
-- Safe to run again. Replayed in the sim, not tested in game.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (272657, 1570865) AND `ScriptName` = 'spell_wcme_mending_tide_weaker';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(272657, 'spell_wcme_mending_tide_weaker'),
(1570865, 'spell_wcme_mending_tide_weaker');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 979748), ('spell_proc', 965476);
DELETE FROM `spell_proc` WHERE `SpellId` IN (979748, 965476);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(979748, 0, 10, 0, 131072, 0, 16, 1, 2, 0, 0, 0, 0, 100, 1000, 0),
(965476, 0, 0, 0, 0, 0, 16384, 2, 2, 0, 0, 0, 0, 0, 1000, 0);
