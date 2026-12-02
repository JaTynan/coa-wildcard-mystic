-- Stone Shard counts as Earth Shock (James, 2 Dec 2026). Two of the core's enchant rules list Earth Shock by spell id:
-- Elemental Fusion (277175, any shock cast) and Ungrounded (1590346, Earth Shock damage). Each gets a rule of our own
-- (rule 200, as in file 170: same enchant, effect, event, chance and cooldown as the core's rule) listing Stone Shard's
-- 30 spells (285085 and 285087-285095, the enchant's copy 983049-983058, CoA's copy 1588938 and 1588940-1588948; 285086
-- and 1588939 are Fingers of Stone). All share Earth Shock's 6 sec cooldown (file 205). The core keeps the cooldown per
-- enchant effect, so our rule shares Elemental Fusion's 10 sec cooldown. The core's rows are not touched. Script side:
-- patches/33-stone-shard-is-earth-shock.ps1. Data only; read at server start. Safe to run again: 000-reset removes
-- every row of this table whose comment starts with WCME:, and deleting this file removes the rules.
DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND `enchant_spell` IN (277175, 1590346);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `comment`) VALUES
(277175, 0, 200, 'cast', 0, '285085 285087 285088 285089 285090 285091 285092 285093 285094 285095 983049 983050 983051 983052 983053 983054 983055 983056 983057 983058 1588938 1588940 1588941 1588942 1588943 1588944 1588945 1588946 1588947 1588948', 100, 10000, '', '', '', '', 'WCME: Elemental Fusion: Stone Shard counts as Earth Shock'),
(1590346, 0, 200, 'damage', 0, '285085 285087 285088 285089 285090 285091 285092 285093 285094 285095 983049 983050 983051 983052 983053 983054 983055 983056 983057 983058 1588938 1588940 1588941 1588942 1588943 1588944 1588945 1588946 1588947 1588948', 100, 0, '', '', '', '', 'WCME: Ungrounded: Stone Shard counts as Earth Shock');
