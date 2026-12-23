-- Ability review batch 140 (25 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 140, group A (25 Dec 2026): Track Hidden to Arcane Focus (Hunter, Mage). Paraphrased; no tooltip
-- text.
-- 1. Arcane Concentration (40340; 11213, 12574, 12575; CoA 1111213, 1112574, 1112575; Mystic Enchant 1312577): the
--    stock ranks counted mage spells only; any magic damage counts now. The CoA ranks count healing too. Their
--    Clearcasting (12536, 1112536) was never used up, so everything was free for 15 seconds; one spell uses it now. The
--    Mystic Enchant had no proc row: spells that do no damage set it off too. Damage only now.
-- 2. Wing Clip (40154; 2974, CoA 1102974): the CoA copy only slows; its hit needs a Savagery enchant. Hip Fire,
--    Slow to Down and Cruel Play (982018, 982019, 982061) did nothing.
-- 3. Arcane Focus (41898): the hit chance of CoA rank 3 and of the Mystic Enchant (1112840, 1312840) aimed at an enemy,
--    so the whole passive failed.
-- 4. Amplify Magic (40076), Arcane Focus (stock: penetration follows your level at once), Wyvern Sting (40614; CoA ranks
--    have no 6 second limit on players): in patches/55-talent-fixes.ps1 only.
-- 5. Arcane Barrage (40857). Glyph of Arcane Barrage and Resonant Barrage (63092, 118700, 1572875) knew one version of
--    the spell; Arcane Motes (81389) and Slow Barrage (982038) did nothing. Resonant Barrage's buff was never used up
--    and had no Spellsteal part. Divine Barrage uses the modifiers of Arcane Barrage and counts for these too. So do Temporal
--    and Divine Blast (Arcane Blast) and Divine and Shadow Missiles (Arcane Missiles) for Arcane Motes, Divine Prophet and
--    Power Overwhelming (81389, 281905, 275432, 1585102).
-- 6. Arcane Explosion (40092). Arcane Cascade (1181140): nothing set off its Arcane Charge, and Temporal and Divine Blast did
--    not place one.
-- 7. Fiery, Arctic and Arcane Power Well (1582821, 1582863, 1582905) and Stay Frosty (1583513) knew the CoA mage spells
--    only. Every damaging cast of the school counts now, one roll per cast. The free cast (1582822, 1582864, 1582906) was
--    never used up: everything of the other schools was free for 10 seconds. Stay Frosty's stacks helped the CoA Fingers of
--    Frost alone and never went away; Deep Freeze gives a charge of it with the build.
-- 8. Omen of Clarity: the stock Clearcasting (16870) is right (file 296). The CoA one (1116870) covers Starsurge, Sunburst,
--    Feral Frenzy, Efflorescence and Astral Plasma too, and those did not use it up.
-- Infused Arcane Shot's Clearcasting (1586519) gets its row in file 457 (group 137B); only the script is bound here.
-- Track Hidden (40235), Track Humanoids (40234), Track Undead (41131): no change needed here.
-- Live at the next start: all rows here. With the build: a spell already being cast when Clearcasting comes no
-- longer uses it up, and the CoA Clearcasting leaves energy and rage costs alone; Wing Clip's half of 2; 4; the
-- glyphs restore from missing instead of maximum mana; Spell Slinger (270804) goes off; Resonant Barrage's extra
-- Arcane Blast stack; Arcane Charge spreading. Until then the six new script names below are only reported as
-- unknown and change nothing.
-- Safe to run again: 000-reset removes the owned rows and the WCME: rules and puts back the core's rows; this file
-- deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 1112840), ('spell_dbc', 1312840),
    ('spell_proc', -11213), ('spell_proc', -1111213), ('spell_proc', 1111213), ('spell_proc', 1112574),
    ('spell_proc', 1112575), ('spell_proc', 1312577), ('spell_proc', 12536), ('spell_proc', 1112536), ('spell_proc', 81389),
    ('spell_proc', 1572846), ('core_script', 81389),
    ('spell_proc', 1582822), ('spell_proc', 1582864), ('spell_proc', 1582906), ('spell_proc', 1116870);

