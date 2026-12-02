-- Flamestrike gave everyone enchant effects for free (found by the ability audit of 29 Nov 2026,
-- docs/audits/2026-11-29-example-builds-core-25.md; corrected after the independent check of this file).
--
-- In the spell data, Flamestrike and Flameburst cast extra spells with no condition at all:
--   the stock ranks (2120 and its ranks, Flameburst 283012-283020, and the core's racial Felfire Barrage 15001194)
--   cast a hook (283010) that casts
--     283021  a +50% speed area for allies      (Fire Walk With Me, enchants 952120 and 283296)
--     271203  a heal over time for allies       (Cleansing Flames of the Apostate, enchant 271210, and its buff 271206)
--     271193  a damage shield for allies        (the buff 271206, Flames of the Apostate)
--   the other versions (Flamestrike 902120 and its ranks, 972120, 991473, Lesser Flamestrike 402120 and its ranks,
--   and the Scorched Ground fields 411160 and 411161) cast
--     411155  the same +50% speed area          (Fire Walk With Me 952120 and 283296)
--   and the Hero versions (Flamestrike 1102120 and its ranks, which the custom-race trainer teaches, and Flameburst
--   1583334-1583342) cast
--     1584167 a +40% speed area                 (Fire Walk With Me 1584166)
-- Ascension's own server decided who got each; that code is gone, so here every cast did all of it: damage, healing,
-- a shield and a speed boost with no enchant or talent.
--
-- The fix needs no build: the core checks the `conditions` table before any spell is cast (Spell::CheckCast, also for
-- a spell another spell triggers), so each of the five is cast only when the caster holds an aura it belongs to. One
-- that fails its condition is simply not cast, with no error shown; the damage of Flamestrike itself is untouched.
-- Our own Fire Walk With Me hook (patch mystic-enchants-scripts) casts 411155 and 1584167 for holders of those
-- enchants, who pass the condition.
--
-- Assumptions and known limits:
-- - The shield needs the Flames of the Apostate buff at any number of stacks (its description says full stacks;
--   `conditions` cannot count stacks). The heal over time is allowed with the enchant alone or with the buff.
-- - The other Flames of the Apostate (1568421) gets neither: its description gives Flamestrike no shield or heal.
-- - Fire Walk With Me 952120 says it does not work with Flameburst; the condition is on the speed area, which cannot
--   tell which spell laid it, so a holder gets it from Flameburst too.
-- Not tested in game: unverified until tested. Test: a character with none of these enchants casts Flamestrike (the
-- stock one, and the Hero one 1102120) beside an ally: no speed, heal or shield on the ally. With .aura 283296 the
-- speed area is back; with .aura 271210 the heal over time is back.
--
-- Safe to run again: 000-reset removes every `conditions` row whose Comment starts with WCME.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `Comment` LIKE 'WCME:%'
  AND `SourceEntry` IN (283021, 271203, 271193, 411155, 1584167);
-- 17 = a spell's cast condition; 1 = the caster has this aura (value 1) with this effect (value 2). Rows of one
-- spell with different ElseGroup numbers are alternatives: any one is enough.
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
  `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
  `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 283021, 0, 0, 1, 0, 283296, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike +50% speed area only with Fire Walk With Me 283296'),
(17, 0, 283021, 0, 1, 1, 0, 952120, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike +50% speed area only with Fire Walk With Me 952120'),
(17, 0, 411155, 0, 0, 1, 0, 283296, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike +50% speed area only with Fire Walk With Me 283296'),
(17, 0, 411155, 0, 1, 1, 0, 952120, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike +50% speed area only with Fire Walk With Me 952120'),
(17, 0, 1584167, 0, 0, 1, 0, 1584166, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike +40% speed area only with Fire Walk With Me 1584166'),
(17, 0, 271203, 0, 0, 1, 0, 271210, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike heal over time only with Cleansing Flames of the Apostate 271210'),
(17, 0, 271203, 0, 1, 1, 0, 271206, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike heal over time only with Flames of the Apostate 271206'),
(17, 0, 271193, 0, 0, 1, 0, 271206, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike shield only with Flames of the Apostate 271206');
