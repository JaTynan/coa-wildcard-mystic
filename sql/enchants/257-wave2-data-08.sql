-- Fix wave 2, data batch 8 (9 Dec 2026): proc rows, rule-table rows, cast links and a spell power coefficient for 25 talents and
-- abilities the audit found broken or half working. Data only: every table here is read at server start (no build). Rebuilt spell rows
-- are in file 258, script bindings in file 259.
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc) and the core's migrations; the triage notes were
-- only a start.
--  1. Hammer of Storms (273953): no change. Its text gives the damage bonus (Thunder Clap or Hammer of the Righteous damage grants
--     +25% to Lightning Bolt, Chain Lightning and Stormstrike), and the core's rule already does that. The cooldown cut and the
--     threat that only the helper spell 273958 describes stay unwired, as that text is a different design.
--  2. Freezing Blood (284205): follows its own text now. Consuming Cold Blood grants the buff (the rule watches the "Cold Blooded"
--     spell Cold Blood casts when it is used up), and while the buff is up every damaging rogue melee or ranged ability adds 10% of its
--     damage as Frost damage (the buff becomes a dummy aura the rule engine reads, file 258). The link
--     to the unrelated twin 979135 (a Cold Blood cooldown design) is removed. Not covered: the Reborn Cold Blood (1114177), which
--     has no "consumed" spell, and a Cold Blood used up by Mutilate (a script removes it without the "consumed" cast).
--  3. Living Seed (48496, 48499, 48500 and the CoA copies 1148496, 1148499, 1148500): critical Lesser Healing Wave heals plant the
--     seed too, with the rank's own chance. Three unused client spells (748496, 748499, 748500) are held as passives by the talent
--     ranks and carry a Lesser Healing Wave row and the druid script.
--  4. Grave Ammunition (288840): the two loaded buffs are used up by the next Auto Shot (they had no proc data, so the shot never
--     triggered). Blood Plague ticks now load Plague-Tipped Ammunition, as Frost Fever ticks already load Black-Ice Ammunition.
--  5. Winter's Lock (288935): Chains of Ice (every rank and copy) brands the target. The brand (288936) now counts for every Frost
--     damage you deal (file 258), not only death knight spells.
--  6. Runeblade Reflection (288940): only Blood Strike, Heart Strike, Rune Strike, Death Strike and Obliterate hits (off-hand and
--     CoA copies share their class flags) cut Dancing Rune Weapon, not every melee ability.
--  7. Bloodletter's Rhythm (288960): only Blood Strike (off-hand and copies) adds a stack.
--  8. Runic Contagion (288975): the core's rule now casts the native Rune Strike enabler (56817), which Rune Strike checks for; the
--     empty aura the rule used to cast could not be seen by Rune Strike. Replaces one core rule column (restored by 000-reset).
--  9. Shattering Rime (288979): the Obliterate rule also lists the CoA Obliterate copies, and the +100% Howling Blast buff (288980)
--     is used up by your next Howling Blast.
-- 10. Frozen Ruin (288989): only Obliterate critical hits grant the Frost Strike buff (289003); the Frost Strike that uses it up
--     grants the Obliterate buff (289004), which is used up by the next Obliterate.
-- 11. Spiked Reinforcement (280405, equip spell 280406): blocks now set off the spike (same rule the Guardian twin uses), and the
--     damage gets its 5% attack power part.
-- 12. Poised Reinforcement (280415, equip spell 280416): a block while below 20% health grants the block value buff. Not covered: a
--     block that stops all the damage does not count (the rule engine has no hit-taken event without damage).
-- 13. Twisted Seal (280610): a deflected harmful spell now silences its caster (the proc never had flags). Only the silence effect
--     can proc. The Cultist copy 525065 already works through the core's own row and script, so it is left alone.
-- 14. Lifeblood (280830): a hit taken (melee, ranged, spell, periodic) casts Rejuvenating Venom centred on you, at most once a second
--     (James, 9 Dec).
-- 15. Fear Ward (6346): the ward is used up by the first Fear it stops (proc flags 0x22000, immune hit, one charge), as the Reborn
--     copy does. Replaces the core's row (restored by 000-reset).
-- 16. Arcane Blast (36032): the stack buff is removed when you cast Arcane Explosion, Arcane Missiles (the channel) or Arcane Barrage (it had no
--     proc chance, so nothing ever removed it). Replaces the core's row (restored by 000-reset).
-- 17. Impact (64343): the stun buff now fires on your next Fire Blast and is used up by it. Replaces the core's row (restored by
--     000-reset).
-- 18. Improved Hamstring (12289 ranks): the capstone root works at most once every 10 sec. Replaces the core's row (restored by
--     000-reset).
-- 19. Sweeping Strikes (12328): no change. The core's own migration (rev_20261003_30) already gives it proc flags and removes the
--     stock script that blocked it, and the strike's weapon damage already scales with attack power.
-- 20. Weapon Mastery (20504, 20505): the crit stack builds when an attack is dodged or blocked, full blocks included (not on every hit), 50% for both
--     ranks.
-- 21. Enrage (12317 ranks): the chain row hid the core's rank 5 row (the loader keeps the first row it meets for a spell), so the
--     capstone's 5 sec limit never applied. The chain row becomes four rank rows with the same values (restored by 000-reset).
-- 22. Shredding Blows (12319 ranks, buff ranks 12966-12968): ranged critical hits count too, and melee and ranged attacks and abilities use the charges.
--     The chain row for the buff is replaced by explicit rows (its two Flurry-like neighbours keep the core's values).
-- 23. Setup (13983 ranks): dodges and parries add the combo point (the core row had dodge and full resist); once per second as
--     before. The Reborn copies keep their own text (dodge or full resist) and their own rows. The Ghostly Strike duration clause
--     needs nothing: file 141 already links its helper spells, whose class flag matches Ghostly Strike's effect spells.
-- 24. Ruthlessness (14156 ranks): the extra combo point happens at most once every 2 sec.
-- 25. Inspiration (14892 ranks): Prayer of Mending's heal can set it off too.
-- Safe to run again: 000-reset removes every owned spell_proc and spell_bonus_data row (restoring the core rows this file replaces)
-- and every WCME: rule and link. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 284205),
('spell_proc', 284210),
('spell_proc', 748496),
('spell_proc', 748499),
('spell_proc', 748500),
('spell_proc', 288841),
('spell_proc', 288842),
('spell_proc', 288935),
('spell_proc', 288940),
('spell_proc', 288960),
('spell_proc', 288980),
('spell_proc', 288989),
('spell_proc', 289003),
('spell_proc', 289004),
('spell_proc', 280406),
('spell_proc', 280416),
('spell_proc', 280610),
('spell_proc', 280830),
('spell_proc', 6346),
('spell_proc', 36032),
('spell_proc', 64343),
('spell_proc', -12289),
('spell_proc', 20504),
('spell_proc', 20505),
('spell_proc', -12317),
('spell_proc', 12317),
('spell_proc', 13045),
('spell_proc', 13046),
('spell_proc', 13047),
('spell_proc', -12319),
('spell_proc', -12966),
('spell_proc', 12966),
('spell_proc', 12967),
('spell_proc', 12968),
('spell_proc', 12969),
('spell_proc', 12970),
('spell_proc', -13983),
('spell_proc', -14156),
('spell_proc', -14892),
('spell_bonus_data', 280407);
DELETE FROM `spell_proc` WHERE `SpellId` IN (284205, 284210, 748496, 748499, 748500, 288841, 288842, 288935, 288940, 288960, 288980, 288989, 289003, 289004, 280406, 280416, 280610, 280830, 6346, 36032, 64343, -12289, 20504, 20505, -12317, 12317, 13045, 13046, 13047, -12319, -12966, 12966, 12967, 12968, 12969, 12970, -13983, -14156, -14892);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(284205, 0, 0, 0x0, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x2, 0, 0, 100, 0, 0),
(284210, 0, 8, 0x0, 0x0, 0x0, 0x110, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(748496, 0, 11, 0x80, 0x0, 0x0, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(748499, 0, 11, 0x80, 0x0, 0x0, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(748500, 0, 11, 0x80, 0x0, 0x0, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(288841, 0, 0, 0x0, 0x0, 0x0, 0x40, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(288842, 0, 0, 0x0, 0x0, 0x0, 0x40, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(288935, 0, 15, 0x4, 0x0, 0x0, 0x10000, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(288940, 0, 15, 0x1400010, 0x20020000, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(288960, 0, 15, 0x400000, 0x0, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(288980, 0, 15, 0x0, 0x2, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(288989, 0, 15, 0x0, 0x20000, 0x0, 0x10, 0x1, 0x2, 0x2, 0x0, 0, 0, 100, 0, 0),
(289003, 0, 15, 0x0, 0x4, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(289004, 0, 15, 0x0, 0x20000, 0x0, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(280406, 0, 0, 0x0, 0x0, 0x0, 40, 0x1, 0x0, 8256, 0x0, 0, 0, 100, 0, 0),
(280416, 0, 0, 0x0, 0x0, 0x0, 40, 0x0, 0x0, 8256, 0x0, 0, 0, 100, 0, 0),
(280610, 0, 0, 0x0, 0x0, 0x0, 0x22000, 0x0, 0x0, 0x200, 0x0, 5, 0, 100, 0, 0),
(280830, 0, 0, 0x0, 0x0, 0x0, 0xA22A8, 0x0, 0x0, 0x0, 0x0, 6, 0, 100, 1000, 0),
(6346, 0, 0, 0x0, 0x0, 0x0, 0x22000, 0x0, 0x0, 0x100, 0x0, 0, 0, 100, 0, 1),
(36032, 0, 3, 0x1800, 0x8000, 0x0, 0x10000, 0x0, 0x1, 0x0, 0x0, 0, 0, 100, 0, 1),
(64343, 0, 3, 0x2, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(-12289, 0, 4, 0x2, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 10000, 0),
(20504, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x0, 0x2, 0x2050, 0x0, 0, 0, 50, 0, 0),
(20505, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x0, 0x2, 0x2050, 0x0, 0, 0, 50, 0, 0),
(12317, 0, 0, 0x0, 0x0, 0x0, 0x226A8, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(13045, 0, 0, 0x0, 0x0, 0x0, 0x226A8, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(13046, 0, 0, 0x0, 0x0, 0x0, 0x226A8, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(13047, 0, 0, 0x0, 0x0, 0x0, 0x226A8, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-12319, 0, 0, 0x0, 0x0, 0x0, 0x154, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(12966, 0, 0, 0x0, 0x0, 0x0, 0x154, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(12967, 0, 0, 0x0, 0x0, 0x0, 0x154, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(12968, 0, 0, 0x0, 0x0, 0x0, 0x154, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(12969, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0),
(12970, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0, 0, 0, 0, 0),
(-13983, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x30, 0x0, 0, 0, 0, 1000, 0),
(-14156, 0, 8, 0x3E0000, 0x9, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0, 0, 0, 2000, 0),
(-14892, 0, 6, 0x10001E00, 0x10024, 0x0, 0x0, 0x0, 0x2, 0x2, 0x2, 0, 0, 0, 0, 0);
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (284205, 284210, 288840, 288979, 280416, 280830);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(284205, 0, 200, 'cast', 0, '530920', 100, 0, '', '', '', '', '284210', 0, 0, 'WCME: Freezing Blood: using up Cold Blood grants the Frost damage buff'),
(284210, 0, 200, 'damage', 0, '', 100, 0, '', '', '', '', '284213', 10, 0, 'WCME: Freezing Blood: abilities add 10% of their damage as Frost damage'),
(288840, 0, 200, 'periodic_damage', 0, '55078 59879 61951 61952 61953 61954 61955 61956 61957 61958 61959 61960 61961 1155078 1159879', 100, 0, '', '', '', '', '288842', 0, 0, 'WCME: Grave Ammunition: Blood Plague ticks load Plague-Tipped Ammunition'),
(288979, 1, 200, 'cast', 0, '1149020 1151423 1151424 1151425 1166198', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Shattering Rime: the CoA Obliterate copies empower Howling Blast too'),
(280416, 0, 200, 'damaged', 0, '', 100, 0, '', '', 'health<20', '', '280417', 0, 0, 'WCME: Poised Reinforcement: a block below 20% health grants the block value buff'),
(280830, 0, 200, 'damaged', 0, '', 100, 0, '', '', '', '', '280831', 0, 0, 'WCME: Lifeblood: melee and ranged hits taken cast Rejuvenating Venom on you'),
(280830, 0, 201, 'damage', 0, '', 100, 0, '', '', '', '', '280831', 0, 0, 'WCME: Lifeblood: spell and periodic damage taken cast Rejuvenating Venom on you');
UPDATE `coa_mystic_enchant_proc` SET `trigger_spells` = '56817' WHERE `enchant_spell` = 288975 AND `effect` = 0 AND `rule` = 0;
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 284205 AND `spell_effect` = 979135 AND `type` = 2;
DELETE FROM `wcme_spell_companion` WHERE `ability_spell` IN (48496, 48499, 48500, 1148496, 1148499, 1148500);
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(48496, 748496, 0, 'Living Seed rank 1: Lesser Healing Wave crits also plant the seed'),
(48499, 748499, 0, 'Living Seed rank 2: Lesser Healing Wave crits also plant the seed'),
(48500, 748500, 0, 'Living Seed rank 3: Lesser Healing Wave crits also plant the seed'),
(1148496, 748496, 0, 'Living Seed rank 1 (CoA): Lesser Healing Wave crits also plant the seed'),
(1148499, 748499, 0, 'Living Seed rank 2 (CoA): Lesser Healing Wave crits also plant the seed'),
(1148500, 748500, 0, 'Living Seed rank 3 (CoA): Lesser Healing Wave crits also plant the seed');
DELETE FROM `spell_bonus_data` WHERE `entry` IN (280407);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280407, 0, 0, 0.05, 0, 'WCME: Spiked Reinforcement (tooltip: 5% AP)');
