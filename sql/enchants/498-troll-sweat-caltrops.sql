-- Troll Sweat's reward and Caltrops' gear share (James, 26 Dec 2026). Paraphrased.
-- 1. Troll Sweat (Epic Mystic Enchant 982870, talent 284972, CoA copy 1588582): the text promises a reward without naming
--    one, and every melee ability gave a stack. Now only killing a player who is worth honor gives one, and from 10 stacks
--    each kill worth experience or honor heals you for 10% of your health, once every 10 seconds, with the heal of Against
--    All Odds (282088). Death still takes the stacks. With several versions only one counts stacks and heals.
-- 2. Caltrops (280749): 0.5% of ranged attack power and 0.25% of spell power on each strike. The text named 25% and 12%, but
--    its 12 traps strike an enemy that stands still about 200 times a throw, which made some builds 3 to 6 times as strong.
-- Data only; read at server start. Safe to run again. Replayed on the test server, not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 982870), ('spell_proc', 284972), ('spell_proc', 1588582), ('spell_bonus_data', 280749);

DELETE FROM `spell_proc` WHERE `SpellId` IN (982870, 284972, 1588582);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(982870, 0, 0, 0, 0, 0, 0x2, 0, 0, 0, 2, 0, 0, 0, 0, 0),
(284972, 0, 0, 0, 0, 0, 0x2, 0, 0, 0, 2, 0, 0, 0, 0, 0),
(1588582, 0, 0, 0, 0, 0, 0x2, 0, 0, 0, 2, 0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (982870, 284972, 1588582);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(982870, 'spell_ascension_mystic_enchant_proc'),
(284972, 'spell_ascension_mystic_enchant_proc'),
(1588582, 'spell_ascension_mystic_enchant_proc');

DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` IN (982870, 284972, 1588582);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(982870, 0, 0, 'kill', 0, '', 100, 0, '', '', 'target_player', '', '', 0, 0, 'WCME: Troll Sweat: a stack for a player'),
(982870, 1, 0, 'kill', 0, '', 100, 10000, '', '', 'stacks:982871>=10', '', '282088', 0, 0,
    'WCME: Troll Sweat: the reward'),
(284972, 0, 0, 'kill', 0, '', 100, 0, '', '', 'target_player stacks:982870<1', '', '', 0, 0,
    'WCME: Troll Sweat (talent): a stack for a player'),
(284972, 1, 0, 'kill', 0, '', 100, 10000, '', '', 'stacks:284974>=10 stacks:982870<1', '', '282088', 0, 0,
    'WCME: Troll Sweat (talent): the reward'),
(1588582, 0, 0, 'kill', 0, '', 100, 0, '', '', 'target_player stacks:982870<1 stacks:284972<1', '', '', 0, 0,
    'WCME: Troll Sweat (CoA): a stack for a player'),
(1588582, 1, 0, 'kill', 0, '', 100, 10000, '', '', 'stacks:1588584>=10 stacks:982870<1 stacks:284972<1', '', '282088',
    0, 0, 'WCME: Troll Sweat (CoA): the reward');

DELETE FROM `spell_bonus_data` WHERE `entry` = 280749;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(280749, 0.0025, 0, 0.005, 0, 'WCME: Caltrops, each strike');
