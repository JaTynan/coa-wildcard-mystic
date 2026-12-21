-- Ability review batch 68, group A (21 Dec 2026; CODE-NEW rows). The C++ is batch 68 group A at the end of
-- patches/55-talent-fixes.ps1. Paraphrased; no tooltip text.
--
-- 1. Bloodsurge (talent 40875; 46913-46915): the proc row now also listens for ranged abilities (Heroic Throw, shots)
--    and damaging spells of no class, live after a restart. The CoA Bloodthirst (1123881) gets the core's Bloodsurge
--    script too. With the build a Bloodthirst cast with Bloodsurge up refreshes the caster's Bloodbath bleeds on the
--    target, and a Bloodsurge proced by that same Bloodthirst is kept for the next one; before the build the
--    1123881 binding is the old script (cooldown reset and buff use only).
-- 2. Brutal Pummel (talent 41047; 32512, 32513): proc rows limit it to Pummel. With the build
--    spell_wcme_b68a_brutal_pummel rolls the rank's chance for the two Sunder Armor stacks and pacifies only while
--    the warrior is below 35% health, and rank 2's interrupt damage (32515) comes from the build's hook. Before the
--    build every Pummel hit applies both Sunder stacks and the Pacify.
-- 3. Recklessness (ability 40107; 1719, CoA 1101719, Mystic Enchant 81516): 1719 now carries its attack speed
--    (986821), its range companion (991719) and helper 1190831 (stun, snare and root durations halved; 1719's own
--    effect for that names no mechanic) while it lasts, live after a restart; 81516's movement speed rides on 986821
--    through the client's SpellAffect rows. Every ability that took the crit bonus now uses a charge (the core rows
--    listed only some). With the build: one charge per ability however many targets it hits, 1719's charges are kept
--    against creatures, an ability cast at an enemy out of melee range (Heroic Throw too; not Charge, Intercept or
--    leaps) charges the warrior to it (991720), and 81516's kill during Recklessness adds 3 sec to it (986822), once
--    every 3 sec. Before the build 991719's charge does nothing (no
--    target at cast time); 81516's kill row already extends a running Recklessness, but a kill without one also
--    starts the 3 sec wait.
-- 4. Critical Block (talent 40897; 47294-47296): code only. With the build blocks stop doubling the block value and
--    instead cut what is left of a blocked hit from a creature by 8/16/25% (plus Shield Finesse's boost), not while
--    Touched by the Light (either copy) is known. No row here.
-- Rows added here are listed in wcme_owned or marked WCME:. The proc rows of -46913, 1719 and 1101719 replace core
-- rows: 000-reset puts the core's rows back with the core's own values. The 1123881 binding uses a core script name,
-- listed in wcme_owned as core_script. Safe to run again: this file deletes its own rows before inserting. Not tested
-- in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190831), ('spell_proc', -46913),
    ('spell_proc', 32512), ('spell_proc', 32513), ('spell_proc', 1719), ('spell_proc', 1101719),
    ('spell_proc', 991719), ('spell_proc', 81516), ('core_script', 1123881);

