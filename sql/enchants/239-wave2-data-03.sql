-- Fix wave 2, data batch 3 (6 Dec 2026): proc rows, rule-table rows, action rows and a cast link for 25 talents and
-- abilities the audit found broken or half working. Data only: every table here is read at server start (no build).
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc); the triage notes were only a start.
--  1. Favour of the Soulflayer (275865): casting Hunger For Blood (stock and CoA) while Bathe in Blood (983095) is up now
--     uses Bathe in Blood up and gives the Favour buff (275863). Core rule engine, rule 200; the proc row is ours.
--  2. Felblade (276067): only the spell power and attack power shares are fixed (file 240). The cooldown reset on Chaos
--     Bolt and Fel Cleave needs a helper passive the tables do not have: not done.
--  3. Forbidden Dance (271997): the buff it grants (271985) now throws the Shadow Dagger (271987) on every Ambush while
--     it is up (action table; the proc row on the buff limits it to Ambush).
--  4. Traumatic Wounds (273713): Claw, Shred, Ravage, Mangle (Cat) and Bloodthirst damage now extends Rip and Rake (273717).
--     The talent's proc row also lists melee hits now, so the Rake energy rule (file 007) also fires on Rake's opening hit.
--  5. Violent Combo (276308): finishing moves of the Rogue and Druid (Eviscerate, Rupture, Expose Armor, Deadly Throw, Envenom,
--     Dispatch, Crimson Tempest, Recuperate, Kidney Shot, Slice and Dice, Rip, Ferocious Bite, Maim, Savage Roar; every
--     rank and CoA copy) have a 20% chance to give 2 combo points. The old Shield Slam twin link from file 005 is removed.
--  6. Vindication (9452 and 26016, ranks 1 and 2; rank 3 is 209452): the core's one chain row (-9452) also covered rank 3 and
--     made the core skip rank 3's own row, so all ranks used 3 procs a minute. The chain row is removed; ranks 1 and 2 now
--     have their own rows (17% and 34% as their data says) and the same Holy-or-Paladin-melee check rank 3 has (core script
--     aura_wildcard_vindication). Rank 3 now uses the core's own row (65%). The debuff triggers are fixed in file 240.
--  7. Lava Flows (51480 ranks 1 to 3): the haste buff (965564-6) now comes on Flame Shock or Lava Burst casts only (one row for
--     every rank; the dispel haste is the core's own script and is left alone).
--  8. Deadly Brew (51625 ranks 1 and 2): Deadly Poison is added to the poisons that can give Crippling Poison and Wound Poison
--     is dropped, as the tooltip lists them; a 1 sec internal cooldown is added. The CoA copy (1151625) has its own tooltip
--     (Instant, Wound, Mind-Numbing) and its own core row, so it is left alone.
--  9. Twilight Eruption (998840): Mind Blast or Haunt damage now cuts Lava Burst's cooldown (998844) and Lava Burst damage
--     extends Vampiric Touch and Unstable Affliction (998843, additive, rebuilt in file 240). Only rank 1 of those two is
--     extended (the helper names one spell id per effect); the other ranks need code.
-- 10. Icy Onslaught (299101): the damage reduction (299102) is now given when the empowered Rune Strike hits (hit phase: its
--     damage modifier is applied only when the strike hits); the proc row also takes over using up the empowerment.
-- 11. Revengeful Sentinel (299131): the Shield Wall cooldown cut (299132) now happens when the empowered Revenge hits; the proc
--     row also takes over using up the empowerment.
-- 12. Purification By Light (270766): now has a proc chance (33%, the same-named Legendary's; the tooltip gives none) on
--     direct weapon damage melee, ranged and spell hits. The helpers' scaling is in file 240.
-- 13. Spell Slinger (270804): no row. The core already fires the Arcane Burst when Clearcasting is used up
--     (spell_mage_clearcasting) and removed this spell's own proc row on purpose; a row here would add a burst per cast.
-- 14. Cleansing Flames of the Apostate (271210): its buff Flames of the Apostate (271206) now heals three nearby allies on
--     Pyroblast direct damage (271201) and one on Pyroblast periodic damage (271197). Scaling in file 240.
-- 15. Unrelenting Wrath (272318): casting it also cuts Frenzy Shot's cooldown (helper 272322, a cast link). The lesser
--     Beast Within clause is not done: its helper (984398) is empty and nothing says what it should be.
-- 16. Sharpened Blade (272360): it now fires only on Deadly Bite damage (it fired on any melee ability), at 50%. Its buff's
--     damage bonuses use modifier kinds the core ignores (file not changed): partly fixed.
-- 17. Demonic Influence (272728): the pet buff is now given only while you are in Metamorphosis. Wild Imps are not covered.
-- 18. Wild Felfire (272762): the fiery rain now comes only from Chaos Bolt damage (every Chaos Bolt rank and copy) instead of
--     every harmful spell hit. Scaling in file 240.
-- 19. Assuaging Shadows (272809): casting Shadow Dance now releases the Shadow Nova (damage 272806 and slow 272810; it fired
--     on any melee ability before).
-- 20. Twilight Paragon (273752): Paragon of Darkness (273750) now makes Mind Flay, Mind Sear and Penance deal Twilight
--     Torment (273751). Scaling for it and for Twilight Treason (273756) is in file 240.
-- 21. Holy Spirit (273921): the buff is used up by the next Holy Shock (one charge, as Howl of Winter is). Holy Shock's
--     heal and damage are triggered by 20473, so the row allows triggered spells.
-- 22. Encroaching Storm (274083): the core's rule lists stock spells only; rule 200 adds the six CoA ids its gaps file lists.
--     The Air Ascendance cut is rebuilt in file 240.
-- 23. Phalanx Strike (274318): its buff (274266) also raises Shield Slam now (file 240).
-- 24. Blood Bane (274421): Rend and Deep Wounds periodic damage gives Blood Bane (274429); Deadly Poison damage gives Venom
--     Coated Blade (274428). It fired on every melee spell hit before.
-- Not done (see the report): Devil's Claws (36699), needs a second buff of another length and the CoA twins.
-- Safe to run again: 000-reset removes every owned spell_proc, aura_link and spell_bonus_data row, every WCME: rule, link and
-- action row. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', -9452),
('spell_proc', 9452),
('spell_proc', 26016),
('spell_proc', -51480),
('spell_proc', -51625),
('spell_proc', 270766),
('spell_proc', 271206),
('spell_proc', 271985),
('spell_proc', 272360),
('spell_proc', 272809),
('spell_proc', 273713),
('spell_proc', 273750),
('spell_proc', 273921),
('spell_proc', 274421),
('spell_proc', 275865),
('spell_proc', 276308),
('spell_proc', 299101),
('spell_proc', 299131);
DELETE FROM `spell_proc` WHERE `SpellId` IN (-9452, 9452, 26016, -51480, -51625, 270766, 271206, 271985, 272360, 272809, 273713, 273750, 273921, 274421, 275865, 276308, 299101, 299131);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(275865, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(276308, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x4, 0x0, 0x0, 0, 0, 20, 0, 0),
(271985, 0, 8, 0x200, 0x0, 0x0, 0x10, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0),
(273713, 0, 0, 0x0, 0x0, 0x0, 0x40010, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(272809, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(273750, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(299101, 0, 15, 0x0, 0x20000000, 0x0, 0x10, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(299131, 0, 4, 0x400, 0x0, 0x0, 0x10, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(273921, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x7, 0x4, 0x0, 0xA, 0, 0, 100, 0, 1),
(270766, 0, 0, 0x0, 0x0, 0x0, 0x10110, 0x1, 0x2, 0x0, 0x0, 0, 0, 33, 0, 0),
(272360, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 50, 0, 0),
(274421, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(271206, 0, 0, 0x0, 0x0, 0x0, 0x55550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(-51480, 0, 11, 0x10000000, 0x1000, 0x0, 0x10000, 0x1, 0x1, 0x0, 0x0, 1, 0, 100, 0, 0),
(9452, 0, 0, 0x0, 0x0, 0x0, 0x51010, 0x1, 0x2, 0x3, 0x2, 0, 0, 17, 0, 0),
(26016, 0, 0, 0x0, 0x0, 0x0, 0x51010, 0x1, 0x2, 0x3, 0x2, 0, 0, 34, 0, 0),
(-51625, 0, 8, 0x1a000, 0x0, 0x0, 0x0, 0x5, 0x2, 0x0, 0x2, 0, 0, 0, 1000, 0);
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (271206, 272360, 272728, 272762, 272809, 273750, 274083, 274421, 275865, 998840);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(275865, 0, 200, 'cast', 0, '51662 1151662', 100, 0, '983095', '', '', '983095', '275863', 0, 0, 'WCME: Favour of the Soulflayer: Hunger For Blood uses up Bathe in Blood and gives the Favour buff'),
(271206, 1, 200, 'direct_damage', 0, '11366 12505 12522 12523 12524 12525 12526 17273 17274 18809 20228 27132 31263 33938 33975 36277 38535 42890 42891 350097 760381 982171 992696 992933 1111366 1112505 1112522 1112523 1112524 1112525 1112526 1117273 1117274 1118809 1120228 1127132 1131263 1133938 1133975 1136277 1138535 1142890 1142891 1211366 1461366 1462505 1462522 1462523 1462524 1462525 1462526 1468809 1477132 1483938 1492890 1492891', 100, 0, '', '', '', '', '271201', 0, 0, 'WCME: Cleansing Flames: Pyroblast direct damage heals three nearby allies'),
(271206, 2, 200, 'periodic_damage', 0, '11366 12505 12522 12523 12524 12525 12526 17273 17274 18809 20228 27132 31263 33938 33975 36277 38535 42890 42891 350097 760381 982171 992696 992933 1111366 1112505 1112522 1112523 1112524 1112525 1112526 1117273 1117274 1118809 1120228 1127132 1131263 1133938 1133975 1136277 1138535 1142890 1142891 1211366 1461366 1462505 1462522 1462523 1462524 1462525 1462526 1468809 1477132 1483938 1492890 1492891', 100, 0, '', '', '', '', '271197', 0, 0, 'WCME: Cleansing Flames: Pyroblast periodic damage heals one nearby ally'),
(272809, 0, 200, 'cast', 0, '51713 271999 1151713 1251713 1569654', 100, 0, '', '', '', '', '272810', 0, 0, 'WCME: Assuaging Shadows: Shadow Dance releases the Shadow Nova slow'),
(272809, 1, 200, 'cast', 0, '51713 271999 1151713 1251713 1569654', 100, 0, '', '', '', '', '272806', 0, 0, 'WCME: Assuaging Shadows: Shadow Dance releases the Shadow Nova damage'),
(273750, 0, 200, 'damage', 0, '15407 16568 17165 17311 17312 17313 17314 18807 22919 25387 26143 28310 29570 32000 32417 35507 36447 37276 37330 38243 40842 42396 43512 47540 47549 47666 47667 47750 47757 47758 47762 47763 47805 48045 48155 48156 49821 52586 52983 52984 52985 52986 52987 52988 52998 52999 53000 53001 53002 53003 53005 53006 53007 53022 53023 57941 58381 59367 59974 60472 80178 81388 85220 281900 285634 301080 301990 301991 301992 301993 301994 301995 301996 301997 302000 302001 302002 302003 302004 302005 302006 302007 302008 302009 302010 302011 350091 351020 536275 815407 954944 954945 954946 954947 954948 954949 954950 954951 954952 954953 975257 975258 977914 983925 983926 984536 992851 997033 1007016 1115407 1116568 1117165 1117311 1117312 1117313 1117314 1118807 1122919 1123953 1125387 1126044 1126143 1128310 1129570 1132000 1132417 1135507 1136447 1137276 1137330 1137621 1138243 1140842 1142396 1143512 1147540 1147666 1147750 1147757 1147758 1148045 1148046 1148047 1148048 1148049 1148050 1148051 1148155 1148156 1149821 1152586 1152983 1152984 1152985 1152986 1152987 1152988 1152998 1152999 1153000 1153001 1153002 1153003 1153005 1153006 1153007 1153022 1157941 1158381 1159367 1159974 1160472 1215407 1247540 1258381 1367311 1367312 1367313 1367314 1368807 1375387 1398155 1398156 1408381 1465407 1467311 1467312 1467313 1467314 1468807 1475387 1498155 1498156 1508381 1581166 1581167 1581168 1581169 1581170 1581171 1581172 1581173 1581174 1581175 1581185 1581214 1590305 1590306 1590307 1590308 1590309 1590310 1590311 1590312 1590313 1590314', 100, 0, '', '', '', '', '273751', 0, 0, 'WCME: Twilight Paragon: Paragon of Darkness makes Mind Flay, Mind Sear and Penance deal Twilight Torment'),
(272360, 0, 200, 'damage', 0, '272355', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Sharpened Blade: only Deadly Bite damage can grant it (first effect)'),
(272360, 1, 200, 'damage', 0, '272355', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Sharpened Blade: only Deadly Bite damage can grant it (second effect)'),
(274421, 0, 200, 'periodic_damage', 0, '772 6546 6547 6548 11572 11573 11574 11575 12721 12834 12849 12867 23255 25208 38716 46845 47465 80629 92716 234785 254126 365391 462136 535782 966041 966042 966043 1100772 1106546 1106547 1106548 1111572 1111573 1111574 1112721 1112834 1112849 1112867 1125208 1146845 1147465 1212834 1212849 1212867 1312867 1407046 1407048 10092716', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Blood Bane: Rend or Deep Wounds ticks grant Blood Bane'),
(274421, 0, 201, 'damage', 0, '2818 2819 2823 2824 11353 11354 11355 11356 25349 25351 26967 26968 27186 27187 57969 57970 57972 57973 123110 123111 123112 123113 123114 123115 123116 123117 123118 144887 202823 202824 372238 594302 984583 1102818 1102819 1102823 1102824 1111353 1111354 1111355 1111356 1125349 1125351 1126967 1126968 1127186 1127187 1157969 1157970 1157972 1157973 2011355 2011356 2025351 2026967 2027186 2057972 2057973 2060011 2060012 2060013 2060014 2060015 2060016 2060017 2060018 2060019', 100, 0, '', '', '', '', '274428', 0, 0, 'WCME: Blood Bane: Deadly Poison damage grants Venom Coated Blade'),
(272762, 1, 200, 'damage', 0, '50796 50865 50866 59170 59171 59172 69576 71108 802057 991941 992781 1150796 1159170 1159171 1159172 1169576 1171108 1250796 2572042', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Wild Felfire: only Chaos Bolt damage calls down the fiery rain'),
(272728, 0, 200, 'hit', 0, '', 100, 0, '47241 54817 54879 59672 59673 61610 980638 1147241 1154817 1154879 1159672 1159673 1161610 1247241 1259672 1259673', '', '', '', '', 0, 0, 'WCME: Demonic Influence: only while in Metamorphosis'),
(998840, 1, 200, 'damage', 0, '51505 51559 60043 954954 954955 954956 954957 1151505 1160043', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Twilight Eruption: Lava Burst damage extends Vampiric Touch and Unstable Affliction'),
(274083, 0, 200, 'cast', 0, '1100331 1100403 1100421 1101064 1108004 1151514', 100, 0, '', '', 'stacks:53817>=5', '', '', 0, 0, 'WCME: Encroaching Storm: the CoA Lightning Bolt, Chain Lightning and Healing Wave ids the core rule lacks');
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (271985, 276308) OR (`enchant_spell` = 273713 AND `rule` = 1);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`,
    `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(271985, 0, '', 0, '', '', 100, 0, 'cast_target', '271987', 0, 'Forbidden Dance: Ambush while the buff is up throws the Shadow Dagger (the proc row limits it to Ambush)'),
(273713, 1, '1082 1083 1084 3029 5201 5221 5222 6785 6787 6790 6791 6800 8992 9829 9830 9849 9850 9866 9867 23880 23881 23885 23892 23893 23894 24187 25251 27000 27001 27002 27005 27555 30335 31289 33876 33884 33982 33983 48565 48566 48569 48570 48571 48572 48578 48579 51772 57791 57792 80614 302027 302028 302029 302030 901695 901700 901761 992804 1101082 1103029 1105201 1105221 1106785 1106787 1106800 1108992 1109829 1109830 1109849 1109850 1109866 1109867 1123880 1123881 1123885 1123892 1123893 1123894 1124187 1125251 1127000 1127001 1127002 1127005 1127555 1130335 1131289 1133876 1133982 1133983 1148565 1148566 1148569 1148570 1148571 1148572 1148578 1148579 1151772 1157791 1157792 1223881 1233876', 0, '', '', 100, 0, 'cast_target', '273717', 0, 'Traumatic Wounds: Claw, Shred, Ravage, Mangle (Cat) and Bloodthirst damage extends Rip and Rake'),
(276308, 0, '408 1079 1080 1081 1943 2098 5171 6760 6761 6762 6774 8623 8624 8639 8640 8643 8647 8649 8650 9492 9493 9752 9894 9896 11197 11198 11273 11274 11275 11299 11300 14874 14903 15583 15691 15692 22568 22570 22827 22828 22829 24248 26679 26803 26804 26805 26865 26866 26867 27008 27557 27611 27615 30621 30832 31016 31018 32645 32660 32661 32684 32864 37074 39967 41177 41389 46189 48576 48577 48667 48668 48669 48671 48672 48673 48674 49616 49799 49800 49802 52610 57641 57992 57993 60008 62071 71933 86377 156943 300905 300906 300907 384294 700002 901720 901762 905171 906774 954553 954554 954555 954556 954557 954558 954559 954560 954809 954883 954884 954885 954886 954887 954888 954889 965425 982189 993015 1100408 1101079 1101943 1102098 1105171 1106760 1106761 1106762 1106774 1108623 1108624 1108639 1108640 1108643 1108647 1108649 1108650 1109492 1109493 1109752 1109894 1109896 1111197 1111198 1111273 1111274 1111275 1111299 1111300 1114874 1114903 1115583 1115691 1115692 1122568 1122570 1122827 1122828 1122829 1124248 1126679 1126865 1126866 1126867 1127008 1127557 1127611 1127615 1130621 1130832 1131016 1131018 1132645 1132646 1132684 1132864 1137074 1139967 1141177 1141389 1146189 1148576 1148577 1148667 1148668 1148669 1148671 1148672 1148673 1148674 1149616 1149799 1149800 1149802 1152610 1157641 1157992 1157993 1160008 1162071 1171933 1398204 1398232 2304553 2304554 2304555 2304556 2304557 2304558 2304559 2304560 2304561 2304809 2304883 2304884 2304885 2304886 2304887 2304888 2304889 2315425 2315427 2572052', 0, '', '', 100, 0, 'cast_target', '1576794', 0, 'Violent Combo: a finishing move gives 2 combo points (the proc row holds the 20% chance)');
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 272318 AND `spell_effect` = 272322;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(272318, 272322, 0, 'WCME: Unrelenting Wrath resets Frenzy Shot (cooldown cut helper 272322)');
