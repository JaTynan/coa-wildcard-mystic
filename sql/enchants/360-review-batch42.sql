-- Ability review batch 42 (20 Dec 2026), group C: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 42 group C section) for its main clause.
-- 1. Debilitating Roar (talent 37376, 283530; Mystic Enchant 1692975 teaches the same spell): the talent's modifiers
--    name only Challenging Roar (druid class flag), so the Shout got its Echo (file 149) but not the extra second or
--    the shorter cooldown. spell_wcme_b42c_debilitating_shout (Challenging Shout 1161, CoA 1101161) takes the talent's
--    12 sec off the Shout's cooldown after each cast and, on the CoA Shout (no damage effect for the Echo to change),
--    gives each target the stock Shout's aura with the Echo's 15% less damage done; the build lets the talent's
--    duration modifier reach both Shouts. The Roar half already works from the client data.
-- 2. Demonic Reoccurence (talent 36583, 272730; Mystic Enchant 1692599): the build takes 10 points off the
--    Metamorphosis damage bonus against players and their pets while the talent's companion (272731) is up (file 140
--    blanked that effect because the core could not limit it to players). New SpellAffect rows let the companions reach
--    the CoA Metamorphosis (1147241) and its stun and snare helper (1154817) as they reach the stock ones (the crit
--    helper 1154879 is already named in the client data). The Legendary of the same name (1570995) no longer links the
--    talent as its twin (its file 001 row is removed): its own data and script already do its own text (a flat 75 sec
--    cooldown cut, half the armour, no crit or stun cut), and the link stacked the talent's halved cooldown and 90%
--    armour cut on top. Assumed: the cut against players follows Metamorphosis at the moment each hit or tick lands,
--    so a damage over time spell applied in the form that ticks after it ends is not cut, and one applied before it
--    that ticks inside it is (under 10% error on those ticks).
-- 3. Desynchronization (138243, 280795): spell_wcme_b42c_desynchronization resyncs the target (280796, no health
--    regeneration) when the disarm ends for any reason but death. The Chronomancer copy (561310) gets the same for
--    casters who do not use the Chronomancer's class code (the core's own script covers those who do, with 561388).
--    280796's second effect (all healing taken -101%) is not in the text: our copy of 280796 (spell_dbc, owned) is
--    the client's row with that effect blanked, so only the no-regeneration effect is left.
-- 4. Devil's Claws (talent 36699, 274348 and Mystic Enchant 1692692; CoA Mystic Enchant 1235485, 1573349): the rule's
--    trigger was a bare dummy. spell_wcme_b42c_devils_claws adds 7 sec of the buff (274349, CoA 1573350) on a Searing
--    Pain cast and 15 sec on Berserk, up to 30 sec in all (assumed cap; the text gives none). Rule 200 adds the CoA
--    Searing Pain ranks and the CoA Berserk to the talent; the CoA copy gets the core's rule script, its proc row and a
--    rule with every rank. Cat-a-clysm's hidden helper (274381, CoA 1573379) now adds 7 sec per talent copy the caster
--    has, instead of force-casting a 1 sec buff that reset the time (spell_wcme_b42c_devils_claws_cataclysm). Proc rows
--    make the buff's fire hit with 7% mana (274370, CoA 1573352) fire on Claw, Shred, Ravage and Mangle (Cat) hits;
--    the CoA buff's own flags leave out Ravage, as its text does. The energy cost cut already worked from the data.
-- 5. Doppelganger (talent 37554, 284943; Mystic Enchants 982834 and 1588513): proc rows on Vanish (rogue class flag,
--    stock and CoA ranks, cast step) and spell_wcme_b42c_doppelganger summon creature 350002 (made here from the Mirror
--    Image template 31216 if the id is free: no script, NullCreatureAI, no experience) for the summon spell's 4 sec.
--    The build gives it the rogue's look, faction, level, health and run speed, sends it running in a random
--    direction and puts it on the threat list of every enemy that had the rogue.
-- Lead: no 000-reset change. Every binding is spell_wcme_ except the CoA Devil's Claws copy's
-- spell_ascension_mystic_enchant_proc, which 000-reset's core_script list already names (listed in wcme_owned as
-- core_script). The rules' comments start WCME:, the spell_proc and spell_dbc rows and the creature are listed in
-- wcme_owned, and 000-reset empties wcme_spellaffect_dbc.
-- Until the build: the bindings name unknown scripts (logged); the Devil's Claws rules then cast the bare dummy and the
-- buff's proc rows do nothing without the buff; Vanish's proc rows cast the summon spell itself, whose guardian follows
-- the rogue and shows the template's invisible model; the SpellAffect rows, 280796's copy and the Legendary's
-- unlinking (file 001) work at once.
-- Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 274349), ('spell_proc', 1573350),
    ('spell_proc', 1573349), ('spell_proc', 284943), ('spell_proc', 982834), ('spell_proc', 1588513),
    ('core_script', 1573349), ('spell_dbc', 280796);

