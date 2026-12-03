-- Fix wave 1, group D (3 Dec 2026): script bindings for the patch 55 section "Fix wave 1, group D".
-- Needs the first build that contains that section. Until it is installed the server only logs these script names as
-- unknown and the abilities behave as before. Not tested in game: unverified until a player report or an automated
-- test.
--
-- 1. Invocation (986067): while the channel lasts the mage has 886067 (35% less damage taken, damage taken recorded);
--    when it ends, 30% of the recorded damage comes back as mana over 10 seconds (986068). The record's proc rule is in
--    file 221.
-- 2. Shield of Righteousness (53600 only: the Reborn copies' text has no heal): also heals the paladin for half of their
--    Holy spell power when the strike lands (the tooltip gives no number: an educated guess, listed for James).
-- 3. Shockwave (46968): only one of its two halves fires: Seismic Shockwave (846969) when empowered by 3 stacks of
--    Seismic Shockwave or Tooth and Nail, or by Nail; the plain wave (846968) otherwise. Without this both fire, two
--    stuns and, with patch 55's damage fix, double damage.
-- 4. Mind Flay: slows its target by 50% (Mind Flay Slow 815408) for as long as the channel's aura is on the target; the
--    priest is not slowed. Every copy whose text promises the slow and whose data lacks it: the 9 stock ranks, 984536,
--    1367311-1398156, 1581166-1581174, 992851 and 255776. The Reborn and 1215407 / 1465407 copies slow by themselves.
--
-- Safe to run again: 000-reset removes every spell_wcme_ binding first.
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(986067, 'spell_wcme_invocation'),
(886067, 'spell_wcme_invocation_record'),
(53600, 'spell_wcme_shield_of_righteousness_heal'),
(46968, 'spell_wcme_shockwave_gate'),
(15407, 'spell_wcme_mind_flay_slow'),
(17311, 'spell_wcme_mind_flay_slow'),
(17312, 'spell_wcme_mind_flay_slow'),
(17313, 'spell_wcme_mind_flay_slow'),
(17314, 'spell_wcme_mind_flay_slow'),
(18807, 'spell_wcme_mind_flay_slow'),
(25387, 'spell_wcme_mind_flay_slow'),
(48155, 'spell_wcme_mind_flay_slow'),
(48156, 'spell_wcme_mind_flay_slow'),
(984536, 'spell_wcme_mind_flay_slow'),
(992851, 'spell_wcme_mind_flay_slow'),
(255776, 'spell_wcme_mind_flay_slow'),
(1367311, 'spell_wcme_mind_flay_slow'),
(1367312, 'spell_wcme_mind_flay_slow'),
(1367313, 'spell_wcme_mind_flay_slow'),
(1367314, 'spell_wcme_mind_flay_slow'),
(1368807, 'spell_wcme_mind_flay_slow'),
(1375387, 'spell_wcme_mind_flay_slow'),
(1398155, 'spell_wcme_mind_flay_slow'),
(1398156, 'spell_wcme_mind_flay_slow'),
(1581166, 'spell_wcme_mind_flay_slow'),
(1581167, 'spell_wcme_mind_flay_slow'),
(1581168, 'spell_wcme_mind_flay_slow'),
(1581169, 'spell_wcme_mind_flay_slow'),
(1581170, 'spell_wcme_mind_flay_slow'),
(1581171, 'spell_wcme_mind_flay_slow'),
(1581172, 'spell_wcme_mind_flay_slow'),
(1581173, 'spell_wcme_mind_flay_slow'),
(1581174, 'spell_wcme_mind_flay_slow');
