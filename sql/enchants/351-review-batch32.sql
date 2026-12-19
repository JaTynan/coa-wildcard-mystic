-- Ability review batch 32 (19 Dec 2026), group B: priority-3 rows whose trigger rule in the core lists only the stock
-- version of its trigger ability. Paraphrased; no tooltip text. Each rule below is a copy of the core's own rule (same
-- enchant, effect, event, chance, cooldown and required aura) with rule number 200, listing every rank of the
-- trigger-ability copies the core's rule leaves out (file 170's pattern). The core's rows are not touched, and the rule
-- engine keeps one cooldown per aura effect for all its rules, so nothing fires twice. One part (3) needs the next
-- server build: patch 55's batch 32 group B section.
-- Held, nothing here: Battle Fervor (talent 270704), because its Legendary copy 84459 (linked to it in file 004)
-- has its own text with parts that cannot be finished in this batch.
-- 1. Crushing Impact (270706, Mystic Enchant 1692885) and Victorious Charge (270694, Mystic Enchant 1692883): the CoA
--    Charge (1100100, 1106178, 1111578), the other warrior Charge 954617 and Battle Charge (270697, also taught by
--    Mystic Enchant 4524; 1567884; 983854 and its ranks 984466-984473), whose own text says it counts as Charge.
--    Victorious Charge keeps the core's 6 sec cooldown.
-- 2. Battering Ram (talent 283515, Mystic Enchant 1693203): the CoA Slam (1101464 and its 8 ranks) applies Sunder Armor
--    too; its armor part already works for both Slams. Its Epic copy 964332 (Mystic Enchant 3551, same two parts) had
--    no proc data, so its Sunder Armor part never fired: it now procs on a Slam hit (either version, class mask).
-- 3. Master of Arms (talent 284000, Mystic Enchant 1693245): the CoA Slam, Execute (1105308 and its 8 ranks) and
--    Overpower (1107384) give Mortal Arms as well. Mortal Arms (284001) had no proc data: any melee ability fired it
--    and it was never used up. It now fires only on a Mortal Strike hit (stock or CoA, class mask) and goes away when
--    it does (both stacks; 7 percent of Strength as armor penetration rating per stack). The Epic 978709 (Mystic
--    Enchant 3801) has its own text and is no longer linked to the talent (file 003's link is removed here): using up
--    Strength of Arms' Mortal Strike follow-up (965687, and its unused rank 2 965688) gives a stack of its own buff
--    978710 (5 percent of Strength as armor penetration rating, up to 2 stacks), through patch 55's
--    spell_wcme_b32b_strength_of_arms_used bound below.
-- 4. Onslaught (talent 275913, Mystic Enchant 1693387): the Reborn Colossus Smash 1186361 (also taught by Mystic
--    Enchant 44113) grants it too.
-- 5. Defias Tactics (talent 276633, Mystic Enchant 1692907): the CoA Sinister Strike (1101752, 12 ranks) and Multi-Shot
--    (1102643, 8 ranks).
-- 6. Demonic Persistence (talent 276506, Mystic Enchant 1692821): the CoA Mind Blast (1108092, 13 ranks) and Incinerate
--    (1129722, 7 ranks). The sacrifice itself is patch 55's spell_wcme_demonic_persistence_talent (on 276508).
-- 7. Swift Justice (talent 281300, Mystic Enchant 1692917): the CoA Smite (1100585, 12 ranks) and Flash Heal (1102061,
--    11 ranks), still only while Surge of Light is up (stock 33151; the CoA 1133151 counts as the same aura).
-- 8. Frozen Reflexes (talent 299964, Mystic Enchant 4825): the CoA Mongoose Bite (1101495 and its 5 ranks), still only
--    with Fingers of Frost up.
-- Safe to run again: 000-reset removes every rule whose comment starts with WCME:, the owned spell_proc rows, the
-- spell_wcme_ script bindings and file 003's link (re-added by 003, removed again here); this file deletes its own
-- rows before inserting. Not tested in game: unverified.

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND `enchant_spell` IN
    (270694, 270706, 283515, 284000, 275913, 276633, 276506, 281300, 299964);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(270694, 0, 200, 'cast', 0,
    '1100100 1106178 1111578 954617 270697 1567884 983854 984466 984467 984468 984469 984470 984471 984472 984473',
    100, 6000, '', '', '', '', '', 0, 0, 'WCME: Victorious Charge: CoA Charge and Battle Charge (core rule 0/0 lists only stock Charge)'),
(270706, 0, 200, 'cast', 0,
    '1100100 1106178 1111578 954617 270697 1567884 983854 984466 984467 984468 984469 984470 984471 984472 984473',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Crushing Impact: CoA Charge and Battle Charge (core rule 0/0 lists only stock Charge)'),
(283515, 1, 200, 'cast', 0,
    '1101464 1101465 1101466 1101467 1108820 1111604 1111605 1125241 1125242',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Battering Ram: CoA Slam (core rule 1/0 lists only stock Slam)'),
(284000, 0, 200, 'cast', 0,
    '1101464 1101465 1101466 1101467 1108820 1111604 1111605 1125241 1125242 1105308 1120658 1120660 1120661 '
    '1120662 1125234 1125236 1147470 1147471 1107384',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Master of Arms: CoA Slam, Execute and Overpower (core rule 0/0 lists only stock)'),
(275913, 0, 200, 'cast', 0, '1186361',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Onslaught: Reborn Colossus Smash (core rule 0/0 lists only stock)'),
(276633, 0, 200, 'cast', 0,
    '1101752 1101757 1101758 1101759 1101760 1108621 1111293 1111294 1126861 1126862 1148637 1148638 1102643 1114288 '
    '1114289 1114290 1125294 1127021 1149047 1149048',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Defias Tactics: CoA Sinister Strike and Multi-Shot (core rule 0/0 lists only stock)'),
(276506, 0, 200, 'cast', 0,
    '1108092 1108102 1108103 1108104 1108105 1108106 1110945 1110946 1110947 1125372 1125375 1148126 1148127 1129722 '
    '1129730 1129731 1129732 1132231 1147837 1147838',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Demonic Persistence: CoA Mind Blast and Incinerate (core rule 0/0 lists only stock)'),
(281300, 0, 200, 'cast', 0,
    '1100585 1100591 1100598 1100984 1101004 1106060 1110933 1110934 1125363 1125364 1148122 1148123 1102061 1109472 '
    '1109473 1109474 1110915 1110916 1110917 1125233 1125235 1148070 1148071',
    100, 0, '33151', '', '', '', '', 0, 0, 'WCME: Swift Justice: CoA Smite and Flash Heal (core rule 0/0 lists only stock)'),
(299964, 0, 200, 'cast', 0, '1101495 1114269 1114270 1114271 1136916 1153339',
    100, 0, '44544 74396', '', '', '', '', 0, 0, 'WCME: Frozen Reflexes: CoA Mongoose Bite (core rule 0/0 lists only stock)');

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 284001), ('spell_proc', 964332);

DELETE FROM `spell_proc` WHERE `SpellId` IN (284001, 964332);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(284001, 0, 4, 0x2000000, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(964332, 0, 4, 0x200000, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 978709 AND `spell_effect` = 284000 AND `type` = 2;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (965687, 965688) AND
    `ScriptName` = 'spell_wcme_b32b_strength_of_arms_used';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(965687, 'spell_wcme_b32b_strength_of_arms_used'),
(965688, 'spell_wcme_b32b_strength_of_arms_used');
