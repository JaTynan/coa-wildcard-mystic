-- Fix wave 2, data batch 23 (10 Dec 2026): data fixes for 25 talents the audit found broken or half working (the next DATA-MODIFIER
-- entries). Data only: every table here is read at server start (no build). Rebuilt and new spell rows are in file 296.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc, SpellAffect.dbc) and the core's code and migrations; the
-- triage notes were only a start. Entries 9 and 12 are skipped (not data); 5, 7, 13, 14, 18, 24 are partly done. Parts that need C++ are
-- named below and left for the paired code PR.
--  1. Arcane Instability (40451): ranks 2 and 3 (15059, 15060) raise all magic schools, as rank 1 does (file 296).
--  2. Convection (40469): rank 2 (16109) no longer cuts the cost of the Thunderstorm family (file 296); 916109 gets the same row (it cannot
--     be obtained). The enchant players get, 916039, already has the right mask.
--  3. Nature's Swiftness (40483): Chain Heal joins the instant-cast mask of 16188 (file 296).
--  4. Purification (40484): same-effect group 2190004 with Spiritual Healing, Gift of Nature and the Answered Prayers healing companions:
--     only the highest healing increase applies.
--  5. Nature's Grace (40515): rank 3 (61346) no longer grants the Natural Destruction buff (file 296); the enchant keeps its own link and the
--     proc row for that buff is already in file 234. NOT done: Starsurge is missing from the core's proc row (-16880; a core row, left for James).
--  6. Vengeance, druid (40517): ranks 1-4 take crit damage steps of 20, 23, 27 and 30 percent on the 150 percent base (about 180, 184.5, 190.5
--     and 195; rank 5 stays at 34, about 201), and all five now count spell crits only (magic schools).
--  7. Omen of Clarity (40539): Clearcasting (16870) cuts cost as a spell modifier on the same class mask the proc row uses, so a spell
--     that is free is also a spell that uses the charge. Spells outside that mask (other classes, Starsurge) are no longer free.
--  8. Gift of Nature (40540): in group 2190004 (see 4).
--  9. Intensity (40541): skipped. The mana amount is a percent of base mana; it needs the core's energize case (code).
-- 10. Subtlety (40544): rank 2 (17119) gets the Nature's Grasp bit of ranks 1 and 3 (file 296). The CoA copy 1117119 follows its own text.
-- 11. Devastation (40560, enchant 918130): a second crit effect with an empty mask reaches Beam of Hatred through its SpellAffect row.
-- 12. Divine Fury (40584): skipped. The damage clause is limited to priest spells by the aura's family check; it needs a code change.
-- 13. Improved Imp (40588): each rank also raises the damage of Wild Imp Firebolt (413110): a damage modifier by the SpellAffect row. The
--     rank 2 and 3 rows also take rank 1's start-at-apply flag. NOT done: Wild Imps spawned before the passive applies are covered
--     only if they cast after it (nothing to do for a modifier). Not covered: the CoA Wild Imp's Firebolt 1413110.
-- 14. Unholy Power (40598, enchant 918769): each rank also raises Wild Imp Firebolt damage by the same percent as its own effect.
--     Not covered: copies 1209458-1209462 and 1218769-1218773 (cannot be obtained).
-- 15. Survival Tactics (40608, CoA 1119286, 1119287): the resist cut now reaches the Immolation Trap effect spell (file 296).
-- 16. Counterattack (40611, 7 ranks): 0.3 attack power and 0.3 spell power (James, 10 Dec: Revenge level, half the tooltip's 0.6;
--     client-patch/spell_texts.py corrects the tooltip). Replaces the core's rows (listed in enchants/core-proc-row-replacements.csv).
-- 17. Mortal Shots (40623): the five ranks are now a crit damage modifier on the ranged shots (the Mystic Enchant copy's mask), not an
--     all-school crit damage aura that also raised melee and spells. Auto Shot is not in that mask. The core adds hunter flag 0x4000 to
--     that mask (SpellInfoCorrections), so Serpent Sting, Cobra Fang and the Medicinal Sting heal gain the crit bonus too.
-- 18. Improved Blessing of Might (40641): Shared Might (920042, 920043) now scales with the caster's level, 0.3 a level. Rank 2 should give
--     0.6: its helpers (1190073, 1190074) exist and its trigger fields name them, but the script casts the rank 1 helpers (code).
-- 19. Vengeance, paladin (40642): rank 3's buff (20053) loses the undescribed second effect (rulebook: the tooltip wins).
-- 20. Blessed Weapons (40652): same-effect group 2190005 with the named all-damage talents: only the highest applies. The group lists
--     Enhanced Weapon Mastery, Unending Fury, Blood Gorged (first rank only; the server takes chains by their first rank), Blood Presence and
--     the Answered Prayers Holy companions. The CoA twins are not in it.
-- 21. Anticipation (40683): the no-stack group is already in file 292 (batch 22, PR 500); this file only removes the unmentioned block value
--     effect of ranks 1 and 2 of the paladin talent (file 296).
-- 22. Healing Grace (40698): Flame Shock joins the dispel resist mask of all three ranks (file 296). Other shaman damage over time spells
--     were not found in the stock data; the CoA copies follow their own text.
-- 23. Improved Defensive Stance (40703): the spell crit clause uses the attacker spell crit aura (179) on the magic schools, not the spell
--     hit aura it had (file 296).
-- 24. Demonic Tactics (40721): ranks 4 and 5 are back on the all-crit aura (the ranged crit was missing); each rank holds a crit helper
--     (1190075-1190079) that reaches Wild Imp Firebolt. NOT done: the Wild Imp's own crit on other casts (it only has Firebolt).
-- 25. Shadow and Flame (40723): rank 2 gets the Hand of Gul'dan bit of ranks 1 and 3; all three ranks also scale Beam of Hatred
--     (SpellAffect row, operation 24, same value) (file 296).
-- Safe to run again: 000-reset removes every owned spell_bonus_data row, every WCME: link, the two spell groups and puts the core's
-- Counterattack rows back. Core rows replaced: Counterattack (6 rows). Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 19306),
('spell_bonus_data', 19308),
('spell_bonus_data', 20909),
('spell_bonus_data', 20910),
('spell_bonus_data', 27067),
('spell_bonus_data', 48998),
('spell_bonus_data', 48999);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (30242, 30245, 30246, 30247, 30248);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(30242, 1190075, 2, 'WCME: Demonic Tactics rank 1 holds its Wild Imp crit helper'),
(30245, 1190076, 2, 'WCME: Demonic Tactics rank 2 holds its Wild Imp crit helper'),
(30246, 1190077, 2, 'WCME: Demonic Tactics rank 3 holds its Wild Imp crit helper'),
(30247, 1190078, 2, 'WCME: Demonic Tactics rank 4 holds its Wild Imp crit helper'),
(30248, 1190079, 2, 'WCME: Demonic Tactics rank 5 holds its Wild Imp crit helper');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (19306, 19308, 20909, 20910, 27067, 48998, 48999);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(19306, 0.3, 0, 0.3, 0, 'WCME: Counterattack (0.3 AP + 0.3 SP, Revenge level; James 10 Dec, tooltip corrected)'),
(19308, 0.3, 0, 0.3, 0, 'WCME: Counterattack (0.3 AP + 0.3 SP, Revenge level; James 10 Dec, tooltip corrected)'),
(20909, 0.3, 0, 0.3, 0, 'WCME: Counterattack (0.3 AP + 0.3 SP, Revenge level; James 10 Dec, tooltip corrected)'),
(20910, 0.3, 0, 0.3, 0, 'WCME: Counterattack (0.3 AP + 0.3 SP, Revenge level; James 10 Dec, tooltip corrected)'),
(27067, 0.3, 0, 0.3, 0, 'WCME: Counterattack (0.3 AP + 0.3 SP, Revenge level; James 10 Dec, tooltip corrected)'),
(48998, 0.3, 0, 0.3, 0, 'WCME: Counterattack (0.3 AP + 0.3 SP, Revenge level; James 10 Dec, tooltip corrected)'),
(48999, 0.3, 0, 0.3, 0, 'WCME: Counterattack (0.3 AP + 0.3 SP, Revenge level; James 10 Dec, tooltip corrected)');

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 960496 AND 960509;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(960496, 18694, 413110),
(960497, 18695, 413110),
(960498, 18696, 413110),
(960499, 18769, 413110),
(960500, 18770, 413110),
(960501, 18771, 413110),
(960502, 18772, 413110),
(960503, 18773, 413110),
(960504, 918769, 413110),
(960505, 1190075, 413110),
(960506, 1190076, 413110),
(960507, 1190077, 413110),
(960508, 1190078, 413110),
(960509, 1190079, 413110);

DELETE FROM `spell_group` WHERE `id` IN (2190004, 2190005);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190004, 16178),
(2190004, 14898),
(2190004, 17104),
(2190004, 918155),
(2190004, 918156),
(2190004, 918157),
(2190004, 918158),
(2190004, 918159),
(2190005, 20196),
(2190005, 29082),
(2190005, 56927),
(2190005, 48266),
(2190005, 50096),
(2190005, 918160),
(2190005, 918161),
(2190005, 918162),
(2190005, 918168),
(2190005, 918169);

DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190004, 2190005);
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190004, 3, 'Healing talents: only the highest applies'),
(2190005, 3, 'All-damage talents: only the highest applies');
