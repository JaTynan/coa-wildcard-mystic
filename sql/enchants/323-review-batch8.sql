-- Ability review batch 8 (16 Dec 2026; phase 1 re-read of the wave 2 batch 1 fixes, #407). Paraphrased; no tooltip text.
-- Madness of the Old Gods (272960): its buff (272952, +5% damage, 15 sec) was also given by Whispers of the Old Gods
-- (272950) without the talent. The core's rule for Whispers' third effect fires that buff on Shadow Word: Pain damage
-- (once per 7 sec, so nearly always up); Whispers' own tooltip never offers it. The rule's chance becomes 0, so only
-- the Madness talent gives the buff, on each Tentacle summon (file 226). The Legendary Whispers (965445) keeps its own
-- Madness (965471) through the summon script, which the paired code change limits to Legendary holders.
-- Data only for this file: no build. Safe to run again: 000-reset puts the core's chance back first.
-- Not tested in game: unverified until a player report or an automated test.

UPDATE `coa_mystic_enchant_proc` SET `chance` = 0 WHERE `enchant_spell` = 272950 AND `effect` = 2 AND `rule` = 0;
