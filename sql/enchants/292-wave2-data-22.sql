-- Fix wave 2, data batch 22 (10 Dec 2026): data fixes for 25 abilities and talents the audit found broken or half working (the next
-- DATA-MODIFIER entries). Data only: every table here is read at server start (no build). Rebuilt and new spell rows are in file 293.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's code and migrations; the triage notes
-- were only a start. Parts that need C++ are named below and left for the paired code PR.
--  1. Rocket Launcher (138310, 289140-289145): the damage helper 289146 takes the tooltip's 0.4 spell power and 0.4 attack power. NOT done: the
--     core reads melee attack power for it, not ranged (code).
--  2-3. Witchblood, Vampiric, Pyro, Holy Water, Surging and Dark Tonic (138322, 138325): file 293 puts all ten tonic spells in one cooldown
--     category, so using one starts the 3 minute cooldown of the others. The class twins (802271-802279, 572295 and so on) are not touched.
--  4. Snapseed (138333, 289330-289336): every rank takes 0.3 ranged attack power and no spell power. NOT done: ranged attack power (code).
--  5. Ember Touch (138340, 289415-289423): every rank takes the tooltip's 0.08 bonus healing (rank 1 had 2.75 from the client row). NOT done:
--     the Spirit term (code).
--  6. Corrupt Mind (138346, 289473; the enchant teaches the same spell): each target hit also gets Mind Rot (289475), including the first target.
--     The text bounces to two more enemies; the root and fear are unchanged. Whether damage ends the effect is not checked.
--  7. Water Breathing (40014, 131): file 293 sends the swim speed to the same friendly target as the breathing.
--  8. Fade (40039, 586): file 293 adds the 30% shorter stun duration that the buff text promises; client-patch/spell_texts.py adds it
--     to the spellbook text (James, 10 Dec).
--  9. Divine Shield (40048, 642): file 293 makes the 50% damage cut cover every school (it covered Holy only). It also switches on the
--     50% healing cut that the buff text names (the effect was in the row with no effect type).
-- 10. Disengage (40066, 781): file 293 removes the second effect, which gave every hunter the Paratrooper legendary kit. Paratrooper stays
--     with its enchant.
-- 11. Hammer of Justice (40069, 853): file 293 sets the flag that lets a stun interrupt non-player casting, as the other ranks have.
-- 12. Soothe Animal (40149, 8955): file 293 sets the top target level of rank 2 to 60, as its text says.
-- 13. Evasion (40174, 5277 and 26669): file 293 turns the empty damage slot into the ranged hit cut the text promises (50%).
--     The 50% disorient cut in the third slot is not in the text and is left alone. The CoA copies have their own text.
-- 14. Revenge (40192, 9 ranks): attack power share 0.19 instead of the core's 0.31. Replaces the core's rows (restored by 000-reset).
-- 15. Immolation Trap (40219, 8 tick spells): 0.20 ranged attack power per tick, as the tooltip's formula gives (the core had 0.02).
--     Replaces the core's rows. The CoA copies (1113797 and so on) have their own text and rows.
-- 16. Explosive Trap (40220, 6 effect spells): 0.25 ranged attack power on the hit and 0.1 a tick over 10 ticks (1.0 in all; the
--     tooltip said 1.5, James chose the balance review's 1.0 on 10 Dec and client-patch/spell_texts.py corrects the tooltip). Replaces
--     the core's rows. The CoA copies have their own text.
-- 17. Flight Form (40268, rank 2 Swift Flight Form 40120): file 293 adds the Outland and Northrend only flag that rank 1 has.
-- 18. Arcane Mind (40341, 11232, 12500, 12501): each rank holds a hidden helper (1190070-1190072, file 293) that lengthens Alter Time by
--     0.66, 1.33 and 2 sec. The CoA copies have their own text.
-- 19. Presence of Mind (40346, 12043): file 293 removes Polymorph, the conjures, Mass Slow and Ring of Frost from the mask and adds the
--     Blizzard and Hailstorm bit. Blizzard shares the bit but has no base cast time, so the core never spends the charge on it. Other classes'
--     spells are not covered.
-- 20. Anticipation (40365): one same-effect group (2190001) with the warrior, paladin, death knight and shaman talents (the first three
--     texts say they do not stack with other Anticipation talents). The group works on dodge, so the shaman's disarm part is untouched.
-- 21. Dual Wield Specialization (40398): one same-effect group (2190002) with Dual Wield Mastery (813715): the off-hand damage bonus
--     counts once (the highest). The crit chance and the attack speed are other effects and still add.
-- 22. Blade Flurry (40400): one exclusive group (2190003) with Sweeping Strikes (12328): casting one ends the other.
-- 23. Lethality (40412, 14128-14137): file 293 adds Instant Poison, Wound Poison and Kingsbane to the five ranks' mask. Deadly Poison
--     is not added (its damage is periodic). The CoA copies and the enchant 1314137 follow the CoA text and are left alone.
-- 24. Cold Blood (40421, 14177): the damage bonus helper 530921 is held while Cold Blood is up (file 293: its dropped modifier operation
--     is now the damage operation, +20%). NOT done: the 10% against players and the 10 yard range (James and code).
-- 25. Holy Focus (40442, 14889 and 15008-15011): the crit damage steps are set to give about 180, 184.5, 190.5, 195 and 199.5 percent
--     (whole percent steps only), against 160, 170, 180, 190 and 201 before, and now for spells only (magic schools).
--     The text's "does not stack with similar effects" is not enforced.
-- Safe to run again: 000-reset removes every owned spell_bonus_data row, every WCME: link, the three spell groups and puts the core's
-- Revenge and trap rows back. Core rows replaced: Revenge, Immolation Trap and Explosive Trap (23 rows). Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 289146),
('spell_bonus_data', 289330),
('spell_bonus_data', 289331),
('spell_bonus_data', 289332),
('spell_bonus_data', 289333),
('spell_bonus_data', 289334),
('spell_bonus_data', 289335),
('spell_bonus_data', 289336),
('spell_bonus_data', 289415),
('spell_bonus_data', 289416),
('spell_bonus_data', 289417),
('spell_bonus_data', 289418),
('spell_bonus_data', 289419),
('spell_bonus_data', 289420),
('spell_bonus_data', 289421),
('spell_bonus_data', 289422),
('spell_bonus_data', 289423),
('spell_bonus_data', 6572),
('spell_bonus_data', 6574),
('spell_bonus_data', 7379),
('spell_bonus_data', 11600),
('spell_bonus_data', 11601),
('spell_bonus_data', 25269),
('spell_bonus_data', 25288),
('spell_bonus_data', 30357),
('spell_bonus_data', 57823),
('spell_bonus_data', 13797),
('spell_bonus_data', 14298),
('spell_bonus_data', 14299),
('spell_bonus_data', 14300),
('spell_bonus_data', 14301),
('spell_bonus_data', 27024),
('spell_bonus_data', 49053),
('spell_bonus_data', 49054),
('spell_bonus_data', 13812),
('spell_bonus_data', 14314),
('spell_bonus_data', 14315),
('spell_bonus_data', 27026),
('spell_bonus_data', 49064),
('spell_bonus_data', 49065);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (11232, 12500, 12501, 14177, 289473);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(289473, 289475, 1, 'WCME: Corrupt Mind hit applies Mind Rot'),
(11232, 1190070, 2, 'WCME: Arcane Mind holds its Alter Time duration helper'),
(12500, 1190071, 2, 'WCME: Arcane Mind holds its Alter Time duration helper'),
(12501, 1190072, 2, 'WCME: Arcane Mind holds its Alter Time duration helper'),
(14177, 530921, 2, 'WCME: Cold Blood holds its damage modifier while it is up');

