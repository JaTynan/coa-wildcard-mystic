-- Fix wave 2, data batch 1 (4 Dec 2026): proc rules, rule-table rows, aura links, a cast link and a spell power
-- coefficient for talents the audit found half working. Data only: every table here is read at server start (no build).
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc); the triage notes were only a start.
--  1. Lightning Eclipses (271665): Solar Eclipse now gives its Lightning Bolt / Chain Lightning damage helper (271664)
--     and Lunar Eclipse its crit helper (271663), through the core's aura link table, held while the Eclipse lasts.
--  2. Frost Pulse (271934): the pulse (271937) gets the spell power and attack power shares its tooltip formula names.
--     The second hit on the Frost Bomb target (271944) is not in the formula and keeps its flat damage.
--  3. Prophet of Wrath (275427): Crusader Strike, Divine Storm and Judgement casts add 1 sec to Divine Illumination
--     (275394); Smite, Holy Fire and Holy Shock casts take 3 sec off its cooldown (275447). Core rule engine, rule 200.
--  4. Holy Shatter (276466): a Frost critical strike now puts a mark (Ice Prism 276460) on the target.
--  5. Fire Arsenal (278093): casting one of its six spells now grants one of the six empowerments at random (its own
--     randomiser spell is an effect the core does not run). The rule sits on the talent's second effect, so the core's
--     own rule on the first effect is left as it ships. Each empowerment is used by the next spell it names (one charge);
--     the Hellfire one also gives its damage-taken cut (278105); the Blast Wave one makes Blast Wave's damage tick again
--     over 6 sec on each target hit (278103, 100% of the hit, through the rule engine's amount_pct).
--  6. Natural Destruction (283031, and copy 410400): the always-on Nature's Grace talents are out of both watch lists in
--     file 007; the granted buffs fire only on the critical strikes their text names, using a stack (283033: Fire
--     spells; 410401: Fireball or Pyroblast).
--  7. Mind Core's buff (283040): used by the next Mind Blast, which also takes 6 sec off Void Eruption (283049).
--  8. Demonic Synergy's pet buff (283399): used up by the pet's next critical spell or ability.
--  9. Primal Frenzy (283541): its own buff chance fires only on Rip and Rake damage (15%), as its text says. Its twin link
--     to 1584951 (armour penetration, a different text) is removed from file 003.
-- 10. A Quick Death (283565): Execute or Kill Shot now grants its own melee and ranged haste stack (283566) through the
--     action table. The twin link to 965317 (Execute only, melee haste only) is removed from file 004.
-- 11. Arcane Arrows' buff (284903): its 10 charges are used by Auto Shot, each firing an Arcane Arrow (284902, rebuilt in
--     file 235 as Arcane damage with the tooltip's level, spell power and attack power parts).
-- 12. Hunger For Blood (51662): also gives Blood Rush (863848, 30% movement speed for 5 sec).
-- 13. Savage Defense (277401, 277402): fire only on melee critical strikes (hit mask crit, as stock 62600), no bleed ticks.
-- 14. Divine Ferocity (299956): the buff (299957) is used by the next Divine Storm; the CoA Mongoose Bite and Counterattack
--     ranks now give it too (rule 200).
-- 15. Permafrost Wound (299968): Mongoose Bite or Raptor Strike damage on a target with your bleed extends it by 1 sec
--     (299971, made additive in file 235).
-- 16. Furnace Rhythm's buff (299023): used by the next Bloodthirst, which then grants Rhythm (299024, 15% haste).
-- Safe to run again: 000-reset removes every owned spell_proc, aura_link and spell_bonus_data row, every WCME: rule,
-- link and action row. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 278096),
('spell_proc', 278097),
('spell_proc', 278098),
('spell_proc', 278099),
('spell_proc', 278100),
('spell_proc', 278101),
('spell_proc', 283033),
('spell_proc', 410401),
('spell_proc', 283040),
('spell_proc', 283399),
('spell_proc', 283541),
('spell_proc', 283565),
('spell_proc', 284903),
('spell_proc', 277401),
('spell_proc', 277402),
('spell_proc', 299957),
('spell_proc', 299023),
('aura_link', 271665),
('spell_bonus_data', 271937);
DELETE FROM `spell_proc` WHERE `SpellId` IN (278096, 278097, 278098, 278099, 278100, 278101, 283033, 410401, 283040, 283399, 283541, 283565, 284903, 277401, 277402, 299957, 299023);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(278096, 0, 5, 0x40, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 1),
(278097, 0, 5, 0x20, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x8, 0, 0, 100, 0, 1),
(278098, 0, 3, 0x0, 0x40, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(278099, 0, 3, 0x800000, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x8, 0, 0, 100, 0, 1),
(278100, 0, 3, 0x4, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x8, 0, 0, 100, 0, 1),
(278101, 0, 5, 0x0, 0x0, 0x2, 0x15400, 0x7, 0x2, 0x0, 0xa, 0, 0, 100, 0, 1),
(283033, 4, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x2, 0x4, 0, 0, 100, 0, 0),
(410401, 0, 3, 0x400001, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x2, 0x4, 0, 0, 100, 0, 0),
(283040, 0, 6, 0x2000, 0x0, 0x0, 0x10000, 0x7, 0x1, 0x0, 0x8, 0, 0, 100, 0, 1),
(283399, 0, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x2, 0x0, 0, 0, 100, 0, 1),
(283541, 0, 7, 0x801000, 0x0, 0x0, 0x40010, 0x1, 0x2, 0x0, 0x0, 0, 0, 15, 0, 0),
(283565, 0, 0, 0x0, 0x0, 0x0, 0x110, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(284903, 0, 0, 0x0, 0x0, 0x0, 0x40, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 10),
(277401, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(277402, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(299957, 0, 10, 0x0, 0x20000, 0x0, 0x10, 0x7, 0x1, 0x0, 0x8, 0, 0, 100, 0, 1),
(299023, 0, 4, 0x0, 0x400, 0x0, 0x10, 0x7, 0x1, 0x0, 0x8, 0, 0, 100, 0, 1);
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (275427, 276466, 278093, 278098, 299956, 299968);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(275427, 0, 200, 'cast', 0, '10321 14517 14518 17281 20184 20185 20186 20267 20268 20271 23590 28775 35170 35395 35509 36647 41467 43838 50773 53385 53407 53408 54158 54171 54172 54762 54763 54764 54765 54766 54767 57774 58127 65166 66003 66006 71549 100104 115020 115021 115022 120097 120098 120099 120111 120112 120113 156586 156587 254510 254511 254512 254602 254608 300520 355167 365108 365127 365152 383937 383938 680645 704412 806515 975170 982197 984326 992303 992304 992305 992307 992308 992309 992964 1120184 1120185 1120186 1120267 1120268 1120271 1123590 1123591 1128775 1135395 1135402 1135403 1135404 1135405 1135406 1141467 1153385 1153407 1153408 1154158 1154171 1154172 1157774 1235395 1253385 1435895 1453885 2101439 2102023 2116571 2116572 2126523 2130635 2141855 2154507 10014517', 100, 0, '', '', '', '', '275394', 0, 0, 'WCME: Prophet of Wrath: Crusader Strike, Divine Storm or Judgement adds 1 sec to Divine Illumination'),
(275427, 1, 200, 'cast', 0, '585 591 598 984 1004 6060 10933 10934 14914 15261 15262 15263 15264 15265 15266 15267 17140 17141 17142 18165 18167 20473 20485 20929 20930 23860 25363 25364 25384 25902 25903 25911 25912 25913 25914 25915 25917 27174 27175 27176 29522 29563 32771 33072 33073 33074 35155 35160 36340 36947 38585 38921 39323 48122 48123 48134 48135 48820 48821 48822 48823 48824 48825 61923 66114 66538 67676 68014 68015 68016 69967 71146 71546 71547 71778 71779 71841 71842 85122 85216 85227 93725 254089 254090 254682 350025 350026 351003 351017 351211 351212 355547 355664 801420 885267 901102 975189 992919 992977 993026 993764 1001113 1100585 1100591 1100598 1100984 1101004 1106060 1110933 1110934 1114914 1115261 1115262 1115263 1115264 1115265 1115266 1115267 1117140 1117141 1117142 1118165 1118167 1120473 1120929 1120930 1123860 1125363 1125364 1125384 1125902 1125903 1125911 1125912 1125913 1125914 1127174 1127175 1127176 1129563 1132771 1133072 1133073 1133074 1136340 1136947 1138585 1138921 1148122 1148123 1148128 1148134 1148135 1148136 1148820 1148821 1148822 1148823 1148824 1148825 1181271 1220473 1411434 2101406 2101407 2101408 2101409 2101418 2101419 2101420 2101421 2101428 2101429 2101430 2101431 2102013 2102014 2102015 2102016 2102055 2106305 2106306 2106307 2106308 2118012 2118013 2118014 2118015 2123420 2123421 2123422 2123423 2123424 2123425 2123426 2123427 2123428 2123429 2125146 2125147 2125148 2125149 2130621 2130622 2130623 2130624 2130625 2130626 2130627 2130628 2130704 2130705 2130706 2130707 2135125 2135126 2135127 2135128 2137016 2137189 2137190 2137191 2140101 2140102 2140103 2140104 2141875 2141876 2141877 2141878 2145165 2154517', 100, 0, '', '', '', '', '275447', 0, 0, 'WCME: Prophet of Wrath: Smite, Holy Fire or Holy Shock takes 3 sec off Divine Illumination'),
(276466, 1, 200, 'critical_damage', 16, '', 100, 0, '', '', '', '', '276460', 0, 0, 'WCME: Holy Shatter: a Frost critical strike marks the target (Ice Prism)'),
(278093, 1, 200, 'cast', 0, '1949 2120 2121 5740 6219 8422 8423 10215 10216 11113 11114 11677 11678 11683 11684 13018 13019 13020 13021 27086 27133 27212 27213 31661 31681 31712 33041 33042 33043 33933 42925 42926 42944 42945 42949 42950 47819 47820 47823 47897 61290 954958 954959 954960 954961 954962', 100, 0, '', '', '', '', '278096 278097 278098 278099 278100 278101', 0, 0, 'WCME: Fire Arsenal: one of the six empowerments at random (its randomiser effect is not run by the core)'),
(278098, 0, 0, 'direct_damage', 0, '', 100, 0, '', '', '', '', '278103', 100, 0, 'WCME: Blast Wave Arsenal: Blast Wave damage ticks again over 6 sec'),
(299956, 0, 200, 'cast', 0, '1101495 1114269 1114270 1114271 1119306 1120909 1120910 1127067 1136916 1148998 1148999 1153339', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Divine Ferocity: the CoA Mongoose Bite and Counterattack ranks (core rule 0/0 lists stock only)'),
(299968, 0, 200, 'damage', 0, '1495 1496 2973 14260 14261 14262 14263 14264 14265 14266 14269 14270 14271 14279 27014 31566 32915 36916 48995 48996 53339 63087 304263 355251 355252 355639 700036 831566 901004 1101495 1102973 1114260 1114261 1114262 1114263 1114264 1114265 1114266 1114269 1114270 1114271 1127014 1136916 1148995 1148996 1153339 1163087 3001495', 100, 0, '', '299969', '', '', '299971', 0, 0, 'WCME: Permafrost Wound: Mongoose Bite or Raptor Strike extends the bleed by 1 sec');
DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 271665;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(271665, '48517 48519 1148517', 271664, 'WCME: Lightning Eclipses: Solar Eclipse raises Lightning Bolt and Chain Lightning damage'),
(271665, '48518 48520 1148518', 271663, 'WCME: Lightning Eclipses: Lunar Eclipse raises Lightning Bolt and Chain Lightning crit');
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (283565);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`,
    `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(283565, 0, '5308 5309 7160 20647 20658 20660 20661 20662 25234 25236 26651 38959 47470 47471 53351 56426 61005 61006 61140 149229 181028 340142 365079 376580 408379 954968 954969 954970 954971 982156 1105308 1120647 1120658 1120660 1120661 1120662 1125234 1125236 1147470 1147471 1153351 1161005 1161006 2100277 2100895 2100896 2101717 2101718 2102753 2102754 2118404 2118405 2122363 2122364 2141814 2141913 2142382 2156363 2156364', 0, '', '', 100, 0, 'cast_self', '283566', 0, 'A Quick Death: Execute or Kill Shot grants a stack of A Quick Death');
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 51662 AND `spell_effect` = 863848;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(51662, 863848, 0, 'WCME: Hunger For Blood also gives Blood Rush (movement speed), as its tooltip says');
DELETE FROM `spell_bonus_data` WHERE `entry` = 271937;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(271937, 0.15, 0, 0.097, 0, 'WCME: Frost Pulse (tooltip: 15% spell power, 9.7% attack power)');
