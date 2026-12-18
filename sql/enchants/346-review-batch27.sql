-- Ability review batch 27 (18 Dec 2026), group A: priority-2 rows. Paraphrased; no tooltip text. The behaviour is
-- C++ (patch 55, review batch 27 group A); these rows bind it and give it data.
-- 1. Harnessed Energy (talent 283730, Mystic Enchant 1693223; Mystic Enchant 3718's 977745 links to it in file 004):
--    with the talent, Arcane Blast gives one charge of the buff 283732 (up to its 5, timer refreshed) in place of its
--    stacking debuff (C++ in spell_mage_arcane_blast). The core's rule that recast 283732 at full charges on every
--    Arcane Blast gets chance 0. 283732 gets a proc row (Arcane school, cast phase, 5 charges) and is bound to
--    spell_wcme_b27a_harnessed_energy: each Arcane damage spell other than Arcane Blast uses one charge, a channel
--    such as Arcane Missiles when it ends. Mystic Enchant 1235964 (1585522) has class mask 0 and no scroll: not
--    obtainable.
-- 2. Hastened Strikes (talent 283227, Mystic Enchant 1692960): its proc row now takes melee abilities as well as auto
--    attacks (once a second) and leaves out effect 1, the core rule's cut of the stock Sweeping Strikes only; it is
--    bound to spell_wcme_b27a_hastened_strikes, which takes 2 sec off both Sweeping Strikes (12328, CoA 1112328).
--    Both Sweeping Strikes are bound to spell_wcme_b27a_hastened_strikes_crit (Critical Swings 283229 while they last)
--    and the stock area strike 997604 to spell_wcme_b27a_hastened_strikes_sweep (the primary target is always among
--    its 5 targets). The CoA Sweeping Strikes' extra attack goes to the primary target when no other enemy is near
--    (C++ in spell_warr_sweeping_strikes). 1583917 has no source: not obtainable.
-- 3. Ice Barrage (talent 272427, Mystic Enchant 1692579): no longer lent the Legendary twin 1570523 (file 003; its
--    Icicles came from two spells only, never ran out and hit for a different amount). It gets its own proc row (Frost
--    damage, triggered spells included) and spell_wcme_b27a_ice_barrage: Cone of Cold, Deep Freeze's damage, Frostbolt,
--    Frostfire Bolt and Ray of Frost store an Icicle (one per cast, up to 5, 20 sec), Ice Lance launches them.
-- 4. Lunar Spirits (talent 282353, Mystic Enchant 1693048): no longer lent twin 84535 (file 004; a different text,
--    with Moonfire 90% weaker). Its placeholder row from file 004 stays (two dummies). It gets a proc row (Arcane
--    Missiles hits, triggered) and spell_wcme_b27a_lunar_spirits: a hit on an enemy with your Moonfire puts Lunar
--    Spirits 282358 on up to 5 enemies within 10 yards. 282358 takes 0.065 of spell power and 0.04225 of attack power
--    per tick, as its tooltip's formula has it (its data had 0.052 and no attack power). 1582756 has no source.
-- 5. Lunar Synergy (talent 282083, Mystic Enchant 4288): Eclipse's proc row (-48516) lets triggered spells through;
--    the C++ in aura_ascension_eclipse turns every one away except Arcane Missiles damage while Lunar Synergy is held,
--    which counts for Lunar Eclipse with Eclipse's own chance and 30 sec cooldown. The helper 282082 is bound to
--    spell_wcme_b27a_lunar_synergy_extend: 0.5 sec more Lunar Eclipse and 0.25 sec more Owlkin Frenzy (the core's
--    effect set Owlkin Frenzy to 0.25 sec). A new rule adds the two Arcane Missiles ranks the core's rule leaves out
--    (7268, 7271).
-- Until the build with patch 55's batch 27 group A section, the binding names do not exist: the core logs them at
-- start; Harnessed Energy then gives no buff at all (the rule is off here) and Arcane Blast keeps its debuff, Hastened
-- Strikes cuts no cooldown, Ice Barrage and Lunar Spirits do nothing, and Eclipse takes no Arcane Missiles damage.
-- The Lunar Spirits coefficients work at once. 000-reset puts back the core's 283730 effect 2 rule 0 chance and the
-- core's 283227 and -48516 proc rows. Safe to run again: 000-reset removes owned spell_proc and spell_bonus_data rows,
-- every spell_wcme_ binding, WCME: links and rules first; this file deletes its own rows before inserting. Not tested
-- in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 283732), ('spell_proc', 283227),
    ('spell_proc', 272427), ('spell_proc', 282353), ('spell_proc', -48516), ('spell_bonus_data', 282358);

