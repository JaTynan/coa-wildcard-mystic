-- Ability review batch 89 (22 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Fury of the Light (36795, 275463): while Divine Illumination is up, its helper 275429 raised critical damage for
--    Holy, Fire and Nature. The text promises Holy only, so the helper now names Holy alone. Data only.
-- 2. Hot Hands (36789, 275397): Pyroblast and Arctis count for the Hot Streak talent, but only the stock chain (44445,
--    file 026) let them in. The Reborn Hot Streak chain (1144445) now does too; the core script still ignores them for
--    anyone without Hot Hands. Data only.
-- 3. Immolating Backdraft (36481, 271548): Immolate sets off the Backdraft talent, but the Reborn Backdraft chain (1147258)
--    took only Conflagrate. Its row now lets Immolate through, and spell_wcme_backdraft (already in the server) accepts
--    Immolate only while Immolating Backdraft is on the player. Data only.
-- C++ in patch 55 (next build), no rows here: Freedom by Death, Group Think, Growing Light, Holy Ground, Locust Ranger.
-- Incarnation of Chaos (138218): one row leaves file 008.
-- The core's own values of the two spell_proc rows are put back by 000-reset.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_dbc', 275429), ('spell_proc', -1144445), ('spell_proc', -1147258);

DELETE FROM `spell_dbc` WHERE `ID` = 275429;
INSERT INTO `spell_dbc` VALUES
(275429, 0, 0, 0, 320, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 40, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, 29, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 163, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 15170, 0, 63974, 0, 0, 'Fury of the Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (-1144445, -1147258);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(-1144445, 0, 3, 0x00400013, 0x00011000, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-1147258, 0, 5, 0x00000004, 0x00800000, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = -1147258 AND `ScriptName` = 'spell_wcme_backdraft';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-1147258, 'spell_wcme_backdraft');

-- Ability review batch 89, group B (22 Dec 2026). Paraphrased; no tooltip text.
-- 1. Locust Resurgence (talent 36498, 271740): only plain Steady Shot took a second off Chimera Shot. The elemental
--    Steady Shots (Frost, Holy, Flare, Thorn, Locust, Shadow, Mystic, Umbral), Grove Shot and Quick Draw, which all go
--    by Steady Shot's modifiers, and the Reborn Steady Shot now do too. A second rule beside the core's own.
-- 2. Lunar Frenzy (talent 36544, 272247): entering an Eclipse handed out rank 1 of the Owlkin Frenzy talent for as long
--    as the Eclipse lasted, which only gives a small chance when hit in Moonkin Form, and its end took away the talent
--    of a player who had really learned rank 1. Entering an Eclipse now gives the Owlkin Frenzy buff itself (48391, 10
--    sec), in any form; the old link is gone from file 007. The rule goes by the Eclipse buff landing: the core
--    reports no cast for a buff that another effect triggers.
-- 3. Overflow (talent 36626, 273415): patch 55 does the talent's own text, and passes over its old link (file 003) to an
--    enchant of the same name with another text. Until that build the link keeps working. No row is needed here.
-- Mending Hands (37176) and Overload Mastery (37125): patch 55 only. Items 1 and 2 are live at the next start.
-- Safe to run again: 000-reset removes the WCME: rules and the owned rows first. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 272247), ('core_script', 272247);

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (271740, 272247) AND `effect` = 0 AND `rule` = 200;
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(271740, 0, 200, 'cast', 0,
    '271745 271753 271754 271755 271756 271757 271758 271759 276811 276828 276829 276830 276831 '
    '276832 276833 276834 278240 278266 278267 278268 278269 278270 278271 278272 285612 286042 '
    '286043 286044 286045 286046 286047 286048 903060 903061 903062 903063 903064 903065 903066 '
    '903067 903068 903069 903070 903071 903072 903073 903074 903075 903076 903077 903078 903079 '
    '903080 903081 903082 903083 903084 903085 903086 903087 903088 903089 903090 903091 903092 '
    '903093 903094 903095 903096 903097 903098 903099 907916 907917 907918 907919 907920 907921 '
    '907922 907923 907924 907925 907926 907927 907928 907929 907930 907931 954052 954475 954476 '
    '954477 954478 954479 954480 954481 985601 985625 985626 985627 985628 985629 985630 985631 '
    '985632 997010 997012 997013 997014 1156641 1156644 1156645 1156646 1156647 1569208',
    100, 0, '', '', '', '', '', 0, 0, 'WCME: Locust Resurgence: the elemental and Reborn Steady Shots count too'),
(272247, 0, 200, 'hit', 0, '48517 48518 1148517 1148518', 100, 0, '', '', '', '', '48391', 0, 0,
    'WCME: Lunar Frenzy: entering an Eclipse gives the Owlkin Frenzy buff');

DELETE FROM `spell_proc` WHERE `SpellId` = 272247;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272247, 0, 7, 0, 0, 0x4000, 0x15400, 0, 0x2, 0, 0x2, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` = 272247 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(272247, 'spell_ascension_mystic_enchant_proc');
