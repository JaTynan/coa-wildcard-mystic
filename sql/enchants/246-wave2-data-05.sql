-- Fix wave 2, data batch 5 (6 Dec 2026): proc rows, rule-table rows, a cast link, an action row and spell power coefficients for 25
-- talents and abilities the audit found broken or half working. Data only: every table here is read at server start (no build).
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc); the triage notes were only a start.
--  1. Icecrown Double-Tap (277496): only direct Frost damage (a spell proc row with the Frost school and no damage-over-time ticks)
--     grants the buff (277497); the buff's two charges are now used by Kill Shot casts (its class flag, so every Kill Shot copy).
--  2. Magical Ammunition (277515): Multi-Shot (and Focused Burst, every rank and CoA copy) now uses up the stacks (277516), as
--     'next Multi-Shot' says. Core rule engine, rule 200 on the first effect. The school Multi-Shots (Blazing, Glacial and the
--     like) are magic spells, so the core's rule that gives stacks matches them first: they add a stack instead of using them.
--  3. Coldstrike Marksmanship (277522): only a critical strike of direct Frost damage grants the buff (277500); each Hunter shot that
--     uses its +20% (the buff's own class flags) uses one charge. Each proc gives one charge; with the build that has patch 55
--     code batch 05 (binding in file 248) the charges add up to 6, as the tooltip says.
--  4. Coldshot (277525): only Hunter shots (auto shot and ranged-class Hunter spells) grant Frostbreak (277528). Frostbreak now
--     shortens the next Ray of Frost's channel and tick time alike (rebuilt in file 247; James, 7 Dec: same ticks, shorter
--     channel), and that Ray of Frost uses it up.
--  5. Stormforged Edge (277607): the next Stormstrike (or Wind Strike and the other strike spells that share its flag) uses up the
--     buff (277608). The weapon hits Stormstrike throws are triggered and cannot use it up first; the cast does, after they land.
--  6. I'm a Fan of Knives (277612): the next Fan of Knives (or another spell with its flag) uses a charge of the buff (277613):
--     one charge per throw, after it landed (review batch 151), not one per enemy hit; with the build that has patch 55 code
--     batch 05 (file 248) the charges add up to 3, as the tooltip says.
--  7. Renewing Light (277720): Circle of Healing (its class flag) uses up every stack of the buff (277721) in one cast.
--  8. Shadow Blades (277847): the extra hit (277848) now has the 0.3 spell power and 0.195 attack power parts its tooltip gives, and
--     the melee combo point builders the first action row left out (Thrust, Eclipse Strike, the Strike and pierce families,
--     Riposte, Kingsbane, Deadly Follow-up, Sinister Throw, Knightly Strike) get it too (action row 1). Ranged builders (Pistol
--     Shot, Shuriken Toss) are left out: the tooltip says melee.
--  9. Lava Surge (277930): its helper (277931), rebuilt in file 247, now resets every Lava Burst and Glacial Burst (class flag), not
--     only the stock and Glacial chains. No change in this file.
-- 10. Voidblade (277938): casting a Shadow spell now grants Voidblade (277939); the Voidcut chance (277937) is held by a cast link
--     while Voidblade is on, and fires on the combo point builders its mask names. Partly fixed: the Dark Intent clause (277941) and
--     'not refreshable at max stacks' are not done.
-- 11. Thunderburst (278226): Thunder Clap and Execute (every rank) now give the bolt (278227) at the spell's own 35%; the bolt gets the
--     20% spell power and 20% attack power parts, and extra threat (1.5 times, as Storm Smash in file 215). Execute's damage is
--     a triggered spell, so the row allows triggered spells.
-- 12. Rune-etched Bullets (278250): the next Arcane Blast uses up the instant cast buff (278251), as its text says.
-- 13. Boundless Salvation (278343): its second effect is added in file 247 (a copy of the first, naming 278348), so a Holy Light heal
--     now takes 5 sec more off Tyr's Deliverance as well. The core's rule for the first effect (every direct Holy heal) is untouched.
-- 14. Northern Winds (281330): Frost Shock (its class flag, so Ice Shock and Frost Blast too) now gives the speed buff (281331).
--     Partly fixed: the 'no slow' half names the stock Frost Shock chain only; the Reborn chain (1108056) needs a SpellAffect row.
-- 15. Boomer (281369): direct Fire damage now gives the explosion (281370) and the critical strike buff (281371), at the spell's own
--     25% and once every 8 sec. The explosion gets the 8.12% spell power and 12.5% attack power parts. The level part of its
--     tooltip is already in the spell (base level 10, 2 per level).
-- 16. Flamekeeper (281376): not done. The rule engine's critical strike event needs a spell, so white-hit crits need a new rule and
--     a changed core spell_proc row (and a restore line in the reset). Melee ability crits already work.
-- 17. Battle Cultist: Firebrand (281515): not done, the same reason as Flamekeeper.
-- 18. Turning Tides (281591): each enemy hit by Typhoon (the damage spells of every rank and CoA copy) now adds 4 sec to your
--     Riptide on allies; the helper (281592) is rebuilt in file 247 to add time to every Riptide rank instead of setting it.
-- 19. Wanding (281718): the next spell cast (not a wand shot) uses up all the stacks (281719).
-- 20. Arcane Synergy (282080): the next Starfire uses up the stacks (282081). Astral Flare, which shares Starfire's flag, is covered.
-- 21. On the Hunt (282164): no change. File 193 already gives the pet buff (Mend Pet landing and each tick).
-- 22. Lunar Explosion (282355): the next Arcane Explosion uses up the buff (282356).
-- 23. Hammerdin (282983): Paladin damage (melee, ranged and magic hits such as Hammer of Wrath, not damage over time, not triggered spells,
--     so Judgement's triggered damage does not count) now has its own
--     20% to cast Hammer from the Heavens and cut Hour of Judgement; the hammer (282987) gets 9.1% spell power and attack power.
-- 24. Transcendental Embrace (283192): only a critical heal of Healing Wave, Lesser Healing Wave, Regrowth or Healing Touch (every
--     rank and CoA copy) grants the buff (283193) now (rule 200 plus a binding in file 248). The buff's one next Chain Heal
--     now uses one charge (the DBC had 3) and counts heals (its proc flags had left them out, so charges were never used).
-- 25. One with the Forest (283209 and copy 1583876): only a critical melee hit (ability or auto attack) in Bear Form, once per sec,
--     extends Barkskin by 1 sec; the helper (283210) is rebuilt in file 247 as a duration effect on Barkskin (stock and CoA).
-- Safe to run again: 000-reset removes every owned spell_proc, spell_bonus_data and spell_threat row, every WCME: rule and link row and
-- the action table. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 277496),
('spell_proc', 277497),
('spell_proc', 277522),
('spell_proc', 277500),
('spell_proc', 277525),
('spell_proc', 277528),
('spell_proc', 277608),
('spell_proc', 277613),
('spell_proc', 277721),
('spell_proc', 277938),
('spell_proc', 277937),
('spell_proc', 278226),
('spell_proc', 278251),
('spell_proc', 281330),
('spell_proc', 281369),
('spell_proc', 281591),
('spell_proc', 281719),
('spell_proc', 282081),
('spell_proc', 282356),
('spell_proc', 282983),
('spell_proc', 283192),
('spell_proc', 283193),
('spell_proc', 283209),
('spell_proc', 1583876),
('spell_bonus_data', 277848),
('spell_bonus_data', 278227),
('spell_bonus_data', 281370),
('spell_bonus_data', 282987),
('spell_threat', 278227);
DELETE FROM `spell_proc` WHERE `SpellId` IN (277496, 277497, 277522, 277500, 277525, 277528, 277608, 277613, 277721, 277938, 277937, 278226, 278251, 281330, 281369, 281591, 281719, 282081, 282356, 282983, 283192, 283193, 283209, 1583876);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(277496, 16, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(277497, 0, 9, 0x0, 0x800000, 0x0, 0x100, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 2),
(277522, 16, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(277500, 0, 9, 0x71a00, 0x80820001, 0x4093c1, 0x15550, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(277525, 0, 9, 0x0, 0x0, 0x0, 0x140, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(277528, 0, 3, 0x8, 0x0, 0x0, 0x10000, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(277608, 0, 11, 0x0, 0x10, 0x0, 0x10, 0x7, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(277613, 0, 8, 0x0, 0x40000, 0x0, 0x15510, 0x7, 0x4, 0x0, 0x4, 0, 0, 100, 0, 1),
(277721, 0, 6, 0x10000000, 0x0, 0x0, 0x15400, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(277938, 32, 0, 0x0, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x0, 0, 0, 0, 0, 0),
(277937, 0, 8, 0x2600010e, 0x0, 0x0, 0x110, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(278226, 0, 4, 0x20000080, 0x0, 0x0, 0x110, 0x1, 0x2, 0x0, 0x2, 0, 0, 0, 0, 0),
(278251, 0, 3, 0x20000000, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x8, 0, 0, 100, 0, 1),
(281330, 0, 11, 0x80000000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 1, 0, 0, 0, 0),
(281369, 4, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 8000, 0),
(281591, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(281719, 0, 0, 0x0, 0x0, 0x0, 0x15400, 0x7, 0x1, 0x0, 0x0, 0, 0, 100, 0, 1),
(282081, 0, 7, 0x4, 0x0, 0x0, 0x15400, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(282356, 0, 3, 0x1000, 0x0, 0x0, 0x15400, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(282983, 0, 10, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(283192, 0, 0, 0x0, 0x0, 0x0, 0x15550, 0x0, 0x3, 0x0, 0x2, 0, 0, 0, 0, 0),
(283193, 0, 11, 0x100, 0x0, 0x0, 0x15510, 0x7, 0x2, 0x0, 0x8, 0, 0, 100, 0, 1),
(283209, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(1583876, 0, 0, 0x0, 0x0, 0x0, 0x14, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0);
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (277515, 278343, 281591, 283192, 283209, 1583876);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`, `chance_per_combo`,
    `comment`) VALUES
(277515, 0, 200, 'cast', 0, '2643 14288 14289 14290 25294 27021 49047 49048 882643 882644 882645 882646 882647 882648 882649 1102643 1114288 1114289 1114290 1125294 1127021 1149047 1149048', 100, 0, '277516', '', '', '277516', '', 0, 0, 'WCME: Magical Ammunition: Multi-Shot (and Focused Burst) uses up the stacks'),
(278343, 1, 200, 'direct_heal', 0, '635 639 647 1026 1042 3472 10328 10329 25292 27135 27136 48781 48782 1100635 1100639 1100647 1101026 1101042 1103472 1110328 1110329 1125292 1127135 1127136 1148781 1148782', 100, 0, '', '', '', '', '278348', 0, 0, 'WCME: Boundless Salvation: Holy Light takes 5 sec more off Tyrs Deliverance (second effect, added in file 247)'),
(281591, 0, 200, 'hit', 0, '53227 61387 61388 61390 61391 1153227 1161387 1161388 1161390 1161391', 100, 0, '', '', '', '', '281592', 0, 0, 'WCME: Turning Tides: each enemy hit by Typhoon adds 4 sec to your Riptide'),
(283192, 0, 200, 'critical_heal', 0, '331 332 547 913 939 959 5185 5186 5187 5188 5189 6778 8004 8005 8008 8010 8903 8936 8938 8939 8940 8941 9750 9758 9856 9857 9858 9888 9889 10395 10396 10466 10467 10468 25297 25357 25391 25396 25420 26978 26979 26980 48377 48378 48442 48443 49272 49273 49275 49276 1100331 1100332 1100547 1100913 1100939 1100959 1105185 1105186 1105187 1105188 1105189 1106778 1108004 1108005 1108008 1108010 1108903 1108936 1108938 1108939 1108940 1108941 1109750 1109758 1109856 1109857 1109858 1109888 1109889 1110395 1110396 1110466 1110467 1110468 1125297 1125357 1125391 1125396 1125420 1126978 1126979 1126980 1148377 1148378 1148442 1148443 1149272 1149273 1149275 1149276', 100, 0, '', '', '', '', '283193', 0, 0, 'WCME: Transcendental Embrace: critical Healing Wave, Lesser Healing Wave, Regrowth or Healing Touch'),
(283209, 0, 200, 'critical_damage', 0, '', 100, 1000, '5487 9634 1105487 1109634', '', '', '', '', 0, 0, 'WCME: One with the Forest: melee ability crit in Bear Form extends Barkskin, once per sec'),
(283209, 0, 201, 'auto_attack', 0, '', 100, 1000, '5487 9634 1105487 1109634', '', '', '', '', 0, 0, 'WCME: One with the Forest: melee auto attack crit in Bear Form extends Barkskin, once per sec'),
(1583876, 0, 200, 'critical_damage', 0, '', 100, 1000, '5487 9634 1105487 1109634', '', '', '', '', 0, 0, 'WCME: One with the Forest (copy 1583876): melee ability crit in Bear Form extends Barkskin, once per sec'),
(1583876, 0, 201, 'auto_attack', 0, '', 100, 1000, '5487 9634 1105487 1109634', '', '', '', '', 0, 0, 'WCME: One with the Forest (copy 1583876): melee auto attack crit in Bear Form extends Barkskin, once per sec');
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 277847 AND `rule` = 1;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`,
    `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(277847, 1, '14251 274269 274304 274305 274306 274307 274308 274309 274310 274311 274312 274313 274314 274514 274533 274534 274535 274536 274537 274538 274539 274540 274541 274542 274543 277580 284128 903000 903001 903002 903003 903004 903005 903006 903007 903008 903009 903010 903011 903012 903013 903014 903015 903016 903017 903018 903019 903020 903021 903022 903023 903024 903025 903026 903027 903028 903029 903030 903031 903032 903033 903034 903035 903036 903037 903038 903039 903040 903041 903042 903043 903044 903045 903046 903047 903048 903049 903050 903051 903052 903053 903054 903055 903056 903057 903058 903059 907894 907895 907896 907897 907898 907899 907900 907901 907902 907903 907904 907905 910420 910440 910460 910480 910500 910520 913342 913343 913344 913345 913346 913347 913348 913349 913350 913351 913352 913353 913354 913355 913356 913357 913358 913359 913360 913361 913362 913363 913364 913365 913366 913367 913368 913369 913370 913371 913372 913373 913374 913375 913376 913377 913378 913379 913380 913381 913382 913383 913384 913385 913386 913387 913388 913389 913390 913391 913392 913393 913394 913395 913396 913397 913398 913399 913400 913401 913402 913403 913404 913405 913406 913407 913408 913409 913410 913411 913412 913413 978305 978569 978617 978908 978909 978910 978911 978912 978913 978914 978915 978916 978917 978918 978959 978960 978961 978962 978963 978964 978965 978966 978967 978968 978969 979081 979657 984683 1114251 1464251 1573260 1573603 1579429 1586518', 0, '', '', 100, 0, 'cast_target', '277848 277849', 0, 'WCME: Shadow Blades: more combo point attacks (Thrust, Eclipse Strike, the Strike and pierce families, Riposte and others)');
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 277938 AND `spell_effect` = 277937;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(277938, 277937, 2, 'WCME: Voidblade carries its Voidcut chance (277937) while it is on the character');
DELETE FROM `spell_bonus_data` WHERE `entry` IN (277848, 278227, 281370, 282987);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(277848, 0.3, 0, 0.195, 0, 'WCME: Shadow Blades extra hit (tooltip: 30% spell power, 19.5% attack power)'),
(278227, 0.2, 0, 0.2, 0, 'WCME: Thunderburst bolt (tooltip: 20% of spell power plus attack power)'),
(281370, 0.0812, 0, 0.125, 0, 'WCME: Boomer explosion (tooltip: 8.12% spell power, 12.5% attack power)'),
(282987, 0.091, 0, 0.091, 0, 'WCME: Hammer from the Heavens (tooltip: 9.1% spell power, 9.1% attack power)');
DELETE FROM `spell_threat` WHERE `entry` IN (278227);
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES
(278227, 0, 1.5, 0);
