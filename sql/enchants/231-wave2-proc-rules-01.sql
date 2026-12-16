-- Fix wave 2, pattern batch 1 (4 Dec 2026): talents whose proc aura had no spell_proc row, so they never fired or
-- fired on every hit. Data only; every row is read at server start. No new build: spell_wcme_enchant_action is in
-- every build since build6 and spell_ascension_mystic_enchant_proc is the core's own script.
-- 1. Whirl of Rage (271784): its two trigger effects fired Bloodrage and Enrage on every warrior melee special. Both
--    effects are switched off (DisableEffectsMask 6) and the action table casts them from Whirlwind damage only (the
--    same Whirlwind list as Titanic Mutilate in 015), at most once a second so a Whirlwind on many targets gives one.
--    Enrage (14204) is cast only while you have the Enrage talent (stock or CoA ranks), as the tooltip's "if known".
--    The action table stops at the first rule that matches, so the talent rule comes first and casts both spells.
-- 2. Draconic Slam's buff (271898): one charge, used only by the Slam it changes (AttributesMask 8, as 014 does). It is
--    used when the Slam finishes (review batch 10): Slam's damage is a second spell it casts, and a charge used at the
--    cast removed the buff before that hit, so only the instant cast applied, never the extra damage.
-- 3. Fingers of Death's buff (274171): fired Shadow Lance on any three spells; now only Ice Lance (mage family flag
--    0x20000, every stock and CoA rank). Its 3 charges come from the spell data and stay. Its second effect is off
--    (review batch 10): file 007's action rule already gives Touch of Death (274172) on each Ice Lance, so it came twice.
-- 4. Celestial Replenishment (talent 275263): restored mana on every harmful spell; now only when an Eclipse is
--    triggered, through the core's rule script, exactly as its Epic twin 1574868 (core file rev_20261018_90).
-- Safe to run again: 000-reset removes owned spell_proc and core_script rows, every action rule and every WCME: rule.
-- Not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 271784), ('spell_proc', 271898), ('spell_proc', 274171), ('spell_proc', 275263), ('core_script', 275263);
DELETE FROM `spell_proc` WHERE `SpellId` IN (271784, 271898, 274171, 275263);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(271784, 0, 0, 0, 0, 0, 0x10, 0x1, 0x2, 0x0, 0x2, 0x6, 0, 100, 1000, 0),
(271898, 0, 0, 0, 0, 0, 0x10010, 0x7, 0x4, 0x0, 0x8, 0x0, 0, 100, 0, 1),
(274171, 0, 3, 0x20000, 0, 0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x2, 0, 100, 0, 3),
(275263, 0, 0, 0, 0, 0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0x0, 0, 0, 0, 0);
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (271784);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`,
    `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(271784, 0, '1680 8989 9633 13736 15576 15577 15578 15589 17207 24236 26038 26083 26084 26686 28334 28335 29573 29851 29852 31737 31738 31909 31910 33238 33239 33500 36132 36142 36175 36981 36982 37582 37583 37640 37641 37704 38618 38619 39232 40236 40653 40654 41056 41057 41058 41059 41061 41097 41098 41194 41195 41399 41400 43442 45895 45896 46270 46271 48280 48281 49807 50228 50229 52027 52028 52977 54797 55266 55267 55463 55977 59322 59323 59549 59550 61076 61078 61136 61137 61139 63805 63806 63807 63808 65510 67037 67716 85372 90028 92185 92186 92192 93047 100314 100610 102908 102909 102924 102925 125008 151058 202909 202925 254149 254150 254584 254585 254899 255141 256419 256713 340163 351283 378409 450044 450045 512007 650314 800941 836142 836175 955271 966001 982154 993054 993055 994011 999103 1002326 1002327 1003258 1007087 1007122 1101680 1101681 1144949 1150622 1180111 1250622 1340163 1836142 1836175 2090043 2090044 2100191 2100611 2100612 2101712 2102555 2104042 2104043 2104044 2106027 2106028 2106612 2111469 2112315 2116101 2116569 2118408 2118409 2125153 2125157 2125240 2125241 2125242 2130184 2130631 2132102 2132103 2135030 2135031 2135032 2135816 2136316 2136395 2136480 2137805 2137806 2137822 2140486 10008989 10015578', 0, '', '12317 13045 13046 13047 13048 1112317 1113045 1113046 1113047 1113048', 100, 0, 'cast_self', '14204 2687', 0, 'Whirl of Rage: with the Enrage talent, Whirlwind damage grants Enrage and Bloodrage'),
(271784, 1, '1680 8989 9633 13736 15576 15577 15578 15589 17207 24236 26038 26083 26084 26686 28334 28335 29573 29851 29852 31737 31738 31909 31910 33238 33239 33500 36132 36142 36175 36981 36982 37582 37583 37640 37641 37704 38618 38619 39232 40236 40653 40654 41056 41057 41058 41059 41061 41097 41098 41194 41195 41399 41400 43442 45895 45896 46270 46271 48280 48281 49807 50228 50229 52027 52028 52977 54797 55266 55267 55463 55977 59322 59323 59549 59550 61076 61078 61136 61137 61139 63805 63806 63807 63808 65510 67037 67716 85372 90028 92185 92186 92192 93047 100314 100610 102908 102909 102924 102925 125008 151058 202909 202925 254149 254150 254584 254585 254899 255141 256419 256713 340163 351283 378409 450044 450045 512007 650314 800941 836142 836175 955271 966001 982154 993054 993055 994011 999103 1002326 1002327 1003258 1007087 1007122 1101680 1101681 1144949 1150622 1180111 1250622 1340163 1836142 1836175 2090043 2090044 2100191 2100611 2100612 2101712 2102555 2104042 2104043 2104044 2106027 2106028 2106612 2111469 2112315 2116101 2116569 2118408 2118409 2125153 2125157 2125240 2125241 2125242 2130184 2130631 2132102 2132103 2135030 2135031 2135032 2135816 2136316 2136395 2136480 2137805 2137806 2137822 2140486 10008989 10015578', 0, '', '', 100, 0, 'cast_self', '2687', 0, 'Whirl of Rage: without it, Bloodrage only');
DELETE FROM `spell_script_names` WHERE `spell_id` IN (271784, 275263) AND (`ScriptName` LIKE 'spell\_wcme\_%' OR `ScriptName` = 'spell_ascension_mystic_enchant_proc');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(271784, 'spell_wcme_enchant_action'), (275263, 'spell_ascension_mystic_enchant_proc');
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (275263);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `comment`) VALUES
(275263, 0, 0, 'cast', 0, '48517 48518 48519 48520 1148517 1148518', 100, 0, '', '', '', '', 'WCME: Celestial Replenishment (talent 275263): triggering an Eclipse restores mana, as Epic twin 1574868');
