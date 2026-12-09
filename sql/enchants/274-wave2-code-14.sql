-- Fix wave 2, code batch 14 (9 Dec 2026): the code parts that data batch 14 (files 272 and 273) left out. Switches on the scripts
-- in patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 14":
--   Doomhammer's Fury (36484): Molten Mana (271587, cast by the buffs 271580 and 271586) restores mana equal to the percentage of
--     attack power in 417701's first effect (40), read when the server has 417701. The Reborn copies 430824, 1568913 and 1568938 get the same.
--   Engaging Shots (36536): the Disengage cut is 1 sec against monsters (272139) and 0.5 sec against players and what they
--     control (272144), with the two conditions the patch adds to the Mystic Enchant proc rules. The core rule 0 (stock shots)
--     gets target_not_player; rule 201 (the CoA shots, file 272's rule 200, which this file replaces) casts the 1 sec cut and
--     rule 202 (every shot) casts the 0.5 sec cut against players. All rules share the effect's 1 sec cooldown.
--   Deathbringer (36607, Reborn copy 1571534): area and multi-target spells and abilities no longer trigger the Shadow damage.
--     The core's proc row for 273088 (3 sec cooldown) stays.
--
-- Needs the build with this version of patches/55-talent-fixes.ps1; until then the bindings below name scripts the server does
-- not have and the rules below name conditions it does not know (it logs both and skips them; the core rule 0 then also stops,
-- so Engaging Shots does nothing until the build). Safe to run again: 000-reset removes every spell_wcme_ binding and WCME: rule
-- and puts the core rule 0 back. Not tested in game: unverified.
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` = 272141 AND `rule` IN (200, 201, 202);
UPDATE `coa_mystic_enchant_proc` SET `conditions` = 'target_not_player' WHERE `enchant_spell` = 272141 AND `effect` = 0 AND `rule` = 0;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`, `comment`) VALUES
(272141, 0, 201, 'cast', 0, '1102643 1103044 1103674 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1114288 1114289 1114290 1119434 1120900 1120901 1120902 1120903 1120904 1125294 1127019 1127021 1127065 1134490 1149044 1149045 1149047 1149048 1149049 1149050 1153209 1153301 1153351 1156641 1160051 1160052 1160053 1161005 1161006 1163668 1163669 1163670 1163671 1163672 1156644 1156645 1156646 1156647', 100, 1000, '', '', 'target_not_player', '', '272139', 0, 0, 'WCME: Engaging Shots: the CoA shots cut Disengage by 1 sec against monsters'),
(272141, 0, 202, 'cast', 0, '2643 3044 3674 3675 14281 14282 14283 14284 14285 14286 14287 14288 14289 14290 19434 20900 20901 20902 20903 20904 25294 27019 27021 27065 34120 34490 49044 49045 49047 49048 49049 49050 49051 49052 53209 53301 53319 53320 53351 56641 57306 57307 57308 57309 60051 60052 60053 61005 61006 63668 63669 63670 63671 63672 954968 954969 954970 954971 1102643 1103044 1103674 1114281 1114282 1114283 1114284 1114285 1114286 1114287 1114288 1114289 1114290 1119434 1120900 1120901 1120902 1120903 1120904 1125294 1127019 1127021 1127065 1134490 1149044 1149045 1149047 1149048 1149049 1149050 1153209 1153301 1153351 1156641 1160051 1160052 1160053 1161005 1161006 1163668 1163669 1163670 1163671 1163672 1156644 1156645 1156646 1156647', 100, 1000, '', '', 'target_player', '', '272144', 0, 0, 'WCME: Engaging Shots: every shot cuts Disengage by 0.5 sec against players');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_w2c14_molten_mana', 'spell_wcme_w2c14_deathbringer');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(271587, 'spell_wcme_w2c14_molten_mana'), (430824, 'spell_wcme_w2c14_molten_mana'), (1568913, 'spell_wcme_w2c14_molten_mana'),
(1568938, 'spell_wcme_w2c14_molten_mana'),
(273088, 'spell_wcme_w2c14_deathbringer'), (1571534, 'spell_wcme_w2c14_deathbringer');
