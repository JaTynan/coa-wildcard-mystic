-- Ability review batch 33 (20 Dec 2026), group A: priority-3 CODE-IDS rows. Paraphrased; no tooltip text. Rule copies
-- below are copies of the core's own rule (same enchant, effect, event, chance, cooldown, conditions) with rule number
-- 200, listing the trigger-ability versions the core's rule leaves out (file 170's pattern); the core's rows are not
-- touched. One part (1) needs the next server build: patch 55's batch 33 group A section.
-- 1. Kindles for Holy Fire (talent 270327, Mystic Enchant 1692859): C++ only. Its buff 270301 holds Ascension's
--    against-monsters and against-players modifiers, which the core ignores, so Holy Fire gained nothing and the buff
--    stayed for its whole duration. wcme_b33a_hooks now raises the next Holy Fire's direct damage (25% a stack against
--    monsters, 20% a stack against players, up to 3 stacks) and ends the buff; the damage over time is not raised.
-- 2. Empowered Light (talent 275361, Mystic Enchant 1692754): the other versions of its abilities a Hero can learn
--    grant the buff too: CoA Crusader Strike (1135395, 6 ranks), Divine Storm ranks 2-7 (54762-54767) and the CoA
--    1153385, CoA Exorcism (1100879, 9 ranks), CoA Hammer of Wrath (1124275, 6 ranks), the CoA Judgements (1120271,
--    1153407, 1153408), both CoA Aimed Shot chains (1119434 and 1469434, 9 ranks each), CoA Kill Shot (1153351, 3
--    ranks) and CoA Chimera Shot 1153209. The buff 275362 now cuts Holy Fire's cast time by 33% a stack, as its text
--    says (it was 34%).
-- 3. Pack Leader (talent 277566, Mystic Enchant 1693403): the CoA versions of the Maelstrom Weapon spenders the core
--    rule names (Lightning Bolt, Chain Lightning, Healing Wave, Lesser Healing Wave, Chain Heal, Hex; every rank) and
--    the second CoA Lightning Bolt and Chain Lightning chains (1145284 and 1145297) count too. The Epic Pack Leader
--    984612 (Mystic Enchant 1591171) has its own text and had nothing behind it: spending 5 Maelstrom Weapon stacks
--    (or 5 Twilight Maelstrom stacks, as for the talent in file 324) now grants its Feral Spirit buff 984613, and it
--    applies the talent's Spirit Wolf healing companion 277750 (file 147's pattern). Assumed: "next Feral Spirit"
--    means the buff lasts until it runs out; Feral Spirit's 3 min cooldown makes that one use.
-- 4. Wildclaw (talent 278470, Mystic Enchant 1693500): the CoA Maul (1106807, 10 ranks) grants it too. Its buff
--    278471 now goes away after the next Bloodthirst (one charge, spent when the buff changes the spell, at the end of
--    the cast so every target's damage and threat count) and applies only to Bloodthirst: its class mask also matched
--    Felblade, and it missed the Bloodthirst chain 688020-688023. The buff's modifiers now have no class mask and name
--    each Bloodthirst in wcme_spellaffect_dbc (23881, 1123881, 688020-688023) and each thirst copy a Hero can learn
--    (Flamethirst 910300, Hailthirst 910320, Stormthirst 910340, Duskthirst 910360, Dawnthirst 910380, Manathirst
--    910400), which the old class mask reached. It now hits 3 more targets, as its text says (Bloodthirst has no
--    chain of its own, so the old +3 gave 2), and its threat part targets the caster.
-- 5. Razor-sharp Claws (talent 281928, Mystic Enchant 1693115): the talent already works with the CoA Rake, since the
--    core's aura check also finds each Rake's CoA copy (stock id + 1100000). The Epic copy 81405 (Mystic Enchant 639,
--    same text) had no rule or proc data: it now gets the talent's rule (a Maul hit on a target with your Rake
--    refreshes the Rake through its own 81410), its proc row and the core's spell_ascension_mystic_enchant_proc.
-- Until the build, part 1 does nothing new; everything else works at once.
-- Safe to run again: 000-reset removes every WCME: rule and link, the owned spell_proc, spell_dbc and core_script rows
-- and every wcme_spellaffect_dbc row first; this file deletes its own rows before inserting. Not tested in game:
-- unverified.

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` IN (200, 201) AND `enchant_spell` IN
    (275361, 277566, 984612, 278470, 81405);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(275361, 0, 200, 'cast', 0,
    '1135395 1135402 1135403 1135404 1135405 1135406 54762 54763 54764 54765 54766 54767 1153385 1100879 1105614 '
    '1105615 1110312 1110313 1110314 1127138 1148800 1148801 1124275 1124274 1124239 1127180 1148805 1148806 1120271 '
    '1153407 1153408 1119434 1120900 1120901 1120902 1120903 1120904 1127065 1149049 1149050 1469434 1470900 1470901 '
    '1470902 1470903 1470904 1477065 1499049 1499050 1153351 1161005 1161006 1153209',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Empowered Light: the other learnable versions of its abilities (core rule 0/0 lists only stock)'),
(277566, 0, 200, 'cast', 0,
    '1100331 1100332 1100403 1100421 1100422 1100529 1100547 1100548 1100913 1100915 1100930 1100939 1100943 1100959 '
    '1101064 1102860 1106041 1108004 1108005 1108008 1108010 1110391 1110392 1110395 1110396 1110466 1110467 1110468 '
    '1110605 1110622 1110623 1115207 1115208 1125357 1125391 1125396 1125420 1125422 1125423 1125439 1125442 1125448 '
    '1125449 1149237 1149238 1149270 1149271 1149272 1149273 1149275 1149276 1151514 1155458 1155459 1145284 1145286 '
    '1145287 1145288 1145289 1145290 1145291 1145292 1145293 1145294 1145295 1145296 1149239 1149240 1145297 1145298 '
    '1145299 1145300 1145301 1145302 1149268 1149269',
    100, 0, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Pack Leader: the other Maelstrom Weapon spenders (core rule 0/0 lists only stock)'),
(984612, 0, 200, 'cast', 0,
    '331 332 403 421 492 493 529 547 548 913 915 930 939 943 959 1064 2860 6041 8004 8005 8008 8010 10391 10392 10395 '
    '10396 10466 10467 10468 10605 10622 10623 15207 15208 25357 25391 25396 25420 25422 25423 25439 25442 25448 '
    '25449 49237 49238 49270 49271 49272 49273 49275 49276 51514 55458 55459 1100331 1100332 1100403 1100421 1100422 '
    '1100529 1100547 1100548 1100913 1100915 1100930 1100939 1100943 1100959 1101064 1102860 1106041 1108004 1108005 '
    '1108008 1108010 1110391 1110392 1110395 1110396 1110466 1110467 1110468 1110605 1110622 1110623 1115207 1115208 '
    '1125357 1125391 1125396 1125420 1125422 1125423 1125439 1125442 1125448 1125449 1149237 1149238 1149270 1149271 '
    '1149272 1149273 1149275 1149276 1151514 1155458 1155459 1145284 1145286 1145287 1145288 1145289 1145290 1145291 '
    '1145292 1145293 1145294 1145295 1145296 1149239 1149240 1145297 1145298 1145299 1145300 1145301 1145302 1149268 '
    '1149269',
    100, 0, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Pack Leader (Epic): 5 spent Maelstrom Weapon stacks grant its Feral Spirit buff'),
(984612, 0, 201, 'cast', 0,
    '585 591 598 686 695 705 879 984 1004 1088 1106 5614 5615 6060 7641 8092 8102 8103 8104 8105 8106 10312 10313 '
    '10314 10933 10934 10945 10946 10947 11659 11660 11661 14914 15261 15262 15263 15264 15265 15266 15267 25307 '
    '25363 25364 25372 25375 25384 27138 27209 27243 27251 27252 27253 30108 30124 30404 30405 34914 34916 34917 '
    '34918 47808 47809 47835 47836 47841 47843 48122 48123 48126 48127 48134 48135 48159 48160 48181 48189 48190 '
    '48800 48801 59161 59163 59164 80171 270182 270183 270184 270185 270186 270187 270188 270189 270190 275433 275471 '
    '275472 275473 275474 275475 275476 275477 276811 276828 276829 276830 276831 276832 276833 276834 277900 277913 '
    '277914 277915 281090 281091 281092 281093 281094 281095 281096 284492 284493 284494 284495 284496 284497 284498 '
    '284499 284500 284501 284502 284503 284504 688005 688006 688007 760122 760142 760143 760144 760145 760146 760147 '
    '760148 903068 903069 903070 903071 903072 903073 903074 903075 982331 982332 982333 982334 982335 982336 982337 '
    '982338 982339 982340 982341 982342 982343 1100585 1100591 1100598 1100686 1100695 1100705 1100879 1100984 '
    '1101004 1101088 1101106 1105614 1105615 1106060 1107641 1108092 1108102 1108103 1108104 1108105 1108106 1110312 '
    '1110313 1110314 1110933 1110934 1110945 1110946 1110947 1111659 1111660 1111661 1114914 1115261 1115262 1115263 '
    '1115264 1115265 1115266 1115267 1125307 1125363 1125364 1125372 1125375 1125384 1127138 1127209 1127243 1130108 '
    '1130404 1130405 1134914 1134916 1134917 1147808 1147809 1147835 1147836 1147841 1147843 1148122 1148123 1148126 '
    '1148127 1148134 1148135 1148136 1148159 1148160 1148181 1148800 1148801 1159161 1159163 1159164 1587489 1587490 '
    '1587491 1587492 1587493 1587494 1587495 1587496 1587497 1587498 1587499 1587500 1587501 2110122 2110142 2110143 '
    '2110144 2110145 2110146 2110147 2110148',
    100, 0, '', '', 'stacks:9990085>=5', '', '', 0, 0, 'WCME: Pack Leader (Epic): 5 spent Twilight Maelstrom stacks count too (file 324)'),
(278470, 0, 200, 'cast', 0,
    '1106807 1106808 1106809 1108972 1109745 1109880 1109881 1126996 1148479 1148480',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Wildclaw: CoA Maul (core rule 0/0 lists only stock)'),
(81405, 0, 200, 'hit', 0,
    '6807 6808 6809 8972 9745 9880 9881 26996 48479 48480 991320 1106807 1106808 1106809 1108972 1109745 1109880 '
    '1109881 1126996 1148479 1148480',
    100, 0, '', '1822 1823 1824 1826 9904 27003 48573 48574', '', '', '', 0, 0, 'WCME: Razor-sharp Claws (Epic): Maul refreshes your Rake, as the core rule of the talent');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 984612), ('spell_proc', 81405),
    ('spell_proc', 278471), ('core_script', 984612), ('core_script', 81405), ('spell_dbc', 275362),
    ('spell_dbc', 278471);

DELETE FROM `spell_proc` WHERE `SpellId` IN (984612, 81405, 278471);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(984612, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(81405, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(278471, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x7, 0x4, 0x0, 0x8, 0, 0, 100, 0, 1);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (984612, 81405) AND
    `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(984612, 'spell_ascension_mystic_enchant_proc'),