DELETE FROM `spell_proc` WHERE `SpellId` IN (283732, 283227, 272427, 282353, -48516);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(283732, 64, 0, 0x0, 0x0, 0x0, 0x11110, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 5),
(283227, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x0, 0x0, 2, 0, 100, 1000, 0),
(272427, 16, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(282353, 64, 3, 0x200000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0, 0, 100, 0, 0),
(-48516, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x2, 0, 0, 0, 0, 0);

UPDATE `coa_mystic_enchant_proc` SET `chance` = 0 WHERE `enchant_spell` = 283730 AND `effect` = 2 AND `rule` = 0;
DELETE FROM `spell_script_names` WHERE `spell_id` = 283732 AND `ScriptName` = 'spell_wcme_b27a_harnessed_energy';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (283732, 'spell_wcme_b27a_harnessed_energy');

DELETE FROM `spell_script_names` WHERE `spell_id` = 283227 AND `ScriptName` = 'spell_wcme_b27a_hastened_strikes';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (283227, 'spell_wcme_b27a_hastened_strikes');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (12328, 1112328) AND
    `ScriptName` = 'spell_wcme_b27a_hastened_strikes_crit';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(12328, 'spell_wcme_b27a_hastened_strikes_crit'),
(1112328, 'spell_wcme_b27a_hastened_strikes_crit');
DELETE FROM `spell_script_names` WHERE `spell_id` = 997604 AND `ScriptName` = 'spell_wcme_b27a_hastened_strikes_sweep';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (997604, 'spell_wcme_b27a_hastened_strikes_sweep');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 272427 AND `spell_effect` = 1570523 AND
    `comment` LIKE 'WCME:%';
DELETE FROM `spell_script_names` WHERE `spell_id` = 272427 AND `ScriptName` = 'spell_wcme_b27a_ice_barrage';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (272427, 'spell_wcme_b27a_ice_barrage');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 282353 AND `spell_effect` = 84535 AND `comment` LIKE 'WCME:%';
DELETE FROM `spell_bonus_data` WHERE `entry` = 282358;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(282358, 0, 0.065, 0, 0.04225, 'WCME: Lunar Spirits (282353) tick, tooltip formula');
DELETE FROM `spell_script_names` WHERE `spell_id` = 282353 AND `ScriptName` = 'spell_wcme_b27a_lunar_spirits';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (282353, 'spell_wcme_b27a_lunar_spirits');

DELETE FROM `spell_script_names` WHERE `spell_id` = 282082 AND `ScriptName` = 'spell_wcme_b27a_lunar_synergy_extend';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (282082, 'spell_wcme_b27a_lunar_synergy_extend');
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 282083 AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `comment`) VALUES
(282083, 0, 200, 'damage', 0, '7268 7271', 100, 0, '', '', '', '',
    'WCME: Lunar Synergy (enchant 4288), the two Arcane Missiles ranks the core rule leaves out');

