-- Stone Shard counts as Earth Shock (James, 2 Dec 2026). Two of the core's enchant rules list Earth Shock by spell id:
-- Elemental Fusion (277175, any shock cast) and Ungrounded (1590346, Earth Shock damage). Each gets Stone Shard's ids
-- added (285085-285095, CoA's copies 983049-983058 and 1588938-1588948). Script side: patches/33-stone-shard-is-earth-
-- shock.ps1. These are core rows changed in place, so deleting this file does not undo it; the undo is the same UPDATEs
-- with the ids taken out again (REPLACE(spells, ' <ids>', '')). Data only; read at server start. Safe to run again:
-- each UPDATE adds the ids only when the row doesn't already hold them.
UPDATE `coa_mystic_enchant_proc` SET `spells` = CONCAT(`spells`, ' 285085 285086 285087 285088 285089 285090 285091 285092 285093 285094 285095 983049 983050 983051 983052 983053 983054 983055 983056 983057 983058 1588938 1588939 1588940 1588941 1588942 1588943 1588944 1588945 1588946 1588947 1588948')
WHERE `enchant_spell` IN (277175, 1590346) AND `effect` = 0 AND CONCAT(' ', `spells`, ' ') NOT LIKE '% 285085 %';
