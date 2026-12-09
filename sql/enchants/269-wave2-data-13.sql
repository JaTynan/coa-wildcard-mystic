-- Fix wave 2, data batch 13 (9 Dec 2026): data fixes for 25 talents and abilities the audit found broken or half working (the first
-- DATA-MODIFIER entries). Data only: every table here is read at server start (no build). New and rebuilt spell rows are in file 270.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's code and migrations; the triage notes
-- were only a start. Entries 14320, 37248, 37309 and 37409 are skipped (14320 is already right; the others need code).
--  1. Frostflame Shock! (36563, 272446): while Brain Freeze is up (stock and CoA buffs) the player holds the client's own Frostflame
--     Shock Brain Freeze helper (272448: no cost, no cast time, as the Fireball buff does). NOT done: Frostflame Shock does not use up
--     Brain Freeze (needs code); the enchant copy 944546 is a different effect and is not touched.
--  2. Druid of the Flame (36698, 274346): Claw, Mangle, Shred and Ravage deal the effect's percentage more against a target with your
--     Ignite (core bonus rule, class mask of the effect).
--  3. Cleanse In Flames (37150, 281573): the six Paladin abilities deal the effect's percentage more against a target with your Holy
--     Fire (core bonus rule, class mask of the effect). The rank 4 enchant copy 81217 has its own text and is not touched.
--  4. Envenomed (37155): file 270 rebuilds effect 0 of 281612, 81224 and 1580395 as a damage bonus against bleeding targets.
--  5. Imposing Combo (37640): file 270 sets 40% threat on the three helpers 285599-285601. The enchant copies 990045 and 1590250 hold
--     no helpers and are not covered.
--  6. Twisted Faith (40909): file 270 takes Mind Flay out of effect 1 of ranks 1-3 and their CoA copies (ranks 4-5 already had it).
--  7. Mental Dexterity (40967): file 270 makes ranks 1-3 real rating-from-Intellect effects. The CoA copies are a different design.
--  8. Cauterize (137892): file 270 makes 280330 remove one bleed.
--  9. Hammer of Kings (138258): the pulse damage 280911 takes the tooltip's 0.22 spell power and 0.12 attack power. NOT covered: the
--     Reborn copy 804751 (its pulse 804752 has a core row with no coefficients).
-- 10. Cataclysmic Power (138344, 289461): Fireball and Incinerate (every rank and copy) deal 2% more per Fire periodic effect of yours on
--     the target (core bonus rule, counting the Fire damage-over-time auras the player can learn).
-- 11. Lunar Marksmanship (14320): skipped. Both effects of 299945 already carry the Arcane Shot class flag; the audit misread it.
-- 12. Built up Thirst (36502): file 270 gives the buff 271777 its 20 per combo point and one charge.
-- 13. Clad in Frost (36836, 276006): the twin link is dropped. In Frost Presence or Mana-Forged Barrier, casting Ice Barrier or
--     Icebound Fortitude gives the client's own buff (276011) (rule 1, refreshed by rule 0), and while it is up any Frost cast cuts
--     the Ice Barrier cooldown by the client's helper (299151: stock Ice Barrier only). The enchant rank copies are not changed.
-- 14. Forked Lightning (37118, 281363 and 81111 through the twin 1579746): file 270 makes the fork aura trigger its damage spell every
--     second; the damage takes the tooltip's 0.01713 spell power. NOT done: the jump to a nearby enemy (spells 1579750-1579752).
-- 15. Rain of Arrows (37187): each rank's tick spell takes 0.1 ranged attack power; the Reborn ticks 0.0837.
-- 16. Armor of Faith (37248): skipped (needs code).
-- 17. Mass Killing Spree (37309): skipped (needs code).
-- 18. Scattered Burst (37364): the cone 1584648 takes 0.15 spell power and 0.15 attack power.
-- 19. Critical Cycles (37409): skipped (needs code).
-- 20. Bloody Maelstrom (37471, 284252): the buff 284253 now also holds a Heart Strike copy (1190021, file 270) so the nova follows
--     Heart Strike. NOT covered: the enchant copy 979172. The per-stack bonus is not copied (it stays on the Warrior family).
-- 21. Downpour (37592): all 7 ranks and the Reborn copy 1589425 take 0.26813 bonus healing and 0.054 attack power. The copy 983524 has no
--     coefficients in its text and is not touched.
-- 22. Shatter (40332): file 270 uses the script numbers the core knows, so ranks 1-3 get 17, 34 and 50% (Reborn copies already did).
-- 23. Trap Mastery (40606): file 270 gives effect 2 of ranks 1-3 and the CoA copies the extra snakes (flat modifier on Snake Trap Effect).
-- 24. Death's Embrace (40883): file 270 gives effect 1 of ranks 1-3 an all-ones class mask. NOT covered: Reborn copies (their masks are
--     explicit lists that already include Drain Soul).
-- 25. King of the Jungle (40923): rank 3 and its CoA copy hold a hidden helper (1190022, file 270) with the 0.5 s cut of the Cat Form and
--     Bear Form global cooldown.
-- 26. Corrupted Maelstrom Weapon (custom Epic card 1576284; James, 9 Dec): its stacks (1576264) also cut plain Chaos Bolt's cast
--     time by 34% each, so 3 stacks make it instant, as for Pure Chaos Bolt (file 185). The damage part and the spend already cover
--     it through the shared warlock flag. Ranks 1-6 and the CoA ranks 1-4; the tooltip is reworded in the client patch.
-- Safe to run again: 000-reset removes every owned spell_proc row, spell_bonus_data row and aura link, the bonus and action rows, and every
-- WCME: link. No core row is replaced. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 276006),
('aura_link', 272446),
('spell_bonus_data', 280911),
('spell_bonus_data', 1579748),
('spell_bonus_data', 281829),
('spell_bonus_data', 281830),
('spell_bonus_data', 281831),
('spell_bonus_data', 281832),
('spell_bonus_data', 281833),
('spell_bonus_data', 281834),
('spell_bonus_data', 1581052),
('spell_bonus_data', 1581053),
('spell_bonus_data', 1581054),
('spell_bonus_data', 1581055),
('spell_bonus_data', 1581056),
('spell_bonus_data', 1581057),
('spell_bonus_data', 1584648),
('spell_bonus_data', 285269),
('spell_bonus_data', 285325),
('spell_bonus_data', 285326),
('spell_bonus_data', 285327),
('spell_bonus_data', 285328),
('spell_bonus_data', 285329),
('spell_bonus_data', 285330),
('spell_bonus_data', 1589425);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (48495, 1148495, 284253, 276006);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(48495, 1190022, 2, 'WCME: King of the Jungle rank 3 holds its Cat Form and Bear Form global cooldown cut'),
(1148495, 1190022, 2, 'WCME: King of the Jungle rank 3 (CoA copy) holds its Cat Form and Bear Form global cooldown cut'),
(284253, 1190021, 2, 'WCME: Bloody Maelstrom buff holds its Heart Strike copy');

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` IN (272446);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(272446, '57761 1157761 1257761 1579137 1579163 301119', 272448, 'WCME: Frostflame Shock!: the Brain Freeze helper for Frostflame Shock while Brain Freeze is up');

DELETE FROM `spell_proc` WHERE `SpellId` IN (276006);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(276006, 0, 0, 0x0, 0x0, 0x0, 87312, 0x0, 0x1, 0x0, 0x0, 0, 0, 0, 0, 0);

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 276006;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(276006, 0, '11426 11427 13031 13032 13033 27134 33405 43038 43039 688812 688813 688814 688815 892273 1111426 1113031 1113032 1113033 1127134 1133405 1143038 1143039 1187675 48792 1148792', 0, '', '276011', 100, 0, 'cast_self', '276011 299151', 0, 'Clad in Frost: Ice Barrier or Icebound Fortitude refreshes the buff and, as a Frost cast, cuts the Ice Barrier cooldown'),
(276006, 1, '11426 11427 13031 13032 13033 27134 33405 43038 43039 688812 688813 688814 688815 892273 1111426 1113031 1113032 1113033 1127134 1133405 1143038 1143039 1187675 48792 1148792', 0, '', '48263 1148263 701463 254213', 100, 0, 'cast_self', '276011', 0, 'Clad in Frost: in Frost Presence or Mana-Forged Barrier, Ice Barrier or Icebound Fortitude grants the buff'),
(276006, 2, '', 16, '', '276011', 100, 0, 'cast_self', '299151', 0, 'Clad in Frost: Frost casts cut the Ice Barrier cooldown while the buff is up');

DELETE FROM `spell_script_names` WHERE `spell_id` = 276006 AND `ScriptName` = 'spell_wcme_enchant_action';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(276006, 'spell_wcme_enchant_action');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` IN (274346, 281573, 289461) AND `comment` LIKE 'WCME:%';
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`,
    `use_mask`, `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`,
    `comment`) VALUES
(274346, 0, 0, 'damage', '', 0, 1, '', '12654 1112654', '', 0, '', 0, 1, 'WCME: Druid of the Flame: Claw, Mangle, Shred and Ravage deal more against your Ignite'),
(281573, 0, 0, 'damage', '', 0, 1, '', '14914 15261 15262 15263 15264 15265 15266 15267 25384 48134 48135 1114914 1115261 1115262 1115263 1115264 1115265 1115266 1115267 1125384 1148134 1148135 1148136', '', 0, '', 0, 1, 'WCME: Cleanse In Flames: Paladin strikes and Holy Shock deal more against your Holy Fire'),
(289461, 0, 0, 'damage', '133 143 145 3140 8400 8401 8402 10148 10149 10150 10151 25306 27070 29722 29735 29736 32231 38692 42832 42833 47837 47838 93830 300946 300947 300948 300949 688000 688001 688002 688003 1100133 1100143 1100145 1103140 1108400 1108401 1108402 1110148 1110149 1110150 1110151 1125306 1127070 1129722 1129730 1129731 1129732 1132231 1138692 1142832 1142833 1147837 1147838', 0, 0, '', '', '133 143 145 348 707 1094 1949 2941 3140 8050 8052 8053 8400 8401 8402 10148 10149 10150 10151 10447 10448 11366 11665 11667 11668 11683 11684 12505 12522 12523 12524 12525 12526 12654 13797 14298 14299 14300 14301 18809 25306 25309 25457 27024 27070 27132 27213 27215 29228 31263 33938 34889 35323 38692 42832 42833 42890 42891 44457 44522 44523 44614 44660 44661 44662 44663 44664 47610 47810 47811 47823 49053 49054 49232 49233 55359 55360 55482 55483 55484 55485 91850 91858 91879 91885 91889 272429 272434 272435 272436 272437 272438 272439 272440 272441 274734 274756 274757 274758 274759 274760 274761 274762 274763 274764 274765 276742 276743 276752 276753 276754 276755 276756 276757 276758 276759 276760 276761 276762 276763 276764 276765 276766 276767 276768 276769 276770 276771 276772 276773 278005 278006 278007 278008 278009 283815 283816 283817 283818 283819 283820 283821 283822 283823 283824 283825 283826 283827 284599 284601 284602 284603 284604 284605 284606 284607 285710 285713 285714 285715 285716 285717 285718 285719 285720 285721 285970 285973 285974 285975 285976 285977 289443 289444 289445 289446 289447 289448 289449 289450 289451 289452 289453 289454 289455 501594 501595 501596 501597 501598 501599 501600 501831 501832 501833 501834 501835 502020 502021 502022 502023 502024 502025 502026 502027 502028 502029 502030 502031 502333 502334 502335 502336 502337 502338 502339 502340 503784 503785 503786 503787 503788 503789 503790 503895 503896 503897 503898 503899 504574 534600 534601 534602 534603 534604 535505 535506 535507 535508 572159 572160 572578 572835 573336 574344 574345 600348 601949 608050 611366 617962 688000 688001 688002 688003 704368 706415 706416 706417 706418 706419 706420 706888 712483 800791 800856 801028 801029 801030 801031 801032 801033 801132 801291 801451 802597 804169 804418 805476 805500 806335 806965 806966 806967 806968 806969 806970 891050 891051 891062 892241 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904180 904181 904182 904183 904184 904185 904186 904187 907020 907021 907022 907023 907024 907025 907026 907027 907028 977832 977834 977835 977836 977837 977838 977839 977840 977841 977842 977843 977844 977845 977846 978668 979000 979001 979002 979003 979004 979005 979006 979007 979008 982491 982492 982493 982494 982495 982496 982497 982498 982795 983978 983979 984015 984016 984017 984023 990171 990172 990173 990174 990175 990176 990177 990178 990179 990280 990281 990282 990283 990284 990285 990286 997021 997022 997023 997024 997103 997104 997105 997106 997107 997108 997109 997110 997111 997112 997299 997300 997301 997302 997303 997700 997702 997703 997704 997705 997706 997707 997708 997709 997710 997711 997712 1144616 1144617 1144618 1187118 1187142 1187197 1187217 1187229 1187426 1187429 1187445 1187633 1461366 1462505 1462522 1462523 1462524 1462525 1462526 1468809 1477132 1483938 1492890 1492891 1570545 1577907 1577908 1577909 1577910 1577911 1577912 1577913 1577914 1577915 1577916 1577917 1577918 1585793 1585794 1585795 1585796 1585797 1585798 1585799 1585800 1585801 1587697 1590372 1590642', 0, '', 0, 1, 'WCME: Cataclysmic Power: Fireball and Incinerate deal more per Fire periodic effect of yours on the target');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (280911, 1579748, 281829, 281830, 281831, 281832, 281833, 281834, 1581052, 1581053, 1581054, 1581055, 1581056, 1581057, 1584648, 285269, 285325, 285326, 285327, 285328, 285329, 285330, 1589425);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280911, 0.22, 0, 0.12, 0, 'WCME: Hammer of Kings pulse (tooltip: 0.22 SP, 0.12 AP)'),
(1579748, 0.01713, 0, 0, 0, 'WCME: Forked Lightning fork (tooltip: 0.01713 SP)'),
(281829, 0, 0, 0.1, 0, 'WCME: Rain of Arrows tick (tooltip: 0.1 ranged AP)'),
(281830, 0, 0, 0.1, 0, 'WCME: Rain of Arrows tick (tooltip: 0.1 ranged AP)'),
(281831, 0, 0, 0.1, 0, 'WCME: Rain of Arrows tick (tooltip: 0.1 ranged AP)'),
(281832, 0, 0, 0.1, 0, 'WCME: Rain of Arrows tick (tooltip: 0.1 ranged AP)'),
(281833, 0, 0, 0.1, 0, 'WCME: Rain of Arrows tick (tooltip: 0.1 ranged AP)'),
(281834, 0, 0, 0.1, 0, 'WCME: Rain of Arrows tick (tooltip: 0.1 ranged AP)'),
(1581052, 0, 0, 0.0837, 0, 'WCME: Rain of Arrows tick, CoA copy (tooltip: 0.0837 ranged AP)'),
(1581053, 0, 0, 0.0837, 0, 'WCME: Rain of Arrows tick, CoA copy (tooltip: 0.0837 ranged AP)'),
(1581054, 0, 0, 0.0837, 0, 'WCME: Rain of Arrows tick, CoA copy (tooltip: 0.0837 ranged AP)'),
(1581055, 0, 0, 0.0837, 0, 'WCME: Rain of Arrows tick, CoA copy (tooltip: 0.0837 ranged AP)'),
(1581056, 0, 0, 0.0837, 0, 'WCME: Rain of Arrows tick, CoA copy (tooltip: 0.0837 ranged AP)'),
(1581057, 0, 0, 0.0837, 0, 'WCME: Rain of Arrows tick, CoA copy (tooltip: 0.0837 ranged AP)'),
(1584648, 0.15, 0, 0.15, 0, 'WCME: Scattered Burst cone (tooltip: 0.15 SP, 0.15 AP)'),
(285269, 0.26813, 0, 0.054, 0, 'WCME: Downpour heal (tooltip: 0.26813 bonus healing, 0.054 AP)'),
(285325, 0.26813, 0, 0.054, 0, 'WCME: Downpour heal (tooltip: 0.26813 bonus healing, 0.054 AP)'),
(285326, 0.26813, 0, 0.054, 0, 'WCME: Downpour heal (tooltip: 0.26813 bonus healing, 0.054 AP)'),
(285327, 0.26813, 0, 0.054, 0, 'WCME: Downpour heal (tooltip: 0.26813 bonus healing, 0.054 AP)'),
(285328, 0.26813, 0, 0.054, 0, 'WCME: Downpour heal (tooltip: 0.26813 bonus healing, 0.054 AP)'),
(285329, 0.26813, 0, 0.054, 0, 'WCME: Downpour heal (tooltip: 0.26813 bonus healing, 0.054 AP)'),
(285330, 0.26813, 0, 0.054, 0, 'WCME: Downpour heal (tooltip: 0.26813 bonus healing, 0.054 AP)'),
(1589425, 0.26813, 0, 0.054, 0, 'WCME: Downpour heal (tooltip: 0.26813 bonus healing, 0.054 AP)');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 960280 AND 960289;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(960280, 1576264, 50796),
(960281, 1576264, 50865),
(960282, 1576264, 50866),
(960283, 1576264, 59170),
(960284, 1576264, 59171),
(960285, 1576264, 59172),
(960286, 1576264, 1150796),
(960287, 1576264, 1159170),
(960288, 1576264, 1159171),
(960289, 1576264, 1159172);