DELETE FROM `spell_dbc` WHERE `ID` = 1190831;
INSERT INTO `spell_dbc` VALUES
(1190831, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100,
0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 0,
0, 0, 0.0, 0.0, 0.0, -50, -50, -50, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 232, 232, 232, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0,
0, 0, 0, 12, 11, 7, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18965, 0, 0, 'Recklessness', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0,
1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 1719 AND `spell_effect` IN (986821, 991719, 1190831) AND
    `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(1719, 986821, 2, 'WCME: Recklessness: attack speed while it lasts'),
(1719, 991719, 2, 'WCME: Recklessness: extra range and charge while it lasts'),
(1719, 1190831, 2, 'WCME: Recklessness: shorter stuns and movement impairing effects while it lasts');

DELETE FROM `spell_proc` WHERE `SpellId` IN (-46913, 32512, 32513, 1719, 1101719, 991719, 81516);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-46913, 0, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 0, 6000, 0),
(32512, 0, 4, 0x8, 0x0, 0x0, 0x10, 0x0, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(32513, 0, 4, 0x8, 0x0, 0x0, 0x10, 0x0, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1719, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x8, 0x0, 0, 0, 0, 0),
(1101719, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x8, 0x0, 0, 0, 0, 0),
(991719, 0, 4, 0x2E604EEE, 0x0040C745, 0x02D00001, 0x1110, 0x0, 0x1, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(81516, 0, 0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x2, 0, 100, 3000, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b68a_brutal_pummel',
    'spell_wcme_b68a_recklessness_charges', 'spell_wcme_b68a_reckless_charge',
    'spell_wcme_b68a_recklessness_kill_extension');
DELETE FROM `spell_script_names` WHERE `spell_id` = 1123881 AND
    `ScriptName` = 'spell_hero_warrior_bloodsurge_bloodthirst';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(32512, 'spell_wcme_b68a_brutal_pummel'), (32513, 'spell_wcme_b68a_brutal_pummel'),
(1719, 'spell_wcme_b68a_recklessness_charges'), (1101719, 'spell_wcme_b68a_recklessness_charges'),
(991719, 'spell_wcme_b68a_reckless_charge'),
(81516, 'spell_wcme_b68a_recklessness_kill_extension'),
(1123881, 'spell_hero_warrior_bloodsurge_bloodthirst');

-- Ability review batch 68 (21 Dec 2026), group B: CODE-NEW rows (Warrior). Paraphrased; no tooltip text. The scripts
-- named here come with the next server build (patch 55's batch 68 group B section); until then their bindings are
-- only logged and helper 1190841 is unused, so nothing changes before the build.
-- 1. Focused Rage (talent 40710, 29787, 29790, 29792): no rows; the change is C++ only. With the build the rage cost
--    cut reaches every ability that costs rage (also those of other classes a Hero learns), and rank 3 gives 829792's
--    rage each time the target of your Vigilance (50720, 1150720) takes damage, at most once a second (829793).
--    Before the build only the warrior abilities in the talent's class mask cost less and the capstone does nothing.
-- 2. Improved Bloodrage (talent 40368, 12301, 12818): the rage-over-time auras of Bloodrage (29131, Reborn 1129131,
--    1569254) are bound to spell_wcme_b68b_bloodrage_ward. With the build, while one lasts and you are in Defensive
--    Stance, you take 2/4% less damage (901124 at the rank's second effect); leaving the stance ends it at once.
--    Before the build the damage reduction never applies.
-- 3. Improved Disarm (talent 40375, 12313, 12804; Reborn 1112313, 1112804): Disarm (676, Reborn 1100676) is bound to
--    spell_wcme_b68b_disarm_vulnerability. With the build a target you disarm also carries helper 1190841 (hidden,
--    damage taken up by the best Improved Disarm rank you have, 5/10%) until the disarm ends; on the Reborn Disarm only
--    the part its own damage-taken effect does not already give. Before the build only the Reborn Disarm with a
--    Reborn rank raises damage taken.
-- 4. Sword and Board (talent 40880, 46951-46953): bound to spell_wcme_b68b_sword_and_board. With the build the core
--    reads the rank's proc as any cast (not only Revenge and Devastate), and the script keeps casts that spent rage.
--    The core proc row -46951 is not changed here; before the build only Revenge and Devastate trigger it, as now.
--    The Reborn ranks (1146951 chain) keep their own Devastate and Revenge text and row.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190841);

DELETE FROM `spell_dbc` WHERE `ID` = 1190841;
INSERT INTO `spell_dbc` VALUES
(1190841, 0, 0, 0, 144, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1,
1, 1, 0.0, 0.0, 0.0, 4, -1, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 87, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0,
127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 27356, 0, 0, 'Improved Disarm', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0,
0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b68b_bloodrage_ward',
    'spell_wcme_b68b_disarm_vulnerability', 'spell_wcme_b68b_sword_and_board');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(29131, 'spell_wcme_b68b_bloodrage_ward'),
(1129131, 'spell_wcme_b68b_bloodrage_ward'),
(1569254, 'spell_wcme_b68b_bloodrage_ward'),
(676, 'spell_wcme_b68b_disarm_vulnerability'),
(1100676, 'spell_wcme_b68b_disarm_vulnerability'),
(46951, 'spell_wcme_b68b_sword_and_board'),
(46952, 'spell_wcme_b68b_sword_and_board'),
(46953, 'spell_wcme_b68b_sword_and_board');