DELETE FROM `spell_bonus_data` WHERE `entry` IN (289146, 289330, 289331, 289332, 289333, 289334, 289335, 289336, 289415, 289416, 289417, 289418, 289419, 289420, 289421, 289422, 289423, 6572, 6574, 7379, 11600, 11601, 25269, 25288, 30357, 57823, 13797, 14298, 14299, 14300, 14301, 27024, 49053, 49054, 13812, 14314, 14315, 27026, 49064, 49065);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(289146, 0.4, 0, 0.4, 0, 'WCME: Rocket Launcher hit (tooltip: 0.4 SP and 0.4 RAP)'),
(289330, 0, 0, 0.3, 0, 'WCME: Snapseed (tooltip: 0.3 RAP, no spell power)'),
(289331, 0, 0, 0.3, 0, 'WCME: Snapseed (tooltip: 0.3 RAP, no spell power)'),
(289332, 0, 0, 0.3, 0, 'WCME: Snapseed (tooltip: 0.3 RAP, no spell power)'),
(289333, 0, 0, 0.3, 0, 'WCME: Snapseed (tooltip: 0.3 RAP, no spell power)'),
(289334, 0, 0, 0.3, 0, 'WCME: Snapseed (tooltip: 0.3 RAP, no spell power)'),
(289335, 0, 0, 0.3, 0, 'WCME: Snapseed (tooltip: 0.3 RAP, no spell power)'),
(289336, 0, 0, 0.3, 0, 'WCME: Snapseed (tooltip: 0.3 RAP, no spell power)'),
(289415, 0.08, 0, 0, 0, 'WCME: Ember Touch (tooltip: 0.08 bonus healing)'),
(289416, 0.08, 0, 0, 0, 'WCME: Ember Touch (tooltip: 0.08 bonus healing)'),
(289417, 0.08, 0, 0, 0, 'WCME: Ember Touch (tooltip: 0.08 bonus healing)'),
(289418, 0.08, 0, 0, 0, 'WCME: Ember Touch (tooltip: 0.08 bonus healing)'),
(289419, 0.08, 0, 0, 0, 'WCME: Ember Touch (tooltip: 0.08 bonus healing)'),
(289420, 0.08, 0, 0, 0, 'WCME: Ember Touch (tooltip: 0.08 bonus healing)'),
(289421, 0.08, 0, 0, 0, 'WCME: Ember Touch (tooltip: 0.08 bonus healing)'),
(289422, 0.08, 0, 0, 0, 'WCME: Ember Touch (tooltip: 0.08 bonus healing)'),
(289423, 0.08, 0, 0, 0, 'WCME: Ember Touch (tooltip: 0.08 bonus healing)'),
(6572, 0, 0, 0.19, 0, 'WCME: Revenge (tooltip: 0.19 AP)'),
(6574, 0, 0, 0.19, 0, 'WCME: Revenge (tooltip: 0.19 AP)'),
(7379, 0, 0, 0.19, 0, 'WCME: Revenge (tooltip: 0.19 AP)'),
(11600, 0, 0, 0.19, 0, 'WCME: Revenge (tooltip: 0.19 AP)'),
(11601, 0, 0, 0.19, 0, 'WCME: Revenge (tooltip: 0.19 AP)'),
(25269, 0, 0, 0.19, 0, 'WCME: Revenge (tooltip: 0.19 AP)'),
(25288, 0, 0, 0.19, 0, 'WCME: Revenge (tooltip: 0.19 AP)'),
(30357, 0, 0, 0.19, 0, 'WCME: Revenge (tooltip: 0.19 AP)'),
(57823, 0, 0, 0.19, 0, 'WCME: Revenge (tooltip: 0.19 AP)'),
(13797, 0, 0, 0, 0.2, 'WCME: Immolation Trap tick (tooltip: 0.20 RAP per tick)'),
(14298, 0, 0, 0, 0.2, 'WCME: Immolation Trap tick (tooltip: 0.20 RAP per tick)'),
(14299, 0, 0, 0, 0.2, 'WCME: Immolation Trap tick (tooltip: 0.20 RAP per tick)'),
(14300, 0, 0, 0, 0.2, 'WCME: Immolation Trap tick (tooltip: 0.20 RAP per tick)'),
(14301, 0, 0, 0, 0.2, 'WCME: Immolation Trap tick (tooltip: 0.20 RAP per tick)'),
(27024, 0, 0, 0, 0.2, 'WCME: Immolation Trap tick (tooltip: 0.20 RAP per tick)'),
(49053, 0, 0, 0, 0.2, 'WCME: Immolation Trap tick (tooltip: 0.20 RAP per tick)'),
(49054, 0, 0, 0, 0.2, 'WCME: Immolation Trap tick (tooltip: 0.20 RAP per tick)'),
(13812, 0, 0, 0.25, 0.1, 'WCME: Explosive Trap (0.25 RAP hit, 1.0 RAP over 10 ticks; James 10 Dec, tooltip corrected)'),
(14314, 0, 0, 0.25, 0.1, 'WCME: Explosive Trap (0.25 RAP hit, 1.0 RAP over 10 ticks; James 10 Dec, tooltip corrected)'),
(14315, 0, 0, 0.25, 0.1, 'WCME: Explosive Trap (0.25 RAP hit, 1.0 RAP over 10 ticks; James 10 Dec, tooltip corrected)'),
(27026, 0, 0, 0.25, 0.1, 'WCME: Explosive Trap (0.25 RAP hit, 1.0 RAP over 10 ticks; James 10 Dec, tooltip corrected)'),
(49064, 0, 0, 0.25, 0.1, 'WCME: Explosive Trap (0.25 RAP hit, 1.0 RAP over 10 ticks; James 10 Dec, tooltip corrected)'),
(49065, 0, 0, 0.25, 0.1, 'WCME: Explosive Trap (0.25 RAP hit, 1.0 RAP over 10 ticks; James 10 Dec, tooltip corrected)');

DELETE FROM `spell_group` WHERE `id` IN (2190001, 2190002, 2190003);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190001, 12297),
(2190001, 20096),
(2190001, 55129),
(2190001, 16254),
(2190002, 13715),
(2190002, 813715),
(2190003, 13877),
(2190003, 12328);

DELETE FROM `spell_group_stack_rules` WHERE `group_id` IN (2190001, 2190002, 2190003);
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190001, 3, 'Anticipation (warrior, paladin, death knight, shaman): dodge does not stack'),
(2190002, 3, 'Dual Wield Specialization and Dual Wield Mastery: the off-hand bonus does not stack'),
(2190003, 1, 'Blade Flurry and Sweeping Strikes cannot be active together');
