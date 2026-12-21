-- Ability review batch 61 (21 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 61 group A section); until then their bindings are only logged.
-- 1. Moonkin Form (ability 40518, 24858; its passive 24905): the passive's mana return now rolls on every direct
--    damaging spell that hits (normal or critical), at the passive's own 33% chance, instead of 15 procs a minute on
--    critical hits only (live after a restart). The core's single-target check (spell_dru_moonkin_form_passive_proc)
--    stays. With the build its armour bonus counts cloth and leather items only, as its text says (patch 55 group
--    B). The CoA copy (1124858, passive 1124905) says critical strikes and items, and keeps the core's row.
-- 2. Nature's Grasp (ability 40224, 16689 and its ranks to 53312): with the build a hit only roots the attacker, and
--    only uses a charge, when the attacker is within 15 yards and is not rooted already
--    (spell_wcme_b61a_natures_grasp). The CoA ranks (1116689 to 1153312) name neither limit and keep their own row.
-- 3. Berserk (ability 40929, 50334; the CoA copy 1150334): Mangle reaching 3 targets was already live (the core links
--    58923, CoA 1158923). With the build activating Berserk clears the cooldown of every obtainable Mangle (Bear) rank,
--    nine stock and five CoA ids (the core only cleared five stock ids; spell_wcme_b61a_berserk_mangle), and while
--    50334 is up the Savage Defense shield absorbs twice as much (spell_dru_savage_defense, patch 55).
-- 4. Faerie Fire (Feral) (ability 40225, 16857; the CoA copy 1116857): the Bear Form strike (60089) takes 18% of
--    attack power (was 15%) and the CoA strike (1160089) the 15% its text gives (was 5%; live after a restart). With
--    the build the CoA strike is cast at all (the core only applied it as an aura, which did nothing).
-- 5. Heart of the Wild (talent 40531, 17003-17005): the ranks' second value no longer raises another spell's first
--    value (it reached Devil's Claws 274349 and 978417 and shrank their energy cost cut; its own target 965437 is never
--    applied): it becomes a plain value (live after a restart). With the build Cat Form adds that 2/4/6% attack
--    power (24900) instead of half the Intellect bonus, and Bear Form no longer adds a second stamina bonus on top of
--    the talent's own (the form passive already carries it; a form passive without the talent's flag, the CoA Bear
--    Form's 1101178, gets 24899 with the talent's value). The CoA ranks (1117003, 1117004) keep the core's half.
-- Lead: 000-reset must put back the core rows this file replaces: spell_proc 24905 and spell_bonus_data 60089 and
-- 1160089 (added there). Every other row is listed in wcme_owned, bindings are spell_wcme_ names. Safe to run again:
-- this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 24905), ('spell_bonus_data', 60089),
    ('spell_bonus_data', 1160089), ('spell_dbc', 17003), ('spell_dbc', 17004), ('spell_dbc', 17005);

