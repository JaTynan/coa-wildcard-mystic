-- Ability review batch 52 (20 Dec 2026), group S: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 52 group S section); until then their bindings are only logged.
-- 1. Runeforged Verdict (talent 43116, 288845; Mystic Enchant 4300 is the same spell): the core rule now needs the
--    Judgement's target to carry the caster's Frost Fever or Blood Plague and counts the CoA Judgement copies too; the
--    buff it grants (288846) keeps its own data but holds one charge, so one Frost Strike, Heart Strike or Obliterate
--    uses it (the stock end-of-cast spellmod charge path). With the build the same Judgement extends those diseases by
--    2 sec each time, at most 6 sec past their normal length.
-- 2. Sacred Conduction (talent 16594, 998810; Mystic Enchant 4845 is the same spell): the stack buff (998811) is copied
--    with an empty class mask and names its targets in wcme_spellaffect_dbc (969934-969938, 969945-969948): the stock
--    and CoA Lightning Bolt and Chain Lightning rank chains, the 688012 Chain Lightning chain and the stock and CoA
--    Lightning Overload bolt chains (45284, 45297, 1145284, 1145297), which the old mask reached too, so it no longer
--    raises Lava Beam, Fulmination, Thunder Bolt, Energy Bolt, Desolate Wind Bolt or Living Lightning (live after a
--    restart). With the build new stacks of 998811 no longer refresh its duration.
-- 3. Saronite Phalanx (talent 43109, 288825; Mystic Enchant 4294 is the same spell): the buff (288826) is copied with
--    an empty class mask and names its targets in wcme_spellaffect_dbc (969900-969931): every Rune Strike, Shield Slam
--    (including the six element Shield Slam talents) and Shield of Righteousness copy, so the stacks reach all three
--    (live after a restart; it no longer reaches Runic Contagion). Rule 200 lets a dodge or block (as well as a parry)
--    restore a Bone Shield charge and grant 288826, sharing the core rule's 5 sec cooldown; the event needs the build
--    (until then the core skips the row as an unknown event, logged). With the build the restored charge stops at
--    Bone Shield's maximum.
-- 4. Searing Brand (ability 138343, 289443-289455; Mystic Enchant 4912 teaches it): ranks 2-13 take rank 1's spell
--    power share per tick (spell_bonus_data on the first rank covers the chain). The dispel strike (289456) gets 150%
--    of spell power and a copy (keeping the client's name and rank) that ignores range and line of sight, since its
--    caster may stand far from the dispeller.
--    With the build dispelling Searing Brand makes its caster hit the dispeller with it.
-- 5. Searing Rage (talent 37618, 285460 and Mystic Enchant 1693305; Mystic Enchant 4175, 986027): new proc rows let the
--    stack buffs (285461, the enchant copy's 986031) see the end of a Lava Lash or Stormstrike cast. With the build
--    each Searing Totem hit gives the owner 5 rage and a stack; at 5 stacks the next Lava Lash or Stormstrike (enchant
--    copy: Lava Lash only, 30% instead of 50% against players) deals 50% more and the cast uses the stacks up. Nothing
--    applies these buffs before the build, so the rows do nothing until then. The two passive copies carried a stray
--    1% damage modifier with no class mask, which raised every druid-family spell; SpellAffect rows 969932-969933 point
--    it at the passive itself, so it does nothing (after a restart).
-- Lead: 000-reset must put the core's Runeforged Verdict rule back: spells '20271 53407 53408' and target_aura '' on
-- enchant_spell 288845, effect 0, rule 0. Every other row is listed in wcme_owned (the core has none for these ids),
-- the rule's comment starts WCME:, bindings are spell_wcme_ names and 000-reset empties wcme_spellaffect_dbc. Safe to
-- run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 288846), ('spell_dbc', 288826),
    ('spell_dbc', 289456), ('spell_dbc', 998811), ('spell_proc', 285461), ('spell_proc', 986031), ('spell_bonus_data', 289443),
    ('spell_bonus_data', 289456);

UPDATE `coa_mystic_enchant_proc` SET `spells` = '20271 53407 53408 1120271 1153407 1153408',
    `target_aura` = CONCAT('55078 55095 55139 61951 61952 61953 61954 61955 61956 61957 61958 61959 61960 61961 ',
    '118828 365397 1155078 1155095 1255095')
    WHERE `enchant_spell` = 288845 AND `effect` = 0 AND `rule` = 0;

DELETE FROM `spell_dbc` WHERE `ID` IN (288846, 288826, 289456, 998811);
INSERT INTO `spell_dbc` VALUES
(998811, 0, 0, 0, 16, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 84024, 0, 0, 'Sacred Conduction', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288846, 0, 0, 0, 16, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 6, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 29, -101, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 16777216, 131076, 0, 16777216, 131076, 0, 0, 0, 0, 53630, 0, 62904, 0, 0, 'Runeforged Verdict', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 34, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(288826, 0, 0, 0, 0, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 29, 0, 0, 0, 0, 0, 6, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 171, 0, 1, 0, 0, 0.0, 0.0, 0.0, 49, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 49222, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5052, 1, 0, 'Saronite Phalanx', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(289456, 0, 1, 0, 65536, 8388608, 4, 0, 1048576, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 15, 0, 0, 0, 100, 0, 0, 13, 13, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 2, 0, 0, 1, 1, 0.0, 20.0, 0.0, 0, 110, -1, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1063504, 0, 3189, 0, 0, 'Searing Brand', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Dispel Damage', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 14, 133, 1500, 0, 0, 0, 0, 0, 8, 1, 0, 0, 1.0, 1.0, 0.6, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 969900 AND 969933;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(969900, 288826, 56815),
(969901, 288826, 62036),
(969902, 288826, 66217),
(969903, 288826, 1156815),
(969904, 288826, 1162036),
(969905, 288826, 1166217),
(969906, 288826, 23922),
(969907, 288826, 23923),
(969908, 288826, 23924),
(969909, 288826, 23925),
(969910, 288826, 25258),
(969911, 288826, 30356),
(969912, 288826, 47487),
(969913, 288826, 47488),
(969914, 288826, 1123922),
(969915, 288826, 1123923),
(969916, 288826, 1123924),
(969917, 288826, 1123925),
(969918, 288826, 1125258),
(969919, 288826, 1130356),
(969920, 288826, 1147487),
(969921, 288826, 1147488),
(969922, 288826, 4294056396),
(969923, 288826, 4294056376),
(969924, 288826, 4294056356),
(969925, 288826, 4294056336),
(969926, 288826, 4294056316),
(969927, 288826, 4294056296),
(969928, 288826, 53600),
(969929, 288826, 61411),
(969930, 288826, 1153600),
(969931, 288826, 1161411),
(969932, 285460, 285460),
(969933, 986027, 986027);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 969934 AND 969938;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(969934, 998811, 4294966893),
(969935, 998811, 4294966875),
(969936, 998811, 4293866893),
(969937, 998811, 4293866875),
(969938, 998811, 4294279284);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 969945 AND 969948;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(969945, 998811, 4294922012),
(969946, 998811, 4294921999),
(969947, 998811, 4293822012),
(969948, 998811, 4293821999);

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 288825 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(288825, 1, 200, 'avoided', 0, '', 100, 5000, '49222 1149222', '', '', '', '', 0, 0,
    'WCME: Saronite Phalanx: a dodged, parried or blocked melee hit restores a Bone Shield charge');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (289443, 289456);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(289443, 0, 0.09, 0, 0, 'Searing Brand: rank 1 spell power share for every rank'),
(289456, 1.5, 0, 0, 0, 'Searing Brand: dispel strike, the text''s spell power share');

DELETE FROM `spell_proc` WHERE `SpellId` IN (285461, 986031);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(285461, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x4, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(986031, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x4, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b52s_runeforged_verdict',
    'spell_wcme_b52s_sacred_conduction', 'spell_wcme_b52s_saronite_restore', 'spell_wcme_b52s_searing_brand',
    'spell_wcme_b52s_searing_rage_spend');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(288845, 'spell_wcme_b52s_runeforged_verdict'),
(998811, 'spell_wcme_b52s_sacred_conduction'),
(288826, 'spell_wcme_b52s_saronite_restore'),
(289443, 'spell_wcme_b52s_searing_brand'), (289444, 'spell_wcme_b52s_searing_brand'), (289445, 'spell_wcme_b52s_searing_brand'), (289446, 'spell_wcme_b52s_searing_brand'), (289447, 'spell_wcme_b52s_searing_brand'), (289448, 'spell_wcme_b52s_searing_brand'), (289449, 'spell_wcme_b52s_searing_brand'), (289450, 'spell_wcme_b52s_searing_brand'), (289451, 'spell_wcme_b52s_searing_brand'), (289452, 'spell_wcme_b52s_searing_brand'), (289453, 'spell_wcme_b52s_searing_brand'), (289454, 'spell_wcme_b52s_searing_brand'), (289455, 'spell_wcme_b52s_searing_brand'),
(285461, 'spell_wcme_b52s_searing_rage_spend'), (986031, 'spell_wcme_b52s_searing_rage_spend');

-- Ability review batch 52 (20 Dec 2026), group T: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 52 group T section); until then their bindings are only logged and
-- nothing here changes what a player sees.
-- 1. Seismic Shockwave (talent 37259, 282302; Mystic Enchant 1693153): with the build only melee abilities you use
--    (not triggered ones, not Shockwave) grant the stacking buff (282303): physical ones through the core rule, which
--    keeps its physical school mask (a mask of 0 would grant on any cast before the build), the others (Frost Strike,
--    Hammer of the Righteous, Gloomblade...) by the script. The proc row (core: melee-class casts, any school) is
--    unchanged. Shockwave (46968, and the Reborn copy
--    1146968) uses all stacks up once it has landed. At 3 stacks the Reborn copy also reaches 5 yards further and
--    stuns 1 sec longer (the existing helper 1582591, held only for that cast); 46968 already switched to its wider,
--    longer wave (846969) through spell_wcme_shockwave_gate. The damage per stack was already live.
-- 2. Sentinel Glaive (ability 138256, 280900; the Starcaller copy 800506 for anyone not a Starcaller): with the build
--    the Arcane part adds 3% of your maximum mana, the share the CoA Starcaller data gives 800506.
-- 3. Servant of the Old Gods (talent 37044, 278113; Mystic Enchant 1693458): its new proc row (all effects switched
--    off, so the empty trigger never fires) lets the script see Gloomblade casts. With the build each Gloomblade you
--    cast, at most once every 3 sec, makes each of your Tentacles of the Old Gods strike the Gloomblade target for
--    the talent's roll (0 to 350) plus 15 per level plus your spell power plus your attack power as Shadow damage
--    (1190530, new, server only; no coefficient of its own, credited to you).
-- 4. Shadow Born (talent 36888, 276549; Mystic Enchant 1692825): with the build the buff (276546) adds its second
--    value (15% a stack) to Shadowburn and Twilight Shock direct damage against monsters, and the next hit of either
--    uses the buff up. Twilight Shock counts because its text says it uses Shadowburn's modifiers.
-- 5. Shadow Core (talent 37296, 283038 and Mystic Enchant 1692951; Mystic Enchant 2478, 410602): new proc rows on
--    harmful spell casts (all effects switched off, so the empty dummy no longer fires on every harmful spell). With
--    the build a Mind Blast you cast adds one Molten Core charge (applying Molten Core 71165 with one charge when none
--    is up) for 283038. For 410602 it refills an active Molten Core to its full charges; with none up it applies one
--    charge and the 8 sec Shadow Core Recovery (410603), which blocks that grant while it lasts and raises the Molten
--    Core talents' proc chance by 6 (wcme_spellaffect_dbc 969939-969944 name the stock and CoA Molten Core ranks; no
--    effect until something applies 410603, which only the build does). With 410602, Molten Core being applied or
--    refreshed (spell_wcme_b52t_molten_core_mind_core on the six Molten Core buffs) applies Mind Core (410605), and the
--    next Mind Blast cast (spell_wcme_b52t_mind_core_blast) uses it up for 20% more damage.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190530), ('spell_proc', 278113),
    ('spell_proc', 283038), ('spell_proc', 410602);

DELETE FROM `spell_dbc` WHERE `ID` = 1190530;
INSERT INTO `spell_dbc` VALUES
(1190530, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 2, 0, 0, 1,
0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Servant of the Old Gods', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
'', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0,
0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 969939 AND 969944;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(969939, 410603, 47245),
(969940, 410603, 47246),
(969941, 410603, 47247),
(969942, 410603, 1147245),
(969943, 410603, 1147246),
(969944, 410603, 1147247);

DELETE FROM `spell_proc` WHERE `SpellId` IN (278113, 283038, 410602);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(278113, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x1, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(283038, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x7, 0x1, 0x0, 0x0, 0x1, 0, 100, 0, 0),
(410602, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x7, 0x1, 0x0, 0x0, 0x1, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b52t_seismic_grant',
    'spell_wcme_b52t_seismic_shockwave', 'spell_wcme_b52t_sentinel_glaive', 'spell_wcme_b52t_servant_old_gods',
    'spell_wcme_b52t_shadow_born', 'spell_wcme_b52t_shadow_core', 'spell_wcme_b52t_molten_core_mind_core',
    'spell_wcme_b52t_mind_core_blast');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(282302, 'spell_wcme_b52t_seismic_grant'), (46968, 'spell_wcme_b52t_seismic_shockwave'),
(1146968, 'spell_wcme_b52t_seismic_shockwave'), (280900, 'spell_wcme_b52t_sentinel_glaive'),
(800506, 'spell_wcme_b52t_sentinel_glaive'), (278113, 'spell_wcme_b52t_servant_old_gods'),
(276549, 'spell_wcme_b52t_shadow_born'), (283038, 'spell_wcme_b52t_shadow_core'),
(410602, 'spell_wcme_b52t_shadow_core'),
(71165, 'spell_wcme_b52t_molten_core_mind_core'), (71162, 'spell_wcme_b52t_molten_core_mind_core'),
(47383, 'spell_wcme_b52t_molten_core_mind_core'), (1171165, 'spell_wcme_b52t_molten_core_mind_core'),
(1171162, 'spell_wcme_b52t_molten_core_mind_core'), (1147383, 'spell_wcme_b52t_molten_core_mind_core'),
(8092, 'spell_wcme_b52t_mind_core_blast'), (8102, 'spell_wcme_b52t_mind_core_blast'),
(8103, 'spell_wcme_b52t_mind_core_blast'), (8104, 'spell_wcme_b52t_mind_core_blast'),
(8105, 'spell_wcme_b52t_mind_core_blast'), (8106, 'spell_wcme_b52t_mind_core_blast'),
(10945, 'spell_wcme_b52t_mind_core_blast'), (10946, 'spell_wcme_b52t_mind_core_blast'),
(10947, 'spell_wcme_b52t_mind_core_blast'), (25372, 'spell_wcme_b52t_mind_core_blast'),
(25375, 'spell_wcme_b52t_mind_core_blast'), (48126, 'spell_wcme_b52t_mind_core_blast'),
(48127, 'spell_wcme_b52t_mind_core_blast'), (1108092, 'spell_wcme_b52t_mind_core_blast'),
(1108102, 'spell_wcme_b52t_mind_core_blast'), (1108103, 'spell_wcme_b52t_mind_core_blast'),
(1108104, 'spell_wcme_b52t_mind_core_blast'), (1108105, 'spell_wcme_b52t_mind_core_blast'),
(1108106, 'spell_wcme_b52t_mind_core_blast'), (1110945, 'spell_wcme_b52t_mind_core_blast'),
(1110946, 'spell_wcme_b52t_mind_core_blast'), (1110947, 'spell_wcme_b52t_mind_core_blast'),
(1125372, 'spell_wcme_b52t_mind_core_blast'), (1125375, 'spell_wcme_b52t_mind_core_blast'),
(1148126, 'spell_wcme_b52t_mind_core_blast'), (1148127, 'spell_wcme_b52t_mind_core_blast'),
(688004, 'spell_wcme_b52t_mind_core_blast'), (688005, 'spell_wcme_b52t_mind_core_blast'),
(688006, 'spell_wcme_b52t_mind_core_blast'), (688007, 'spell_wcme_b52t_mind_core_blast'),
(983778, 'spell_wcme_b52t_mind_core_blast'), (983779, 'spell_wcme_b52t_mind_core_blast'),
(983780, 'spell_wcme_b52t_mind_core_blast'), (983781, 'spell_wcme_b52t_mind_core_blast'),
(983782, 'spell_wcme_b52t_mind_core_blast'), (983783, 'spell_wcme_b52t_mind_core_blast'),
(983784, 'spell_wcme_b52t_mind_core_blast'), (983785, 'spell_wcme_b52t_mind_core_blast'),
(983786, 'spell_wcme_b52t_mind_core_blast'), (983787, 'spell_wcme_b52t_mind_core_blast'),
(983788, 'spell_wcme_b52t_mind_core_blast'), (983789, 'spell_wcme_b52t_mind_core_blast'),
(983790, 'spell_wcme_b52t_mind_core_blast'), (1411446, 'spell_wcme_b52t_mind_core_blast'),
(1411447, 'spell_wcme_b52t_mind_core_blast'), (100645, 'spell_wcme_b52t_mind_core_blast');
