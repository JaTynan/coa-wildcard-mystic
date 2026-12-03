-- Fix wave 1, group C (3 Dec 2026): script bindings for the C++ half in patches/55-talent-fixes.ps1 (section "Fix wave
-- 1, group C"). The data half and the full list of fixes is sql/enchants/218-wave1-c-ability-data.sql.
-- Ironfur (760100): the press casts the base 4% reduction (760120) and one of three application timers; each timer
-- (760102, 760103, 760104) keeps the stacks of 760101 equal to the timers still running when it ends.
-- Missile Barrage's Fire and Frost companions (854480-854482, file 142) also get spell_wcme_missile_barrage_companion
-- next to their action-table script: one roll per cast, direct damage that hits, nothing with Arcane in its school
-- (that rolls on the talent's own row). The other parts of that section (Chain Heal, Execute, Sinister Strike,
-- Hemorrhage, Aimed Shot, the talent's own Missile Barrage check, Cat Form) are hooks in the core's own code and need
-- no binding.
-- Needs the build with this version of patches/55-talent-fixes.ps1; until then the server names the scripts it lacks in
-- its startup log, Ironfur works as before (shared timer, no base 4%) and the companions keep only the action table.
-- Safe to run again: 000-reset removes every spell_wcme_ binding. Not tested in game: unverified until a player report
-- or an automated test.
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(760100, 'spell_wcme_ironfur'),
(760102, 'spell_wcme_ironfur_timer'), (760103, 'spell_wcme_ironfur_timer'), (760104, 'spell_wcme_ironfur_timer'),
(854480, 'spell_wcme_missile_barrage_companion'), (854481, 'spell_wcme_missile_barrage_companion'),
(854482, 'spell_wcme_missile_barrage_companion');