DELETE FROM `spell_proc` WHERE `SpellId` = 24905;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(24905, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x3, 0x0, 0x0, 0, 0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (60089, 1160089);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(60089, 0, 0, 0.18, 0, 'Faerie Fire (Feral): Bear Form strike, the text''s attack power share'),
(1160089, 0, 0, 0.15, 0, 'Faerie Fire (Feral): CoA Bear Form strike, its text''s attack power share');

DELETE FROM `spell_dbc` WHERE `ID` IN (17003, 17004, 17005);
INSERT INTO `spell_dbc` VALUES
(17003, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1,
1, 0.0, 0.0, 0.0, 2, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 137, 4, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0,
3, 0, 12, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 8388608, 0, 0, 240, 0, 0, 'Heart of the Wild', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0,
0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(17004, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1,
1, 0.0, 0.0, 0.0, 5, 3, 3, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 137, 4, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0,
3, 0, 12, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 8388608, 0, 0, 240, 0, 0, 'Heart of the Wild', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0,
0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0),
(17005, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1,
1, 0.0, 0.0, 0.0, 8, 5, 5, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 137, 4, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0,
3, 0, 12, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 8388608, 0, 0, 240, 0, 0, 'Heart of the Wild', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0,
0, 1, 0, 0, 0, 1.0, 0.0, 1.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b61a_natures_grasp',
    'spell_wcme_b61a_berserk_mangle');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(16689, 'spell_wcme_b61a_natures_grasp'), (16810, 'spell_wcme_b61a_natures_grasp'),
(16811, 'spell_wcme_b61a_natures_grasp'), (16812, 'spell_wcme_b61a_natures_grasp'),
(16813, 'spell_wcme_b61a_natures_grasp'), (17329, 'spell_wcme_b61a_natures_grasp'),
(27009, 'spell_wcme_b61a_natures_grasp'), (53312, 'spell_wcme_b61a_natures_grasp'),
(50334, 'spell_wcme_b61a_berserk_mangle'), (1150334, 'spell_wcme_b61a_berserk_mangle');

-- Ability review batch 61 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 61 group B section); until then their bindings are only logged.
-- 1. Survival of the Fittest (talent 40820, 33853-33856): the stock ranks raised the Bear Form passives' armour value
--    with their third effect and the core also cast 62069 with the same number, so the bonus came twice. The ranks are
--    copied with that effect made inert (as the CoA copies 1133853-1133856 already are), so 62069 alone gives it
--    (live after a restart). With the build 62069 raises cloth and leather armour only, as the text says.
-- 2. Improved Barkskin (talent 41035, 63410-63411): with the build the armour passive (66530; 1166530 for the CoA
--    ranks) follows the rank the character carries, not the talent table a Wildcard Hero does not use, comes back at
--    login and after learning (spell_wcme_b61b_improved_barkskin), and raises cloth and leather armour only.
-- 3. Living Spirit (talent 40823, 34151-34153): with the build rank 3 makes Rejuvenation ticks heal 50% more on
--    targets under half health. No row here.
-- 4. Nourish (ability 40279, 50464-50625): Glyph of Nourish now reaches ranks 2-5 (the core binds its script to rank 1
--    only). With the build the bonus with your Rejuvenation, Regrowth, Lifebloom or Wild Growth on the target is 50%
--    (CoA copy 1150464: 30%, its own text), and another class's HoT with the same flags no longer counts.
-- 5. Revitalize (talent 40931, 48539-48545; Mystic Enchant 222, 948539): the enchant now procs only from your
--    Rejuvenation, Wild Growth and Efflorescence ticks (its generated row took any periodic effect). The talent's
--    row (-48539, every rank) names the five druid heals of its text, direct or periodic, at chance 100 so the
--    core script alone rolls 5/10/15% and 33/67/100% (the core row took any heal of any family and let the script
--    filter: same outcome, fewer checks). With the build each talent proc restores 1% mana, 8 energy and 4 rage (it
--    refilled the whole mana bar), and rank 3 rolls 15% on HoT ticks again (two scripts each rolled), keeping the
--    Healing Touch refund.
-- Rows here are listed in wcme_owned (spell_dbc and spell_proc; the Nourish bindings as core_script); the bindings to
-- spell_wcme_ scripts are cleared by 000-reset by name. The core row -48539 is replaced and 000-reset puts it back;
-- the core has no spell_proc row for 948539 and no Nourish binding past rank 1. Safe to run again. Not tested in
-- game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 33853), ('spell_dbc', 33855), ('spell_dbc', 33856),
    ('spell_proc', 948539), ('spell_proc', -48539), ('core_script', 50466), ('core_script', 50623),
    ('core_script', 50624), ('core_script', 50625);

DELETE FROM `spell_dbc` WHERE `ID` IN (33853, 33855, 33856);
INSERT INTO `spell_dbc` VALUES
(33853, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 144, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 3, 1,
1, 1, 0.0, 0.0, 0.0, 1, -3, 10, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 137, 187, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0,
0, -1, 0, 0, 0, 6, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 961, 0, 0,
'Survival of the Fittest', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 1', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0,
0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0),
(33855, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 144, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 3, 1,
1, 1, 0.0, 0.0, 0.0, 3, -5, 21, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 137, 187, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0,
0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 961, 0, 0,
'Survival of the Fittest', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 2', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0,
0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0),
(33856, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 144, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 3, 1,
1, 1, 0.0, 0.0, 0.0, 5, -7, 32, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 137, 187, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0,
0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 961, 0, 0,
'Survival of the Fittest', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Rank 3', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0,
0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (948539, -48539);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(948539, 0, 7, 0x10, 0x4000000, 0x10000000, 0x40000, 0x2, 0x2, 0x0, 0x0, 0x0, 0, 5, 0, 0),
(-48539, 0, 7, 0x70, 0x4000000, 0x10000000, 0x44000, 0x2, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_dru_nourish'
    AND `spell_id` IN (50466, 50623, 50624, 50625);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(50466, 'spell_dru_nourish'), (50623, 'spell_dru_nourish'), (50624, 'spell_dru_nourish'), (50625, 'spell_dru_nourish');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b61b_improved_barkskin';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(63410, 'spell_wcme_b61b_improved_barkskin'), (63411, 'spell_wcme_b61b_improved_barkskin'),
(1163410, 'spell_wcme_b61b_improved_barkskin'), (1163411, 'spell_wcme_b61b_improved_barkskin');
