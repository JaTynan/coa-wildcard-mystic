-- Fix wave 2, data batch 4 (6 Dec 2026): proc rows, rule-table rows, a cast link and spell power coefficients for 25 talents
-- and abilities the audit found broken or half working. Data only: every table here is read at server start (no build).
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc); the triage notes were only a start.
--  1. Sanguine Strikes (274423): only periodic damage from Rend, Garrote, Rupture or Crimson Tempest (every rank and copy) grants
--     the buff (274425), no longer every melee ability hit; the next Hemorrhage hit uses it up (it needs the hit phase: its
--     damage bonus is a spell modifier). Core rule engine, rule 200.
--  2. Toxic Strikes (274426): Instant Poison damage (every rank and copy) grants the stack buff (274427) instead of every melee
--     special; Slam, Overpower and Mortal Strike hits now use it up (its own removal helper 274439 runs on that proc). Hydra's Fang
--     (the critical strike half) is not done: it needs a second effect on the talent, and using up 3 stacks needs code.
--  3. Exploding Storm (274468): only Stormstrike or Lava Lash (the cast, not the weapon hits it throws) grants the buff (274469),
--     through a proc row with their class flags.
--  4. Arcane Reloading (274588): only Arcane Missiles damage (the core's list for the sister talent Arugal's Tainted Arcanum, stock
--     and CoA) cuts Aimed Shot's cooldown, not any damaging spell. Rule 200 plus the talent's own proc row.
--  5. Burst of Flames (274640): only periodic damage from Corruption, Conflagrate, Immolate or Shadowflame grants the buff
--     (274644); the buff is used up by the next Pyroblast hit.
--  6. Midnight Flames' buff (274643): Conflagrate now consumes it, as its text says.
--  7. Elemental Destruction's buff (274737): an Immolate or Conflagrate hit now uses it up, as its text says.
--  8. Lunar Fire (274980): direct Fire damage (any caster, stock and CoA) can give Eclipse (Lunar) only while you know Eclipse
--     (rank 3 or its CoA copy) and at most once every 30 sec. The 30 sec marker spell the talent also names is left out: the
--     rule's own cooldown does its job.
--  9. Astral Fusion (274987): Wrath or Starfire damage grants the stack buff (274990); the hit that makes the third stack also
--     cuts Starsurge's cooldown (275011). The next Starsurge uses the buff up.
-- 10. Focused Hunt (275103): the pet buff (275092) now gives the energy (275100) when your pet's special attacks hit (not its
--     auto attacks). The rule that gives the buff is the core's and is left alone.
-- 11. Victorious Stand (275132): casting Last Stand now gives the Victorious Stand! buff (275135); the next Victory Rush damage
--     with it takes 35 sec more off Last Stand and uses it up. The core's rule for the 10 sec cut is left alone. The cooldown
--     helpers name Last Stand 12975 only (a spell effect holds one id), so the CoA Last Stand copies get the buff and the
--     bonus Victory Rush damage but their cooldown cut is not done.
-- 12. Goldrinn's Fury (275739): Cat abilities (the class flags its own effect names) now apply Arugal's Gift (275740), and the
--     DoT gets the tooltip's attack power and spell power shares (8% each per tick). Rake and Rip ticks apply it too: the
--     row's class flags also filter periodic ticks (they also catch the CoA cat bleeds that share those flags).
-- 13. Arugal's Tainted Arcanum's debuff (275797): each Curse of Agony or Unstable Affliction tick on the target (the debuff's
--     own class flags) uses one of its 10 charges; other damage over time no longer burns them.
-- 14. Teachings of Arugal (275798): not done. The core's rule on its only effect matches every Shadow cast first, so a cast-time
--     condition cannot be added by data, and Arugal's Fury (275804) needs a second effect on the talent.
-- 15. Raging Onslaught (275920): no change. Its proc row is in file 176 and the build with its script is installed.
-- 16. Gurubashi Tactics (275921): now needs an ability that costs rage (the proc row's rage-cost check), has the 4 sec internal
--     cooldown, and leaves out Raging Blow (its class flag is the only one left out of the row's warrior flag mask). Warrior
--     abilities only: a Rage ability with no class flags at all, or of another class (Maul), does not count. Partly fixed:
--     each proc recasts Rage!, and a recast resets its charges, so stored charges can still be lost. Adding one charge
--     at a time needs code (a script like the core's Raging Onslaught one).
-- 17. Harvest Essence (275962): not done. The core's rule matches every Shadow cast first (no cast-time condition possible), and
--     using up stacks with Drain Life while casting the Drain Soul and Drained helpers needs code or a rebuilt talent.
-- 18. Bitter Cold (276007): its sunder armour proc (276010 effect 2) now has a proc row (the spell's own 20%, Frost damage).
--     The CoA and extra Ice Barrier ranks and the CoA Icebound Fortitude (1148792) join the core's list of casts that start it.
--     The icy tick (276013) gets the tooltip's spell power and attack power shares.
-- 19. Borrowing Time (276364): only casting Renew, Align or Synchronize (every rank and CoA copy) grants Borrowed Time now,
--     instead of every beneficial magic cast.
-- 20. Tethered Power (276583): the elemental's listener (276588) now fires on your Tethered Elemental's critical strikes
--     (melee, ranged and spell hits), which cast Elemental Air (276582) on you.
-- 21. Grove Medicine (276886): the healing over time (276920) gets the tooltip's spell power and ranged attack power shares. The
--     Chimera Shot pulse was already sent by Medicinal Sting's own passive (file 212), so it is left alone.
-- 22. Leader of the Elements (277165): the Greater Fire Elemental's cooldown cut (277167) is now cast with the Water, Air and
--     Earth cut (277166), by a cast link. The Shock clause (the helpers 277168 to 277173) is not done.
-- 23. Frosty Frost Frostbolt (277465): not done. The core's rule counts every Frostbolt and runs first; an "every third" counter
--     with the order of two procs on one cast cannot be proven in data.
-- 24. Master of Kunai (277475): no change. Its proc rows are in file 176 and the build with its script is installed.
-- 25. Stalker of the Frozen Wastes (277490): the ranged haste (277491) now comes when you cast Frozen Orb (cast phase, mage
--     Frozen Orb class flag) instead of on every harmful magic hit.
-- Safe to run again: 000-reset removes every owned spell_proc and spell_bonus_data row and every WCME: rule and link. Not tested in
-- game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 274423),
('spell_proc', 274425),
('spell_proc', 274426),
('spell_proc', 274427),
('spell_proc', 274468),
('spell_proc', 274588),
('spell_proc', 274640),
('spell_proc', 274644),
('spell_proc', 274643),
('spell_proc', 274737),
('spell_proc', 274980),
('spell_proc', 274987),
('spell_proc', 274990),
('spell_proc', 275092),
('spell_proc', 275739),
('spell_proc', 275797),
('spell_proc', 275921),
('spell_proc', 276010),
('spell_proc', 276364),
('spell_proc', 276588),
('spell_proc', 277490),
('spell_bonus_data', 276013),
('spell_bonus_data', 275740),
('spell_bonus_data', 276920);
DELETE FROM `spell_proc` WHERE `SpellId` IN (274423, 274425, 274426, 274427, 274468, 274588, 274640, 274644, 274643, 274737, 274980, 274987, 274990, 275092, 275739, 275797, 275921, 276010, 276364, 276588, 277490);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(274423, 0, 0, 0, 0, 0, 0x40000, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(274425, 0, 8, 0x2000000, 0, 0, 0x10, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(274426, 0, 0, 0, 0, 0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(274427, 0, 4, 0x2200004, 0, 0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(274468, 0, 11, 0, 0x10, 0x4, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(274588, 0, 0, 0, 0, 0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(274640, 0, 0, 0, 0, 0, 0x40000, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(274644, 0, 3, 0x400000, 0, 0, 0x10000, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(274643, 0, 5, 0, 0x800000, 0, 0x10000, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(274737, 0, 5, 0x4, 0x800000, 0, 0x10000, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(274980, 4, 0, 0, 0, 0, 0x11110, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(274987, 0, 0, 0, 0, 0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(274990, 0, 7, 0, 0, 0x80000, 0x10000, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(275092, 0, 0, 0, 0, 0, 0x10110, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(275739, 0, 7, 0x839000, 0x480, 0x240420, 0x40010, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(275797, 0, 5, 0x400, 0x100, 0, 0x80000, 0x1, 0x0, 0x0, 0x2, 0, 0, 100, 0, 0),
(275921, 0, 4, 0xFFFFFFFF, 0xFFFFFFFF, 0xFDFFFFFF, 0x10, 0x1, 0x2, 0x0, 0x4, 0, 0, 100, 4000, 0),
(276010, 16, 0, 0, 0, 0, 0x10110, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(276364, 0, 0, 0, 0, 0, 0x4400, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(276588, 0, 0, 0, 0, 0, 0x10114, 0x1, 0x2, 0x2, 0x0, 0, 0, 100, 0, 0),
(277490, 0, 3, 0, 0, 0x8000000, 0x15510, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0);
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (274423, 274426, 274588, 274640, 274980, 274987, 275132, 276007, 276364);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(274423, 0, 200, 'periodic_damage', 0, '772 6546 6547 6548 11572 11573 11574 11575 25208 46845 47465 80629 92716 234785 254126 365391 462136 535782 1100772 1106546 1106547 1106548 1111572 1111573 1111574 1125208 1146845 1147465 1407046 1407048 10092716 703 8631 8632 8633 11289 11290 26839 26884 29433 48675 48676 982178 1100703 1108631 1108632 1108633 1111289 1111290 1126839 1126884 1137066 1148675 1148676 1580246 1943 8639 8640 11273 11274 11275 14874 14903 15583 26867 48671 48672 156943 384294 1101943 1108639 1108640 1111273 1111274 1111275 1114874 1114903 1115583 1126867 1148671 1148672 954809 954883 954884 954885 954886 954887 954888 954889 2304809 2304883 2304884 2304885 2304886 2304887 2304888 2304889', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Sanguine Strikes: Rend, Garrote, Rupture or Crimson Tempest ticks grant the Hemorrhage buff'),
(274426, 0, 200, 'damage', 0, '8679 8680 99080 99081 99082 99083 99084 99085 99086 99087 99088 208679 208686 208688 1108679 1108680 2011338 2011339 2011340 2026891 2057967 2057968 2060001 2060002 2060003 2060004 2060005 2060006 2060007 2060008 2060009', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Toxic Strikes: Instant Poison damage grants a stack'),
(274588, 0, 200, 'damage', 0, '5143 5144 5145 5146 7269 7270 8416 8417 8418 8419 10211 10212 10273 10274 15735 15736 15790 15791 22272 22273 25345 25346 27075 27076 29955 29956 31742 31743 31751 33031 33419 33462 33552 33553 33832 33833 33988 33989 34446 34447 35033 35034 38263 38264 38699 38700 38703 38704 39414 42843 42844 42845 42846 85255 254208 340100 350134 351044 607268 954311 954312 982194 993035 1105143 1105144 1105145 1107268 1107269 1107270 1108416 1108417 1108418 1108419 1110211 1110212 1110273 1110274 1115735 1115736 1115790 1115791 1122272 1122273 1125345 1125346 1127075 1127076 1129955 1129956 1131742 1131743 1131751 1133031 1133419 1133462 1133552 1133553 1133832 1133833 1133988 1133989 1134446 1134447 1135033 1135034 1138263 1138264 1138699 1138700 1138703 1138704 1139414 1142843 1142844 1142845 1142846 12000005 12000006 12000007 12000008 12000009 12000010 12000011 12000012 12000013 12000014 12000015 12000017 12000018 12000019 12000020 12000021 12000022 12000023 12000024 12000025 12000026 12000027 12000028 12000029 12000030 12000031 12000032 12000033 12000034 12000035 12000036 12000037 12000039 12000040 12000041 12000042 12000043 12000044 12000045 12000046 12000047 12000048 12000049 12000050 12000051 12000052 12000053 12000054 12000055 12000056 12000057 12000058 12000059 12000061 12000062 12000063 12000064 12000065 12000066 12000067 12000068 12000069 12000070 12000071 12000072 12000073 12000074 12000075 12000076 12000077 12000078 12000079 12000080 12000081 12000083 12000084 12000085 12000086 12000087 12000088 12000089 12000090 12000091 12000092 12000093 12000094 12000095 12000096 12000097 12000098 12000099 12000100 12000101 12000102 12000103 12000105 12000106 12000107 12000108 12000109 12000110 12000111 12000112 12000113 12000114', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Arcane Reloading: only Arcane Missiles damage cuts Aimed Shot cooldown'),
(274640, 0, 200, 'periodic_damage', 0, '172 6222 6223 7648 11671 11672 18376 21068 25311 27216 28829 30938 31405 32063 32197 37113 39212 39621 41988 47782 47812 47813 56898 58811 340029 511003 511004 511005 992024 1100172 1106222 1106223 1107648 1111671 1111672 1118376 1121068 1125311 1127216 1128829 1130938 1131405 1132063 1132197 1137113 1139212 1139621 1141988 1147782 1147812 1147813 1156898 1158811 1400672 1406722 1406723 1412171 10006223 10011671 10021068 17962 17964 1117962 1117964 1217962 348 707 1094 2941 11665 11667 11668 25309 27215 44267 46191 47810 47811 145010 254504 281751 281752 281753 281754 281755 281756 281757 281758 281759 281760 281761 372361 434344 1100348 1100707 1101094 1102941 1111665 1111667 1111668 1125309 1127215 1144267 1146191 1147810 1147811 1400848 1401207 1401594 1403441 1412167 10002941 37377 37378 39437 47897 47960 61290 61291 901040 901041 954958 954959 954960 954961 954962 954963 954964 954965 954966 954967 1137377 1137378 1147897 1147960 1161290 1161291 2572046', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Burst of Flames: Corruption, Conflagrate, Immolate or Shadowflame ticks grant the Pyroblast buff'),
(274980, 0, 200, 'direct_damage', 4, '', 100, 30000, '48525 1148525', '', '', '', '', 0, 0, 'WCME: Lunar Fire: direct Fire damage can give Eclipse (Lunar) while Eclipse is known, once every 30 sec'),
(274987, 0, 200, 'damage', 0, '5176 5177 5178 5179 5180 6780 8905 9912 17144 18104 26984 26985 48459 48461 820001 820002 901763 909216 909217 909218 909219 992909 1105176 1105177 1105178 1105179 1105180 1106780 1108905 1109912 1117144 1118104 1126984 1126985 1148459 1148461 2912 8949 8950 8951 9875 9876 21668 25298 26986 35243 38935 40344 48464 48465 102941 202941 820004 992911 1102912 1108949 1108950 1108951 1109875 1109876 1121668 1125298 1126986 1135243 1138935 1140344 1148464 1148465', 100, 0, '', '', 'stacks:274990=2', '', '', 0, 0, 'WCME: Astral Fusion: the hit that makes the third stack cuts Starsurge cooldown'),
(274987, 1, 200, 'damage', 0, '5176 5177 5178 5179 5180 6780 8905 9912 17144 18104 26984 26985 48459 48461 820001 820002 901763 909216 909217 909218 909219 992909 1105176 1105177 1105178 1105179 1105180 1106780 1108905 1109912 1117144 1118104 1126984 1126985 1148459 1148461 2912 8949 8950 8951 9875 9876 21668 25298 26986 35243 38935 40344 48464 48465 102941 202941 820004 992911 1102912 1108949 1108950 1108951 1109875 1109876 1121668 1125298 1126986 1135243 1138935 1140344 1148464 1148465', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Astral Fusion: Wrath or Starfire damage grants a stack'),
(275132, 0, 200, 'cast', 0, '12975 12976 1112975 1212975 1362976 1462975', 100, 0, '', '', '', '', '275135', 0, 0, 'WCME: Victorious Stand: Last Stand grants the Victory Rush buff'),
(275132, 0, 201, 'damage', 0, '34428 665439 865439 965439 1134428', 100, 0, '275135', '', '', '275135', '', 0, 0, 'WCME: Victorious Stand: Victory Rush with the buff cuts Last Stand cooldown and uses the buff up'),
(276007, 0, 200, 'cast', 0, '892273 1111426 1113031 1113032 1113033 1127134 1133405 1143038 1143039 1148792', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Bitter Cold: the CoA and extra Ice Barrier ranks and CoA Icebound Fortitude the core rule lacks'),
(276364, 0, 200, 'cast', 0, '139 6074 6075 6076 6077 6078 10927 10928 10929 25221 25222 25315 27606 28807 44174 46192 48067 48068 148146 254088 375497 500301 801120 1100139 1106074 1106075 1106076 1106077 1106078 1110927 1110928 1110929 1125221 1125222 1125315 1127606 1128807 1144174 1146192 1148067 1148068 1400639 1406574 1406575 1406577 1406578 1411429 276343 986163 1576837 276345 986165 1576880', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Borrowing Time: Renew, Align or Synchronize casts grant Borrowed Time');
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 277166 AND `spell_effect` = 277167;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(277166, 277167, 0, 'WCME: Leader of the Elements: the Fire Elemental cooldown cut comes with the Water, Air and Earth cut');
DELETE FROM `spell_bonus_data` WHERE `entry` IN (276013, 275740, 276920);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(276013, 0.0667, 0, 0.0435, 0, 'WCME: Bitter Cold tick (tooltip: 6.67% spell power, 4.35% attack power)'),
(275740, 0, 0.08, 0, 0.08, 'WCME: Arugal''s Gift (tooltip: 8% spell power and 8% attack power per tick)'),
(276920, 0, 0.0165, 0, 0.0351, 'WCME: Grove Medicine HoT (tooltip: 1.65% spell power, 3.51% ranged attack power per tick)');