-- 3: the whole client rows; only the target of the first effect differs.
DELETE FROM `spell_dbc` WHERE `ID` IN (1112840, 1312840);
INSERT INTO `spell_dbc` VALUES
(1112840, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 2, -4, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 333, 72, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 1, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 52, 0, 50, 'Arcane Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1312840, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 45, 45, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 2, -4, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 333, 72, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 1, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 52, 0, 50, 'Arcane Focus', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 1, 5 and 6: who sets off what. -11213 covers the three stock ranks; the CoA ranks are listed one by one.
DELETE FROM `spell_proc` WHERE `SpellId` IN (
    -11213, -1111213, 1111213, 1112574, 1112575, 1312577, 12536, 1112536, 81389, 1572846,
    1582822, 1582864, 1582906, 1116870);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-11213, 126, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(1111213, 0, 0, 0, 0, 0, 81920, 3, 2, 0, 0, 0, 0, 0, 0, 0),
(1112574, 0, 0, 0, 0, 0, 81920, 3, 2, 0, 0, 0, 0, 0, 0, 0),
(1112575, 0, 0, 0, 0, 0, 81920, 3, 2, 0, 0, 0, 0, 0, 0, 0),
(1312577, 0, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0),
(12536, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 0),
(1112536, 126, 0, 0, 0, 0, 0, 0, 1, 0, 4, 0, 0, 0, 0, 0),
(81389, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(1572846, 0, 3, 536870912, 16, 0, 65536, 0, 2, 0, 0, 2, 0, 100, 0, 1),
(1582822, 123, 0, 0, 0, 0, 87376, 0, 1, 0, 4, 0, 0, 100, 0, 1),
(1582864, 111, 0, 0, 0, 0, 87376, 0, 1, 0, 4, 0, 0, 100, 0, 1),
(1582906, 63, 0, 0, 0, 0, 87376, 0, 1, 0, 4, 0, 0, 100, 0, 1),
(1116870, 0, 7, 14924799, 126879699, 340526080, 87376, 0, 1, 0, 12, 0, 0, 100, 0, 1);

DELETE FROM `spell_script_names` WHERE `spell_id` = 81389 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
DELETE FROM `spell_script_names` WHERE `ScriptName` LIKE 'spell\_wcme\_b140a\_%';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81389, 'spell_ascension_mystic_enchant_proc'),
(1102974, 'spell_wcme_b140a_wing_clip'),
(1155383, 'spell_wcme_b140a_missing_mana'),
(1181141, 'spell_wcme_b140a_arcane_charge'),
(1572846, 'spell_wcme_b140a_resonant_barrage'),
(1582822, 'spell_wcme_b140a_free_cast'),
(1582864, 'spell_wcme_b140a_free_cast'),
(1582906, 'spell_wcme_b140a_free_cast'),
(1586519, 'spell_wcme_b140a_free_cast'),
(1583513, 'spell_wcme_b140a_stay_frosty');

-- 7: only casts that deal damage count (the check of the Stay Frosty talent, in patch 55 since batch 90).
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b90b_stay_frosty' AND
    `spell_id` IN (1582821, 1582863, 1582905, 1583513);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1582821, 'spell_wcme_b90b_stay_frosty'),
(1582863, 'spell_wcme_b90b_stay_frosty'),
(1582905, 'spell_wcme_b90b_stay_frosty'),
(1583513, 'spell_wcme_b90b_stay_frosty');

-- 7: the core's own rule rolled once per target hit and knew the CoA mage spells alone. It counts casts now, and rule 240
-- counts the casts of every other damaging spell. 000-reset puts the core's rule back.
UPDATE `coa_mystic_enchant_proc` SET `event` = 'cast', `trigger_spells` = CASE `enchant_spell` WHEN 1582821 THEN '1582822'
    WHEN 1582863 THEN '1582864' WHEN 1582905 THEN '1582906' ELSE '1583514' END
    WHERE `enchant_spell` IN (1582821, 1582863, 1582905, 1583513) AND `effect` = 0 AND `rule` = 0;
DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 240 AND `effect` = 0 AND
    `enchant_spell` IN (1582821, 1582863, 1582905, 1583513);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1582821, 0, 240, 'cast', 4, '', 100, 0, '', '', '', '', '1582822', 0, 0,
    'WCME: Fiery Power Well: every damaging Fire spell'),
(1582863, 0, 240, 'cast', 16, '', 100, 0, '', '', '', '', '1582864', 0, 0,
    'WCME: Arctic Power Well: every damaging Frost spell'),
(1582905, 0, 240, 'cast', 64, '', 100, 0, '', '', '', '', '1582906', 0, 0,
    'WCME: Arcane Power Well: every damaging Arcane spell'),
(1583513, 0, 240, 'cast', 126, '', 100, 0, '', '', '', '', '1583514', 0, 0,
    'WCME: Stay Frosty: every damaging spell');

-- 7: Stay Frosty's stacks raise the chance of the stock talent (and its Mystic Enchant) too, and go when it triggers.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 997080 AND 997082;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(997080, 1583514, 44543),
(997081, 1583514, 44545),
(997082, 1583514, 944543);
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (74396, 1144544) AND `spell_effect` = -1583514;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(74396, -1583514, 0, 'WCME: Stay Frosty (enchant) is used up when Fingers of Frost triggers'),
(1144544, -1583514, 0, 'WCME: Stay Frosty (enchant) is used up when the CoA Fingers of Frost triggers');

