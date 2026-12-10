-- Fix wave 2, code batch 16 (9 Dec 2026): the code parts that data batch 16 (files 278 and 279) left out. Switches on the scripts
-- in patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 16"; that section's other two parts need no rows:
--   Blood Rain (37266): its debuff 282341 raises the caster's bleed damage of every class (bleed mechanic), not only Rend.
--   Temporal Rift (37534): rank n of 284758-284767 and of the Arcane Explosion (Temporal Rift) twin 982612-982621 explodes
--     with 982623 + n - 1 (the coefficients of all ten explosions are in file 278).
--   Megafrost (37543, 284822-284827): each combo point spent adds 0.0325 SP and 0.0195 AP. The rows below set the
--     coefficients to 0 so the Spell.dbc coefficient (0.018 to 0.193 by rank) is not added on top. On the old binary (before
--     the build with this version of patch 55) the rows alone take the spell power share away and nothing adds it back.
--   Screams of the Past (37511, 284547, 284549-284551): the caster's own Psychic Trauma (284553) does not break the fear.
--   Unstable Evocation (37475, Mystic Enchant 979715): while channeling Evocation (12051, CoA 1112051) its holder is immune
--     to silence and interrupts (helper 1190061, file 279); the helper goes when the channel ends.
--
-- Until that build the bindings below name scripts the server does not have (it logs them and goes on). Safe to run again:
-- 000-reset removes every spell_wcme_ binding and owned spell_bonus_data row. Not tested in game: unverified.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 284822),
('spell_bonus_data', 284823),
('spell_bonus_data', 284824),
('spell_bonus_data', 284825),
('spell_bonus_data', 284826),
('spell_bonus_data', 284827);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (284822, 284823, 284824, 284825, 284826, 284827);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(284822, 0, 0, 0, 0, 'WCME: Megafrost rank 1 (per combo point: 0.0325 SP, 0.0195 AP from spell_wcme_w2c16_megafrost)'),
(284823, 0, 0, 0, 0, 'WCME: Megafrost rank 2 (per combo point: 0.0325 SP, 0.0195 AP from spell_wcme_w2c16_megafrost)'),
(284824, 0, 0, 0, 0, 'WCME: Megafrost rank 3 (per combo point: 0.0325 SP, 0.0195 AP from spell_wcme_w2c16_megafrost)'),
(284825, 0, 0, 0, 0, 'WCME: Megafrost rank 4 (per combo point: 0.0325 SP, 0.0195 AP from spell_wcme_w2c16_megafrost)'),
(284826, 0, 0, 0, 0, 'WCME: Megafrost rank 5 (per combo point: 0.0325 SP, 0.0195 AP from spell_wcme_w2c16_megafrost)'),
(284827, 0, 0, 0, 0, 'WCME: Megafrost rank 6 (per combo point: 0.0325 SP, 0.0195 AP from spell_wcme_w2c16_megafrost)');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_w2c16_megafrost', 'spell_wcme_w2c16_screams_of_the_past',
    'spell_wcme_w2c16_unstable_evocation');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(284822, 'spell_wcme_w2c16_megafrost'),
(284823, 'spell_wcme_w2c16_megafrost'),
(284824, 'spell_wcme_w2c16_megafrost'),
(284825, 'spell_wcme_w2c16_megafrost'),
(284826, 'spell_wcme_w2c16_megafrost'),
(284827, 'spell_wcme_w2c16_megafrost'),
(284547, 'spell_wcme_w2c16_screams_of_the_past'),
(284549, 'spell_wcme_w2c16_screams_of_the_past'),
(284550, 'spell_wcme_w2c16_screams_of_the_past'),
(284551, 'spell_wcme_w2c16_screams_of_the_past'),
(12051, 'spell_wcme_w2c16_unstable_evocation'),
(1112051, 'spell_wcme_w2c16_unstable_evocation');