DELETE FROM `spell_dbc` WHERE `ID` = 280796;
INSERT INTO `spell_dbc` VALUES
(280796, 0, 0, 0, 327696, 134218240, 1073741824, 0, 536872960, 0, 41943040, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0,
0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 18, 18, 32, 0, 0, 0, 0, 0, 4, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -11, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 294, 0, 0, 0, 0,
0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, -2, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2651, 0,
114749, 0, 50, 'Resynchronization', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 'Debuff', '',
'', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '',
'', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1250, 0, 0, 0,
0, 0, 0, 1, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (1161, 1101161, 280795, 561310, 274348, 1573349, 274381, 1573379,
    284943, 982834, 1588513) AND `ScriptName` IN ('spell_wcme_b42c_debilitating_shout',
    'spell_wcme_b42c_desynchronization', 'spell_wcme_b42c_devils_claws', 'spell_wcme_b42c_devils_claws_cataclysm',
    'spell_wcme_b42c_doppelganger');
DELETE FROM `spell_script_names` WHERE `spell_id` = 1573349 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1161, 'spell_wcme_b42c_debilitating_shout'),
(1101161, 'spell_wcme_b42c_debilitating_shout'),
(280795, 'spell_wcme_b42c_desynchronization'),
(561310, 'spell_wcme_b42c_desynchronization'),
(274348, 'spell_wcme_b42c_devils_claws'),
(1573349, 'spell_wcme_b42c_devils_claws'),
(1573349, 'spell_ascension_mystic_enchant_proc'),
(274381, 'spell_wcme_b42c_devils_claws_cataclysm'),
(1573379, 'spell_wcme_b42c_devils_claws_cataclysm'),
(284943, 'spell_wcme_b42c_doppelganger'),
(982834, 'spell_wcme_b42c_doppelganger'),
(1588513, 'spell_wcme_b42c_doppelganger');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (962300, 962301);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(962300, 272731, 1147241),
(962301, 272730, 1154817);

