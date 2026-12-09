-- Fix wave 2, code batch 12 (9 Dec 2026): the code parts that data batches 8-11 (files 257-265) left out. Switches on the
-- scripts in patches/55-talent-fixes.ps1, section "Fix wave 2, code batch 12":
--   Fear Ward (6346, Reborn copy 1106346): only a spell with a mechanic the ward stops (fear, horror, turn) uses it up; other
--     harmful spells the target is immune to no longer take the charge (file 257 gave the ward its charge).
--   Freezing Blood (284205): a Cold Blood used up by Mutilate now casts Cold Blood's own "consumed" buff (530920), as Cold
--     Blood's tooltip says; file 257's rule then grants Freezing Blood. Core script edit, no rows.
--   Poised Reinforcement (280416): a block below 20% health grants the block value buff even when it stops all the damage.
--     The script replaces file 257's rule (removed below) and file 259's rule engine binding; file 257's proc row stays.
--   Blessed Hands (rank 3, 853661): your heals on a target of your Hand spell heal 15% more while that Hand is on it. Code
--     only, no rows.
--   Mending Tide (272657): every target a Mending Tides heal (272661) heals gets your Mending Chains (272660, 3 sec, more
--     Chain Heal healing from you). Mending Tides is already on one target at a time (single-target in the client data).
--   Divine Infusion (286266, copies 955143 and 1590838): when the buff lands, enemy players around the friendly target are
--     knocked up (286268 / 955145 / 1590840, players only).
--   Faerie Blink (282949, 1583151, stock 92426): each target hit by its volley cuts its cooldown by 2 sec (the stock copy
--     3 sec, monsters only, as its text says). File 263 makes the blink cast the volley.
--   Ancient of Lore (281260, Primalist 805105) and Ancient of War (281261): party members the form's aura reaches get Ancient
--     Weariness (281263, 10 min); a member with Weariness from another caster's form does not get the aura.
--   Avatar (886380, stock 86380): run speed is fixed at 80%, neither raised nor lowered. Core edit, no rows.
-- Not done: Bone Arrow's Rapid Killing (284878): the tooltip gives no chance per bleed tick.
--
-- Needs the build with this version of patches/55-talent-fixes.ps1; until then the bindings below name scripts the server
-- does not have (it logs them and goes on), and Poised Reinforcement does nothing. Safe to run again: 000-reset removes every
-- spell_wcme_ binding and every WCME: rule, and file 259 rebinds the rule engine before this file runs.
-- Not tested in game: unverified.
DELETE FROM `coa_mystic_enchant_proc` WHERE `enchant_spell` = 280416 AND `comment` LIKE 'WCME:%';
DELETE FROM `spell_script_names` WHERE `spell_id` = 280416 AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_w2c12_fear_ward', 'spell_wcme_w2c12_poised_reinforcement',
    'spell_wcme_w2c12_mending_tides_heal', 'spell_wcme_w2c12_divine_infusion', 'spell_wcme_w2c12_divine_infusion_knockup',
    'spell_wcme_w2c12_faerie_volley', 'spell_wcme_w2c12_ancient_form');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(6346, 'spell_wcme_w2c12_fear_ward'), (1106346, 'spell_wcme_w2c12_fear_ward'),
(280416, 'spell_wcme_w2c12_poised_reinforcement'),
(272661, 'spell_wcme_w2c12_mending_tides_heal'),
(286266, 'spell_wcme_w2c12_divine_infusion'), (955143, 'spell_wcme_w2c12_divine_infusion'),
(1590838, 'spell_wcme_w2c12_divine_infusion'),
(286268, 'spell_wcme_w2c12_divine_infusion_knockup'), (955145, 'spell_wcme_w2c12_divine_infusion_knockup'),
(1590840, 'spell_wcme_w2c12_divine_infusion_knockup'),
(282952, 'spell_wcme_w2c12_faerie_volley'), (1583154, 'spell_wcme_w2c12_faerie_volley'), (92429, 'spell_wcme_w2c12_faerie_volley'),
(281260, 'spell_wcme_w2c12_ancient_form'), (805105, 'spell_wcme_w2c12_ancient_form'), (281261, 'spell_wcme_w2c12_ancient_form');
