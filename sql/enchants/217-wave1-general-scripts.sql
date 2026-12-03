-- Fix wave 1, group B (3 Dec 2026): switches on the scripts in patches/55-talent-fixes.ps1, section "Fix wave 1,
-- group B". Each script's comment there says what it does; in short:
--   Carnage Incarnate 276203: twice as long in Bear Form.
--   Upheaval 276116: 125% more damage with Rockbiter Weapon on the off-hand weapon.
--   Dragon Charge 271897: the speed burst, and the fire cone when you reach an enemy (271902: four times the damage to
--     an enemy permanently immune to slows).
--   Lava Sweep 271579: 25% more to the primary target with Flametongue on the weapon.
--   Swashbuckler: Flurry of Blows 281602: 30% melee haste while Swashbuckling (281603). Its aura link in 007 is gone.
--   Time-bind 276344 and its CoA copy 1576859: heals back 30% of the damage taken during the bond; one ally at a
--     time; energy cost only with Temporal Distortion or Eternity known.
--   Synchronize 276345 and its CoA copy 1576880 (heal 1576881): heals only your Aligned or Time-bound allies,
--     holds your Aligned durations while channelling; energy cost only with Temporal Distortion or Eternity known.
--   Hammer the Gap 277019 and ranks: more damage per Sunder Armor stack (7%, or 5% at ranks 7-8).
--   Living Lightning 271153 and ranks: forks into its Chain Lightning strike.
--   Shield Strike 274264 and ranks: spell power and attack power part grows with the square of the combo points.
--   Fel Infused Weapon 276075: 15% more with a single two-handed weapon.
--   Dragon Warrior 271907: Dragon Roar uses up Dragon Fury and stuns only at 3 stacks.
--   One With The Light 275358: Hammer of the Righteous no longer fires the Holy strike (its proc row is in 215).
-- The Lava Sweep script is spell_wcme_lava_sweep_flametongue, not spell_wcme_lava_sweep: that name belongs to the
-- enchant's aura script, bound to 417700 by 034-lava-sweep.sql, and nothing here deletes or rebinds it.
-- Javelin's armor-piercing, Time-bind's single target, Shadow Artillery's ranged attack power, Thunder Hide's
-- creatures-only reduction, One With The Light's 30% against players and Wrath of the Plague's crit limit need no
-- rows: they are in the same patch section.
--
-- Needs the build with this version of patches/55-talent-fixes.ps1. Until it is installed the names are unknown and
-- only logged, so these spells behave as before. Safe to run again: 000-reset removes every spell_wcme_ binding.
-- Not tested in game: unverified.
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_carnage_incarnate', 'spell_wcme_upheaval',
    'spell_wcme_lava_sweep_flametongue', 'spell_wcme_dragon_charge', 'spell_wcme_dragon_charge_cone',
    'spell_wcme_flurry_of_blows',
    'spell_wcme_chrono_energy', 'spell_wcme_time_bind_bond', 'spell_wcme_synchronize_targets',
    'spell_wcme_synchronize_stall', 'spell_wcme_hammer_the_gap', 'spell_wcme_living_lightning_fork',
    'spell_wcme_shield_strike', 'spell_wcme_fel_infused_attack', 'spell_wcme_dragon_warrior_roar',
    'spell_wcme_one_with_the_light');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(276203, 'spell_wcme_carnage_incarnate'),
(276116, 'spell_wcme_upheaval'),
(271579, 'spell_wcme_lava_sweep_flametongue'),
(271897, 'spell_wcme_dragon_charge'),
(271902, 'spell_wcme_dragon_charge_cone'),
(281602, 'spell_wcme_flurry_of_blows'),
(276344, 'spell_wcme_chrono_energy'), (1576859, 'spell_wcme_chrono_energy'), (276345, 'spell_wcme_chrono_energy'),
(1576880, 'spell_wcme_chrono_energy'),
(276344, 'spell_wcme_time_bind_bond'), (1576859, 'spell_wcme_time_bind_bond'),
(276350, 'spell_wcme_synchronize_targets'), (1576881, 'spell_wcme_synchronize_targets'),
(276345, 'spell_wcme_synchronize_stall'), (1576880, 'spell_wcme_synchronize_stall'),
(277019, 'spell_wcme_hammer_the_gap'), (277053, 'spell_wcme_hammer_the_gap'), (277054, 'spell_wcme_hammer_the_gap'),
(277055, 'spell_wcme_hammer_the_gap'), (277056, 'spell_wcme_hammer_the_gap'), (277057, 'spell_wcme_hammer_the_gap'),
(277058, 'spell_wcme_hammer_the_gap'), (277059, 'spell_wcme_hammer_the_gap'),
(271153, 'spell_wcme_living_lightning_fork'), (271155, 'spell_wcme_living_lightning_fork'),
(271156, 'spell_wcme_living_lightning_fork'), (271157, 'spell_wcme_living_lightning_fork'),
(271158, 'spell_wcme_living_lightning_fork'), (271159, 'spell_wcme_living_lightning_fork'),
(271160, 'spell_wcme_living_lightning_fork'), (271161, 'spell_wcme_living_lightning_fork'),
(274264, 'spell_wcme_shield_strike'), (274333, 'spell_wcme_shield_strike'), (274334, 'spell_wcme_shield_strike'),
(274335, 'spell_wcme_shield_strike'), (274336, 'spell_wcme_shield_strike'), (274297, 'spell_wcme_shield_strike'),
(274298, 'spell_wcme_shield_strike'), (274299, 'spell_wcme_shield_strike'), (274300, 'spell_wcme_shield_strike'),
(274301, 'spell_wcme_shield_strike'), (274302, 'spell_wcme_shield_strike'), (274303, 'spell_wcme_shield_strike'),
(276075, 'spell_wcme_fel_infused_attack'),
(271895, 'spell_wcme_dragon_warrior_roar'), (271912, 'spell_wcme_dragon_warrior_roar'),
(271913, 'spell_wcme_dragon_warrior_roar'), (271914, 'spell_wcme_dragon_warrior_roar'),
(271915, 'spell_wcme_dragon_warrior_roar'), (271916, 'spell_wcme_dragon_warrior_roar'),
(275358, 'spell_wcme_one_with_the_light');
