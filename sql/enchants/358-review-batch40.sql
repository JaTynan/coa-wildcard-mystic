-- Ability review batch 40 (20 Dec 2026), group C: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 40 group C section) for its main clause.
-- 1. Brilliance of Faith (talent 37082, 278510; Mystic Enchant 1693503 teaches the same spell): while Divine Favor
--    (20216, CoA 1120216) is up, spell_wcme_b40c_brilliance_favor gives the talent's helpers one charge each: Holy
--    Shock without its cooldown and with a 1 sec global cooldown (278513), Holy Light healing 30% more (278509), and a
--    hidden marker (278508). The marker's and 278514's jump-target modifier makes Flash of Light jump from its primary
--    target to up to 2 more allies through the core's own chain targeting. The first Holy Shock, Flash of Light or
--    Holy Light cast while the marker is up spends the favor, and the next 2 casts of that spell are empowered the
--    same way (278513, 278514 or 278515, two charges each). The proc rows below use up one charge per cast and give
--    the follow-up helpers their 2 charges ($n of 278513): Holy Shock and Flash of Light at the cast step (a Flash of
--    Light that jumps lands 3 hits; Holy Shock's cast has no class of damage the client data's flags name), Holy
--    Light on its single hit (its 30% is applied when the heal is computed, after the cast step).
-- 2. Bullseye! (talent 36534, 272133; Mystic Enchant 1692557): the core's rule grants Bullseye! (272132) only from the
--    stock Disengage (781); rule 200 adds the CoA copy (1100781) and the ranked copies (688612-688615). While it is up,
--    Piercing Shots ticks deal double damage (C++). The armor clause already works (272132's first effect).
-- 3. Bushcraft (138268, 280984): C++ only, no rows here. Skinning takes half as long while the Bushcraft skill (505)
--    is known (assumed: 50%; the text gives no number). The Crude Leather recipes and the 25% find chance on beasts
--    are already live (SkillLineAbility line 505; the core's AscensionBushcraft.cpp).
-- 4. Carnage Rend (36854, 276204-276213; CoA 1576594-1576603; Mystic Enchants 852265, 1590983): every stock rank's
--    text adds 10% of spell power and 10% of attack power to each tick, but no row and no client share gave it any;
--    the spell_bonus_data rows below give each stock rank 0.1 of each per tick. Every CoA rank's text instead adds
--    Rend's weapon and attack power part to each tick, which only Rend's own chains had: those ranks are bound to the
--    core's Rend script (spell_warr_rend), as file 353 does for Hydra's Venom. The C++ lets the bleed crit while one
--    two-handed weapon is wielded, as patch 55 already does for Rend.
-- 5. Circle of Life (36475, 271484, 271494, 271495, 271497, 271498; CoA 1568763-1568769; Mystic Enchants 852200,
--    1590904): its Halo heals (271499, 271504, 271505, 271508, 271509; CoA 1568770, 1568774, 1568775, 1568778,
--    1568779) get the spell power and attack power shares their text gives (0.20735 and 0.041); they had none (the
--    client data's share is 0 and there was no row). The C++ makes them heal for less the farther the ally is (full at
--    the caster, half at 30 yards; assumed) and makes the +10% their aura promises work for the Holy heals of that
--    aura's caster only.
-- Lead: no 000-reset change. Every binding is spell_wcme_ except Carnage Rend's spell_warr_rend, which 000-reset's
-- core_script list already names; those ids are listed in wcme_owned as core_script. The rule's comment starts
-- WCME:, and the spell_proc and spell_bonus_data rows are listed in wcme_owned (the core has none for these ids).
-- Until the build: Divine Favor's binding names an unknown script (logged) and no helper is granted, so the proc rows
-- do nothing; the Halo heals gain their power shares at once, at full value at any distance; the extra Disengage
-- copies grant Bullseye!'s armor bonus at once; Carnage Rend's tick shares (stock ranks) and Rend's weapon part (CoA
-- ranks) work at once, its crit needs the build. Safe to run again: this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 278513), ('spell_proc', 278509),
    ('spell_proc', 278514), ('spell_proc', 278515), ('spell_bonus_data', 271499), ('spell_bonus_data', 271504),
    ('spell_bonus_data', 271505), ('spell_bonus_data', 271508), ('spell_bonus_data', 271509),
    ('spell_bonus_data', 1568770), ('spell_bonus_data', 1568774), ('spell_bonus_data', 1568775),
    ('spell_bonus_data', 1568778), ('spell_bonus_data', 1568779), ('spell_bonus_data', 276204),
    ('spell_bonus_data', 276205), ('spell_bonus_data', 276206), ('spell_bonus_data', 276207),
    ('spell_bonus_data', 276208), ('spell_bonus_data', 276209), ('spell_bonus_data', 276210),
    ('spell_bonus_data', 276211), ('spell_bonus_data', 276212), ('spell_bonus_data', 276213),
    ('core_script', 1576594), ('core_script', 1576595), ('core_script', 1576596), ('core_script', 1576597),
    ('core_script', 1576598), ('core_script', 1576599), ('core_script', 1576600), ('core_script', 1576601),
    ('core_script', 1576602), ('core_script', 1576603);

