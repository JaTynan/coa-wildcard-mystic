-- Ability review batch 58 (21 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 58 group A section); until then their bindings are only logged.
-- 1. Whirling Bladestorm (talent 37371, 283499 and Mystic Enchant 1693202; Mystic Enchant 3544, 955112; the 1584801
--    copy): while any Bladestorm (46924, 1146924, 1246924, 760336, 760342;
--    the six Blades, 913432 to 913447, since batch 113) is up, the holder runs faster (283503,
--    955116, 1584805, through aura links; live after a restart): 35%, and 30% for the 3544 copy, as its own text
--    says (its buff 955116 is copied with that value). The core's rule that cast the knock-up once at the
--    Bladestorm cast (at the warrior or nobody) is turned off (chance 0). With the build every player a Bladestorm
--    whirlwind hits is knocked into the air once per Bladestorm (spell_wcme_b58a_bladestorm_knock on the whirlwind
--    spells: the copy's knock 283500/955113/1584802 and its marker 283501/955114/1584803, held for the rest of the
--    Bladestorm).
-- 2. Whispers of the Old Gods (talent 36598): held, nothing here (its Tentacle creature does not exist).
-- 3. Wild Wrath (talent 37300, 283053 and Mystic Enchant 1693171; Epic Mystic Enchant 2481, 414023): the core rule that
--    gave the helper 283054 on Steady Shot and Chimera Shot hits is turned off (chance 0), so ranged shots no longer
--    reset Chimera Shot. The stack buff (283055) and the Epic's (414024) are copied with one charge, no proc flags and
--    an empty class mask; wcme_spellaffect_dbc 971000-971003 point them at the stock and CoA Wrath chains only (the
--    old mask also reached Eclipse Blast), so the next Wrath uses every stack (live after a restart). The Epic's third
--    effect becomes its text's critical strike bonus (+6% a stack on Wrath) instead of an unused trigger. The Epic gets
--    a proc row on ranged and magic casts with every effect switched off (its client proc flags granted both its buffs,
--    the Chimera-resetting one too, on every ranged ability); with the build its script grants 414024 on every Steady
--    Shot or Chimera Shot cast and on half of other hunter Shot and Sting casts. With the build a Wrath cast with 3
--    stacks refreshes Insect Swarm (283058, the Epic's 986217) and resets both Chimera Shots (53209, 1153209), and a
--    Wrath cast with the Epic's buff restores 25% of base mana (414026) (spell_wcme_b58a_wrath on every Wrath rank).
-- 4. Worgen Form (ability 36809, 275737; Mystic Enchant 4584 teaches it; the 1575492 copy): proc rows (every effect
--    off) let the form see direct Shadow damage. With the build the form adds melee attack power equal to the level
--    plus 25% of Agility (1190631, server only, refreshed every 5 sec), hastes Shadow Word: Pain, Devouring Plague and
--    Vampiric Touch (1190632, server only, periodic haste) and each direct Shadow cast (once, not per target or tick)
--    cuts Goldrinn's Fury's cooldown by the copy's own value: 2 sec on 275739 and 982811, and 1 sec on 1575519 for
--    the 1575492 copy, whose every Mind Flay hit cuts 1575519 by 5 sec instead (275750's value)
--    (spell_wcme_b58a_worgen_form). That copy's freedom from snares and roots on shifting is already live: the form is
--    Cat Form to the core, whose shapeshift step removes them for every Hero.
-- 5. Wrathful Strikes (talent 36642, 273637 and Mystic Enchant 1692914): the buff (273632) gets one charge and, like
--    its instant-cast part (273640), an empty class mask with wcme_spellaffect_dbc 971004-971007 naming the Wrath
--    chains; an aura link gives 273640 while 273632 lasts. So the next Wrath is instant, deals 40% more and uses the
--    buff up (live after a restart). With the build that Wrath can also be cast in Cat Form (wcme_b58a_hooks).
-- Lead: 000-reset puts the two core rules' chance back to 100 (283499 effect 0, 283053 effect 1, rule 0). Every other
-- row is listed in wcme_owned (the core has none for these ids), bindings are spell_wcme_ names and 000-reset empties
-- wcme_spellaffect_dbc. Safe to run again: this file deletes its own rows before inserting. Not tested in game:
-- unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('aura_link', 283499), ('aura_link', 955112),
    ('aura_link', 1584801), ('aura_link', 273637), ('spell_dbc', 283055), ('spell_dbc', 414024), ('spell_dbc', 273632),
    ('spell_dbc', 273640), ('spell_dbc', 1190631), ('spell_dbc', 1190632), ('spell_dbc', 955116),
    ('spell_proc', 414023), ('spell_proc', 275737), ('spell_proc', 1575492);

UPDATE `coa_mystic_enchant_proc` SET `chance` = 0 WHERE `enchant_spell` = 283499 AND `effect` = 0 AND `rule` = 0;
UPDATE `coa_mystic_enchant_proc` SET `chance` = 0 WHERE `enchant_spell` = 283053 AND `effect` = 1 AND `rule` = 0;

DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` IN (283499, 955112, 1584801, 273637);
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(283499, '46924 1146924 1246924 760336 760342 913432 913435 913438 913441 913444 913447',
    283503, 'WCME: Whirling Bladestorm, faster while Bladestorm lasts'),
(955112, '46924 1146924 1246924 760336 760342 913432 913435 913438 913441 913444 913447',
    955116, 'WCME: Whirling Bladestorm (3544), faster while Bladestorm lasts'),
(1584801, '46924 1146924 1246924 760336 760342 913432 913435 913438 913441 913444 913447',
    1584805, 'WCME: Whirling Bladestorm (1584801), faster in Bladestorm'),
(273637, '273632', 273640, 'WCME: Wrathful Strikes, the next Wrath is instant while the buff lasts');

DELETE FROM `spell_dbc` WHERE `ID` IN (283055, 414024, 273632, 273640, 1190631, 1190632, 955116);
INSERT INTO `spell_dbc` VALUES
(283055, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 2, 1, 1, 29, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, -35, 14, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 108, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25160, 0, 50, 'Wild Wrath', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(414024, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1073741824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 2, 1, 1, 29, 0, 0, 0, 0, 0, 1, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 6, 1, 1, 1, 0.0, 0.0, 0.0, -36, 5, 5, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 108, 108, 107, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 10, 0, 7, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25160, 0, 50, 'Wild Wrath', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 1, 1, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(273632, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 31, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 6, 0, 1, 1, 0, 0.0, 0.0, 0.0, 39, 16, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 108, 107, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4519, 0, 0, 'Wrathful Strikes', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(273640, 0, 0, 0, 385, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, -101, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4519, 0, 0, 'Wrathful Strikes', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190631, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 99, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22060, 0, 7612, 0, 0, 'Worgen Form', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190632, 0, 0, 0, 448, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 316, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 33587200, 1024, 0, 0, 0, 0, 0, 0, 0, 22060, 0, 7612, 0, 0, 'Worgen Form', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955116, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 29, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 31, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22060, 0, 7612, 0, 0, 'Whirling Bladestorm', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 971000 AND 971007;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(971000, 283055, 4294962120),
(971001, 283055, 4293862120),
(971002, 414024, 4294962120),
(971003, 414024, 4293862120),
(971004, 273632, 4294962120),
(971005, 273632, 4293862120),
(971006, 273640, 4294962120),
(971007, 273640, 4293862120);

DELETE FROM `spell_proc` WHERE `SpellId` IN (414023, 275737, 1575492);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(414023, 0, 0, 0x0, 0x0, 0x0, 0x10100, 0x7, 0x1, 0x0, 0x0, 0x7, 0, 100, 0, 0),
(275737, 0x20, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x2, 0x7, 0, 100, 0, 0),
(1575492, 0x20, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x2, 0x7, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b58a_bladestorm_knock', 'spell_wcme_b58a_wrath',
    'spell_wcme_b58a_wild_wrath_epic', 'spell_wcme_b58a_worgen_form');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(50622, 'spell_wcme_b58a_bladestorm_knock'), (844949, 'spell_wcme_b58a_bladestorm_knock'),
(1150622, 'spell_wcme_b58a_bladestorm_knock'), (1144949, 'spell_wcme_b58a_bladestorm_knock'),
(1250622, 'spell_wcme_b58a_bladestorm_knock'), (650622, 'spell_wcme_b58a_bladestorm_knock'),
(760263, 'spell_wcme_b58a_bladestorm_knock'), (760343, 'spell_wcme_b58a_bladestorm_knock'),
(5176, 'spell_wcme_b58a_wrath'), (5177, 'spell_wcme_b58a_wrath'), (5178, 'spell_wcme_b58a_wrath'),
(5179, 'spell_wcme_b58a_wrath'), (5180, 'spell_wcme_b58a_wrath'), (6780, 'spell_wcme_b58a_wrath'),
(8905, 'spell_wcme_b58a_wrath'), (9912, 'spell_wcme_b58a_wrath'), (26984, 'spell_wcme_b58a_wrath'),
(26985, 'spell_wcme_b58a_wrath'), (48459, 'spell_wcme_b58a_wrath'), (48461, 'spell_wcme_b58a_wrath'),
(1105176, 'spell_wcme_b58a_wrath'), (1105177, 'spell_wcme_b58a_wrath'), (1105178, 'spell_wcme_b58a_wrath'),
(1105179, 'spell_wcme_b58a_wrath'), (1105180, 'spell_wcme_b58a_wrath'), (1106780, 'spell_wcme_b58a_wrath'),
(1108905, 'spell_wcme_b58a_wrath'), (1109912, 'spell_wcme_b58a_wrath'), (1126984, 'spell_wcme_b58a_wrath'),
(1126985, 'spell_wcme_b58a_wrath'), (1148459, 'spell_wcme_b58a_wrath'), (1148461, 'spell_wcme_b58a_wrath'),
(414023, 'spell_wcme_b58a_wild_wrath_epic'), (275737, 'spell_wcme_b58a_worgen_form'),
(1575492, 'spell_wcme_b58a_worgen_form');

-- Ability review batch 58 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 58 group B section); until then their bindings are only logged and
-- nothing here changes what a player sees.
-- 1. Barbed Shot (ability 41875, 984828): with the build its two charges come back one every 12 sec, as its text says,
--    instead of the client charge category's 10 sec. Code only; no row here.
-- 2. Frenzy Shot (ability 41994, 954587 ranks 1-7; the 1954587 copy): with the build, while the pet buff Frenzied
--    Cleave (954583; 1954583 for the copy) is up, each pet auto attack that lands makes the pet strike up to 5 other
--    enemies (both copies, as both shots say) within 8 yards of its target with a normal weapon hit: 1190641, new,
--    server only, melee physical weapon damage, so armor, dodge and parry apply. Crowd-controlled enemies that damage
--    would free are skipped.
-- 3. Alter Time (ability 41992, 86397; the 1436397 copy): with the build the recast (86405, 1436405) returns the caster
--    at once (the core's return step only ran when the effect timed out), and every return also restores the health,
--    mana and own magic buffs (time left, stacks, charges, amounts) the caster had when casting it; the 1436397 copy
--    restores every own buff that has a duration, magic or not, but never an absorb shield, as its text says. Buffs
--    gained since stay. Dying, being too far (200 yards) from the start point or a teleport still cancel it with no
--    restore.
-- 4. Arcane Orb (ability 42034, 955032 ranks 1-7; the 2305032 copy): with the build every damage rank (955034,
--    955048-955053; 2305034, 2305048-2305053) takes 11.9% of spell power and 7.735% of attack power, the shares in
--    its text (rank 1 had 16.6% of spell power and no attack power, ranks 2-7 neither), and one orb's later hits on a
--    target it already hit deal 50% less. Code only (coefficients at load, so no spell_bonus_data row turns the orb
--    stronger before the halving arrives); these rows only bind the script.
-- 5. Brilliance Aura (ability 41949, 91234; the 1191234 copy): with the build it reaches 35 yards (was 40) and each
--    one-second tick restores 2% of the member's missing mana instead of 2% of maximum mana (991234, 1191235).
-- Every row added here is listed in wcme_owned or carries a spell_wcme_ name (the core has none for these ids). No core
-- row is changed. Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190641);

DELETE FROM `spell_dbc` WHERE `ID` = 1190641;
INSERT INTO `spell_dbc` VALUES
(1190641, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 58, 0, 0, 0,
0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0,
0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Frenzied Cleave', '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '',
'', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0,
0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b58b_frenzied_cleave',
    'spell_wcme_b58b_alter_time_recast', 'spell_wcme_b58b_alter_time_restore', 'spell_wcme_b58b_arcane_orb_strike',
    'spell_wcme_b58b_brilliance_missing_mana');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(954583, 'spell_wcme_b58b_frenzied_cleave'), (1954583, 'spell_wcme_b58b_frenzied_cleave'),
(86405, 'spell_wcme_b58b_alter_time_recast'), (1436405, 'spell_wcme_b58b_alter_time_recast'),
(86401, 'spell_wcme_b58b_alter_time_restore'), (1436401, 'spell_wcme_b58b_alter_time_restore'),
(955034, 'spell_wcme_b58b_arcane_orb_strike'), (955048, 'spell_wcme_b58b_arcane_orb_strike'),
(955049, 'spell_wcme_b58b_arcane_orb_strike'), (955050, 'spell_wcme_b58b_arcane_orb_strike'),
(955051, 'spell_wcme_b58b_arcane_orb_strike'), (955052, 'spell_wcme_b58b_arcane_orb_strike'),
(955053, 'spell_wcme_b58b_arcane_orb_strike'), (2305034, 'spell_wcme_b58b_arcane_orb_strike'),
(2305048, 'spell_wcme_b58b_arcane_orb_strike'), (2305049, 'spell_wcme_b58b_arcane_orb_strike'),
(2305050, 'spell_wcme_b58b_arcane_orb_strike'), (2305051, 'spell_wcme_b58b_arcane_orb_strike'),
(2305052, 'spell_wcme_b58b_arcane_orb_strike'), (2305053, 'spell_wcme_b58b_arcane_orb_strike'),
(991234, 'spell_wcme_b58b_brilliance_missing_mana'), (1191235, 'spell_wcme_b58b_brilliance_missing_mana');
