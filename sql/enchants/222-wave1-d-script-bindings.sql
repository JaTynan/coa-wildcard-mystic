-- Fix wave 1, group D (3 Dec 2026): script bindings for the patch 55 section "Fix wave 1, group D".
-- Needs the first build that contains that section. Until it is installed the server only logs these script names as
-- unknown and the abilities behave as before. Not tested in game: unverified until a player report or an automated
-- test.
--
-- 1. Invocation (986067): while the channel lasts the mage has 886067 (36% less damage taken, damage taken recorded);
--    when it ends, 30% of the recorded damage comes back as mana over 10 seconds (986068). The record's proc rule is in
--    file 221.
-- 2. Shield of Righteousness (53600; Reborn 1153600 and 1161411): also heals the paladin for half of their Holy spell
--    power (the tooltip gives no number: an educated guess, listed for James).
-- 3. Shockwave (46968): only one of its two halves fires: Seismic Shockwave (846969) when empowered by 3 stacks of
--    Seismic Shockwave or Tooth and Nail, or by Nail; the plain wave (846968) otherwise. Without this both fire, two
--    stuns and, with patch 55's damage fix, double damage.
--
-- Safe to run again: 000-reset removes every spell_wcme_ binding first.
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(986067, 'spell_wcme_invocation'),
(886067, 'spell_wcme_invocation_record'),
(53600, 'spell_wcme_shield_of_righteousness_heal'),
(1153600, 'spell_wcme_shield_of_righteousness_heal'),
(1161411, 'spell_wcme_shield_of_righteousness_heal'),
(46968, 'spell_wcme_shockwave_gate');