DELETE FROM `spell_proc` WHERE `SpellId` IN (278513, 278509, 278514, 278515);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(278513, 0, 10, 0x200000, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x8, 0x0, 0, 100, 0, 2),
(278509, 0, 10, 0x80000000, 0x0, 0x0, 0x14000, 0x2, 0x2, 0x0, 0x8, 0x0, 0, 100, 0, 1),
(278514, 0, 10, 0x40000000, 0x0, 0x0, 0x14000, 0x2, 0x1, 0x0, 0x8, 0x0, 0, 100, 0, 2),
(278515, 0, 10, 0x80000000, 0x0, 0x0, 0x14000, 0x2, 0x2, 0x0, 0x8, 0x0, 0, 100, 0, 2);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (271499, 271504, 271505, 271508, 271509, 1568770, 1568774, 1568775,
    1568778, 1568779, 276204, 276205, 276206, 276207, 276208, 276209, 276210, 276211, 276212, 276213);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(271499, 0.20735, 0, 0.041, 0, 'Circle of Life rank 1: Halo heal, spell power and attack power'),
(271504, 0.20735, 0, 0.041, 0, 'Circle of Life rank 2: Halo heal, spell power and attack power'),
(271505, 0.20735, 0, 0.041, 0, 'Circle of Life rank 3: Halo heal, spell power and attack power'),
(271508, 0.20735, 0, 0.041, 0, 'Circle of Life rank 4: Halo heal, spell power and attack power'),
(271509, 0.20735, 0, 0.041, 0, 'Circle of Life rank 5: Halo heal, spell power and attack power'),
(1568770, 0.20735, 0, 0.041, 0, 'Circle of Life (CoA) rank 1: Halo heal, spell power and attack power'),
(1568774, 0.20735, 0, 0.041, 0, 'Circle of Life (CoA) rank 2: Halo heal, spell power and attack power'),
(1568775, 0.20735, 0, 0.041, 0, 'Circle of Life (CoA) rank 3: Halo heal, spell power and attack power'),
(1568778, 0.20735, 0, 0.041, 0, 'Circle of Life (CoA) rank 4: Halo heal, spell power and attack power'),
(1568779, 0.20735, 0, 0.041, 0, 'Circle of Life (CoA) rank 5: Halo heal, spell power and attack power'),
(276204, 0, 0.1, 0, 0.1, 'Carnage Rend rank 1: bleed tick, spell power and attack power'),
(276205, 0, 0.1, 0, 0.1, 'Carnage Rend rank 2: bleed tick, spell power and attack power'),
(276206, 0, 0.1, 0, 0.1, 'Carnage Rend rank 3: bleed tick, spell power and attack power'),
(276207, 0, 0.1, 0, 0.1, 'Carnage Rend rank 4: bleed tick, spell power and attack power'),
(276208, 0, 0.1, 0, 0.1, 'Carnage Rend rank 5: bleed tick, spell power and attack power'),
(276209, 0, 0.1, 0, 0.1, 'Carnage Rend rank 6: bleed tick, spell power and attack power'),
(276210, 0, 0.1, 0, 0.1, 'Carnage Rend rank 7: bleed tick, spell power and attack power'),
(276211, 0, 0.1, 0, 0.1, 'Carnage Rend rank 8: bleed tick, spell power and attack power'),
(276212, 0, 0.1, 0, 0.1, 'Carnage Rend rank 9: bleed tick, spell power and attack power'),
(276213, 0, 0.1, 0, 0.1, 'Carnage Rend rank 10: bleed tick, spell power and attack power');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (20216, 1120216) AND
    `ScriptName` = 'spell_wcme_b40c_brilliance_favor';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(20216, 'spell_wcme_b40c_brilliance_favor'),
