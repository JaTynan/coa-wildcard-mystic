-- Ability review batch 82 (21 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Shield Mastery (talent 40705; 29598, 29599): the block value and the shorter Shield Block cooldown only counted
--    in Defensive Stance (stance field on the passive), which the text does not say. Its CoA copy (1129598, 1129599)
--    and its Mystic Enchant (1329599) have no such limit, and Shield Block itself works in every stance. These rows are
--    the client's own with the stance field cleared. Data only: live at the next start.
-- 2. Shield Bash (40005): code in patch 55's batch 82 group A section (next build): interrupts of different classes
--    share their cooldown. Before the build only Shield Bash and Pummel share it. No rows.
-- 3. Puncture (40370), Resolve (40704), Shield Block (40137): no change here.
-- Safe to run again: 000-reset removes owned spell_dbc rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 29598), ('spell_dbc', 29599);

DELETE FROM `spell_dbc` WHERE `ID` IN (29598, 29599);
INSERT INTO `spell_dbc` VALUES
(29598, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 14, -10001, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 150, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 4096, 0, 0, 0, 0, 0, 0, 0, 2007, 0, 50, 'Shield Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(29599, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 29, -20001, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 150, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 4096, 0, 0, 0, 0, 0, 0, 0, 2007, 0, 50, 'Shield Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- Ability review batch 82 (21 Dec 2026), group B: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Shield Slam (ability 40245, 23922-47488): the magic dispel is a second spell (823922) that rolled its own miss,
--    dodge and parry after the slam had already landed, so a slam that hit often removed nothing. It now always lands
--    when the slam lands (attribute only; the dispel resistance of the effect itself still counts). The
--    elemental Shield Slams and Shield Strike use the same dispel spell and gain the same.
-- 2. Shield Specialization (talent 40675): the talent ranks are fine. Its Mystic Enchants (912298 and 1312727) and the
--    top ranks of the Reborn talent (1112298 chain) had no proc row of their own, so the core's default gave the rage on
--    ordinary hits taken and never on a dodge or parry. Same rule as the talent's core row: block, dodge or parry.
-- 3. Shockwave (talent ability 40881, 46968): both of its waves (846968, Seismic 846969) hit only a 24 degree sliver:
--    their cone target type is the 24 degree one, and the core's wide-cone row names 46968, which has no cone of its
--    own. Both now use the 104 degree frontal cone type the Reborn copy (1146968) has. The stun lasted 3 sec where the
--    ability's text gives 4 (as the Reborn copy does); the Seismic wave keeps its extra second, so 5.
--    The racial Stonebreaker Shockwave (15001234) triggers the same pair and let both fire: it now uses the same gate
--    and spends the Seismic stacks as 46968 does.
-- 4. Shield Wall (40070), Spell Reflection (40244): no change here.
-- Data only: live at the next start. Safe to run again: 000-reset removes owned rows first; this file deletes its own
-- rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 823922), ('spell_dbc', 846968), ('spell_dbc', 846969),
('spell_proc', 912298), ('spell_proc', 1312727), ('spell_proc', -1112298);

DELETE FROM `spell_dbc` WHERE `ID` IN (823922, 846968, 846969);
INSERT INTO `spell_dbc` VALUES
(823922, 0, 0, 0, 262160, 0, 0, 327680, 0, 0, 0, 0, 131072, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 40, 40, 0, 1, 0, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 64, 0, 38, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 413, 0, 0, 'Shield Slam - Dispel', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(846968, 1201, 0, 0, 327696, 0, 1073741824, 0, 0, 0, 0, 25165824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 60, 60, 35, 1, 150, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 2, 3, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, 47, 12, 0, 0, 104, 104, 0, 0, 0, 0, 13, 13, 0, 12, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10703, 0, 2777, 0, 0, 'Shockwave', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 32768, 0, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(846969, 1201, 0, 0, 327696, 0, 1073741824, 0, 0, 0, 0, 25165824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 60, 60, 28, 1, 150, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 2, 3, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, 47, 12, 0, 0, 104, 104, 0, 0, 0, 0, 18, 18, 0, 12, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21879, 0, 2777, 0, 0, 'Seismic Shockwave', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 32768, 0, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 15001234
    AND `ScriptName` IN ('spell_wcme_shockwave_gate', 'spell_wcme_b52t_seismic_shockwave');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(15001234, 'spell_wcme_shockwave_gate'),
(15001234, 'spell_wcme_b52t_seismic_shockwave');

DELETE FROM `spell_proc` WHERE `SpellId` IN (912298, 1312727, -1112298);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(912298, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x0, 0x0, 0, 0, 0, 0),
(1312727, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x0, 0x0, 0, 0, 0, 0),
(-1112298, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x0, 0x0, 0, 0, 0, 0);
