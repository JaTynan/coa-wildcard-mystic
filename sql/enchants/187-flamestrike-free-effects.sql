-- Flamestrike gave everyone three enchant effects for free (found by the ability audit of 29 Nov 2026,
-- docs/audits/2026-11-29-example-builds-core-25.md). In the spell data every rank of Flamestrike (2120 and its ranks)
-- and of Flameburst (283012-283020) casts a hook spell (283010) that in turn casts, with no condition at all:
--   283021  a speed area for allies        (belongs to the Fire Walk With Me enchants 952120 and 283296)
--   271203  a heal over time for allies    (belongs to Flames of the Apostate, the buff of enchant 271210, and to
--   271193  a damage shield for allies      its other version 1568421)
-- Ascension's own server decided who got each; that code is gone, so here every Flamestrike did all three: damage,
-- healing, a shield and a speed boost with no enchant or talent.
--
-- The fix needs no build: the core checks the `conditions` table before any spell is cast (Spell::CheckCast), so each
-- of the three is allowed only when the caster holds the aura it belongs to. A spell that fails its condition here is
-- simply not cast; Flamestrike's own damage is untouched.
--
-- Assumptions: the heal and the shield are tied to holding the Flames of the Apostate buff at any number of stacks
-- (its description ties them to full stacks; `conditions` cannot count stacks). Fire Walk With Me 1584166 keeps its
-- own +40% field (patch mystic-enchants-scripts) and is not given the +50% one.
-- Not tested in game: unverified until tested. Test: a character with none of these enchants casts Flamestrike beside
-- an ally: no speed, heal or shield on the ally. With .aura 283296: the speed area is back.
--
-- Safe to run again: 000-reset removes every `conditions` row whose Comment starts with WCME.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` IN (283021, 271203, 271193);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
  `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
  `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
-- 17 = a spell's cast condition; 1 = the caster has this aura (value 1) with this effect (value 2). Rows of one
-- spell with different ElseGroup numbers are alternatives: either is enough.
(17, 0, 283021, 0, 0, 1, 0, 283296, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike speed area only with Fire Walk With Me 283296'),
(17, 0, 283021, 0, 1, 1, 0, 952120, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike speed area only with Fire Walk With Me 952120'),
(17, 0, 271203, 0, 0, 1, 0, 271206, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike heal over time only with Flames of the Apostate 271206'),
(17, 0, 271203, 0, 1, 1, 0, 1568421, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike heal over time only with Flames of the Apostate 1568421'),
(17, 0, 271193, 0, 0, 1, 0, 271206, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike shield only with Flames of the Apostate 271206'),
(17, 0, 271193, 0, 1, 1, 0, 1568421, 0, 0, 0, 0, 0, '', 'WCME: Flamestrike shield only with Flames of the Apostate 1568421');