-- Ability review batch 27 (18 Dec 2026), group B. Paraphrased; no tooltip text. The behaviour is C++ (patch 55,
-- review batch 27 group B); these rows bind it and give it data.
-- 1. Nature's Fervor (talent 272282 and its Mystic Enchant 1692572; Legendary 965283 from Mystic Enchant 3567): the
--    talent gave nothing (file 003 linked it to 1570238, a different Thrash enchant of the same name; that link is
--    removed here). 272282 gets a proc row (Lacerate hits) and spell_wcme_b27b_natures_fervor, which gives the shown
--    buff 272293 and its hidden carrier 272283 when a Lacerate lands on a target at full stacks. The carrier and the
--    Legendary's buff 965284 get proc rows (the next Mangle (Bear), Faerie Fire (Feral) or Lacerate hit uses their one
--    charge) and spell_wcme_b27b_natures_fervor_empowered: Mangle tears the target's armor (272286, 965183), Faerie
--    Fire cuts your physical damage taken (272287, 965185), Lacerate takes the carrier's own damage modifier (100%,
--    the Legendary 75%) and threat buff 272280. Before, the Legendary's buff was used up by any ability and had no
--    Mangle or Faerie Fire part.
-- 2. Pack Alpha (talent 281402 and its Mystic Enchant 1693069; Epics 81139 and 1579878): 281402 and 81139 no longer
--    link the Epic 1579878 (file 003); each gets a proc row (Stormstrike and Lava Lash hits, triggered hits included)
--    and spell_wcme_b27b_pack_alpha: each strike extends Pack Alpha (954221) by 1 sec (81139: 1.5) and cuts Feral
--    Spirit's cooldown, stock 51533 or CoA 1151533, by 3 sec (81139: 5). Stock Feral Spirit is bound to
--    spell_wcme_b27b_pack_alpha_summon (its built-in Pack Alpha haste only for holders), the CoA one to
--    spell_wcme_b27b_pack_alpha_coa_summon (gives it to holders). The Epic 1579878's cut (2414046) is bound to
--    spell_wcme_b27b_pack_alpha_epic_payload so it also reaches stock Feral Spirit, and the core's rule for it now
--    needs a target that is not a player, as its text says.
-- 3. Pyroclasmic Shadows (276551, Mystic Enchant 1692824): C++ only (the core's against-monsters and against-players
--    modifiers of 276548 now count). The Pyroclasm aura link stays in file 007.
-- 4. Ragefire Cleave (284950, Mystic Enchant 1693292; Epic 982838 through its file 004 link): the core's infused strike
--    rule fired on every Cleave of a burning target. It now needs 6 Ragefire stacks (284951) and spends them. Both
--    rules also count the other Fireball and Ignite spells a Hero can have (688000-688003, Ignite 800791 and ranks
--    502020-502031); the CoA copies count through the core's copy lookup. The strike 284952 takes 0.05 of spell power
--    and 0.05 of attack power; its weapon part is C++.
-- 5. Sacred Grove (280665, ranks 280668-280670): the ranks are bound to spell_wcme_b27b_sacred_grove (allies in the
--    grove keep 280666: more healing taken, and 280667 every 2 sec) and 280667 to
--    spell_wcme_b27b_sacred_grove_recovery (2% of missing health). The instant heal takes 0.1 of spell power and 0.06
--    of attack power, as the tooltip's formula has it; the recovery takes none.
-- Until the build with patch 55's batch 27 group B section, the binding names do not exist: the core logs them at
-- start; Nature's Fervor and Pack Alpha then do nothing, the Legendary Nature's Fervor buff waits for one of its three
-- abilities, stock Feral Spirit still gives everyone Pack Alpha, the grove gives allies nothing. The Ragefire rules
-- and the coefficients work at once (the infused strike keeps no weapon damage until the build).
-- 000-reset puts the core's Ragefire Cleave and Pack Alpha (1579878) rule values back. Safe to run again: 000-reset
-- removes owned spell_proc and spell_bonus_data rows, every spell_wcme_ binding and the WCME: links (file 003 puts
-- them back before this file removes them again); this file deletes its own rows before inserting. Not tested in
-- game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 272282), ('spell_proc', 272283),
    ('spell_proc', 965284), ('spell_proc', 281402), ('spell_proc', 81139), ('spell_bonus_data', 284952),
    ('spell_bonus_data', 280665), ('spell_bonus_data', 280668), ('spell_bonus_data', 280669),
    ('spell_bonus_data', 280670), ('spell_bonus_data', 280667);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 272282 AND `spell_effect` = 1570238 AND `type` = 2;
