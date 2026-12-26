-- Balance cuts from the combat sim (26 Dec 2026, James approved): Arcane Gunslinger's share of attack and spell power.
-- The numbers per stack are in 496 (client-patch/tuning_rows.py), Fel Infused Flames is in
-- patches/H4-fel-infused-flames.ps1. Arcane Bullet takes 15% of both, on every rank (it took 72% on the first and 64.8%
-- after). Read at server start, needs no build. Safe to run again. Fought on the test server, not tested in game.
UPDATE `spell_bonus_data` SET `direct_bonus` = 0.15, `ap_bonus` = 0.15 WHERE `entry` BETWEEN 978862 AND 978870;
