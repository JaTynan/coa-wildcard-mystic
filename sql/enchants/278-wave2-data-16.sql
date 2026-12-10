-- Fix wave 2, data batch 16 (9 Dec 2026): data fixes for 25 talents and abilities the audit found broken or half working (the next
-- DATA-MODIFIER entries). Data only: every table here is read at server start (no build). Rebuilt and new spell rows are in file 279.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's code; the triage notes were only a start.
-- Parts that need C++ are named below and left for the code PR.
--  1. Spartan Kick (37257): the kick takes 0.5 SP and 0.5 AP (also the Reborn copy); file 279 sets 3 damage per level (was 1.5).
--  2. Throw Weapon (37264): file 279 shortens the stun to 1 s (the self disarm is its own spell and keeps 2 s); the Reborn copy too.
--  3. Blood Rain (37266): NOT done (code). One class mask cannot name the bleeds of every class.
--  4. Nightmare Roots (37285): the strike (7 ranks, and the 7 Reborn ranks) takes 0.24 SP and 0.156 AP.
--  5. Summon Void Zone (37286): the hit takes 0.07 SP and 0.07 AP.
--  6. Hour of Judgement (37288): the area damage takes 0.05 SP and AP per 2 s tick (also the Reborn copy and its hammer, 0.07, its own text).
--     The Hammer from the Heavens of the stock-id copy (282987) already has its row from file 246.
--  7. Venom Belch (37291): 8 ranks take 0.06 SP and AP per tick.
--  8. Twilight Shock (37306): 10 ranks take the spellbook tooltip's 0.32 SP, 0.21 AP, and 0.017 SP, 0.01 AP per tick.
--     Not covered: the skill-line copies 285989-285996 (their text gives no coefficients).
--  9. Flare Strike (37311): the five arrow rain spells take 0.7 SP and 0.7 ranged AP (James, 10 Dec: the balance review's
--     Volley level, half the tooltip's 1.4; client-patch/spell_texts.py corrects the tooltip).
-- 10. Impeccable Timing (37329): file 279 makes the talent grant its 3 s buff every 10 s; a proc row, the core's rule engine and a rule list
--     the named casts that give Missile Barrage while the buff is up.
-- 11. Ethereal Tricks (37427): file 279 adds a second effect so the client's own spell-affect row reaches Thief of Fate.
-- 12. Guerilla Tactics (37443): file 279 adds the Savage Blade flag to the damage bonus (it covered the other three shots).
-- 13. Elemental Anomaly (37464): the hit takes 0.3 SP and 0.3 AP.
-- 14. Repentant Reconciliation (37474): the heal takes 0.06435 healing power and 0.13 AP. The out-of-range third effect of the talent is
--     ignored by the server already and is left as it is.
-- 15. Unstable Evocation (37475): a helper (1190061, file 279) held while it lasts gives silence immunity and immunity to interrupt
--     effects (stun immunity was there); the Reborn copy 1586857 gets the same link. The end blast takes the tooltip's 0 SP and 0 AP.
--     NOT done: the Mystic Enchant 979715 promises the same immunities during Evocation (code list).
-- 16. Rush of Blood (37484): file 279 limits the no-positional effect of the Ambush buff to monsters, and of Mystic Enchant 3872's buff.
-- 17. Screams of the Past (37511): file 279 swaps the unpromised run speed for the silence; its Psychic Trauma takes
--     0.1 SP and 0.065 AP. NOT done: its damage still breaks the fear (the fear's damage pool ignores spell attributes; code list).
-- 18. Razorlash (37513): 8 ranks take 0.12 SP and AP; the bleed (Razorvine, 8 ranks) takes 0.03 per tick, as the card's own text says.
--     The Reborn copy and its bleed follow their own text.
-- 19. Mass Razorlash (37514): 8 ranks take 0.024 SP and AP (bleed as above); the Reborn copy takes 0.06.
-- 20. Shadow Dagger (37515): the damage over time takes 0.04 SP and AP per tick. NOT done: the bounce of the damage over time.
-- 21. Winterfall Firebreath (37518): 8 ranks take 0.0856 SP and 0.05564 AP on the hit.
-- 22. Disease Cloud (37521): the pulse takes 0.08 SP and AP.
-- 23. Temporal Rift (37534): file 279 makes the fuse 4 s (10 ranks); the explosion spells (10) take 0.1605 SP and 0.104325 AP.
--     NOT done: the core's table names the rank 1 explosion for every rank (code). Side effect: the Arcane Explosion (Temporal Rift)
--     twin 982612-982621 shares the same fuse and explosion spells, so it gets the same 4 s and coefficients (its text names neither).
-- 24. Earthborer Acid (37540): the hit and damage over time take 0.3875 and 0.0465 SP and AP; file 279 sets 1 damage per level.
-- 25. Megafrost (37543): NOT done (code). The coefficient grows with the combo points spent and a table row cannot do that.
-- Safe to run again: 000-reset removes every owned spell_proc row, spell_bonus_data row and core script binding, and every WCME: link,
-- rule and bonus. No core row is replaced. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 283275),
('core_script', 283275),
('spell_bonus_data', 282273),
('spell_bonus_data', 1582547),
('spell_bonus_data', 282959),
('spell_bonus_data', 282966),
('spell_bonus_data', 282967),
('spell_bonus_data', 282968),
('spell_bonus_data', 282969),
('spell_bonus_data', 282970),
('spell_bonus_data', 282971),
('spell_bonus_data', 1583175),
('spell_bonus_data', 1583182),
('spell_bonus_data', 1583183),
('spell_bonus_data', 1583184),
('spell_bonus_data', 1583185),
('spell_bonus_data', 1583186),
('spell_bonus_data', 1583187),
('spell_bonus_data', 282977),
('spell_bonus_data', 282984),
('spell_bonus_data', 1583252),
('spell_bonus_data', 1583232),
('spell_bonus_data', 283006),
('spell_bonus_data', 286153),
('spell_bonus_data', 286154),
('spell_bonus_data', 286155),
('spell_bonus_data', 286156),
('spell_bonus_data', 286157),
('spell_bonus_data', 286158),
('spell_bonus_data', 286159),
('spell_bonus_data', 283100),
('spell_bonus_data', 283120),
('spell_bonus_data', 283121),
('spell_bonus_data', 283122),
('spell_bonus_data', 283123),
('spell_bonus_data', 283124),
('spell_bonus_data', 283125),
('spell_bonus_data', 283126),
('spell_bonus_data', 283127),
('spell_bonus_data', 283128),
('spell_bonus_data', 417802),
('spell_bonus_data', 417816),
('spell_bonus_data', 417817),
('spell_bonus_data', 417818),
('spell_bonus_data', 417819),
('spell_bonus_data', 284191),
('spell_bonus_data', 284297),
('spell_bonus_data', 284295),
('spell_bonus_data', 284553),
('spell_bonus_data', 284559),
('spell_bonus_data', 286054),
('spell_bonus_data', 286055),
('spell_bonus_data', 286056),
('spell_bonus_data', 286057),
('spell_bonus_data', 286058),
('spell_bonus_data', 286059),
('spell_bonus_data', 286060),
('spell_bonus_data', 1587587),
('spell_bonus_data', 284564),
('spell_bonus_data', 285164),
('spell_bonus_data', 285165),
('spell_bonus_data', 285166),
('spell_bonus_data', 285167),
('spell_bonus_data', 285168),
('spell_bonus_data', 285169),
('spell_bonus_data', 285170),
('spell_bonus_data', 1587588),
('spell_bonus_data', 284560),
('spell_bonus_data', 286061),
('spell_bonus_data', 286062),
('spell_bonus_data', 286063),
('spell_bonus_data', 286064),
('spell_bonus_data', 286065),
('spell_bonus_data', 286066),
('spell_bonus_data', 286067),
('spell_bonus_data', 1587608),
('spell_bonus_data', 284570),
('spell_bonus_data', 284599),
('spell_bonus_data', 284601),
('spell_bonus_data', 284602),
('spell_bonus_data', 284603),
('spell_bonus_data', 284604),
('spell_bonus_data', 284605),
('spell_bonus_data', 284606),
('spell_bonus_data', 284607),
('spell_bonus_data', 284644),
('spell_bonus_data', 982623),
('spell_bonus_data', 982624),
('spell_bonus_data', 982625),
('spell_bonus_data', 982626),
('spell_bonus_data', 982627),
('spell_bonus_data', 982628),
('spell_bonus_data', 982629),
('spell_bonus_data', 982630),
('spell_bonus_data', 982631),
('spell_bonus_data', 982632),
('spell_bonus_data', 284803);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (284298, 1586857);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(284298, 1190061, 2, 'WCME: Unstable Evocation: while it lasts the caster is also immune to silences and interrupts'),
(1586857, 1190061, 2, 'WCME: Unstable Evocation (Reborn): while it lasts the caster is also immune to silences and interrupts');

DELETE FROM `spell_proc` WHERE `SpellId` IN (283275);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(283275, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (283275) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283275, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (283275);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(283275, 0, 0, 'cast', 0, '30451 30577 30578 30579 30580 42894 42896 42897 91855 891082 1130451 1130452 1130453 1130454 1142894 1142896 1142897 1187133 1187469 2912 8949 8950 8951 9875 9876 25298 26986 48464 48465 688008 688009 688010 688011 1102912 1108949 1108950 1108951 1109875 1109876 1125298 1126986 1148464 1148465 954800 955023 955024 955025 955026 955027 955028 955029 1398209 1954800 1955023 1955024 1955025 1955026 1955027 1955028 1955029 2304800 2305023 2305024 2305025 2305026 2305027 2305028 2305029 44425 44495 44496 44780 44781 1144425 1144780 1144781 133 143 145 3140 8400 8401 8402 10148 10149 10150 10151 25306 27070 38692 42832 42833 688000 688001 688002 688003 1100133 1100143 1100145 1103140 1108400 1108401 1108402 1110148 1110149 1110150 1110151 1125306 1127070 1138692 1142832 1142833 116 205 837 7322 8406 8407 8408 10179 10180 10181 25304 27071 27072 38697 42841 42842 80230 1100116 1100205 1100837 1107322 1108406 1108407 1108408 1110179 1110180 1110181 1125304 1127071 1127072 1138697 1142841 1142842 31589 1131589 44614 44660 44661 44662 44663 44664 47610 1144614 1144616 1144617 1144618 8921 8924 8925 8926 8927 8928 8929 9833 9834 9835 26987 26988 48462 48463 1108921 1108924 1108925 1108926 1108927 1108928 1108929 1109833 1109834 1109835 1126987 1126988 1148462 1148463 955032 955036 955037 955038 955039 955040 955041 1398224 2305032 2305036 2305037 2305038 2305039 2305040 2305041', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Impeccable Timing: while the 3 s buff is up, the named casts grant Missile Barrage (the buff spell fires on them)');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (282273, 1582547, 282959, 282966, 282967, 282968, 282969, 282970, 282971, 1583175, 1583182, 1583183, 1583184, 1583185, 1583186, 1583187, 282977, 282984, 1583252, 1583232, 283006, 286153, 286154, 286155, 286156, 286157, 286158, 286159, 283100, 283120, 283121, 283122, 283123, 283124, 283125, 283126, 283127, 283128, 417802, 417816, 417817, 417818, 417819, 284191, 284297, 284295, 284553, 284559, 286054, 286055, 286056, 286057, 286058, 286059, 286060, 1587587, 284564, 285164, 285165, 285166, 285167, 285168, 285169, 285170, 1587588, 284560, 286061, 286062, 286063, 286064, 286065, 286066, 286067, 1587608, 284570, 284599, 284601, 284602, 284603, 284604, 284605, 284606, 284607, 284644, 982623, 982624, 982625, 982626, 982627, 982628, 982629, 982630, 982631, 982632, 284803);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(282273, 0.5, 0, 0.5, 0, 'WCME: Spartan Kick (tooltip: 0.5 SP, 0.5 AP)'),
(1582547, 0.5, 0, 0.5, 0, 'WCME: Spartan Kick (tooltip: 0.5 SP, 0.5 AP)'),
(282959, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(282966, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(282967, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(282968, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(282969, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(282970, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(282971, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(1583175, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(1583182, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(1583183, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(1583184, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(1583185, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(1583186, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(1583187, 0.24, 0, 0.156, 0, 'WCME: Nightmare Growth strike (tooltip: 0.24 SP, 0.156 AP)'),
(282977, 0.07, 0, 0.07, 0, 'WCME: Summon Void Zone hit (tooltip: 0.07 SP, 0.07 AP)'),
(282984, 0, 0.05, 0, 0.05, 'WCME: Hour of Judgement area damage every 2 s (tooltip: 0.05 SP, 0.05 AP)'),
(1583252, 0, 0.05, 0, 0.05, 'WCME: Hour of Judgement area damage every 2 s (tooltip: 0.05 SP, 0.05 AP)'),
(1583232, 0.07, 0, 0.07, 0, 'WCME: Hammer from the Heavens, Reborn Hour of Judgement (its own text: 0.07 SP, 0.07 AP)'),
(283006, 0, 0.06, 0, 0.06, 'WCME: Venom Belch pool tick (tooltip: 0.06 of SP and AP each second)'),
(286153, 0, 0.06, 0, 0.06, 'WCME: Venom Belch pool tick (tooltip: 0.06 of SP and AP each second)'),
(286154, 0, 0.06, 0, 0.06, 'WCME: Venom Belch pool tick (tooltip: 0.06 of SP and AP each second)'),
(286155, 0, 0.06, 0, 0.06, 'WCME: Venom Belch pool tick (tooltip: 0.06 of SP and AP each second)'),
(286156, 0, 0.06, 0, 0.06, 'WCME: Venom Belch pool tick (tooltip: 0.06 of SP and AP each second)'),
(286157, 0, 0.06, 0, 0.06, 'WCME: Venom Belch pool tick (tooltip: 0.06 of SP and AP each second)'),
(286158, 0, 0.06, 0, 0.06, 'WCME: Venom Belch pool tick (tooltip: 0.06 of SP and AP each second)'),
(286159, 0, 0.06, 0, 0.06, 'WCME: Venom Belch pool tick (tooltip: 0.06 of SP and AP each second)'),
(283100, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(283120, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(283121, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(283122, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(283123, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(283124, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(283125, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(283126, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(283127, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(283128, 0.32, 0.017, 0.21, 0.01, 'WCME: Twilight Shock (spellbook tooltip: 0.32 SP, 0.21 AP hit; 0.017 SP, 0.01 AP per tick)'),
(417802, 0.7, 0, 0.7, 0, 'WCME: Flare Strike arrow rain (0.7 SP and RAP, James 10 Dec; tooltip corrected)'),
(417816, 0.7, 0, 0.7, 0, 'WCME: Flare Strike arrow rain (0.7 SP and RAP, James 10 Dec; tooltip corrected)'),
(417817, 0.7, 0, 0.7, 0, 'WCME: Flare Strike arrow rain (0.7 SP and RAP, James 10 Dec; tooltip corrected)'),
(417818, 0.7, 0, 0.7, 0, 'WCME: Flare Strike arrow rain (0.7 SP and RAP, James 10 Dec; tooltip corrected)'),
(417819, 0.7, 0, 0.7, 0, 'WCME: Flare Strike arrow rain (0.7 SP and RAP, James 10 Dec; tooltip corrected)'),
(284191, 0.3, 0, 0.3, 0, 'WCME: Elemental Anomaly hit (tooltip: 0.3 SP, 0.3 AP)'),
(284297, 0.06435, 0, 0.13, 0, 'WCME: Circle of Reconciliation heal (tooltip: 0.06435 healing power, 0.13 AP)'),
(284295, 0, 0, 0, 0, 'WCME: Unstable Evocation blast (tooltip: 0 SP, 0 AP)'),
(284553, 0, 0.1, 0, 0.065, 'WCME: Psychic Trauma of Screams of the Past (tooltip: 0.1 SP, 0.065 AP per tick)'),
(284559, 0.12, 0, 0.12, 0, 'WCME: Razorlash hit (tooltip: 0.12 of SP and AP)'),
(286054, 0.12, 0, 0.12, 0, 'WCME: Razorlash hit (tooltip: 0.12 of SP and AP)'),
(286055, 0.12, 0, 0.12, 0, 'WCME: Razorlash hit (tooltip: 0.12 of SP and AP)'),
(286056, 0.12, 0, 0.12, 0, 'WCME: Razorlash hit (tooltip: 0.12 of SP and AP)'),
(286057, 0.12, 0, 0.12, 0, 'WCME: Razorlash hit (tooltip: 0.12 of SP and AP)'),
(286058, 0.12, 0, 0.12, 0, 'WCME: Razorlash hit (tooltip: 0.12 of SP and AP)'),
(286059, 0.12, 0, 0.12, 0, 'WCME: Razorlash hit (tooltip: 0.12 of SP and AP)'),
(286060, 0.12, 0, 0.12, 0, 'WCME: Razorlash hit (tooltip: 0.12 of SP and AP)'),
(1587587, 0.12, 0, 0.12, 0, 'WCME: Razorlash hit (tooltip: 0.12 of SP and AP)'),
(284564, 0, 0.03, 0, 0.03, 'WCME: Razorvine bleed (the Razorlash and Mass Razorlash tooltips: 0.03 of SP and AP per tick)'),
(285164, 0, 0.03, 0, 0.03, 'WCME: Razorvine bleed (the Razorlash and Mass Razorlash tooltips: 0.03 of SP and AP per tick)'),
(285165, 0, 0.03, 0, 0.03, 'WCME: Razorvine bleed (the Razorlash and Mass Razorlash tooltips: 0.03 of SP and AP per tick)'),
(285166, 0, 0.03, 0, 0.03, 'WCME: Razorvine bleed (the Razorlash and Mass Razorlash tooltips: 0.03 of SP and AP per tick)'),
(285167, 0, 0.03, 0, 0.03, 'WCME: Razorvine bleed (the Razorlash and Mass Razorlash tooltips: 0.03 of SP and AP per tick)'),
(285168, 0, 0.03, 0, 0.03, 'WCME: Razorvine bleed (the Razorlash and Mass Razorlash tooltips: 0.03 of SP and AP per tick)'),
(285169, 0, 0.03, 0, 0.03, 'WCME: Razorvine bleed (the Razorlash and Mass Razorlash tooltips: 0.03 of SP and AP per tick)'),
(285170, 0, 0.03, 0, 0.03, 'WCME: Razorvine bleed (the Razorlash and Mass Razorlash tooltips: 0.03 of SP and AP per tick)'),
(1587588, 0, 0.05, 0, 0.05, 'WCME: Razorvine bleed, Reborn copy (its own text: 0.05 SP, 0.05 AP per tick)'),
(284560, 0.024, 0, 0.024, 0, 'WCME: Mass Razorlash hit (tooltip: 0.024 of SP and AP)'),
(286061, 0.024, 0, 0.024, 0, 'WCME: Mass Razorlash hit (tooltip: 0.024 of SP and AP)'),
(286062, 0.024, 0, 0.024, 0, 'WCME: Mass Razorlash hit (tooltip: 0.024 of SP and AP)'),
(286063, 0.024, 0, 0.024, 0, 'WCME: Mass Razorlash hit (tooltip: 0.024 of SP and AP)'),
(286064, 0.024, 0, 0.024, 0, 'WCME: Mass Razorlash hit (tooltip: 0.024 of SP and AP)'),
(286065, 0.024, 0, 0.024, 0, 'WCME: Mass Razorlash hit (tooltip: 0.024 of SP and AP)'),
(286066, 0.024, 0, 0.024, 0, 'WCME: Mass Razorlash hit (tooltip: 0.024 of SP and AP)'),
(286067, 0.024, 0, 0.024, 0, 'WCME: Mass Razorlash hit (tooltip: 0.024 of SP and AP)'),
(1587608, 0.06, 0, 0.06, 0, 'WCME: Mass Razorlash, Reborn copy (its own text: 0.06 SP, 0.06 AP)'),
(284570, 0, 0.04, 0, 0.04, 'WCME: Shadow Dagger shadow damage over time (tooltip: 0.04 SP, 0.04 AP per tick)'),
(284599, 0.0856, 0, 0.05564, 0, 'WCME: Winterfall Firebreath hit (tooltip: 0.0856 SP, 0.05564 AP)'),
(284601, 0.0856, 0, 0.05564, 0, 'WCME: Winterfall Firebreath hit (tooltip: 0.0856 SP, 0.05564 AP)'),
(284602, 0.0856, 0, 0.05564, 0, 'WCME: Winterfall Firebreath hit (tooltip: 0.0856 SP, 0.05564 AP)'),
(284603, 0.0856, 0, 0.05564, 0, 'WCME: Winterfall Firebreath hit (tooltip: 0.0856 SP, 0.05564 AP)'),
(284604, 0.0856, 0, 0.05564, 0, 'WCME: Winterfall Firebreath hit (tooltip: 0.0856 SP, 0.05564 AP)'),
(284605, 0.0856, 0, 0.05564, 0, 'WCME: Winterfall Firebreath hit (tooltip: 0.0856 SP, 0.05564 AP)'),
(284606, 0.0856, 0, 0.05564, 0, 'WCME: Winterfall Firebreath hit (tooltip: 0.0856 SP, 0.05564 AP)'),
(284607, 0.0856, 0, 0.05564, 0, 'WCME: Winterfall Firebreath hit (tooltip: 0.0856 SP, 0.05564 AP)'),
(284644, 0.08, 0, 0.08, 0, 'WCME: Disease Cloud pulse (tooltip: 0.08 SP, 0.08 AP)'),
(982623, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(982624, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(982625, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(982626, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(982627, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(982628, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(982629, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(982630, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(982631, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(982632, 0.1605, 0, 0.104325, 0, 'WCME: Temporal Rift explosion (tooltip: 0.1605 SP, 0.104325 AP)'),
(284803, 0.3875, 0.0465, 0.3875, 0.0465, 'WCME: Earthborer Acid (tooltip: 0.3875 SP and AP on the hit, 0.0465 each tick)');
