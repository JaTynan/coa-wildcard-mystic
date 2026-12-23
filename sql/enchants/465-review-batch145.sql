-- Ability review batch 145 (25 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 145, group A (25 Dec 2026): Spiritual Focus to Divine Protection (Paladin, Holy and Protection).
-- Paraphrased; no tooltip text.
-- 1. Avenger's Shield (40785; 31935, CoA 1131935): the spell was right. Glyph of Avenger's Shield (54930, 118083) took the
--    jumps away and never gave its damage: it uses two modifier kinds the core does not know (against creatures, against
--    players). The Epic Swift Avenger (954632) gave no movement speed. Pious Strikes (282014, and the Epic 81455 through it)
--    missed the CoA Avenger's Shield and Hammer of the Righteous. Four Rare enchants for targets under your Avenger's
--    Shield or Holy Fire (982109, 982110, 982111, 982114) did nothing.
--    Build: ranks learned before level 60 keep their full share of spell power and attack power.
-- 2. Divine Guardian (41041; 53527, CoA 1153527): the Mystic Enchant (1353530) never gave the raid its damage cut, because
--    Divine Sacrifice does not count as the kind of spell its own data names; it gets the talent's row.
--    Build: Sacred Shield's 6 second limit no longer grows to 7 with the talent.
-- 3. Divine Intervention (40232; 19752, CoA 1119752): the Paladin spell was right. The Epic of the same name (982788) never
--    sent out its healing pulses during Intervene or its own run.
--    Build: that Epic teaches its run only to those who know Intervene.
-- 4. Turn Evil (40217; 10326, CoA 1110326), build: the stock and CoA spells share the one target you may have.
-- 5. Blessing of Kings (42103; 20217): works; its text now says that it also reaches your party, as do the texts of Blessing
--    of Might, Wisdom and Sanctuary. Greater Blessing of Kings (25898) and the CoA Greater Blessing of Sanctuary (1125899)
--    say that they reach the whole raid. Client patch only.
-- Spiritual Focus (40654), Unyielding Faith (40682), Combat Expertise (40784), Devotion Aura (42040) and Divine Protection
-- (40031) were right.
-- Live at the next start: everything not marked Build. No script name changes.
-- Safe to run again: 000-reset removes the owned rows and the rules marked WCME; this file deletes its own rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 954632), ('spell_proc', 982788), ('spell_proc', 1353530),
('core_script', 954632), ('core_script', 982788);