DELETE FROM `spell_proc` WHERE `SpellId` IN (272282, 272283, 965284);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272282, 0, 0, 0x0, 0x0, 0x0, 0x10010, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(272283, 0, 0, 0x0, 0x0, 0x0, 0x10010, 0x0, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(965284, 0, 0, 0x0, 0x0, 0x0, 0x10010, 0x0, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE (`spell_id` = 272282 AND `ScriptName` = 'spell_wcme_b27b_natures_fervor') OR
    (`spell_id` IN (272283, 965284) AND `ScriptName` = 'spell_wcme_b27b_natures_fervor_empowered');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(272282, 'spell_wcme_b27b_natures_fervor'),
(272283, 'spell_wcme_b27b_natures_fervor_empowered'),
(965284, 'spell_wcme_b27b_natures_fervor_empowered');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (281402, 81139) AND `spell_effect` = 1579878 AND `type` = 2;
DELETE FROM `spell_proc` WHERE `SpellId` IN (281402, 81139);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(281402, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(81139, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0);
DELETE FROM `spell_script_names` WHERE (`spell_id` IN (281402, 81139) AND `ScriptName` = 'spell_wcme_b27b_pack_alpha')
    OR (`spell_id` = 51533 AND `ScriptName` = 'spell_wcme_b27b_pack_alpha_summon')
    OR (`spell_id` = 1151533 AND `ScriptName` = 'spell_wcme_b27b_pack_alpha_coa_summon')
    OR (`spell_id` = 2414046 AND `ScriptName` = 'spell_wcme_b27b_pack_alpha_epic_payload');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(281402, 'spell_wcme_b27b_pack_alpha'),
(81139, 'spell_wcme_b27b_pack_alpha'),
(51533, 'spell_wcme_b27b_pack_alpha_summon'),
(1151533, 'spell_wcme_b27b_pack_alpha_coa_summon'),
(2414046, 'spell_wcme_b27b_pack_alpha_epic_payload');
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_not_player' WHERE `enchant_spell` = 1579878 AND
    `effect` = 0 AND `rule` = 0;

UPDATE `coa_mystic_enchant_proc` SET `target_aura` = '133 143 145 3140 8400 8401 8402 10148 10149 10150 10151 12654 '
    '25306 27070 38692 42832 42833 688000 688001 688002 688003 800791 502020 502021 502022 502023 502024 502025 '
    '502026 502027 502028 502029 502030 502031' WHERE `enchant_spell` = 284950 AND `effect` IN (1, 2) AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'stacks:284951>=6', `consume_aura` = '284951' WHERE
    `enchant_spell` = 284950 AND `effect` = 2 AND `rule` = 0;
DELETE FROM `spell_bonus_data` WHERE `entry` = 284952;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(284952, 0.05, 0, 0.05, 0, 'Ragefire Cleave: infused strike, 0.05 spell power and 0.05 attack power');

DELETE FROM `spell_script_names` WHERE (`spell_id` IN (280665, 280668, 280669, 280670) AND
    `ScriptName` = 'spell_wcme_b27b_sacred_grove') OR (`spell_id` = 280667 AND
    `ScriptName` = 'spell_wcme_b27b_sacred_grove_recovery');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(280665, 'spell_wcme_b27b_sacred_grove'),
(280668, 'spell_wcme_b27b_sacred_grove'),
(280669, 'spell_wcme_b27b_sacred_grove'),
(280670, 'spell_wcme_b27b_sacred_grove'),
(280667, 'spell_wcme_b27b_sacred_grove_recovery');
DELETE FROM `spell_bonus_data` WHERE `entry` IN (280665, 280668, 280669, 280670, 280667);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280665, 0.1, 0, 0.06, 0, 'Sacred Grove rank 1: instant heal, 0.1 spell power and 0.06 attack power'),
(280668, 0.1, 0, 0.06, 0, 'Sacred Grove rank 2: instant heal, 0.1 spell power and 0.06 attack power'),
(280669, 0.1, 0, 0.06, 0, 'Sacred Grove rank 3: instant heal, 0.1 spell power and 0.06 attack power'),
(280670, 0.1, 0, 0.06, 0, 'Sacred Grove rank 4: instant heal, 0.1 spell power and 0.06 attack power'),
(280667, 0, 0, 0, 0, 'Sacred Grove: recovery, a share of missing health, no spell or attack power');
