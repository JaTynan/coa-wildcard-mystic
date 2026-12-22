-- Batch 3: broken enchants whose working twin is a redesigned version (its tooltip differs from ours).
-- The WildcardEnchants addon shows the twin's tooltip for these, so the text matches what they do.
-- Review 2026-11-18: Frozen Chaos (980673) and Compound Power (979740) no longer link their twins (275614, 275317): our
-- scripts do their own text in full, and the twins' core rules doubled it (two more combo points; Frozen Chaos back to 4
-- charges on every crit, since re-applying an aura with charges resets them).
-- Precision Impact (1180200) no longer links twin 290200 either: the core's bonus table does this enchant's own two
-- damage bonuses, and the twin is a different effect (a 20% chance to reset Meteor) the text never mentions.
-- Shadow Siphon (852174) no longer links twin 1180660: the core teaches its own spell (Shadow Siphon 913222, a Death
-- Strike that heals 5% per disease), which it now scripts, so players had both. Frost Shot (851989) no longer links twin
-- 982145 (22 Dec 2026): it teaches its own Frost Shot (903060), which works. Cauterize (850093) and Hammerstorm (852412)
-- have the same double, but their own spells still need code; their links go once that is done.
-- Fix wave 2 (4 Dec 2026): Primal Frenzy (283541) no longer links twin 1584951 (armour penetration, a text its own tooltip
-- does not have); file 234 limits its own Rip and Rake buff chance instead.
-- Review batch 24 (17 Dec 2026): Frugal Disposition (282093, 81513) no longer links twin 1581956 (Healing Wave too, half
-- the overheal, no crit): patch 55 does each copy's own text (file 343).
-- Batch 15 finish (17 Dec 2026): Desperation (81503) no longer links twin 1581832 (healing taken and damage on low-health
-- targets, a text its own tooltip does not have); patch 55 does its own Bloodthirst bonus by missing health.
-- Review batch 27 (18 Dec 2026): Pack Alpha (281402, 81139) no longer links twin 1579878 (Feral Spirit cooldown only,
-- CoA Feral Spirit only), Nature's Fervor (272282) no longer links twin 1570238 (a Thrash enchant of the same name) and
-- Ice Barrage (272427) no longer links twin 1570523 (two Icicle sources, Icicles that never expire, another damage
-- formula): patch 55 does each one's own text (file 346).
-- Review batch 28 (18 Dec 2026): Thundering Blow (282098, 81515) no longer links twin 1581997 (15 percent, a 5 sec
-- cap): patch 55 does each copy's own text (file 347).
-- Review batch 29 (18 Dec 2026): Relentless Strikes (1358425) no longer links twin 914179 (3 more energy on the
-- talent's trigger, which the enchant alone never uses); it works on its own and rests while the talent is held
-- (file 348).
-- Review batch 30 (18 Dec 2026): En Garde! (277049) no longer links twin 1578501 (a Mocking Blow parry buff); patch 55
-- does its own text with Tactical Mastery's new Stagger (file 349).
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(283140, 1583677, 2, 'WCME: Mass Killing Spree uses twin 1583677 (standard, tooltip 0.69 alike)'),
(118123, 55440, 2, 'WCME: Glyph of Healing Wave uses twin 55440 (scripted, tooltip 0.68 alike)'),
(81455, 282014, 2, 'WCME: Pious Strikes uses twin 282014 (standard, tooltip 0.68 alike)'),
(81145, 1588250, 2, 'WCME: Inferno uses twin 1588250 (scripted, tooltip 0.66 alike)'),
(911166, 283032, 2, 'WCME: Providing for Nature uses twin 283032 (standard, tooltip 0.66 alike)'),
(118033, 54824, 2, 'WCME: Glyph of Swiftmend uses twin 54824 (standard, tooltip 0.62 alike)'),
(81472, 270561, 2, 'WCME: Dominant Word: Shield uses twin 270561 (standard, tooltip 0.51 alike)'),
(979761, 1591090, 2, 'WCME: Focal Point uses twin 1591090 (standard, tooltip 0.47 alike)'),
(282208, 1582341, 2, 'WCME: Armor of Faith uses twin 1582341 (scripted, tooltip 0.46 alike)'),
(81522, 282123, 2, 'WCME: Frost Reserve uses twin 282123 (scripted, tooltip 0.45 alike)'),
(81111, 1579746, 2, 'WCME: Forked Lightning uses twin 1579746 (standard, tooltip 0.45 alike)'),
(281363, 1579746, 2, 'WCME: Forked Lightning uses twin 1579746 (standard, tooltip 0.43 alike)'),
(983228, 1589159, 2, 'WCME: Elemental Equilibrium uses twin 1589159 (scripted, tooltip 0.43 alike)'),
(913976, 1313980, 2, 'WCME: Initiative uses twin 1313980 (standard, tooltip 0.39 alike)'),
(983730, 285387, 2, 'WCME: Spot Weakness uses twin 285387 (standard, tooltip 0.38 alike)'),
(986075, 1590006, 2, 'WCME: Power Loop uses twin 1590006 (standard, tooltip 0.38 alike)'),
(978709, 284000, 2, 'WCME: Master of Arms uses twin 284000 (standard, tooltip 0.36 alike)'),
(1356337, 956333, 2, 'WCME: T.N.T. uses twin 956333 (standard, tooltip 0.35 alike)'),
(276006, 1576167, 2, 'WCME: Clad in Frost uses twin 1576167 (standard, tooltip 0.35 alike)'),
(852412, 984307, 2, 'WCME: Hammerstorm uses twin 984307 (standard, tooltip 0.33 alike)'),
(81497, 270631, 2, 'WCME: Atonement uses twin 270631 (scripted, tooltip 0.33 alike)'),
(274209, 1573136, 2, 'WCME: Dark Surgeon uses twin 1573136 (standard, tooltip 0.28 alike)'),
(954359, 272057, 2, 'WCME: Hydromancer uses twin 272057 (standard, tooltip 0.28 alike)'),
(81258, 270272, 2, 'WCME: Battlemage uses twin 270272 (standard, tooltip 0.23 alike)'),
(977711, 1585375, 2, 'WCME: Unstable Void uses twin 1585375 (standard, tooltip 0.22 alike)'),
(978226, 274526, 2, 'WCME: Knight of the Eclipse uses twin 274526 (standard, tooltip 0.21 alike)'),
(1328332, 911189, 2, 'WCME: Frost Warding uses twin 911189 (standard, tooltip 0.20 alike)'),
(118055, 54845, 2, 'WCME: Glyph of Starfire uses twin 54845 (standard, tooltip 0.19 alike)'),
(1329076, 929074, 2, 'WCME: Master of Elements uses twin 929074 (standard, tooltip 0.18 alike)'),
(1355340, 955339, 2, 'WCME: Torment the Weak uses twin 955339 (standard, tooltip 0.15 alike)'),
(954424, 272101, 2, 'WCME: Templar of Flame uses twin 272101 (standard, tooltip 0.13 alike)'),
(965354, 1585225, 2, 'WCME: Blazing Determination uses twin 1585225 (standard, tooltip 0.12 alike)'),
(916187, 1316206, 2, 'WCME: Restorative Totems uses twin 1316206 (standard, tooltip 0.12 alike)'),
(272816, 1571172, 2, 'WCME: Shadow of Death uses twin 1571172 (scripted, tooltip 0.12 alike)'),
(1318095, 918094, 2, 'WCME: Nightfall uses twin 918094 (standard, tooltip 0.11 alike)'),
(978232, 274814, 2, 'WCME: Wind Rager uses twin 274814 (standard, tooltip 0.07 alike)'),
(913715, 1313852, 2, 'WCME: Dual Wield Specialization uses twin 1313852 (standard, tooltip 0.07 alike)'),
-- Overflow: this link serves servers older than review batch 89; from then on patch 55 passes over it and does its own text.
(273415, 1571951, 2, 'WCME: Overflow uses twin 1571951 (standard, tooltip 0.06 alike)'),
(914156, 1314161, 2, 'WCME: Ruthlessness uses twin 1314161 (standard, tooltip 0.05 alike)'),
(84379, 1582341, 2, 'WCME: Armor of Faith uses twin 1582341 (scripted, tooltip 0.04 alike)'),
(965294, 1570523, 2, 'WCME: Ice Barrage uses twin 1570523 (scripted, tooltip 0.03 alike)'),
(283770, 1585634, 2, 'WCME: Critical Cycles uses twin 1585634 (scripted, tooltip 0.03 alike)'),
(284205, 979135, 2, 'WCME: Freezing Blood uses twin 979135 (standard, tooltip 0.02 alike)'),
(86576, 271313, 2, 'WCME: Cryotherapist uses twin 271313 (scripted, tooltip 0.02 alike)'),
(977782, 1585634, 2, 'WCME: Critical Cycles uses twin 1585634 (scripted, tooltip 0.02 alike)'),
(850093, 1181410, 2, 'WCME: Cauterize uses twin 1181410 (standard, tooltip 0.00 alike)');
