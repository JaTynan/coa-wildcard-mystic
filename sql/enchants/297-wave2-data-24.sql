-- Fix wave 2, data batch 24 (10 Dec 2026): data fixes for 25 talents and abilities the audit found broken or half working (the next
-- DATA-MODIFIER entries). Data only: every table here is read at server start (no build). Nearly all fixes are rebuilt spell rows
-- (file 298); this file holds the proc row, the aura link and the companion row. Sources: each spell's own tooltip and data in our
-- client spell data (Spell.dbc) and the core's code and migrations; the triage notes were only a start.
--  1. Sleight of Hand (40740): rank 1 cuts crit taken by 2% (file 298). The CoA copy and the enchant copies follow their own text.
--  2. Heightened Senses (40741): rank 2 cuts all damage taken by 4%, as its own text says (file 298); rank 1 keeps the hit-chance cut.
--  3. Arcane Empowerment (40761): the party and raid damage part is a raid area aura (1, 2, 3%); the CoA copies already had it.
--  4. Mind Mastery (40762): no change. The Brilliance Aura lengthening is 2, 4, 6 seconds by rank and the text says the same; the
--     Timeshift spell the mask also reaches is not obtainable.
--  5. Pure of Heart (40775): poisons are shortened too (file 298).
--  6. Shadow Embrace (40793): debuff ranks 2-5 now raise periodic damage (file 298), and the proc row takes any Shadow spell that
--     deals direct damage, not only Shadow Bolt and Haunt. The heal-cut links exist in the core already (stock and CoA). NOT done:
--     Drain Life and Drain Soul ticks applying the debuff (code list).
--  7. Surge of Light (40796): the proc casts the buff (file 298); the buff costs no mana and a held helper (1190080) stops crits.
--  8. Empowered Healing (40797): rank 1 includes Binding Heal (file 298).
--  9. Pain Suppression (40803): dispel resistance 60% (file 298).
-- 10. Shadow Power (40805): ranks 1-4 crit damage about 180, 185, 190, 195 percent (file 298); rank 5 stays (201%).
-- 11. Wrath of Cenarius (40812): rank 1 gives Wrath its bonus (file 298).
-- 12. Tree of Life (40817): the always-on cost cut (5420) is empty, so the form's own passive gives the 20% in form only (file 298).
-- 13. Master Marksman (40832): the cost cut includes Kill Shot (file 298).
-- 14. Silencing Shot (40833): 75% weapon damage, and non-player casts are interrupted for 3 seconds (files 298; helper 1190081).
-- 15. Backlash (40842): Incinerate is sped up and uses the buff (file 298).
-- 16. Improved Slice and Dice (40852): rank 2 ranged haste equals its melee haste (file 298).
-- 17. Backdraft (40893): Beam of Hatred and the other named channels get the cast time cut (file 298). Gap: they do not use up a
--     charge (the core's consumer row lists warlock masks only), so they keep the cut for the buff's 15 s.
-- 18. Grace (40903): the buff raises healing received from the priest (file 298).
-- 19. Psychic Horror (40910): NOT done. The always-hit attribute would also skip immunities (Divine Shield, Ice Block, reflect), so
--     the "cannot miss" clause is left for a later helper or code.
-- 20. Owlkin Frenzy (40915): Starsurge and Hypnosis keep their cast (file 298).
-- 21. Improved Tree of Life (40932): armour and healing power only in Tree of Life form (file 298).
-- 22. Blood Spatter (40953): Crimson Tempest's bleed gets the bonus (file 298).
-- 23. Improved Steady Shot (40973): Chimera Shot's cost is cut too (file 298).
-- 24. Aspect Mastery (40978): no change. The core removes Aspect of the Viper's healing penalty altogether (SpellInfoCorrections),
--     so there is nothing to cut; the damage part already works.
-- 25. Sniper Training (40983): the stand-still damage bonus reaches Black Arrow (file 298).
-- Safe to run again: 000-reset removes every owned spell_proc row, every WCME: link and every companion row. The core's own Shadow
-- Embrace proc row (-32385) is replaced and restored by 000-reset. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', -32385);

DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME:%' AND `spell_trigger` IN (33151);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(33151, 1190080, 2, 'WCME: Surge of Light: the buffed Smite or Flash Heal cannot crit');

DELETE FROM `spell_proc` WHERE `SpellId` IN (-32385);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(-32385, 32, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);
