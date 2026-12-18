-- Ability review batch 30 (18 Dec 2026), group A: priority-2 code rows. Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 30 group A) unless a row below says otherwise; these rows bind it and give it data.
-- 1. Tactical Mastery (talent 12295, 12676, 12677): rank 3 keeps the client's hidden Stagger passive (20231) on you
--    (aura link), bound to spell_wcme_b30a_stagger (30 percent of each direct hit from another unit, 15 against
--    players, moved into Stagger; none with Titan's Grip, Touched by the Light or Path of Healing). Stagger itself
--    (20232, 10 sec) is bound to spell_wcme_b30a_stagger_damage (its share each second, no second mitigation, no
--    crowd control broken). Ranks 1 and 2 have no capstone; their armour, Stamina and Devastate parts are file 141's
--    links. The companions' Stamina (812295, 812676, 812677, effect 2) was flat Stamina (2/4/6); the tooltip gives a
--    percent, so our copies use percent Stamina (2/4/6 percent, as 277060 does); 812295 keeps file 141's change (no
--    weapon requirement) and so do the other two (they had none).
-- 2. En Garde! (277049, also taught by Mystic Enchant 1692842): bound to spell_wcme_b30a_en_garde, with a proc row for
--    finishing moves on the cast (to count the combo points) and on the hit (any damage class, damaging or not,
--    untriggered only). In Defensive Stance it keeps the Swashbuckling parry and Stamina buff (277060) while you hold
--    one one-handed weapon and nothing in the off hand, and in any stance each finishing move takes 0.6 sec per combo
--    point off Stagger. File 003 no longer links twin 1578501 (a Mocking Blow parry buff its own text never mentions).
-- 3. Intervene (3411): bound to spell_wcme_b30a_intervene (up to 3 enemies attacking the ally are taunted).
-- 4. Soul Leech (talent 30293, 30295, 30296): its proc row (core row, now owned here) takes every direct Shadow or Fire
--    spell hit, and spell_wcme_b30a_soul_leech keeps direct Shadow damage plus Soul Fire, Incinerate, Searing Pain and
--    Conflagrate; the chance per rank stays the spell data's 10/20/30, and the heal per rank its 20/15/20 percent
--    (each rank's tooltip prints its own value, so the client shows these). The heal (30294) is bound to
--    spell_wcme_b30a_soul_leech_heal (at most the talent's effect 0 misc value B percent of maximum health: 15). The
--    CoA ranks (1130293 chain, their own proc row and text) are unchanged.
-- 5. Enslave Demon (890): no rows. The core already teaches Summon Demon, Dismiss Demon, Revive Demon and Demon Lore
--    with it (and takes them away with it).
-- Until the build with patch 55's batch 30 group A section, the binding names spell_wcme_b30a_* do not exist: the core
-- logs them at start. Before that build rank 3's Stagger passive is a plain 30 point shield that breaks once, En Garde!
-- does nothing (its wrong twin link is gone), Intervene behaves as before, and Soul Leech may proc from any direct
-- Shadow or Fire spell hit, unfiltered and uncapped. The percent Stamina of the Tactical Mastery companions is data
-- and works at once. Safe to run again: 000-reset removes WCME: links, owned spell_dbc and spell_proc rows and every
-- spell_wcme_ binding first; this file deletes its own rows before inserting. Not tested in game: unverified.

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 12677 AND `spell_effect` = 20231;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(12677, 20231, 2, 'WCME: Tactical Mastery rank 3 applies its Stagger capstone');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 812295), ('spell_dbc', 812676), ('spell_dbc', 812677);
DELETE FROM `spell_dbc` WHERE `ID` IN (812295, 812676, 812677);
INSERT INTO `spell_dbc` VALUES
(812295, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 19, 14, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 142, 108, 80, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 139, 0, 50, 'Tactical Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(812676, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 39, 29, 3, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 142, 108, 80, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 139, 0, 50, 'Tactical Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(812677, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 59, 44, 5, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 142, 108, 80, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 64, 0, 0, 0, 0, 0, 0, 139, 0, 50, 'Tactical Mastery', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` = 20231 AND `ScriptName` = 'spell_wcme_b30a_stagger';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (20231, 'spell_wcme_b30a_stagger');
DELETE FROM `spell_script_names` WHERE `spell_id` = 20232 AND `ScriptName` = 'spell_wcme_b30a_stagger_damage';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (20232, 'spell_wcme_b30a_stagger_damage');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 277049), ('spell_proc', -30293);

DELETE FROM `spell_proc` WHERE `SpellId` = 277049;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(277049, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x3, 0x0, 0x0, 0x0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` = 277049 AND `ScriptName` = 'spell_wcme_b30a_en_garde';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (277049, 'spell_wcme_b30a_en_garde');

DELETE FROM `spell_script_names` WHERE `spell_id` = 3411 AND `ScriptName` = 'spell_wcme_b30a_intervene';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (3411, 'spell_wcme_b30a_intervene');

DELETE FROM `spell_proc` WHERE `SpellId` = -30293;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-30293, 0x24, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 0, 0, 0);
DELETE FROM `spell_script_names` WHERE `spell_id` = -30293 AND `ScriptName` = 'spell_wcme_b30a_soul_leech';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (-30293, 'spell_wcme_b30a_soul_leech');
DELETE FROM `spell_script_names` WHERE `spell_id` = 30294 AND `ScriptName` = 'spell_wcme_b30a_soul_leech_heal';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (30294, 'spell_wcme_b30a_soul_leech_heal');

-- Ability review batch 30 (18 Dec 2026), group B: priority-2 code rows (Warlock). Paraphrased; no tooltip text.
-- The behaviour is C++ (patch 55, review batch 30 group B) unless a row below says otherwise; these rows bind it and
-- give it data.
-- 1. Improved Demonic Tactics (talent 54347-54349): bound to spell_wcme_b30b_improved_demonic_tactics (the warlock's
--    demons and undead without a pet crit passive, Wild Imps included, get the talent's share of his spell crit).
--    Helper 1190101 (Improved Demonic Tactics: melee and spell crit on the pet, 15 sec, hidden, amounts set by the
--    script) is that share. The stock script (spell_warl_improved_demonic_tactics, core row -54347) keeps the demons'
--    passive part.
-- 2. Conflagrate (17962): C++ only (its damage over time ticks, 2 sec over 6 sec, and can crit, like the Reborn copy
--    1117962); no rows.
-- 3. Destructive Reach (talent 17917, 17918, rank 3 817918): C++ only (range on the warlock's damaging spells with a
--    cast time or a channel; rank 3's crit chance against targets more than 20 yards away); no rows.
-- 4. Fire and Brimstone (talent 47266-47268): the damage half is C++. The Mystic Enchant (947266, ranks 947267-947270)
--    is bound to spell_wcme_b30b_fire_and_brimstone_enchant (the talent's values are recalculated with it); its damage
--    raise counts only for Searing Pain, Incinerate, Soul Fire and Chaos Bolt (C++).
-- 5. Ruin (talent 17959, 59738-59741): C++ only (rank 5's capstone is quadrupled against targets above 75% health);
--    the rank numbers are file 301's rows (rank 5 now 33 there: 199.5 percent instead of 201); no rows here.
-- Until the build with patch 55's batch 30 group B section, the binding names spell_wcme_b30b_* do not exist: the core
-- logs them at start and these spells behave as before; helper 1190101 is unused. Safe to run again: 000-reset removes
-- owned spell_dbc rows and every spell_wcme_ binding first; this file deletes its own rows before inserting. Not tested
-- in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190101);

DELETE FROM `spell_dbc` WHERE `ID` = 1190101;
INSERT INTO `spell_dbc` VALUES
(1190101, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 52, 71, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 126, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Improved Demonic Tactics', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (54347, 54348, 54349) AND
    `ScriptName` = 'spell_wcme_b30b_improved_demonic_tactics';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(54347, 'spell_wcme_b30b_improved_demonic_tactics'),
(54348, 'spell_wcme_b30b_improved_demonic_tactics'),
(54349, 'spell_wcme_b30b_improved_demonic_tactics');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (947266, 947267, 947268, 947269, 947270) AND
    `ScriptName` = 'spell_wcme_b30b_fire_and_brimstone_enchant';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(947266, 'spell_wcme_b30b_fire_and_brimstone_enchant'),
(947267, 'spell_wcme_b30b_fire_and_brimstone_enchant'),
(947268, 'spell_wcme_b30b_fire_and_brimstone_enchant'),
(947269, 'spell_wcme_b30b_fire_and_brimstone_enchant'),
(947270, 'spell_wcme_b30b_fire_and_brimstone_enchant');