(81405, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 984612 AND `spell_effect` = 277750 AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(984612, 277750, 2, 'WCME: Pack Leader (Epic) applies its Spirit Wolf healing companion');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` IN (962203, 962204, 962205, 962206, 962207, 962208, 962209, 962210,
    962211, 962212, 962213, 962214);
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(962203, 278471, 23881),
(962204, 278471, 1123881),
(962205, 278471, 688020),
(962206, 278471, 688021),
(962207, 278471, 688022),
(962208, 278471, 688023),
(962209, 278471, 910300),
(962210, 278471, 910320),
(962211, 278471, 910340),
(962212, 278471, 910360),
(962213, 278471, 910380),
(962214, 278471, 910400);

DELETE FROM `spell_dbc` WHERE `ID` IN (275362, 278471);
INSERT INTO `spell_dbc` VALUES
(275362, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -34, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1048576, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4784, 0, 10, 'Empowered Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(278471, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 124, 3, 99, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 107, 108, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 17, 2, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 52978, 0, 0, 'Wildclaw', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- Ability review batch 33 (20 Dec 2026), group B: priority-3 CODE-IDS rows. Paraphrased; no tooltip text. The rule
-- rows below copy the core's own rule (same enchant, effect, event, chance, cooldown, required aura and condition) with
-- rule number 200 and list every rank of the CoA versions of the trigger abilities that the core's rule leaves out
-- (file 170's pattern); the core's rows are not touched. Parts 2, 4 and 5 need the next server build: patch 55's
-- batch 33 group B section.
-- 1. Conductor (talent 272058, Mystic Enchant 1692551): the CoA Frostbolt (1100116, 16 ranks), Frost Nova (1100122,
--    6 ranks) and Frostfire Bolt (1144614, 4 ranks) grant the buff too. The buff (272032, cast time of Lightning Bolt,
--    Chain Lightning and Lava Burst, up to 3 stacks) had no proc data and was never used up: it is now spent, every
--    stack, by the next cast it speeds up (one charge, cast phase, only a cast it changes). Its second effect, a
--    leftover link to Natural Conductor that the text does not mention, stays off.
-- 2. Charged Ice (talent 278155, Mystic Enchant 1693473): the CoA Frostbolt, Frostfire Bolt, Ice Lance (1130455,
--    7 ranks) and Deep Freeze (1144572) grant it too, still only while Fingers of Frost is up. The rule's check runs
--    before Fingers of Frost's last charge removes it, so the last charge counts as well. A new stack no longer
--    resets the buff's (278156) time left, as its text says: spell_wcme_b33b_charged_ice, bound below.
-- 3. Barrage Overload (talent 277540, Mystic Enchant 1693417): the core's two scripts were bound only to the stock
--    Missile Barrage buff (44401) and Arcane Barrage chain, and a CoA copy with scripts of its own does not inherit
--    them. They are now bound to the CoA Missile Barrage buff (1144401) and every CoA Arcane Barrage (1144425, 1144780,
--    1144781, and 965472, 1244425, 1513425 as files 179 and 186 do), so using up the CoA Missile Barrage gives a stack
--    and the CoA Arcane Barrage unleashes them. Works at once.
-- 4. Primordial Fury (talent 273488, Mystic Enchant 1692646): the CoA Healing Wave, Lightning Bolt, Chain Lightning,
--    Chain Heal, Lesser Healing Wave (every rank) and Hex and the second CoA Lightning Bolt and Chain Lightning chains
--    (1145284 and 1145297; the same spenders as Pack Leader's rule) cast at 5 Maelstrom Weapon stacks grant the buff
--    too. The buff (273487) had no proc data and never fired: now a critical direct damage ability or spell (no
--    periodic damage, no auto attack, no triggered spell) deals its Elemental hit (273489) and takes 50 rage, only
--    while the Hero has 50 rage (patch 55's spell_wcme_b33b_primordial_fury). The hit's spell power and attack power
--    parts (15 and 10 percent, from the text) are coefficients below. Until the build, each qualifying crit fires the
--    hit and the buff's own burn takes up to 50 rage from any Hero (Wildcard Heroes have rage as an active power),
--    without needing it. That window is accepted: one night, as the build installs with the merge.
-- 5. Molten Ammo (talent 277818, Mystic Enchant 1693454): nothing granted the buff. Explosive Shot (every stock and
--    CoA rank) now grants it through the core's rule engine (rule 200, bound below). While it is up, Aimed Shot,
--    Steady Shot and Multi-Shot hits (stock and CoA, class mask) add half the hit's damage as Fire damage (277820) to
--    the target hit (the buff's own 50; patch 55's spell_wcme_b33b_molten_ammo). Until the build, the buff does
--    nothing.
-- Not copies, so not covered here: the Legendary Primordial Fury 977717 is a separate ability with its own working
-- script, spell_wcme_primordial_fury (files 016/017); the Legendary Barrage Overload 1579308 and the Epic Molten Ammo
-- 1180340 are class-only enchants (mage 128 and hunter 4), not Hero copies.
-- Lead: 000-reset's core_script list carries 'aura_wildcard_missile_barrage_overload' and
-- 'spell_wildcard_arcane_barrage_overload'.
-- Safe to run again: 000-reset removes owned core_script bindings, spell_proc and spell_bonus_data rows, every
-- spell_wcme_ binding and every WCME: rule first; this file deletes its own rows before inserting. Not tested in game:
-- unverified.

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND `enchant_spell` IN
    (272058, 278155, 273488, 277818);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(272058, 0, 200, 'cast', 0,
    '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 1138697 '
    '1142841 1142842 1100122 1100865 1106131 1110230 1127088 1142917 1144614 1144616 1144617 1144618',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Conductor: CoA Frostbolt, Frost Nova and Frostfire Bolt (core rule 0/0 lists only stock)'),
(278155, 0, 200, 'cast', 0,
    '1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 1138697 '
    '1142841 1142842 1144614 1144616 1144617 1144618 1130455 1130456 1130457 1142913 1142914 1142915 1142916 1144572',
    100, 0, '44544 74396', '', '', '', '', 0, 0, 'WCME: Charged Ice: CoA Frostbolt, Frostfire Bolt, Ice Lance and Deep Freeze (core rule 0/0 lists only stock)'),
(273488, 0, 200, 'cast', 0,
    '1100331 1100332 1100547 1100913 1100939 1100959 1108005 1110395 1110396 1125357 1125391 1125396 1149272 1149273 '
    '1100403 1100529 1100548 1100915 1100943 1106041 1110391 1110392 1115207 1115208 1125448 1125449 1149237 1149238 '
    '1100421 1100422 1100930 1102860 1110605 1125439 1125442 1149270 1149271 1101064 1110622 1110623 1125422 1125423 '
    '1155458 1155459 1108004 1108008 1108010 1110466 1110467 1110468 1125420 1149275 1149276 1151514 1145284 1145286 '
    '1145287 1145288 1145289 1145290 1145291 1145292 1145293 1145294 1145295 1145296 1149239 1149240 1145297 1145298 '
    '1145299 1145300 1145301 1145302 1149268 1149269',
    100, 0, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Primordial Fury: CoA Maelstrom Weapon spenders (core rule 0/0 lists only stock)'),
(277818, 0, 200, 'cast', 0,
    '53301 53319 53320 60051 60052 60053 1153301 1160051 1160052 1160053',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Molten Ammo: Explosive Shot grants the buff (no core rule)');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 272032), ('spell_proc', 273487),
    ('spell_proc', 277818), ('spell_proc', 277819), ('spell_bonus_data', 273489), ('core_script', 277818),
    ('core_script', 1144401), ('core_script', 1144425), ('core_script', 1144780), ('core_script', 1144781),
    ('core_script', 965472), ('core_script', 1244425), ('core_script', 1513425);

DELETE FROM `spell_proc` WHERE `SpellId` IN (272032, 273487, 277818, 277819);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272032, 0, 11, 0x3, 0x1000, 0x0, 0x10000, 0x1, 0x1, 0x0, 0x8, 0x2, 0, 100, 0, 1),
(273487, 0, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x2, 0x0, 0, 0, 100, 0, 0),
(277818, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 100, 0, 0),
(277819, 0, 9, 0x21000, 0x1, 0x0, 0x100, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 273489;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(273489, 0.15, 0, 0.1, 0, 'WCME: Primordial Fury Elemental hit');

DELETE FROM `spell_script_names` WHERE `spell_id` = 277818 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `spell_id` = 1144401 AND `ScriptName` = 'aura_wildcard_missile_barrage_overload';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (1144425, 1144780, 1144781, 965472, 1244425, 1513425) AND
    `ScriptName` = 'spell_wildcard_arcane_barrage_overload';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (278156, 273487, 277819) AND `ScriptName` IN
    ('spell_wcme_b33b_charged_ice', 'spell_wcme_b33b_primordial_fury', 'spell_wcme_b33b_molten_ammo');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(277818, 'spell_ascension_mystic_enchant_proc'),
(1144401, 'aura_wildcard_missile_barrage_overload'),
(1144425, 'spell_wildcard_arcane_barrage_overload'),
(1144780, 'spell_wildcard_arcane_barrage_overload'),
(1144781, 'spell_wildcard_arcane_barrage_overload'),
(965472, 'spell_wildcard_arcane_barrage_overload'),
(1244425, 'spell_wildcard_arcane_barrage_overload'),
(1513425, 'spell_wildcard_arcane_barrage_overload'),
(278156, 'spell_wcme_b33b_charged_ice'),
(273487, 'spell_wcme_b33b_primordial_fury'),
(277819, 'spell_wcme_b33b_molten_ammo');
