-- Ability review batch 92 (22 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Wave of Despair (37317, 283182): the wave hit everyone in the cone although its text names 8 enemies, and talents that
--    raise only Seed of Corruption's explosion (Improved Corruption's crit chance, for one) missed it although its text
--    says Seed bonuses count. The damage part (283186) now stops at 8 and carries the explosion's class flag too. The
--    enchant that teaches it (852345) also taught that bare damage part of an older copy, free and with no cooldown;
--    that row left file 008. Live at the next start.
-- 2. Weapon Command (37342, 283338; Mystic Enchants 954057 and 283338): the 10% Physical damage skipped abilities that do not
--    themselves need a weapon (Thunder Clap, for one). The hidden buff (954058) now counts for every Physical attack
--    while the two-hander is equipped, as One-Handed Weapon Specialization does (batch 81). Live at the next start.
-- 3. Wingman, the older Mystic Enchant (1580539): it only knew the other version of Challenging Shout, which a Hero cannot
--    learn. It now answers the normal one (1161) too. The oldest one (81267) had no trigger at all: Challenging Shout now
--    raises your own damage taken (81268) and lowers that of nearby allies (81269). The talent (37163, 281660) already
--    worked.
-- 4. Wrath of the Sun (36493, 271680): the Solar Eclipse buff (271675) held a second, hidden 15% damage bonus on top of
--    the 100% the text gives. It is removed. Live at the next start.
-- 5. Brambles (40511, 16836, 16839, 16840): the Thorns bonus was in the data twice (a script value and a modifier), and
--    the core applied the modifier two times per hit, so rank 3 gave about five times the damage instead of 75% more.
--    Only the script value stays, which counts once. The Barkskin daze (50411) lasts 3 seconds as written, not 6, and
--    melee abilities used on you can trigger it, not only auto attacks. The Mystic Enchant copy (1316840) also makes
--    Force of Nature's treants daze while Barkskin is up (helper 1191760, new, server only, on the treants).
--    With the next build (patch 55): the enchant copy's Thorns bonus counts once too, and treants no longer get the
--    talent a second time through their attack power.
-- Improved Leader of the Pack (40824) is code only (patch 55). Words of Time, Force of Nature, Feral Charge and Frenzied
-- Regeneration: no change.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 283186), ('spell_dbc', 954058), ('spell_dbc', 271675), ('spell_dbc', 16836), ('spell_dbc', 16839),
    ('spell_dbc', 16840), ('spell_dbc', 50411), ('spell_dbc', 1191760),
    ('spell_proc', 22812), ('spell_proc', 1122812), ('spell_proc', 81267), ('core_script', 81267);

