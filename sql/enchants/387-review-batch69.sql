-- Ability review batch 69 (21 Dec 2026), group B: defects found in batches 63-68. Paraphrased; no tooltip text.
-- 1. Ascension stack removals (effect 176, 27 spells such as Tidal Waves 986131 and Astral Plane 1182051): with the
--    next server build a removal authored to roll 0 takes one stack (patch 55, batch 69 group B). No data change.
-- 2. Burnout, Reborn copy (1144449, 1144469, 1144470): with the build its critical damage bonus reaches every damaging
--    spell of any class and its extra cost on a critical hit follows any direct damage spell, paid in that spell's own
--    power (patch 55: wcme_b69b_hooks, SpellMgr::LoadSpellProcs, spell_mage_burnout). No data change; before the build
--    it keeps working for mage spells only.
--    Clean-up: the core's stock Burnout proc row (-44449) and its spell_mage_burnout binding target an effect and
--    proc flags that our own Burnout rows (file 301) no longer have, so the proc never fires and the server logs errors
--    for them at start. Both are removed here; 000-reset puts them back with the core's values. Nothing changes in game.
-- 3. Improved Healthstone (Reborn 1118692, 1118693; Mystic Enchant 1318693): with the build every Soulwell and Create
--    Healthstone read the copy's rank, the Mystic Enchant included; the stock ranks 18692 and 18693 keep their own bonus
--    to the healing you take from Healthstones and no longer also make improved stones. No data change.
-- Safe to run again: this file deletes the same two core rows each time. Not tested in game: unverified.

DELETE FROM `spell_proc` WHERE `SpellId` = -44449;
DELETE FROM `spell_script_names` WHERE `spell_id` = -44449 AND `ScriptName` = 'spell_mage_burnout';