-- 1 and 3: what the enchants listen to. 2: the talent's own row.
DELETE FROM `spell_proc` WHERE `SpellId` IN (954632, 982788, 1353530);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(954632, 0, 0, 0, 0, 0, 87376, 0, 3, 0, 2, 0, 0, 0, 0, 0),
(982788, 0, 0, 0, 0, 0, 87376, 0, 1, 0, 0, 0, 0, 100, 0, 0),
(1353530, 1, 10, 0, 0, 4, 1024, 0, 2, 1, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_ascension_mystic_enchant_proc' AND `spell_id` IN (954632, 982788);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(954632, 'spell_ascension_mystic_enchant_proc'),
(982788, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 240 AND `enchant_spell` IN (282014, 954632, 982788);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(282014, 0, 240, 'cast', 0, '1131935 1132699 1132700 1148826 1148827 1153595', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Pious Strikes: the CoA Avenger''s Shield and Hammer of the Righteous too'),
(954632, 0, 240, 'hit', 0, '31935 31947 32699 32700 48826 48827 1131935 1132699 1132700 1148826 1148827', 100, 0, '', '', '',
    '', '', 0, 0, 'WCME: Swift Avenger: movement speed for each target hit'),
(982788, 1, 240, 'cast', 0, '3411 1103411 982792', 100, 0, '', '', '', '', '', 0, 0,
    'WCME: Divine Intervention: healing pulses during Intervene and its own run');

-- 1: Glyph of Avenger's Shield. The second effect is the damage against creatures, the third the damage against players and
-- their pets. The third counts always, the second adds the rest against creatures. With both glyphs only the
-- higher one (118083) counts.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` = 240 AND `enchant_spell` IN
    (54930, 118083, 982109, 982110, 982111, 982114);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(54930, 1, 240, 'damage', '', 0, 1, '', '', '', 0, 'target_monster lacks:118083', 50, 1,
    'WCME: Glyph of Avenger''s Shield: 100 percent more against creatures, with the third effect'),
(54930, 2, 240, 'damage', '', 0, 1, '', '', '', 0, 'lacks:118083', 0, 1,
    'WCME: Glyph of Avenger''s Shield: 50 percent more against players'),
(118083, 1, 240, 'damage', '', 0, 1, '', '', '', 0, 'target_monster', 100, 1,
    'WCME: Glyph of Avenger''s Shield: 150 percent more against creatures, with the third effect'),
(118083, 2, 240, 'damage', '', 0, 1, '', '', '', 0, '', 0, 1,
    'WCME: Glyph of Avenger''s Shield: 50 percent more against players'),
(982109, 0, 240, 'damage', '', 0, 1, '',
    '31935 31947 32699 32700 48826 48827 1131935 1132699 1132700 1148826 1148827', '', 0, '', 0, 1,
    'WCME: Holy Mind Scramble: Mind Flay on a target with your Avenger''s Shield'),
(982110, 0, 240, 'damage', '', 0, 1, '',
    '31935 31947 32699 32700 48826 48827 1131935 1132699 1132700 1148826 1148827', '', 0, '', 0, 1,
    'WCME: Hammer of the Righteous on a target with your Avenger''s Shield'),
(982111, 0, 240, 'damage', '', 0, 1, '',
    '31935 31947 32699 32700 48826 48827 1131935 1132699 1132700 1148826 1148827', '', 0, '', 0, 1,
    'WCME: End Game: Revenge on a target with your Avenger''s Shield'),
(982114, 0, 240, 'damage', '', 0, 1, '', CONCAT(
    '14914 15261 15262 15263 15264 15265 15266 15267 25384 48134 48135 85216 254090 254682 270311 270312 ',
    '270313 270314 270315 270316 270317 270318 270319 270320 270321 614914 814914 815261 815262 815263 ',
    '815264 815265 815266 815267 825384 848134 848135 885267 993026 997221 997222 997223 997224 997225 ',
    '997226 997227 997228 997229 997230 997231 1114914 1115261 1115262 1115263 1115264 1115265 1115266 ',
    '1115267 1117140 1117141 1117142 1118165 1123860 1125384 1129563 1136947 1138585 1148134 1148135 ',
    '1148136 1567290 1567291 1567292 1567293 1567294 1567295 1567296 1567297 1567298 1567299 1567300 ',
    '1590539 1590541 1590542 1590543 1590544 1590545 1590546 1590547 1590548 1590549 1590550'), '', 0, '', 0, 1,
    'WCME: Holy Avenger: Avenger''s Shield on a target with your Holy Fire');

-- Part B
-- Ability review batch 145, group B (25 Dec 2026): Divine Sacrifice to Hand of Salvation (Paladin, Protection). Paraphrased;
-- no tooltip text.
-- 1. Divine Sacrifice (41040; 64205, CoA 1164205, and 1514205 from Mystic Enchant 1398258): 1514205 had no script, so neither
--    its limit nor the end below 20 percent health worked. Build: the script ends the CoA copies too (it took off the stock
--    spell only), counts your party and not the raid, and redirects nothing past the limit or below 20 percent health.
-- 2. Guarded by the Light (40997; 53583, 53585, CoA 1153583, 1153585): the CoA talent refreshed the CoA Divine Plea only.
--    Both versions refresh either Divine Plea now.
-- 3. Hand of Salvation (40078; 1038, CoA 1101038), build: Glyph of Salvation (63225, 118725) takes 20 percent off the
--    damage you take when you cast it on yourself. It did nothing there or added 20 percent, and it protected others.
-- 4. Hand of Freedom (40079; CoA 1101044), build: usable in the same stuns as the stock spell.
-- Divine Strength (40992), Exceptional Devotion Aura (39343), Fire Resistance Aura (42058), Frost Resistance Aura (42057),
-- Guardian's Favor (40650) and Hand of Sacrifice (40197) were right.
-- Live at the next start: Guarded by the Light. Needs the build: 1, 3 and 4. Until then the script on 1514205 changes nothing.
-- Safe to run again: 000-reset removes the owned rows; this file deletes its own rows first.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_dbc', 63521), ('spell_dbc', 1163521), ('core_script', 1514205);

-- 2: whole client rows; each refreshes the stock and the CoA Divine Plea.
DELETE FROM `spell_dbc` WHERE `ID` IN (63521, 1163521);
INSERT INTO `spell_dbc` VALUES
(63521, 0, 0, 0, 384, 0, 4, 131072, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 173, 173, 0, 0, 1, 0, 0.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 54428, 1154428, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2136, 0, 0, 'Guarded by The Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1163521, 0, 0, 0, 384, 0, 4, 131072, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 173, 173, 0, 0, 1, 0, 0.0, 0.0, 0.0, 0, -1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 54428, 1154428, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2136, 0, 0, 'Guarded by The Light', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 1: the core's own script, as on the other two copies.
DELETE FROM `spell_script_names` WHERE `spell_id` = 1514205 AND `ScriptName` = 'spell_pal_divine_sacrifice';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1514205, 'spell_pal_divine_sacrifice');