DELETE FROM `coa_mystic_enchant_proc` WHERE (`rule` = 240 AND `enchant_spell` IN (
    63092, 118700, 1572875, 81389, 281905, 275432, 1585102, 1181140)) OR (`rule` = 241 AND `enchant_spell` = 1181140);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(63092, 0, 240, 'cast', 0, '44425 44495 44496 44780 44781 275465 275467 275468 275469 275470', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Glyph of Arcane Barrage (Rare): the stock ranks and Divine Barrage'),
(118700, 0, 240, 'cast', 0, '1144425 1144780 1144781 275465 275467 275468 275469 275470', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Glyph of Arcane Barrage (Uncommon): the CoA ranks and Divine Barrage'),
(1572875, 0, 240, 'cast', 0, '44425 44495 44496 44780 44781 275465 275467 275468 275469 275470', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Resonant Barrage: the stock ranks and Divine Barrage'),
(81389, 1, 240, 'cast', 0, '5143 5144 5145 5146 8416 8417 10211 10212 25345 27075 38699 38704 42843 42846 1105143 '
    '1105144 1105145 1105146 1108416 1108417 1110211 1110212 1125345 1127075 1138699 1138704 1142843 1142846 44425 '
    '44495 44496 44780 44781 1144425 1144780 1144781 275465 275467 275468 275469 275470 '
    '275434 275435 275436 275437 275438 275439 275440 275441 275442 275443 275444 275445 275446 275796 275805 '
    '275806 275807 275808 275809 275810 275811 275812 275813 275814 275815 275816', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Arcane Motes (Epic 81389): Arcane Missiles, Arcane Barrage and their Divine and Shadow versions'),
(281905, 1, 240, 'cast', 0, '275465 275467 275468 275469 275470 '
    '275434 275435 275436 275437 275438 275439 275440 275441 275442 275443 275444 275445 275446 275796 275805 '
    '275806 275807 275808 275809 275810 275811 275812 275813 275814 275815 275816', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Arcane Motes: Divine Barrage, Divine Missiles and Shadow Missiles'),
(275432, 0, 240, 'damage', 0, '275465 275467 275468 275469 275470 '
    '274026 274042 274043 274052 274053 274054 274055 274056 275433 275471 275472 275473 275474 275475 275476 '
    '275477 930451 930454 930455 930456 930457 '
    '275448 275449 275450 275451 275452 275453 275454 275455 275456 275457 275458 275459 275460 275817 275819 '
    '275820 275821 275822 275823 275824 275825 275826 275827 275828 275829 275830', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Divine Prophet: the spells that use the modifiers of Arcane Barrage, Blast and Missiles'),
(1585102, 0, 240, 'damage', 0, '275465 275467 275468 275469 275470 '
    '274026 274042 274043 274052 274053 274054 274055 274056 275433 275471 275472 275473 275474 275475 275476 '
    '275477 930451 930454 930455 930456 930457 '
    '275448 275449 275450 275451 275452 275453 275454 275455 275456 275457 275458 275459 275460 275817 275819 '
    '275820 275821 275822 275823 275824 275825 275826 275827 275828 275829 275830', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Power Overwhelming: the spells that use the modifiers of Arcane Barrage, Blast and Missiles'),
(1181140, 0, 241, 'hit', 0, '274026 274042 274043 274052 274053 274054 274055 274056 275433 275471 275472 275473 '
    '275474 275475 275476 275477 930451 930454 930455 930456 930457', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Arcane Cascade: Temporal and Divine Blast place the Arcane Charge'),
(1181140, 0, 240, 'direct_damage', 0, '1449 8437 8438 8439 10201 10202 27080 27082 42920 42921 81409 150508 284223 '
    '284233 284234 284235 284236 284237 284238 284239 284240 284241 284697 284698 284699 284700 284701 284702 '
    '284703 284704 284705 284706 377859 401449 408437 408438 408439 410201 410202 427080 427082 442920 442921 '
    '901449 908437 908438 908439 910201 910202 979140 979143 979145 979147 979149 979151 979153 979213 979215 '
    '979217 982546 982547 982548 982549 982550 982551 982552 982553 982554 982555 982623 982624 982625 982626 '
    '982627 982628 982629 982630 982631 982632 992124 992867 1101449 1108437 1108438 1108439 1110201 1110202 '
    '1127080 1127082 1142920 1142921 1397242 1586748 1586758 1586759 1586760 1586761 1586762 1586763 1586764 '
    '1586765 1586766 1587933 1587934 1587935 1587936 1587937 1587938 1587939 1587940 1587941 1587942 1588080 '
    '1588081 1588082 1588083 1588084 1588085 1588086 1588087 1588088 1588089 10008439', 100, 0, '', '1181141', '', '1181141', '1181143', 0, 0,
    'WCME: Arcane Cascade: Arcane Explosion sets off the Arcane Charge');

-- 6: the Arcane Charge restores the mana (1181143) and that sets off its blast (1181144); while Resonant Barrage is up, so
-- is its Spellsteal part (1572847).
DELETE FROM `spell_linked_spell` WHERE (`spell_trigger` = 1181143 AND `spell_effect` = 1181144)
    OR (`spell_trigger` = 1572846 AND `spell_effect` = 1572847);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(1181143, 1181144, 0, 'WCME: Arcane Cascade: the Arcane Charge deals its damage'),
(1572846, 1572847, 2, 'WCME: Resonant Barrage: one more effect for the next Spellsteal');

-- 2 and 5: enchants that raise one ability on a target with another.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `effect` = 0 AND `rule` = 240 AND
    `enchant_spell` IN (982018, 982019, 982038, 982061);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(982018, 0, 240, 'damage', '', 0, 1, '',
    '2974 1102974', '', 0, '', 0, 1, 'WCME: Hip Fire: Aimed Shot on a target with your Wing Clip'),
(982019, 0, 240, 'damage',
    '1495 1496 14269 14270 14271 36916 53339 1101495 1114269 1114270 1114271 1136916 1153339 904480 '
    '904481 904482 904483 904484 904485 904486 904500 904501 904502 904503 904504 904505 904506 904520 '
    '904521 904522 904523 904524 904525 904526 904540 904541 904542 904543 904544 904545 904546 904560 '
    '904561 904562 904563 904564 904565 904566 904580 904581 904582 904583 904584 904585 904586',
    0, 0, '',
    '2974 1102974', '', 0, '', 0, 1, 'WCME: Slow to Down: Mongoose Bite on a target with your Wing Clip'),
(982061, 0, 240, 'damage', '', 0, 1, '',
    '2974 1102974', '', 0, '', 0, 1, 'WCME: Cruel Play: Mutilate on a target with your Wing Clip'),
(982038, 0, 240, 'damage', '', 0, 1, '',
    '120 182 8492 10159 10160 10161 27087 42930 42931 810161 1100120 1108492 1110159 1110160 1110161 1127087 '
    '1142930 1142931 1410661', '', 0, '', 0, 1, 'WCME: Slow Barrage: Arcane Barrage on a target with your Cone of Cold');

-- Part B
-- Ability review batch 140, group B (25 Dec 2026): Arcane Intellect to Dampen Magic (Mage). Paraphrased; no tooltip text.
-- 1. Arcane Stability (40342; 11237, 12463, CoA 1111237, 1112463, 1112464, Mystic Enchant 1316770): the lower mana cost
--    reached the damage spells and Spellsteal only. The class mask now has every flag of the Arcane mage spells (Arcane
--    Intellect, Amplify and Dampen Magic, Blink, Counterspell, Conjure spells, Dispel Curse, Focus Magic, Invisibility, Mage
--    Armor, Mana Shield, Mirror Image, Polymorph, Slow, Slow Fall). Silence in the Library shares Counterspell's flag and
--    uses its modifiers. The enchant's pushback for every Arcane spell needs the build.
-- 2. Arcane Subtlety (40339; 11210, 12592, CoA 1111210, 1112592, Mystic Enchant 1312592): needs the build only.
-- 3. Arcane Power (40347; 12042): Rune of Power (Mystic Enchant 1180009, spell 1180010) says it does not stack with it and
--    did. They share group 2191520 now, strongest first: the rune waits while Arcane Power runs and comes back after it.
--    The higher cost for mana alone needs the build. Power Overwhelming (1585102, buff 1585103) cut the cooldowns of the CoA
--    Arcane Power and Presence of Mind only; the stock ones (12042, 12043) get the same second (helper 1194471).
-- 4. Blink (40122; 1953). The Mystic Enchant Blink (100009) put a tenth of a second of Blink's immunity on you when you
--    equipped it and nothing else; it teaches Blink now. Blink of the Warden (1567110) answered the CoA Blink (1101953) only,
--    which no Hero has, its image was a level 82 boss double without the redirect, and its Arcane Blast charges were the
--    CoA kind. It answers every Blink, gives two stacks of Arcane Blast (36032), and the image (350875) stands where you left
--    for 3 sec and takes the next hostile spell cast on you (1567119 as an owner aura with one charge, the way file 375
--    does it; 1194470 holds the image in place).
-- 5. Conjure Food (40040): the Mystic Enchant Steady Conjure Food (87048) also covered water, mana gems and refreshments.
--    Without a mask the client's own list limits it to both Conjure Food chains.
-- 6. Dampen Magic (40045; 604): the Mystic Enchant Magic Attunement (1312606; CoA 1111247, 1112606) took 2 off the value,
--    which made Dampen Magic stronger but Amplify Magic weaker. As a percentage it adds the same 1 or 2 points to both
--    (5% becomes 7%). Its longer range for Arcane spells also reaches Starburst, Slow Fall, Dispel Curse, Rune of Power
--    and Astral Realm now. The text names no class: Arcane spells of Warlocks, Priests, Druids, Hunters and Shamans get the
--    range too, through 1194472 to 1194476 (one per class, as the game client keeps ranges by class). With the build the
--    server gives it to every Arcane spell itself and those five only tell the client. Until then spells that share a class
--    flag with them (Wrath, Lightning Bolt, Aimed Shot and others) reach 6 yards further too.
--    Use in the Tree of Wrath form needs the build.
-- Arcane Intellect (40094): only its tooltip changes (client patch). Arcane Meditation (40582), Conjure Water (40178) and
-- Counterspell (40135): already right.
-- Live at the next start: the mana cost of 1, the group and Power Overwhelming of 3, 4, 5, and the percentage and range of 6. The rest waits for the build with this version of
-- patches/55-talent-fixes.ps1; until then the image of 4 has no looks of its own (the server logs its script as unknown).
-- Safe to run again: 000-reset removes the owned rows and the WCME: rules; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 11237),
    ('spell_dbc', 12463),
    ('spell_dbc', 87048),
    ('spell_dbc', 1111247),
    ('spell_dbc', 1112606),
    ('spell_dbc', 1312606),
    ('spell_dbc', 1567118),
    ('spell_dbc', 1567119),
    ('spell_dbc', 1194470),
    ('spell_dbc', 1585103), ('spell_dbc', 1194471), ('spell_dbc', 1194472), ('spell_dbc', 1194473),
    ('spell_dbc', 1194474), ('spell_dbc', 1194475), ('spell_dbc', 1194476);

-- 1, 3, 4, 5 and 6: whole client rows with only the named changes; 1194470 to 1194476 are server only helpers.
DELETE FROM `spell_dbc` WHERE `ID` IN (11237, 12463, 87048, 1111247, 1112606, 1312606, 1567118, 1567119, 1194470,
    1585103, 1194471, 1194472, 1194473, 1194474, 1194475, 1194476);
INSERT INTO `spell_dbc` VALUES
(1585103, 0, 0, 0, 0, 1056, 0, 196608, 128, 0, 64, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 80, 80, 80, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 165, 165, 64, 1, 1, 1, 0.0, 0.0, 0.0, -1001, -1001, -1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1112042, 1112043, 0, 0, 0, 0, 0, 0, 1194471, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2281, 0, 0, 'Power Overwhelming CDR', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194471, 0, 0, 0, 0, 1056, 0, 196608, 128, 0, 64, 2147483648, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 80, 80, 80, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 165, 165, 0, 1, 1, 0, 0.0, 0.0, 0.0, -1001, -1001, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 12042, 12043, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2281, 0, 0, 'Power Overwhelming', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 64, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194472, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 131072, 131072, 0, 0, 0, 0, 0, 0, 0, 0, 263, 0, 0, 'Magic Attunement', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194473, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 64, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 263, 0, 0, 'Magic Attunement', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194474, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 7, 4194304, 524288, 0, 0, 0, 0, 0, 0, 0, 0, 263, 0, 0, 'Magic Attunement', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194475, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 211968, 8421377, 0, 0, 0, 0, 0, 0, 0, 0, 0, 263, 0, 0, 'Magic Attunement', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194476, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 8192, 0, 0, 0, 0, 0, 0, 0, 0, 0, 263, 0, 0, 'Magic Attunement', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(11237, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 34, -4, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 149, 108, 333, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 4045536256, 2392080, 352321536, 0, 0, 0, 0, 0, 225, 0, 50, 'Arcane Stability', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(12463, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, 69, -7, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 149, 108, 333, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 4045536256, 2392080, 352321536, 0, 0, 0, 0, 0, 225, 0, 50, 'Arcane Stability', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 1.0, 0, 0),
(87048, 0, 0, 0, 2147484112, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 49, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1437, 0, 0, 'Steady Conjure Food', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1111247, 0, 0, 0, 262352, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 19, 2, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 8, 5, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 8192, 0, 0, 2703260672, 25198608, 24117248, 0, 0, 0, 0, 0, 263, 0, 50, 'Magic Attunement', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1112606, 0, 0, 0, 262352, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 39, 5, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 8, 5, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 8192, 0, 0, 2703260672, 25198608, 24117248, 0, 0, 0, 0, 0, 263, 0, 50, 'Magic Attunement', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1312606, 0, 0, 0, 262352, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 45, 45, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 39, 5, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 8, 5, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 8192, 0, 0, 2703260672, 25198608, 24117248, 0, 0, 0, 0, 0, 263, 0, 50, 'Magic Attunement', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1567118, 0, 0, 0, 384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 0, 0, 20, 20, 27, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 64, 64, 28, 0, 1, 0, 0.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 1, 1, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 350875, 0, 0, 61, 36032, 36032, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 62796, 0, 0, 'Blink of the Warden', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1567119, 0, 0, 0, 0, 0, 0, 67108864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 1, 0, 0, 0, 21, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 143, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 23, 0, 0, 96, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 62796, 0, 0, 'Spell Redirection', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1194470, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -1, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 26, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 62796, 0, 0, 'Blink of the Warden', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 3: Arcane Power and Rune of Power.
DELETE FROM `spell_group` WHERE `id` = 2191520;
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 2191520;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(2191520, 4, 'WCME: Arcane Power and Rune of Power');
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(2191520, 12042), (2191520, 1112042), (2191520, 1180010);

-- 6: Magic Attunement's range for the other classes' Arcane spells: up while the enchant is.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 1312606 AND `spell_effect` BETWEEN 1194472 AND 1194476;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(1312606, 1194472, 2, 'WCME: Magic Attunement: range of Arcane Warlock spells'),
(1312606, 1194473, 2, 'WCME: Magic Attunement: range of Arcane Priest spells'),
(1312606, 1194474, 2, 'WCME: Magic Attunement: range of Arcane Druid spells'),
(1312606, 1194475, 2, 'WCME: Magic Attunement: range of Arcane Hunter spells'),
(1312606, 1194476, 2, 'WCME: Magic Attunement: range of Arcane Shaman spells');

-- 4: the Mystic Enchant Blink teaches Blink.
DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 100009;
INSERT INTO `wcme_enchant_teach` (`enchant_spell`, `taught_spell`, `comment`) VALUES
(100009, 1953, 'Blink teaches Blink');

-- 4: Blink of the Warden after every Blink.
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 1567110 AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(1567110, 0, 200, 'cast', 0, '1953 92426 100009 275204 282949 688600 688601 688602 688603 760216 978728 1574803 1583151 '
    '2110216', 100, 0, '', '', '', '', '', 0, 0, 'WCME: Blink of the Warden: every Blink (core rule 0/0 is the CoA Blink)');

-- 4: its mirror image, made from the stock Mirror Image.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'creature_template', 350875 FROM DUAL
    WHERE NOT EXISTS (SELECT 1 FROM `creature_template` WHERE `entry` = 350875);
DROP TEMPORARY TABLE IF EXISTS `wcme_tmp_creature_template`;
CREATE TEMPORARY TABLE `wcme_tmp_creature_template` SELECT * FROM `creature_template` WHERE `entry` = 31216;
UPDATE `wcme_tmp_creature_template` SET `entry` = 350875, `AIName` = 'NullCreatureAI',
    `ScriptName` = 'npc_wcme_b140b_warden_image';
INSERT IGNORE INTO `creature_template` SELECT * FROM `wcme_tmp_creature_template`
    WHERE `entry` IN (SELECT `id` FROM `wcme_owned` WHERE `tbl` = 'creature_template');
DROP TEMPORARY TABLE `wcme_tmp_creature_template`;
INSERT IGNORE INTO `creature_template_model` (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`,
    `VerifiedBuild`) SELECT 350875, 0, 11686, 1, 1, 0 FROM DUAL
    WHERE EXISTS (SELECT 1 FROM `wcme_owned` WHERE `tbl` = 'creature_template' AND `id` = 350875);
INSERT IGNORE INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`,
    `visibilityDistanceType`, `auras`) SELECT 350875, 0, 0, 0, 1, 0, 0, '1567119 1194470' FROM DUAL
    WHERE EXISTS (SELECT 1 FROM `wcme_owned` WHERE `tbl` = 'creature_template' AND `id` = 350875);