DELETE FROM `spell_dbc` WHERE `ID` IN (283186, 954058, 271675, 16836, 16839, 16840, 50411, 1191760);
INSERT INTO `spell_dbc` VALUES
(283186, 0, 1, 0, 65536, 128, 1074266112, 1073742336, 0, 0, 0, 0, 1073741824, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 8, 0, 0, 0, 101, 0, 70, 60, 60, 0, 0, 0, 0, 0, 0, 6, 30.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 3, 2, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, 631, -1, 0, 0, 0, 104, 104, 0, 0, 0, 0, 10, 10, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4823, 0, 0, 'Wave of Despair', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 32784, 0, 8, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.193, 0.0, 0, 0),
(954058, 0, 0, 0, 448, 0, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 1378, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 9, 3, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 79, 52, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Weapon Command', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(271675, 0, 0, 0, 384, 0, 1073741824, 67109376, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 749, 99, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 107, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 54839, 0, 0, 'Wrath of the Sun', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(16836, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 6, 1, 0, 1, 0.0, 0.0, 0.0, 24, 0, 4, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 4, 0, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 256, 0, 0, 0, 0, 0, 0, 262144, 0, 0, 0, 53, 0, 0, 'Brambles', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(16839, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 6, 1, 0, 1, 0.0, 0.0, 0.0, 49, 0, 9, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 4, 0, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 256, 0, 0, 0, 0, 0, 0, 262144, 0, 0, 0, 53, 0, 0, 'Brambles', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(16840, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 6, 1, 0, 1, 0.0, 0.0, 0.0, 74, 0, 14, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 4, 0, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 256, 0, 0, 0, 0, 0, 0, 262144, 0, 0, 0, 53, 0, 0, 'Brambles', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(50411, 0, 0, 11, 134479888, 0, 1073741828, 131072, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 27, 0, 0, 0, 0, 0, 6, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -51, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 33, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11816, 0, 15, 0, 0, 'Dazed', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1191760, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 20, 100, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1, -1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 79, 42, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1150411, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 53, 0, 0, 'Brambles', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712172, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 256, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- Barkskin's daze: any melee attack on you (the client's class mask only let druid abilities through). The chance stays
-- 0 without Brambles, whose modifier sets it.
DELETE FROM `spell_proc` WHERE `SpellId` IN (22812, 1122812, 81267);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(22812, 0, 0, 0, 0, 0, 40, 1, 2, 0, 2, 3, 0, 0, 0, 0),
(1122812, 0, 0, 0, 0, 0, 40, 1, 2, 0, 2, 3, 0, 0, 0, 0),
(81267, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0);

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (1580539, 81267) AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`, `cooldown_ms`,
    `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `comment`) VALUES
(1580539, 1, 200, 'cast', 0, '1161', 100, 0, '', '', '', '', 'WCME: Wingman (enchant 1580539): the normal Challenging Shout too'),
(81267, 0, 200, 'cast', 0, '1161 1101161', 100, 0, '', '', '', '', 'WCME: Wingman (enchant 81267): you take more damage'),
(81267, 1, 200, 'cast', 0, '1161 1101161', 100, 0, '', '', '', '', 'WCME: Wingman (enchant 81267): allies take less damage');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (1191760, 81267);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (1191760, 'spell_dru_brambles_treant'),
    (81267, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_minion_aura` WHERE `enchant_spell` = 1316840;
INSERT INTO `coa_mystic_enchant_minion_aura` (`enchant_spell`, `minion_entry`, `aura`, `comment`) VALUES
(1316840, 1964, 1191760, 'WCME: Brambles (enchant 1116840): Force of Nature treants daze while Barkskin is up');

-- Ability review batch 92, group B (22 Dec 2026). Paraphrased; no tooltip text.
-- 1. Tranquility (ability 40059; 740 and its 7 later ranks): the heal each rank pulses every 2 sec (44203, 44209, 44205,
--    44206, 44207, 44208, 48444, 48445) went to every friendly unit within 30 yards, strangers and town guards included.
--    Its text is for the caster's group: it now heals party and raid members (and their pets) only. The text also adds
--    0.4 percent of attack power per pulse, which was missing. The share of bonus healing stays 53.8 percent, the core's
--    own number (the text said 20), and the tooltip is corrected to it (client-patch/spell_texts.py). That is the
--    number James kept on 22 Dec 2026. 44209
--    has no bonus row of its own: the core reads the first rank's, 44203. The CoA ranks (1100740 chain)
--    name no share of either and already heal the party only: unchanged.
-- 2. Ferocious Inspiration (talent 40826; 34455, 34459, 34460): its text raises the damage of the whole party and raid
--    and names no pet, but only an active pet carried the aura, so a Hero without one gave nothing. The Hero now carries
--    the same aura (75593, 75446, 75447: 1, 2 or 3 percent, 100 yards) while the talent is known. The pet keeps its own:
--    ranks of one aura never count twice on a target, and the core's group 1056 keeps similar buffs to the best one.
--    The core copies a stock spell's links to its copies: the CoA ranks (1134455, 1134459, 1134460), whose text says
--    the aura comes from the pet, and the Mystic Enchant (934455), whose text only names two shots, each get a neutral
--    link instead, immunity to an unused test spell (29515), as review batches 75 and 78 do.
-- 3. No change needed: Improved Shapeshifting (39006), Leader of the Pack (40532), Mangle (40822), Lifebloom (40266),
--    Nature's Bounty (40537), Wild Growth (40919), Animal Handler (40825), Eyes of the Beast (40075).
-- Data only: live at the next start. Safe to run again: 000-reset removes the WCME: links and the owned rows and puts the
-- core's Tranquility bonus rows back; this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 44203),
('spell_dbc', 44209),
('spell_dbc', 44205),
('spell_dbc', 44206),
('spell_dbc', 44207),
('spell_dbc', 44208),
('spell_dbc', 48444),
('spell_dbc', 48445),
('spell_bonus_data', 44203),
('spell_bonus_data', 44205),
('spell_bonus_data', 44206),
('spell_bonus_data', 44207),
('spell_bonus_data', 44208),
('spell_bonus_data', 48444),
('spell_bonus_data', 48445);

-- Tranquility's pulses: the client rows with only the second target of effect 1 changed (56: party and raid round the caster)
DELETE FROM `spell_dbc` WHERE `ID` IN (44203, 44209, 44205, 44206, 44207, 44208, 48444, 48445);
INSERT INTO `spell_dbc` VALUES
(44203, 0, 0, 0, 0, 0, 1610612740, 1073742336, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 26, 20, 20, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 1, 0, 1.8, 2.2, 0.0, 130, 210, 0, 0, 0, 0, 76, 1, 0, 56, 0, 0, 10, 0, 0, 0, 8, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 50, 'Tranquility', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 7, 128, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(44209, 0, 0, 0, 0, 0, 1610612740, 1073742336, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 36, 30, 30, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 1, 0, 2.2, 2.2, 0.0, 210, 210, 0, 0, 0, 0, 76, 1, 0, 56, 0, 0, 10, 0, 0, 0, 8, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 50, 'Tranquility', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 7, 128, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(44205, 0, 0, 0, 0, 0, 1610612740, 1073742336, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 46, 40, 40, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 0, 0, 2.5999999, 0.0, 0.0, 308, 0, 0, 0, 0, 0, 76, 0, 0, 56, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 50, 'Tranquility', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 7, 128, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.538, 0.0, 0.0, 0, 0),
(44206, 0, 0, 0, 0, 0, 1610612740, 1073742336, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 56, 50, 50, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 0, 0, 3.4000001, 0.0, 0.0, 368, 0, 0, 0, 0, 0, 76, 0, 0, 56, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 50, 'Tranquility', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 0, 0, 7, 128, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.538, 0.0, 0.0, 0, 0),
(44207, 0, 0, 0, 0, 0, 1610612740, 1073742336, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 66, 60, 60, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 0, 0, 3.7, 0.0, 0.0, 428, 0, 0, 0, 0, 0, 76, 0, 0, 56, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 50, 'Tranquility', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 133, 0, 0, 7, 128, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.538, 0.0, 0.0, 0, 0),
(44208, 0, 0, 0, 0, 0, 1610612740, 1073742336, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 74, 70, 70, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 0, 0, 6.0, 0.0, 0.0, 770, 0, 0, 0, 0, 0, 76, 0, 0, 56, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 50, 'Tranquility', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 133, 0, 0, 7, 128, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.538, 0.0, 0.0, 0, 0),
(48444, 0, 0, 0, 0, 0, 1610612740, 1073742336, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 79, 75, 75, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 0, 0, 6.0, 0.0, 0.0, 1646, 0, 0, 0, 0, 0, 76, 0, 0, 56, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 50, 'Tranquility', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 133, 0, 0, 7, 128, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.538, 0.0, 0.0, 0, 0),
(48445, 0, 0, 0, 0, 0, 1610612740, 1073742336, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 84, 80, 80, 0, 0, 0, 0, 0, 0, 135, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 0, 0, 1, 0, 0, 6.0, 0.0, 0.0, 1923, 0, 0, 0, 0, 0, 76, 0, 0, 56, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 220, 0, 50, 'Tranquility', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712188, 0, 133, 0, 0, 7, 128, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0.538, 0.0, 0.0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (44203, 44205, 44206, 44207, 44208, 48444, 48445);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(44203, 0.538, 0, 0.004, 0, 'WCME: Druid - Tranquility pulse (text: 0.4% of attack power)'),
(44205, 0.538, 0, 0.004, 0, 'WCME: Druid - Tranquility pulse (text: 0.4% of attack power)'),
(44206, 0.538, 0, 0.004, 0, 'WCME: Druid - Tranquility pulse (text: 0.4% of attack power)'),
(44207, 0.538, 0, 0.004, 0, 'WCME: Druid - Tranquility pulse (text: 0.4% of attack power)'),
(44208, 0.538, 0, 0.004, 0, 'WCME: Druid - Tranquility pulse (text: 0.4% of attack power)'),
(48444, 0.538, 0, 0.004, 0, 'WCME: Druid - Tranquility pulse (text: 0.4% of attack power)'),
(48445, 0.538, 0, 0.004, 0, 'WCME: Druid - Tranquility pulse (text: 0.4% of attack power)');

-- Ferocious Inspiration: the Hero carries the aura too
DELETE FROM `spell_linked_spell` WHERE `type` = 2 AND ((`spell_trigger` = 34455 AND `spell_effect` = 75593) OR
    (`spell_trigger` = 34459 AND `spell_effect` = 75446) OR (`spell_trigger` = 34460 AND `spell_effect` = 75447) OR
    (`spell_trigger` IN (1134455, 1134459, 1134460, 934455) AND `spell_effect` = -29515));
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(34455, 75593, 2, 'WCME: Ferocious Inspiration rank 1: the Hero carries the group damage aura'),
(34459, 75446, 2, 'WCME: Ferocious Inspiration rank 2: the Hero carries the group damage aura'),
(34460, 75447, 2, 'WCME: Ferocious Inspiration rank 3: the Hero carries the group damage aura'),
(1134455, -29515, 2, 'WCME: Ferocious Inspiration CoA rank 1 keeps out the talent''s own aura (its text: the pet''s)'),
(1134459, -29515, 2, 'WCME: Ferocious Inspiration CoA rank 2 keeps out the talent''s own aura (its text: the pet''s)'),
(1134460, -29515, 2, 'WCME: Ferocious Inspiration CoA rank 3 keeps out the talent''s own aura (its text: the pet''s)'),
(934455, -29515, 2, 'WCME: Ferocious Inspiration enchant keeps out the talent''s group damage aura');