(1120216, 'spell_wcme_b40c_brilliance_favor');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (1576594, 1576595, 1576596, 1576597, 1576598, 1576599, 1576600,
    1576601, 1576602, 1576603) AND `ScriptName` = 'spell_warr_rend';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1576594, 'spell_warr_rend'),
(1576595, 'spell_warr_rend'),
(1576596, 'spell_warr_rend'),
(1576597, 'spell_warr_rend'),
(1576598, 'spell_warr_rend'),
(1576599, 'spell_warr_rend'),
(1576600, 'spell_warr_rend'),
(1576601, 'spell_warr_rend'),
(1576602, 'spell_warr_rend'),
(1576603, 'spell_warr_rend');

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `rule` = 200 AND `enchant_spell` = 272133;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(272133, 0, 200, 'cast', 0, '1100781 688612 688613 688614 688615', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Bullseye! from the CoA and ranked Disengage copies');

-- Ability review batch 40 (20 Dec 2026), group D: CODE-NEW rows. Paraphrased; no tooltip text. Cat-a-clysmic
-- Entrance, Charred Bite and Circle of Valor need the next server build (patch 55's batch 40 group D section) for
-- their main clauses; Cat-a-clysm and Cold Sever are data only.
-- 1. Cat-a-clysm (General ability 36701, ranks 274356 and 274390 to 274396; Mystic Enchant 852233 teaches it): the
--    fire hit now takes the attack power share its text gives as well as the spell power share (0.20475 of each); it
--    had the client's 0.2509 of spell power and no attack power. The hidden Devil's Claws chain its third effect
--    casts belongs to the Devil's Claws talent (36699), whose card describes it; this card promises nothing of it.
-- 2. Cat-a-clysmic Entrance (talent 36700, 274352, Mystic Enchant 1692694; CoA Mystic Enchant 1235487, 1573374):
--    proc rows make each Searing Pain cast (stock and CoA ranks share the class flag) count a stack of the counter
--    (274378, CoA 1573377); the talent's second effect, which would grant the ready buff on every cast, is kept from
--    firing. spell_wcme_b40d_cataclysmic_entrance grants the ready buff (274377, CoA 1573376) at 5 stacks; its proc
--    row and spell_wcme_b40d_cataclysmic_entrance_ready make the next Cat Form unleash Cat-a-clysm (274379, CoA
--    1573378) and use up the counter; spell_wcme_b40d_cataclysmic_entrance_count drops the ready buff when the
--    counter ends. The unleashed hits take Cat-a-clysm's shares as each enchant's card shows them: 0.20475 of spell
--    power and attack power for the stock one, 0.7 of each for the CoA one (the CoA Cat-a-clysm card it shows).
-- 3. Charred Bite (General ability 36703, ranks 274359 to 274368; Mystic Enchant 852235 teaches it): zero
--    coefficient rows replace the client's flat 1.0 spell power share (ranks 1 to 8 only);
--    spell_wcme_b40d_charred_bite adds 0.0587 of spell power and of attack power per combo point and converts up to
--    30 energy left after the cost into the rank's damage factor plus (attack power + spell power) / 410 per point.
-- 4. Circle of Valor (General ability 138257, 280905; Mystic Enchant 850155 teaches it; Sun Cleric copy 520647 for
--    anyone outside the Sun Cleric's class code): the heal (280906) gets its text's 0.425 spell power and 0.125
--    attack power shares (it had none); spell_wcme_b40d_circle_of_valor gives the 30% divert only to allies standing
--    in the circle and the build's hook ends the circle when damage takes the caster under 10% health.
-- 5. Cold Sever (General ability 138085, ranks 913261 to 913269; Mystic Enchant 850045 teaches it): joins the core's
--    healing-taken group 1061, so it no longer stacks with Mortal Strike and similar effects (strongest one counts).
--    The off-hand strike (913469) is Single-Minded Fury's, already cast by its code; this card does not promise it.
-- Lead: no 000-reset change. Every binding is spell_wcme_, and the spell_proc, spell_bonus_data and group 1061 rows
-- are listed in wcme_owned (the reset already clears owned group 1061 rows).
-- Until the build, the bindings name unknown scripts (logged); Searing Pain then stacks the counter only through the
-- proc rows' default action (nothing at 5 stacks), and the Circle still diverts through the old party aura. Until the
-- build Charred Bite has no power scaling at all: its zero rows take away the client's flat spell power share at
-- once, and its combo point and energy scaling come only with the script. The other coefficient rows and the group
-- work at once. Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 274356), ('spell_bonus_data', 274390),
    ('spell_bonus_data', 274391), ('spell_bonus_data', 274392), ('spell_bonus_data', 274393),
    ('spell_bonus_data', 274394), ('spell_bonus_data', 274395), ('spell_bonus_data', 274396),
    ('spell_bonus_data', 274379), ('spell_bonus_data', 1573378), ('spell_bonus_data', 274359),
    ('spell_bonus_data', 274385), ('spell_bonus_data', 274386), ('spell_bonus_data', 274361),
    ('spell_bonus_data', 274362), ('spell_bonus_data', 274363), ('spell_bonus_data', 274364),
    ('spell_bonus_data', 274365), ('spell_bonus_data', 274366), ('spell_bonus_data', 274367),
    ('spell_bonus_data', 274368), ('spell_bonus_data', 280906), ('spell_proc', 274352), ('spell_proc', 1573374),
    ('spell_proc', 274377), ('spell_proc', 1573376), ('spell_group', 913261);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (274356, 274390, 274391, 274392, 274393, 274394, 274395, 274396,
    274379, 1573378, 274359, 274385, 274386, 274361, 274362, 274363, 274364, 274365, 274366, 274367, 274368, 280906);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(274356, 0.20475, 0, 0.20475, 0, 'Cat-a-clysm rank 1: spell power and attack power'),
(274390, 0.20475, 0, 0.20475, 0, 'Cat-a-clysm rank 2: spell power and attack power'),
(274391, 0.20475, 0, 0.20475, 0, 'Cat-a-clysm rank 3: spell power and attack power'),
(274392, 0.20475, 0, 0.20475, 0, 'Cat-a-clysm rank 4: spell power and attack power'),
(274393, 0.20475, 0, 0.20475, 0, 'Cat-a-clysm rank 5: spell power and attack power'),
(274394, 0.20475, 0, 0.20475, 0, 'Cat-a-clysm rank 6: spell power and attack power'),
(274395, 0.20475, 0, 0.20475, 0, 'Cat-a-clysm rank 7: spell power and attack power'),
(274396, 0.20475, 0, 0.20475, 0, 'Cat-a-clysm rank 8: spell power and attack power'),
(274379, 0.20475, 0, 0.20475, 0, 'Cat-a-clysmic Entrance: unleashed Cat-a-clysm, spell power and attack power'),
(1573378, 0.7, 0, 0.7, 0, 'Cat-a-clysmic Entrance (CoA): unleashed Cat-a-clysm, spell power and attack power'),
(274359, 0, 0, 0, 0, 'Charred Bite rank 1: power shares come from spell_wcme_b40d_charred_bite'),
(274385, 0, 0, 0, 0, 'Charred Bite rank 2: power shares come from spell_wcme_b40d_charred_bite'),
(274386, 0, 0, 0, 0, 'Charred Bite rank 3: power shares come from spell_wcme_b40d_charred_bite'),
(274361, 0, 0, 0, 0, 'Charred Bite rank 4: power shares come from spell_wcme_b40d_charred_bite'),
(274362, 0, 0, 0, 0, 'Charred Bite rank 5: power shares come from spell_wcme_b40d_charred_bite'),
(274363, 0, 0, 0, 0, 'Charred Bite rank 6: power shares come from spell_wcme_b40d_charred_bite'),
(274364, 0, 0, 0, 0, 'Charred Bite rank 7: power shares come from spell_wcme_b40d_charred_bite'),
(274365, 0, 0, 0, 0, 'Charred Bite rank 8: power shares come from spell_wcme_b40d_charred_bite'),
(274366, 0, 0, 0, 0, 'Charred Bite rank 9: power shares come from spell_wcme_b40d_charred_bite'),
(274367, 0, 0, 0, 0, 'Charred Bite rank 10: power shares come from spell_wcme_b40d_charred_bite'),
(274368, 0, 0, 0, 0, 'Charred Bite rank 11: power shares come from spell_wcme_b40d_charred_bite'),
(280906, 0.425, 0, 0.125, 0, 'Circle of Valor: heal, spell power and attack power');

DELETE FROM `spell_proc` WHERE `SpellId` IN (274352, 1573374, 274377, 1573376);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(274352, 0, 5, 0x100, 0x0, 0x0, 0x10000, 0x0, 0x1, 0x0, 0x0, 0x2, 0, 100, 0, 0),
(1573374, 0, 5, 0x100, 0x0, 0x0, 0x10000, 0x0, 0x1, 0x0, 0x0, 0x2, 0, 100, 0, 0),
(274377, 0, 7, 0x80000000, 0x0, 0x0, 0x1400, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(1573376, 0, 7, 0x80000000, 0x0, 0x0, 0x1400, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (274352, 1573374, 274377, 1573376, 274378, 1573377, 274359,
    274385, 274386, 274361, 274362, 274363, 274364, 274365, 274366, 274367, 274368, 280905, 520647) AND `ScriptName` IN
    ('spell_wcme_b40d_cataclysmic_entrance', 'spell_wcme_b40d_cataclysmic_entrance_ready',
    'spell_wcme_b40d_cataclysmic_entrance_count', 'spell_wcme_b40d_charred_bite', 'spell_wcme_b40d_circle_of_valor');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(274352, 'spell_wcme_b40d_cataclysmic_entrance'),
(1573374, 'spell_wcme_b40d_cataclysmic_entrance'),
(274377, 'spell_wcme_b40d_cataclysmic_entrance_ready'),
(1573376, 'spell_wcme_b40d_cataclysmic_entrance_ready'),
(274378, 'spell_wcme_b40d_cataclysmic_entrance_count'),
(1573377, 'spell_wcme_b40d_cataclysmic_entrance_count'),
(274359, 'spell_wcme_b40d_charred_bite'),
(274385, 'spell_wcme_b40d_charred_bite'),
(274386, 'spell_wcme_b40d_charred_bite'),
(274361, 'spell_wcme_b40d_charred_bite'),
(274362, 'spell_wcme_b40d_charred_bite'),
(274363, 'spell_wcme_b40d_charred_bite'),
(274364, 'spell_wcme_b40d_charred_bite'),
(274365, 'spell_wcme_b40d_charred_bite'),
(274366, 'spell_wcme_b40d_charred_bite'),
(274367, 'spell_wcme_b40d_charred_bite'),
(274368, 'spell_wcme_b40d_charred_bite'),
(280905, 'spell_wcme_b40d_circle_of_valor'),
(520647, 'spell_wcme_b40d_circle_of_valor');

DELETE FROM `spell_group` WHERE `id` = 1061 AND `spell_id` = 913261;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES (1061, 913261);
