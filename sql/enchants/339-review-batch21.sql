-- Ability review batch 21 (17 Dec 2026), group A: priority-1 code rows. Paraphrased; no tooltip text. Improved Flash
-- Heal, Test of Faith, Mind Melt and Insatiable Blood are C++ only (patch 55, review batch 21 group A); they find their
-- spells by id and need no rows.
-- 1. Soul Harvest (the Wildcard ability 86395, and the copy 1436395 that Mystic Enchant 1398159 teaches): its text says
--    it does not stack with similar effects, yet a Hero holding both could run both damage bonuses at once. They now
--    share no-stack group 2190007: casting one replaces the other. Its timing per afflicted target (Shadow Word: Pain
--    and Devouring Plague included) and the pet share were already live (patch 23, file 191).
-- Lead: 000-reset needs the group's delete lines (id 2190007), next to the 2190006 lines.
-- Safe to run again: 000-reset removes the group first. Works without a build. Not tested in game: unverified.

DELETE FROM `spell_group` WHERE `id` = 2190007;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2190007, 86395),
(2190007, 1436395);

DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2190007;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2190007, 1, 'Soul Harvest copies: one at a time');

-- Ability review batch 21 (17 Dec 2026), group B: priority-1 code rows. Paraphrased; no tooltip text. Mental Quickness,
-- Soul Swap and Siegebreaker are C++ (patch 55, review batch 21 group B); these rows give it data.
-- 1. Mental Quickness (Shaman talent 30812, 30813, 30814, 830815, 830816): proc rule so each rank sees the direct hits
--    its owner deals (melee, ranged, melee and ranged abilities, harmful spells; triggered spells too, not periodic
--    ticks), and the binding spell_wcme_b21b_mental_quickness, which turns a physical hit into Magical Quickness
--    (830822) and any other hit into Physical Quickness (840822), the rank's 2-10% for 6 sec, one at a time.
-- 2. Soul Swap (954614 and its Epic twin 2304614): spell_wcme_b21b_soul_swap copies your damage over time effects off
--    the target and opens Exhale for 5 sec; Soul Swap: Exhale (954853, 2304853) is bound to
--    spell_wcme_b21b_soul_swap_exhale, which puts the copies on a different target. The Exhale override (954615,
--    2304615) already names the right spell (954853 / 2304853): no data change.
-- 3. Siegebreaker (chain 954876, 955126-955129): spell_wcme_b21b_siegebreaker knocks a player target back (954877).
--    The flight auras 954877, 1954877 and 2304877 (the last two put on by the Siegebreaker copies 1954876 and 2304876,
--    the second also taught by Mystic Enchant 1398223) are bound to spell_wcme_b21b_siegebreaker_flight: enemies the
--    flying target touches take that copy's impact spell, once per flight. The cone radius, the impact spells' 100 yard
--    range and the flight auras' longer duration are C++ (spell data at load).
-- Power of the Elements (423785, 423822-423825) needs nothing new: file 202 and patch 31 already give each element's
-- buff. Burning Rush (954806, 2304806) is held: nothing for it here.
-- No 000-reset edits: every binding is a spell_wcme_ script and the spell_proc rows are listed in wcme_owned.
-- Safe to run again: 000-reset removes every spell_wcme_ binding and every owned spell_proc row first. Not tested in
-- game: unverified. Until the next build the bindings name unknown scripts (logged, nothing changes) and Mental
-- Quickness's proc rule fires with no handler (the dummy aura does nothing).

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 30812), ('spell_proc', 30813), ('spell_proc', 30814), ('spell_proc', 830815), ('spell_proc', 830816);

DELETE FROM `spell_proc` WHERE `SpellId` IN (30812, 30813, 30814, 830815, 830816);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(30812, 0, 0, 0x0, 0x0, 0x0, 0x11154, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(30813, 0, 0, 0x0, 0x0, 0x0, 0x11154, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(30814, 0, 0, 0x0, 0x0, 0x0, 0x11154, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(830815, 0, 0, 0x0, 0x0, 0x0, 0x11154, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(830816, 0, 0, 0x0, 0x0, 0x0, 0x11154, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (30812, 30813, 30814, 830815, 830816)
    AND `ScriptName` = 'spell_wcme_b21b_mental_quickness';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (954614, 2304614) AND `ScriptName` = 'spell_wcme_b21b_soul_swap';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (954853, 2304853)
    AND `ScriptName` = 'spell_wcme_b21b_soul_swap_exhale';
DELETE FROM `spell_script_names` WHERE `spell_id` = -954876 AND `ScriptName` = 'spell_wcme_b21b_siegebreaker';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (954877, 1954877, 2304877)
    AND `ScriptName` = 'spell_wcme_b21b_siegebreaker_flight';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(30812, 'spell_wcme_b21b_mental_quickness'),
(30813, 'spell_wcme_b21b_mental_quickness'),
(30814, 'spell_wcme_b21b_mental_quickness'),
(830815, 'spell_wcme_b21b_mental_quickness'),
(830816, 'spell_wcme_b21b_mental_quickness'),
(954614, 'spell_wcme_b21b_soul_swap'),
(2304614, 'spell_wcme_b21b_soul_swap'),
(954853, 'spell_wcme_b21b_soul_swap_exhale'),
(2304853, 'spell_wcme_b21b_soul_swap_exhale'),
(-954876, 'spell_wcme_b21b_siegebreaker'),
(954877, 'spell_wcme_b21b_siegebreaker_flight'),
(1954877, 'spell_wcme_b21b_siegebreaker_flight'),
(2304877, 'spell_wcme_b21b_siegebreaker_flight');
