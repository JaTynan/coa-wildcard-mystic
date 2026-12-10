-- Fix wave 2, data batch 21 (10 Dec 2026): data fixes for 25 abilities the audit found half working (the next DATA-MODIFIER entries).
-- Data only: every table here is read at server start (no build). New and rebuilt spell rows are in file 291.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's code and migrations; the triage notes
-- were only a start. Spell power and attack power terms are rows in spell_bonus_data, one per rank id (no rank relies on the chain lookup).
--  1. Dawn Sever (138088): skipped. Healing reductions never stack in this core (only the strongest applies), so a group row changes nothing.
--  2-7. Flamewave, Frostwave, Thunderwave, Voidwave, Lightwave, Spellwave (138096-138101): both damage helpers of each wave take the
--     tooltip's 32% of attack power. NOT done: both cone variants still fire on every cast (a design question for James).
--  8. Stormpierce (138116): all 12 ranks must be cast from behind the target (custom attribute, as Backstab).
--  9. Ignis Ultimatus (138205): damage takes 1.0 SP, the heal 0.2 SP (5 ranks each).
-- 10. Valkyr's Calling (138208): the landing hit takes 0.225 AP and 0.225 SP.
-- 11. Foul Invocation (138212): a clean helper (1190068, file 291) gives sleep, charm and disease immunity while transformed (aura link).
-- 12. Dragon Leap (138228): the landing hit takes 0.3 SP (6 ranks).
-- 13. Reverse Magic (138240): the mana drain takes 0.2 SP.
-- 14. Arterial Bind (138251): file 291 points the ability at its own heal 280851 (it cast the Bloodmage class helper 681082), which
--     takes 0.1 bonus healing and 0.12 AP per tick; the class spell keeps its own numbers.
-- 15. Pyroclysm (138252): the take-off hit takes full attack power and 0.2 SP. The landing hit is flat in its tooltip.
-- 16. Seismic Wave (138254): heal and damage take 0.1 SP and 0.05 AP (7 ranks); file 291 puts it in Seismic Tremor's cooldown category
--     (server side: the client still shows Tremor ready after a Wave until a client patch carries the category).
-- 17. Quake (138255): the nature part takes 0.2 SP and 0.1 AP (7 ranks), the same as the class copy.
-- 18. Blazing Flourish (138261): each tick takes 0.2 SP and 0.2 AP.
-- 19. Pillar of Flame (138271): file 291 gives each rank the two spell power factors the tooltip states (0.3124 and 0.3436), as the two
--     hits differ and one bonus row would apply one factor to both.
-- 20. Mountain Fury (138278): the pull damage takes 0.15 SP and 0.15 AP (6 ranks). NOT done: the damage-reduction stack is still given
--     every 2 s rather than per pull.
-- 21. Earth's Embrace (138279): the heal ticks take 0.5 SP.
-- 22. Speed Rune (138281): file 291 makes the zone aura cast the 1.5 s linger helper every 250 ms, so speed lasts a moment after leaving.
-- 23. Grove Guardian (138285): the enemy zone ticks take 0.45 AP, the ally zone heal ticks 0.1 SP.
-- 24. Spirit Charge (138286): heal and damage take 0.2 SP (rank 1) and 0.2 SP plus 0.2 AP (ranks 2-5), each rank's tooltip.
-- 25. Hoarfrost (138304): the strike and each tick take 0.1 SP and 0.1 AP (7 ranks).
-- Class twins and Mystic Enchant teaching copies of these abilities keep their own text and are not touched.
-- Also: The Eye of the Storm (137886, scaling in batch 20): file 291 makes its root last the mark's 4 s, as the tooltip says (was 6 s).
-- Safe to run again: 000-reset removes every owned spell_bonus_data and spell_custom_attr row, every WCME: link and the owned spell rows.
-- No core row is replaced. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 913415),
('spell_bonus_data', 913416),
('spell_bonus_data', 913418),
('spell_bonus_data', 913419),
('spell_bonus_data', 913421),
('spell_bonus_data', 913422),
('spell_bonus_data', 913424),
('spell_bonus_data', 913425),
('spell_bonus_data', 913427),
('spell_bonus_data', 913428),
('spell_bonus_data', 913430),
('spell_bonus_data', 913431),
('spell_bonus_data', 280573),
('spell_bonus_data', 280631),
('spell_bonus_data', 280632),
('spell_bonus_data', 280633),
('spell_bonus_data', 280634),
('spell_bonus_data', 280572),
('spell_bonus_data', 280605),
('spell_bonus_data', 280606),
('spell_bonus_data', 280607),
('spell_bonus_data', 280608),
('spell_bonus_data', 280654),
('spell_bonus_data', 280545),
('spell_bonus_data', 280546),
('spell_bonus_data', 280547),
('spell_bonus_data', 280548),
('spell_bonus_data', 280549),
('spell_bonus_data', 280550),
('spell_bonus_data', 280781),
('spell_bonus_data', 280851),
('spell_bonus_data', 280857),
('spell_bonus_data', 280875),
('spell_bonus_data', 280876),
('spell_bonus_data', 280877),
('spell_bonus_data', 280878),
('spell_bonus_data', 280879),
('spell_bonus_data', 280880),
('spell_bonus_data', 280881),
('spell_bonus_data', 280885),
('spell_bonus_data', 280886),
('spell_bonus_data', 280887),
('spell_bonus_data', 280888),
('spell_bonus_data', 280889),
('spell_bonus_data', 280890),
('spell_bonus_data', 280891),
('spell_bonus_data', 280928),
('spell_bonus_data', 281142),
('spell_bonus_data', 281175),
('spell_bonus_data', 281176),
('spell_bonus_data', 281177),
('spell_bonus_data', 281178),
('spell_bonus_data', 281179),
('spell_bonus_data', 281150),
('spell_bonus_data', 281211),
('spell_bonus_data', 281213),
('spell_bonus_data', 281220),
('spell_bonus_data', 281221),
('spell_bonus_data', 281222),
('spell_bonus_data', 281223),
('spell_bonus_data', 281224),
('spell_bonus_data', 289080),
('spell_bonus_data', 289081),
('spell_bonus_data', 289082),
('spell_bonus_data', 289083),
('spell_bonus_data', 289084),
('spell_bonus_data', 289085),
('spell_bonus_data', 289086),
('spell_custom_attr', 913366),
('spell_custom_attr', 913367),
('spell_custom_attr', 913368),
('spell_custom_attr', 913369),
('spell_custom_attr', 913370),
('spell_custom_attr', 913371),
('spell_custom_attr', 913372),
('spell_custom_attr', 913373),
('spell_custom_attr', 913374),
('spell_custom_attr', 913375),
('spell_custom_attr', 913376),
('spell_custom_attr', 913377);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (913415, 913416, 913418, 913419, 913421, 913422, 913424, 913425, 913427, 913428, 913430, 913431, 280573, 280631, 280632, 280633, 280634, 280572, 280605, 280606, 280607, 280608, 280654, 280545, 280546, 280547, 280548, 280549, 280550, 280781, 280851, 280857, 280875, 280876, 280877, 280878, 280879, 280880, 280881, 280885, 280886, 280887, 280888, 280889, 280890, 280891, 280928, 281142, 281175, 281176, 281177, 281178, 281179, 281150, 281211, 281213, 281220, 281221, 281222, 281223, 281224, 289080, 289081, 289082, 289083, 289084, 289085, 289086);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(913415, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913416, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913418, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913419, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913421, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913422, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913424, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913425, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913427, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913428, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913430, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(913431, 0, 0, 0.32, 0, 'WCME: Flamewave family damage helper (tooltip: 32% of attack power, no spell power)'),
(280573, 1.0, 0, 0, 0, 'WCME: Ignis Ultimatus damage (tooltip: 1.0 SP)'),
(280631, 1.0, 0, 0, 0, 'WCME: Ignis Ultimatus damage (tooltip: 1.0 SP)'),
(280632, 1.0, 0, 0, 0, 'WCME: Ignis Ultimatus damage (tooltip: 1.0 SP)'),
(280633, 1.0, 0, 0, 0, 'WCME: Ignis Ultimatus damage (tooltip: 1.0 SP)'),
(280634, 1.0, 0, 0, 0, 'WCME: Ignis Ultimatus damage (tooltip: 1.0 SP)'),
(280572, 0.2, 0, 0, 0, 'WCME: Ignis Ultimatus heal (tooltip: 0.2 SP)'),
(280605, 0.2, 0, 0, 0, 'WCME: Ignis Ultimatus heal (tooltip: 0.2 SP)'),
(280606, 0.2, 0, 0, 0, 'WCME: Ignis Ultimatus heal (tooltip: 0.2 SP)'),
(280607, 0.2, 0, 0, 0, 'WCME: Ignis Ultimatus heal (tooltip: 0.2 SP)'),
(280608, 0.2, 0, 0, 0, 'WCME: Ignis Ultimatus heal (tooltip: 0.2 SP)'),
(280654, 0.225, 0, 0.225, 0, 'WCME: Valkyr''s Calling landing hit (tooltip: 0.225 AP and 0.225 SP)'),
(280545, 0.3, 0, 0, 0, 'WCME: Dragon Leap landing hit (tooltip: 0.3 SP)'),
(280546, 0.3, 0, 0, 0, 'WCME: Dragon Leap landing hit (tooltip: 0.3 SP)'),
(280547, 0.3, 0, 0, 0, 'WCME: Dragon Leap landing hit (tooltip: 0.3 SP)'),
(280548, 0.3, 0, 0, 0, 'WCME: Dragon Leap landing hit (tooltip: 0.3 SP)'),
(280549, 0.3, 0, 0, 0, 'WCME: Dragon Leap landing hit (tooltip: 0.3 SP)'),
(280550, 0.3, 0, 0, 0, 'WCME: Dragon Leap landing hit (tooltip: 0.3 SP)'),
(280781, 0.2, 0, 0, 0, 'WCME: Reverse Magic mana drain (tooltip: 0.2 SP)'),
(280851, 0, 0.1, 0, 0.12, 'WCME: Arterial Bind heal (tooltip: 0.1 bonus healing and 0.12 AP each tick)'),
(280857, 0.2, 0, 1.0, 0, 'WCME: Pyroclysm take-off hit (tooltip: full attack power and 0.2 SP)'),
(280875, 0.1, 0, 0.05, 0, 'WCME: Seismic Wave heal and damage (tooltip: 0.1 SP and 0.05 AP)'),
(280876, 0.1, 0, 0.05, 0, 'WCME: Seismic Wave heal and damage (tooltip: 0.1 SP and 0.05 AP)'),
(280877, 0.1, 0, 0.05, 0, 'WCME: Seismic Wave heal and damage (tooltip: 0.1 SP and 0.05 AP)'),
(280878, 0.1, 0, 0.05, 0, 'WCME: Seismic Wave heal and damage (tooltip: 0.1 SP and 0.05 AP)'),
(280879, 0.1, 0, 0.05, 0, 'WCME: Seismic Wave heal and damage (tooltip: 0.1 SP and 0.05 AP)'),
(280880, 0.1, 0, 0.05, 0, 'WCME: Seismic Wave heal and damage (tooltip: 0.1 SP and 0.05 AP)'),
(280881, 0.1, 0, 0.05, 0, 'WCME: Seismic Wave heal and damage (tooltip: 0.1 SP and 0.05 AP)'),
(280885, 0.2, 0, 0.1, 0, 'WCME: Quake nature damage (tooltip: 0.2 SP and 0.1 AP, as the class copy 803974)'),
(280886, 0.2, 0, 0.1, 0, 'WCME: Quake nature damage (tooltip: 0.2 SP and 0.1 AP, as the class copy 803974)'),
(280887, 0.2, 0, 0.1, 0, 'WCME: Quake nature damage (tooltip: 0.2 SP and 0.1 AP, as the class copy 803974)'),
(280888, 0.2, 0, 0.1, 0, 'WCME: Quake nature damage (tooltip: 0.2 SP and 0.1 AP, as the class copy 803974)'),
(280889, 0.2, 0, 0.1, 0, 'WCME: Quake nature damage (tooltip: 0.2 SP and 0.1 AP, as the class copy 803974)'),
(280890, 0.2, 0, 0.1, 0, 'WCME: Quake nature damage (tooltip: 0.2 SP and 0.1 AP, as the class copy 803974)'),
(280891, 0.2, 0, 0.1, 0, 'WCME: Quake nature damage (tooltip: 0.2 SP and 0.1 AP, as the class copy 803974)'),
(280928, 0.2, 0, 0.2, 0, 'WCME: Blazing Flourish tick (tooltip: 0.2 SP and 0.2 AP)'),
(281142, 0.15, 0, 0.15, 0, 'WCME: Mountain Fury pull damage (tooltip: 0.15 SP and 0.15 AP)'),
(281175, 0.15, 0, 0.15, 0, 'WCME: Mountain Fury pull damage (tooltip: 0.15 SP and 0.15 AP)'),
(281176, 0.15, 0, 0.15, 0, 'WCME: Mountain Fury pull damage (tooltip: 0.15 SP and 0.15 AP)'),
(281177, 0.15, 0, 0.15, 0, 'WCME: Mountain Fury pull damage (tooltip: 0.15 SP and 0.15 AP)'),
(281178, 0.15, 0, 0.15, 0, 'WCME: Mountain Fury pull damage (tooltip: 0.15 SP and 0.15 AP)'),
(281179, 0.15, 0, 0.15, 0, 'WCME: Mountain Fury pull damage (tooltip: 0.15 SP and 0.15 AP)'),
(281150, 0, 0.5, 0, 0, 'WCME: Earth''s Embrace heal tick (tooltip: 0.5 SP)'),
(281211, 0, 0, 0, 0.45, 'WCME: Grove Guardian enemy zone tick (tooltip: 0.45 AP)'),
(281213, 0, 0.1, 0, 0, 'WCME: Grove Guardian ally zone heal tick (tooltip: 0.1 SP)'),
(281220, 0.2, 0, 0, 0, 'WCME: Spirit Charge heal and damage (tooltip: 0.2 SP)'),
(281221, 0.2, 0, 0.2, 0, 'WCME: Spirit Charge heal and damage (rank tooltip: 0.2 SP, 0.2 AP)'),
(281222, 0.2, 0, 0.2, 0, 'WCME: Spirit Charge heal and damage (rank tooltip: 0.2 SP, 0.2 AP)'),
(281223, 0.2, 0, 0.2, 0, 'WCME: Spirit Charge heal and damage (rank tooltip: 0.2 SP, 0.2 AP)'),
(281224, 0.2, 0, 0.2, 0, 'WCME: Spirit Charge heal and damage (rank tooltip: 0.2 SP, 0.2 AP)'),
(289080, 0, 0.1, 0, 0.1, 'WCME: Hoarfrost strike and ticks (tooltip: 0.1 SP and 0.1 AP)'),
(289081, 0, 0.1, 0, 0.1, 'WCME: Hoarfrost strike and ticks (tooltip: 0.1 SP and 0.1 AP)'),
(289082, 0, 0.1, 0, 0.1, 'WCME: Hoarfrost strike and ticks (tooltip: 0.1 SP and 0.1 AP)'),
(289083, 0, 0.1, 0, 0.1, 'WCME: Hoarfrost strike and ticks (tooltip: 0.1 SP and 0.1 AP)'),
(289084, 0, 0.1, 0, 0.1, 'WCME: Hoarfrost strike and ticks (tooltip: 0.1 SP and 0.1 AP)'),
(289085, 0, 0.1, 0, 0.1, 'WCME: Hoarfrost strike and ticks (tooltip: 0.1 SP and 0.1 AP)'),
(289086, 0, 0.1, 0, 0.1, 'WCME: Hoarfrost strike and ticks (tooltip: 0.1 SP and 0.1 AP)');

DELETE FROM `spell_custom_attr` WHERE `spell_id` IN (913366, 913367, 913368, 913369, 913370, 913371, 913372, 913373, 913374, 913375, 913376, 913377);
INSERT INTO `spell_custom_attr` (`spell_id`, `attributes`) VALUES
(913366, 131072),
(913367, 131072),
(913368, 131072),
(913369, 131072),
(913370, 131072),
(913371, 131072),
(913372, 131072),
(913373, 131072),
(913374, 131072),
(913375, 131072),
(913376, 131072),
(913377, 131072);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (280480);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(280480, 1190068, 2, 'WCME: Foul Invocation: immune to sleep, charm and disease while transformed (helper 1190068)');