DELETE FROM `spell_proc` WHERE `SpellId` IN (274349, 1573350, 1573349, 284943, 982834, 1588513);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(274349, 0, 7, 0x18000, 0x400, 0x40000, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1573350, 0, 7, 0x8000, 0x400, 0x40000, 0x10, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1573349, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 0, 0, 0),
(284943, 0, 8, 0x800, 0x0, 0x0, 0x1400, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(982834, 0, 8, 0x800, 0x0, 0x0, 0x1400, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1588513, 0, 8, 0x800, 0x0, 0x0, 0x1400, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND
    `enchant_spell` IN (274348, 1573349);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(274348, 0, 200, 'cast', 0, '1105676 1117919 1117920 1117921 1117922 1117923 1127210 1130459 1147814 1147815 1150334',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Devil''s Claws from the CoA Searing Pain ranks and the CoA Berserk'),
(1573349, 0, 200, 'cast', 0, '5676 17919 17920 17921 17922 17923 27210 30459 47814 47815 50334 1105676 1117919 '
    '1117920 1117921 1117922 1117923 1127210 1130459 1147814 1147815 1150334', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Devil''s Claws (CoA) from Searing Pain and Berserk, stock and CoA');

DROP TEMPORARY TABLE IF EXISTS `wcme_new_creature`;
CREATE TEMPORARY TABLE `wcme_new_creature` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_creature` VALUES (350002);
DELETE FROM `wcme_new_creature` WHERE `id` IN (SELECT `entry` FROM `creature_template`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', `id` FROM `wcme_new_creature`;
DROP TEMPORARY TABLE `wcme_new_creature`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template` SELECT * FROM `creature_template` WHERE `entry` = 31216;
UPDATE `wcme_tmp_creature_template` SET `entry` = 350002, `name` = 'Doppelganger', `subname` = '', `IconName` = '',
    `AIName` = 'NullCreatureAI', `ScriptName` = '', `ExperienceModifier` = 0, `lootid` = 0, `pickpocketloot` = 0,
    `skinloot` = 0, `mingold` = 0, `maxgold` = 0;
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template` WHERE `entry` IN
    (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template`;

DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template_model`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template_model` SELECT * FROM `creature_template_model` WHERE
    `CreatureID` = 31216;
UPDATE `wcme_tmp_creature_template_model` SET `CreatureID` = 350002;
INSERT IGNORE INTO `creature_template_model` SELECT * FROM `wcme_tmp_creature_template_model` WHERE `CreatureID` IN
    (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template_model`;

-- Ability review batch 42 (20 Dec 2026), group D: CODE-NEW rows. Paraphrased; no tooltip text.
-- 1. Destructive Bargain (talent 36947, 277185; Mystic Enchant 1693421 teaches the same spell): the stacking buff
--    (277186) gives its damage against monsters with a modifier kind the core ignores, so bonus rule 200 gives it
--    instead: the buff's effect 0 (8% per stack, up to 5) on every Incinerate, Soul Fire and Beam of Hatred damage
--    spell a Hero can get (stock and CoA ranks, both Beam of Hatred lines), monsters only. The casting speed, mana cost
--    and global cooldown modifiers already reach Incinerate and Soul Fire; the C++ (patch 55, batch 42 group D) adds
--    Beam of Hatred, which has no class flags. The Mystic Enchant copy 1578884 (card 1236110, class mask 0) is not
--    Hero-obtainable and is unchanged.
-- 2. Direct Command (talent 37395, 283666; Mystic Enchant 1693218; Mystic Enchant copy 966052, card 3630): the one
--    extra target already works (jump target modifier). The damage modifiers use kinds the core ignores, so two bonus
--    rules each give it instead on the Seal of Command hits (stock 20424, CoA 1120424-1120429 and Consecrated
--    Strikes' 278746): 283666 gives 20% on every target and 15 more on monsters (35%); 966052 gives 20% and 10 more on
--    monsters (30%). Players and their pets get the player share. The enchant's text says it does not stack with the
--    talent, which is always at least as strong: its rules carry the condition lacks:283666 (the build adds it to the
--    bonus table), so they give nothing while the talent's aura is up.
-- 3. Devouring (talent 37141, 281521; Mystic Enchant 1693084; Mystic Enchant copy 81211, card 579): the refresh
--    helpers 281523 and 986189 are bound to spell_wcme_b42d_devouring_refresh, which refreshes your own Devouring
--    Plague of any rank (stock or CoA), not rank 1 only, and for the talent (281523 names it) the Devour Mind disease
--    (287860 ranks, which uses Devouring Plague's modifiers). Rule 200 lets the talent's refresh fire on a target
--    that carries only Devour Mind's disease. 81211 had no proc row and no rule: rule 200 and the proc row make
--    Warlock damage over time spells (the talent's list less the Death Knight ones) refresh the plague through 986189;
--    its text names Devouring Plague only, so its rule asks for a Devouring Plague on the target and 986189 refreshes
--    nothing else. Its 6 sec shorter plague is its own modifier and already works.
-- 4. Divine Guidance (talent 36595, 272883; Mystic Enchant 1692610): the grant on Penance damage already works. Its
--    buff 272885 now has a proc row: each Penance heal bolt (stock and CoA ranks) spends one of its 3 charges (4 with
--    Spirited Penance) and, through spell_wcme_b42d_penance_empowerment, heals up to 5 group members within 8 yards of
--    the bolt's target with Penitent Blessing (272888) and cuts the active cooldown of Penance by 1 sec. The 40%
--    healing modifier names only the stock heal bolts in SpellAffect.dbc; the rows below add the CoA ones.
--    272888 takes 0.15 of spell power and 0.03 of attack power.
-- 5. Divine Judgement (talent 36596, 272884; Mystic Enchant 1692609): 272884 had the client's any-helpful-spell proc
--    flag and no rule, so its buff came from every heal; it is now bound to the core's rule script with rule 200:
--    Penance heals only. Its buff 272886 gets a proc row: each Penance or Icy Penance damage bolt spends a charge,
--    casts Penitent Burst (272887) at the bolt's target (the spell itself hits up to 5 enemies within 8 yards) and cuts
--    the active cooldown of Penance by 1 sec (the same C++). Its damage modifiers use kinds the core ignores, so
--    bonus rules give 75% on every target (its effect 1) and 25 more on monsters (100%, its effect 0). 272887 takes
--    0.15 of spell power and 0.1125 of attack power.
-- Lead: no 000-reset change. Bindings to the core's spell_ascension_mystic_enchant_proc (272884, 81211) are listed in
-- wcme_owned as core_script; every other binding is spell_wcme_, every rule comment starts WCME:, spell_proc and
-- spell_bonus_data rows are listed in wcme_owned, and wcme_spellaffect_dbc is emptied by 000-reset.
-- Until the build: the Penance buffs spend their charges but neither heal nor explode; their default proc action
-- casts 272889, which already cuts the stock Penance and Icy Penance cooldowns by 1 sec but not the CoA Penance's;
-- the refresh helpers keep refreshing rank 1 only, and for 81211 that is any caster's rank 1 Devouring Plague on the
-- target (temporary); Beam of Hatred misses the bargain's modifiers; the core skips the Direct Command enchant's two
-- rules as an unknown condition (logged), so the enchant gives no bonus. The other bonus rules, the Divine Judgement
-- rule and the power shares work at once (the SpellAffect rows need a restart). Safe to run again: this file deletes
-- its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 81211), ('spell_proc', 272884),
    ('spell_proc', 272885), ('spell_proc', 272886), ('spell_bonus_data', 272887), ('spell_bonus_data', 272888),
    ('core_script', 81211), ('core_script', 272884);

DELETE FROM `coa_mystic_enchant_bonus` WHERE `comment` LIKE 'WCME:%' AND
    ((`enchant_spell` = 277186 AND `rule` = 200) OR
    (`enchant_spell` IN (283666, 966052, 272886) AND `rule` IN (200, 201)));
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(277186, 0, 200, 'damage', '29722 29735 29736 300946 300947 300948 300949 32231 47837 47838 1129722 1129730 1129731 1129732 1132231 1147837 1147838 6353 6367 6368 17924 27211 30545 47824 47825 1106353 1117924 1106265 1130545 1147824 1147825 278001 278165 278166 278167 278168 278169 902187 902210 902211 902212 902213 902214', 0, 0, '', '', '', 0, 'target_monster', 0, 1,
    'WCME: Destructive Bargain, the buff''s effect 0 per stack on its three spells against monsters'),
(283666, 2, 200, 'damage', '20424 1120424 1120426 1120427 1120428 1120429 278746', 0, 0, '', '', '', 0, '', 0, 1,
    'WCME: Direct Command, Seal of Command deals the talent''s effect 2 percent more'),
(283666, 0, 201, 'damage', '20424 1120424 1120426 1120427 1120428 1120429 278746', 0, 0, '', '', '', 0, 'target_monster', 15, 1,
    'WCME: Direct Command, 15 more on monsters (35 in all, the talent''s effect 0)'),
(966052, 2, 200, 'damage', '20424 1120424 1120426 1120427 1120428 1120429 278746', 0, 0, '', '', '', 0, 'lacks:283666', 0, 1,
    'WCME: Direct Command enchant, Seal of Command deals its effect 2 percent more'),
(966052, 0, 201, 'damage', '20424 1120424 1120426 1120427 1120428 1120429 278746', 0, 0, '', '', '', 0, 'target_monster lacks:283666', 10, 1,
    'WCME: Direct Command enchant, 10 more on monsters (30 in all, its effect 0)'),
(272886, 1, 200, 'damage', '47666 47667 302008 302009 302010 302011 52998 52999 53000 1147666 1152998 1152999 1153000 92758 302043 302044 302045 302046 92759 92760 92761 271324 271337 271338 271339 271340 271333 271334 271335', 0, 0, '', '', '', 0, '', 0, 1,
    'WCME: Divine Judgement, Penance bolts deal the buff''s effect 1 percent more'),
(272886, 0, 201, 'damage', '47666 47667 302008 302009 302010 302011 52998 52999 53000 1147666 1152998 1152999 1153000 92758 302043 302044 302045 302046 92759 92760 92761 271324 271337 271338 271339 271340 271333 271334 271335', 0, 0, '', '', '', 0, 'target_monster', 25, 1,
    'WCME: Divine Judgement, 25 more on monsters (100 in all, the buff''s effect 0)');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND
    `enchant_spell` IN (272884, 81211, 281521);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(272884, 0, 200, 'heal', 0, '47540 47549 47666 47667 47750 47757 47758 47762 47763 47805 52983 52984 52985 52986 52987 52988 52998 52999 53000 53001 53002 53003 53005 53006 53007 285634 301080 301990 301991 301992 301993 301994 301995 301996 301997 302000 302001 302002 302003 302004 302005 302006 302007 302008 302009 302010 302011 977914 983925 983926 997033 1147540 1147666 1147750 1147757 1147758 1152983 1152984 1152985 1152986 1152987 1152988 1152998 1152999 1153000 1153001 1153002 1153003 1153005 1153006 1153007 1247540 1590305 1590306 1590307 1590308 1590309 1590310 1590311 1590312 1590313 1590314', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Divine Judgement from Penance heals only'),
(81211, 0, 200, 'hit', 0, '172 348 603 618 619 707 980 981 1014 1094 2941 6217 6222 6223 7648 11665 11667 11668 11671 11672 11711 11712 11713 18376 18671 21068 23439 23642 25309 25311 27215 27216 27218 27243 27251 27252 27253 27285 27292 27293 27294 28829 30108 30124 30404 30405 30910 30938 31117 31405 32063 32197 32863 32865 34438 34439 35183 36123 37113 38252 39212 39367 39621 41988 43523 43991 44141 44267 46191 47782 47810 47811 47812 47813 47831 47832 47833 47834 47835 47836 47841 47843 47863 47864 47867 56898 58811 65813 68157 68158 68159 69404 70388 70904 71112 85423 93720 145010 254504 281751 281752 281753 281754 281755 281756 281757 281758 281759 281760 281761 340029 351081 365400 372361 434344 511003 511004 511005 900980 901866 901867 992024 1100172 1100348 1100603 1100707 1100980 1101014 1101094 1102941 1106217 1106222 1106223 1107648 1111665 1111667 1111668 1111671 1111672 1111711 1111712 1111713 1118376 1118671 1121068 1123642 1125309 1125311 1127215 1127216 1127218 1127243 1127285 1128829 1130108 1130404 1130405 1130910 1130938 1131117 1131405 1132063 1132197 1132863 1132865 1134438 1134439 1135183 1136123 1137113 1138252 1139212 1139367 1139621 1141988 1143523 1143991 1144141 1144267 1146191 1147782 1147810 1147811 1147812 1147813 1147831 1147832 1147833 1147834 1147835 1147836 1147841 1147843 1147863 1147864 1147867 1156898 1158811 1165813 1168157 1168158 1168159 1169404 1170388 1170904 1171112 1230108 1400672 1400848 1401207 1401480 1401594 1403441 1406722 1406723 1412167 1412171 1570915 1570916 1570917 10002941 10006223 10011671 10021068', 100, 0, '', '2944 19276 19277 19278 19279 19280 25467 48299 48300', '', '', '', 0, 0,
    'WCME: Devouring enchant, Warlock damage over time spells refresh your Devouring Plague'),
(281521, 1, 200, 'hit', 0, '172 348 603 618 619 707 980 981 1014 1094 2941 6217 6222 6223 7648 11665 11667 11668 11671 11672 11711 11712 11713 18376 18671 21068 23439 23642 25309 25311 27215 27216 27218 27243 27251 27252 27253 27285 27292 27293 27294 28829 30108 30124 30404 30405 30910 30938 31117 31405 32063 32197 32863 32865 34438 34439 35183 36123 37113 38252 39212 39367 39621 41988 43523 43991 44141 44267 45462 45477 45513 46191 46496 46497 46498 46499 46500 46507 46508 46509 46510 46511 47782 47810 47811 47812 47813 47831 47832 47833 47834 47835 47836 47841 47843 47863 47864 47867 49896 49903 49904 49909 49917 49918 49919 49920 49921 52372 52373 53549 56898 58811 59131 59133 60186 65813 68157 68158 68159 69404 70388 70904 71112 85423 93720 145010 254504 281751 281752 281753 281754 281755 281756 281757 281758 281759 281760 281761 340029 351081 365400 372361 434344 511003 511004 511005 900980 901866 901867 992024 1100172 1100348 1100603 1100707 1100980 1101014 1101094 1102941 1106217 1106222 1106223 1107648 1111665 1111667 1111668 1111671 1111672 1111711 1111712 1111713 1118376 1118671 1121068 1123642 1125309 1125311 1127215 1127216 1127218 1127243 1127285 1128829 1130108 1130404 1130405 1130910 1130938 1131117 1131405 1132063 1132197 1132863 1132865 1134438 1134439 1135183 1136123 1137113 1138252 1139212 1139367 1139621 1141988 1143523 1143991 1144141 1144267 1145462 1145477 1146191 1147782 1147810 1147811 1147812 1147813 1147831 1147832 1147833 1147834 1147835 1147836 1147841 1147843 1147863 1147864 1147867 1149896 1149903 1149904 1149909 1149917 1149918 1149919 1149920 1149921 1152372 1152373 1153549 1156898 1158811 1159131 1159133 1160186 1165813 1166216 1166988 1166989 1166990 1166991 1166992 1168157 1168158 1168159 1169404 1170388 1170904 1171112 1230108 1400672 1400848 1401207 1401480 1401594 1403441 1406722 1406723 1412167 1412171 1570915 1570916 1570917 10002941 10006223 10011671 10021068', 100, 0, '', '287860 287861 287862 287863 287864 287865 287866 287867 287868', '', '', '', 0, 0,
    'WCME: Devouring, also refresh the Devour Mind disease');

DELETE FROM `spell_proc` WHERE `SpellId` IN (81211, 272884, 272885, 272886);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(81211, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(272884, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(272885, 0, 0, 0x0, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 3),
(272886, 0, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 3);

DELETE FROM `spell_script_names` WHERE (`spell_id` IN (81211, 272884) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc') OR (`spell_id` IN (281523, 986189) AND
    `ScriptName` = 'spell_wcme_b42d_devouring_refresh') OR (`spell_id` IN (272885, 272886) AND
    `ScriptName` = 'spell_wcme_b42d_penance_empowerment');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81211, 'spell_ascension_mystic_enchant_proc'),
(272884, 'spell_ascension_mystic_enchant_proc'),
(281523, 'spell_wcme_b42d_devouring_refresh'),
(986189, 'spell_wcme_b42d_devouring_refresh'),
(272885, 'spell_wcme_b42d_penance_empowerment'),
(272886, 'spell_wcme_b42d_penance_empowerment');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (272887, 272888);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(272887, 0.15, 0, 0.1125, 0, 'Divine Judgement: Penitent Burst, spell power and attack power'),
(272888, 0.15, 0, 0.03, 0, 'Divine Guidance: Penitent Blessing, spell power and attack power');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (962340, 962341, 962342, 962343);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(962340, 272885, 1147750),
(962341, 272885, 1152983),
(962342, 272885, 1152984),
(962343, 272885, 1152985);
