-- Every rank of an ability counts for its enchants (26 Dec 2026).
-- 1. Scripts that were bound to the first rank only: the same rows for the later ranks.
-- 2. Thunder Hide and Bloodbath: the trigger settings of the first rank for the later ranks.
-- 3. Living Lightning (86441-86448): the script that sends its strike to an enemy, as the other copies have.
-- 4. The Bloodbath enchant (1398215) taught the bleed (2304815); it now teaches Bloodbath (2304814).
-- 5. The gear shares of the abilities James cut on 26 Dec 2026; their points are in file 496.
-- Rules that name one rank only need no rows here: patches/I2-every-rank-counts.ps1 fills in the others at startup.
-- Safe to run again. Replayed on the test server, not tested in game.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 92816), ('spell_proc', 92817), ('spell_proc', 92818), ('spell_proc', 92819), ('spell_proc',
    92820), ('spell_proc', 92821), ('spell_proc', 92822), ('spell_proc', 92823), ('spell_proc', 92824),
    ('spell_proc', 92825), ('spell_proc', 2251024), ('spell_proc', 2251025), ('spell_proc', 2251026), ('spell_proc',
    2251027);

DELETE FROM `spell_proc` WHERE `SpellId` IN
    (92816, 92817, 92818, 92819, 92820, 92821, 92822, 92823, 92824, 92825, 2251024, 2251025, 2251026, 2251027);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`,
    `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(92816, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(92817, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(92818, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(92819, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(92820, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(92821, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(92822, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(92823, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(92824, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(92825, 0, 0, 0x0, 0x0, 0x0, 0x222bc, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 3000, 3),
(2251024, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(2251025, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(2251026, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0),
(2251027, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_prayer_of_preservation_hot' AND `spell_id` IN
    (888572, 888573, 888574, 888575, 888576, 888577);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(888572, 'spell_wcme_prayer_of_preservation_hot'),
(888573, 'spell_wcme_prayer_of_preservation_hot'),
(888574, 'spell_wcme_prayer_of_preservation_hot'),
(888575, 'spell_wcme_prayer_of_preservation_hot'),
(888576, 'spell_wcme_prayer_of_preservation_hot'),
(888577, 'spell_wcme_prayer_of_preservation_hot');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_loas_assault_offhand' AND `spell_id` IN
    (902239, 902240, 902241, 902242, 902243, 902244, 902245, 902246);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(902239, 'spell_wcme_loas_assault_offhand'),
(902240, 'spell_wcme_loas_assault_offhand'),
(902241, 'spell_wcme_loas_assault_offhand'),
(902242, 'spell_wcme_loas_assault_offhand'),
(902243, 'spell_wcme_loas_assault_offhand'),
(902244, 'spell_wcme_loas_assault_offhand'),
(902245, 'spell_wcme_loas_assault_offhand'),
(902246, 'spell_wcme_loas_assault_offhand');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_zandalari_glaive' AND `spell_id` IN
    (902253, 902254, 902255, 902256, 902257, 902258, 902247, 902248, 902249, 902250, 902251, 902252);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(902253, 'spell_wcme_zandalari_glaive'),
(902254, 'spell_wcme_zandalari_glaive'),
(902255, 'spell_wcme_zandalari_glaive'),
(902256, 'spell_wcme_zandalari_glaive'),
(902257, 'spell_wcme_zandalari_glaive'),
(902258, 'spell_wcme_zandalari_glaive'),
(902247, 'spell_wcme_zandalari_glaive'),
(902248, 'spell_wcme_zandalari_glaive'),
(902249, 'spell_wcme_zandalari_glaive'),
(902250, 'spell_wcme_zandalari_glaive'),
(902251, 'spell_wcme_zandalari_glaive'),
(902252, 'spell_wcme_zandalari_glaive');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_crusaders_promise' AND `spell_id` IN
    (985959, 985960, 985961, 985962, 985963, 985964, 985965, 985966, 985967, 985968, 985969, 985970);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(985959, 'spell_wcme_crusaders_promise'),
(985960, 'spell_wcme_crusaders_promise'),
(985961, 'spell_wcme_crusaders_promise'),
(985962, 'spell_wcme_crusaders_promise'),
(985963, 'spell_wcme_crusaders_promise'),
(985964, 'spell_wcme_crusaders_promise'),
(985965, 'spell_wcme_crusaders_promise'),
(985966, 'spell_wcme_crusaders_promise'),
(985967, 'spell_wcme_crusaders_promise'),
(985968, 'spell_wcme_crusaders_promise'),
(985969, 'spell_wcme_crusaders_promise'),
(985970, 'spell_wcme_crusaders_promise');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_bloodbath' AND `spell_id` IN
    (2251024, 2251025, 2251026, 2251027);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(2251024, 'spell_wcme_bloodbath'),
(2251025, 'spell_wcme_bloodbath'),
(2251026, 'spell_wcme_bloodbath'),
(2251027, 'spell_wcme_bloodbath');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_icy_penance_end' AND `spell_id` IN
    (302039, 302040, 302041, 302042);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(302039, 'spell_wcme_icy_penance_end'),
(302040, 'spell_wcme_icy_penance_end'),
(302041, 'spell_wcme_icy_penance_end'),
(302042, 'spell_wcme_icy_penance_end');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_frozen_light' AND `spell_id` IN
    (302043, 302044, 302045, 302046);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(302043, 'spell_wcme_frozen_light'),
(302044, 'spell_wcme_frozen_light'),
(302045, 'spell_wcme_frozen_light'),
(302046, 'spell_wcme_frozen_light');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_unholy_prayer' AND `spell_id` IN
    (92771, 92772, 92773, 92775, 92774, 92776);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(92771, 'spell_wcme_unholy_prayer'),
(92772, 'spell_wcme_unholy_prayer'),
(92773, 'spell_wcme_unholy_prayer'),
(92775, 'spell_wcme_unholy_prayer'),
(92774, 'spell_wcme_unholy_prayer'),
(92776, 'spell_wcme_unholy_prayer');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_storm_smash' AND `spell_id` IN
    (92807, 92808, 92809, 92810, 92811, 92812, 92813, 92814);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(92807, 'spell_wcme_storm_smash'),
(92808, 'spell_wcme_storm_smash'),
(92809, 'spell_wcme_storm_smash'),
(92810, 'spell_wcme_storm_smash'),
(92811, 'spell_wcme_storm_smash'),
(92812, 'spell_wcme_storm_smash'),
(92813, 'spell_wcme_storm_smash'),
(92814, 'spell_wcme_storm_smash');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_thunder_hide_cast' AND `spell_id` IN
    (92816, 92817, 92818, 92819, 92820, 92821, 92822, 92823, 92824, 92825);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(92816, 'spell_wcme_thunder_hide_cast'),
(92817, 'spell_wcme_thunder_hide_cast'),
(92818, 'spell_wcme_thunder_hide_cast'),
(92819, 'spell_wcme_thunder_hide_cast'),
(92820, 'spell_wcme_thunder_hide_cast'),
(92821, 'spell_wcme_thunder_hide_cast'),
(92822, 'spell_wcme_thunder_hide_cast'),
(92823, 'spell_wcme_thunder_hide_cast'),
(92824, 'spell_wcme_thunder_hide_cast'),
(92825, 'spell_wcme_thunder_hide_cast');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_sunburst' AND `spell_id` IN
    (301098, 301099, 301100, 301101, 301102, 301103, 301104);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(301098, 'spell_wcme_sunburst'),
(301099, 'spell_wcme_sunburst'),
(301100, 'spell_wcme_sunburst'),
(301101, 'spell_wcme_sunburst'),
(301102, 'spell_wcme_sunburst'),
(301103, 'spell_wcme_sunburst'),
(301104, 'spell_wcme_sunburst');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_tidal_shield' AND `spell_id` IN
    (978884, 978885, 978886, 978887, 978888, 978889, 978890, 978891);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(978884, 'spell_wcme_tidal_shield'),
(978885, 'spell_wcme_tidal_shield'),
(978886, 'spell_wcme_tidal_shield'),
(978887, 'spell_wcme_tidal_shield'),
(978888, 'spell_wcme_tidal_shield'),
(978889, 'spell_wcme_tidal_shield'),
(978890, 'spell_wcme_tidal_shield'),
(978891, 'spell_wcme_tidal_shield');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_spiteful_strike' AND `spell_id` IN
    (986331, 986332, 986333, 986334, 986335, 986336, 986337, 986338);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(986331, 'spell_wcme_spiteful_strike'),
(986332, 'spell_wcme_spiteful_strike'),
(986333, 'spell_wcme_spiteful_strike'),
(986334, 'spell_wcme_spiteful_strike'),
(986335, 'spell_wcme_spiteful_strike'),
(986336, 'spell_wcme_spiteful_strike'),
(986337, 'spell_wcme_spiteful_strike'),
(986338, 'spell_wcme_spiteful_strike');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_blind_revenge' AND `spell_id` IN
    (986339, 986340, 986341, 986342, 986343, 986344, 986345, 986346);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(986339, 'spell_wcme_blind_revenge'),
(986340, 'spell_wcme_blind_revenge'),
(986341, 'spell_wcme_blind_revenge'),
(986342, 'spell_wcme_blind_revenge'),
(986343, 'spell_wcme_blind_revenge'),
(986344, 'spell_wcme_blind_revenge'),
(986345, 'spell_wcme_blind_revenge'),
(986346, 'spell_wcme_blind_revenge');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_gunslinger_shot' AND `spell_id` IN
    (998100, 998101, 998102, 998103, 998104, 998105, 998106, 998107, 998108, 998109, 998110);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(998100, 'spell_wcme_gunslinger_shot'),
(998101, 'spell_wcme_gunslinger_shot'),
(998102, 'spell_wcme_gunslinger_shot'),
(998103, 'spell_wcme_gunslinger_shot'),
(998104, 'spell_wcme_gunslinger_shot'),
(998105, 'spell_wcme_gunslinger_shot'),
(998106, 'spell_wcme_gunslinger_shot'),
(998107, 'spell_wcme_gunslinger_shot'),
(998108, 'spell_wcme_gunslinger_shot'),
(998109, 'spell_wcme_gunslinger_shot'),
(998110, 'spell_wcme_gunslinger_shot');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_hoplite_ability' AND `spell_id` IN
    (978901, 978902, 978903, 978904, 978905, 978906, 978907, 978908, 978909, 978910, 978911, 978912, 978913, 978914,
    978915, 978916, 978917, 978918, 300804, 300805, 300806, 300807, 300808, 300809, 300810, 300811, 300812, 300813,
    300814, 300815);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(978901, 'spell_wcme_hoplite_ability'),
(978902, 'spell_wcme_hoplite_ability'),
(978903, 'spell_wcme_hoplite_ability'),
(978904, 'spell_wcme_hoplite_ability'),
(978905, 'spell_wcme_hoplite_ability'),
(978906, 'spell_wcme_hoplite_ability'),
(978907, 'spell_wcme_hoplite_ability'),
(978908, 'spell_wcme_hoplite_ability'),
(978909, 'spell_wcme_hoplite_ability'),
(978910, 'spell_wcme_hoplite_ability'),
(978911, 'spell_wcme_hoplite_ability'),
(978912, 'spell_wcme_hoplite_ability'),
(978913, 'spell_wcme_hoplite_ability'),
(978914, 'spell_wcme_hoplite_ability'),
(978915, 'spell_wcme_hoplite_ability'),
(978916, 'spell_wcme_hoplite_ability'),
(978917, 'spell_wcme_hoplite_ability'),
(978918, 'spell_wcme_hoplite_ability'),
(300804, 'spell_wcme_hoplite_ability'),
(300805, 'spell_wcme_hoplite_ability'),
(300806, 'spell_wcme_hoplite_ability'),
(300807, 'spell_wcme_hoplite_ability'),
(300808, 'spell_wcme_hoplite_ability'),
(300809, 'spell_wcme_hoplite_ability'),
(300810, 'spell_wcme_hoplite_ability'),
(300811, 'spell_wcme_hoplite_ability'),
(300812, 'spell_wcme_hoplite_ability'),
(300813, 'spell_wcme_hoplite_ability'),
(300814, 'spell_wcme_hoplite_ability'),
(300815, 'spell_wcme_hoplite_ability');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_w2c24_shadow_embrace_drain' AND `spell_id` IN
    (1581111, 1581112, 1581113, 1581114, 1581115, 1581116, 1581117, 1581118, 1581161, 1581162, 1581163, 1581164,
    1581165);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1581111, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581112, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581113, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581114, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581115, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581116, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581117, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581118, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581161, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581162, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581163, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581164, 'spell_wcme_w2c24_shadow_embrace_drain'),
(1581165, 'spell_wcme_w2c24_shadow_embrace_drain');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_living_lightning_fork' AND `spell_id` IN
    (86441, 86442, 86443, 86444, 86445, 86446, 86447, 86448);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(86441, 'spell_wcme_living_lightning_fork'),
(86442, 'spell_wcme_living_lightning_fork'),
(86443, 'spell_wcme_living_lightning_fork'),
(86444, 'spell_wcme_living_lightning_fork'),
(86445, 'spell_wcme_living_lightning_fork'),
(86446, 'spell_wcme_living_lightning_fork'),
(86447, 'spell_wcme_living_lightning_fork'),
(86448, 'spell_wcme_living_lightning_fork');

DELETE FROM `wcme_enchant_teach` WHERE `enchant_spell` = 1398215;
INSERT INTO `wcme_enchant_teach` (`enchant_spell`, `taught_spell`, `comment`) VALUES
(1398215, 2304814, 'Bloodbath: teaches Bloodbath, not the bleed it causes');

-- The Legendary Lava Sweep's spell has the 6 sec cooldown of Lava Lash, which it replaces, but not its shared category
-- (3768: Lava Lash, Upheaval, the other Lava Sweeps). Our rows are the client's with Category and CategoryRecoveryTime
-- set (strings blanked but the name); client-patch/racials.py makes the same change on the client.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1568910), ('spell_dbc', 2568910);
DELETE FROM `spell_dbc` WHERE `ID` IN (1568910, 2568910);
INSERT INTO `spell_dbc` VALUES
(1568910, 3768, 0, 0, 327696, 134218240, 1074266112, 0, 0, 0, 33554432, 25165824, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 6000, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 173555, 0, 31, 3, 2, 1, 1, 1, 0.0, 0.0, 0.0, 79, 24, 0, 0, 0, 0, 104, 6, 104, 0, 0, 0, 14, 0, 14, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21889, 0, 4720, 0, 50, 'Lava Sweep', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 4, 133, 1500, 0, 11, 0, 0, 4, 50, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.001, 0, 0),
(2568910, 3768, 0, 0, 327696, 134218240, 1074266112, 0, 0, 0, 33554432, 25165824, 2097152, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 6000, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 173555, 0, 31, 3, 0, 1, 1, 1, 0.0, 0.0, 0.0, 99, 49, -1, 0, 0, 0, 104, 6, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 21889, 0, 4720, 0, 50, 'Lava Sweep', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 4, 133, 1500, 0, 11, 0, 0, 4, 50, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- Shares of spell and attack power for the abilities James cut on 26 Dec 2026 (points: client-patch/tuning_rows.py; Frost
-- Bomb's shares are in file 523).
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 92584), ('spell_bonus_data', 94064), ('spell_bonus_data', 94065),
    ('spell_bonus_data', 94066), ('spell_bonus_data', 94067), ('spell_bonus_data', 94068),
    ('spell_bonus_data', 94069), ('spell_bonus_data', 94070), ('spell_bonus_data', 281809),
    ('spell_bonus_data', 281810), ('spell_bonus_data', 281811), ('spell_bonus_data', 281812),
    ('spell_bonus_data', 281813), ('spell_bonus_data', 281814), ('spell_bonus_data', 281815),
    ('spell_bonus_data', 281816), ('spell_bonus_data', 281817), ('spell_bonus_data', 281847),
    ('spell_bonus_data', 281848), ('spell_bonus_data', 281849), ('spell_bonus_data', 281850),
    ('spell_bonus_data', 281851), ('spell_bonus_data', 281852), ('spell_bonus_data', 281853),
    ('spell_bonus_data', 283006), ('spell_bonus_data', 285446), ('spell_bonus_data', 285450),
    ('spell_bonus_data', 285451), ('spell_bonus_data', 285452), ('spell_bonus_data', 285916),
    ('spell_bonus_data', 285922), ('spell_bonus_data', 285923), ('spell_bonus_data', 285924),
    ('spell_bonus_data', 285925), ('spell_bonus_data', 286153), ('spell_bonus_data', 286154),
    ('spell_bonus_data', 286155), ('spell_bonus_data', 286156), ('spell_bonus_data', 286157),
    ('spell_bonus_data', 286158), ('spell_bonus_data', 286159), ('spell_bonus_data', 286207),
    ('spell_bonus_data', 286208), ('spell_bonus_data', 286209), ('spell_bonus_data', 286210),
    ('spell_bonus_data', 286213), ('spell_bonus_data', 954250), ('spell_bonus_data', 954716),
    ('spell_bonus_data', 954717), ('spell_bonus_data', 954718), ('spell_bonus_data', 954719),
    ('spell_bonus_data', 954720), ('spell_bonus_data', 997177);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (
    92584, 94064, 94065, 94066, 94067, 94068, 94069, 94070, 281809, 281810,
    281811, 281812, 281813, 281814, 281815, 281816, 281817, 281847, 281848, 281849,
    281850, 281851, 281852, 281853, 283006, 285446, 285450, 285451, 285452, 285916,
    285922, 285923, 285924, 285925, 286153, 286154, 286155, 286156, 286157, 286158,
    286159, 286207, 286208, 286209, 286210, 286213, 954250, 954716, 954717, 954718,
    954719, 954720, 997177);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(92584, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(94064, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(94065, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(94066, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(94067, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(94068, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(94069, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(94070, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(281809, 0.054, 0, 0.035, 0, 'WCME: Hailstorm'),
(281810, 0.054, 0, 0.035, 0, 'WCME: Hailstorm'),
(281811, 0.054, 0, 0.035, 0, 'WCME: Hailstorm'),
(281812, 0.054, 0, 0.035, 0, 'WCME: Hailstorm'),
(281813, 0.054, 0, 0.035, 0, 'WCME: Hailstorm'),
(281814, 0.054, 0, 0.035, 0, 'WCME: Hailstorm'),
(281815, 0.054, 0, 0.035, 0, 'WCME: Hailstorm'),
(281816, 0.054, 0, 0.035, 0, 'WCME: Hailstorm'),
(281817, 0.054, 0, 0.035, 0, 'WCME: Hailstorm'),
(281847, 0.12, 0, 0, 0, 'WCME: Fire Storm'),
(281848, 0.12, 0, 0, 0, 'WCME: Fire Storm'),
(281849, 0.12, 0, 0, 0, 'WCME: Fire Storm'),
(281850, 0.12, 0, 0, 0, 'WCME: Fire Storm'),
(281851, 0.12, 0, 0, 0, 'WCME: Fire Storm'),
(281852, 0.12, 0, 0, 0, 'WCME: Fire Storm'),
(281853, 0.12, 0, 0, 0, 'WCME: Fire Storm'),
(283006, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(285446, 0.016, 0, 0.016, 0, 'WCME: Hammerstorm'),
(285450, 0.016, 0, 0.016, 0, 'WCME: Hammerstorm'),
(285451, 0.016, 0, 0.016, 0, 'WCME: Hammerstorm'),
(285452, 0.016, 0, 0.016, 0, 'WCME: Hammerstorm'),
(285916, 0.063, 0, 0.063, 0, 'WCME: Knifestorm'),
(285922, 0.063, 0, 0.063, 0, 'WCME: Knifestorm'),
(285923, 0.063, 0, 0.063, 0, 'WCME: Knifestorm'),
(285924, 0.063, 0, 0.063, 0, 'WCME: Knifestorm'),
(285925, 0.063, 0, 0.063, 0, 'WCME: Knifestorm'),
(286153, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(286154, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(286155, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(286156, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(286157, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(286158, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(286159, 0, 0.036, 0, 0.036, 'WCME: Venom Belch'),
(286207, 0.09, 0, 0, 0, 'WCME: Localized Storm'),
(286208, 0.09, 0, 0, 0, 'WCME: Localized Storm'),
(286209, 0.09, 0, 0, 0, 'WCME: Localized Storm'),
(286210, 0.09, 0, 0, 0, 'WCME: Localized Storm'),
(286213, 0.09, 0, 0, 0, 'WCME: Localized Storm'),
(954250, 0.15, 0, 0.15, 0, 'WCME: Dragon Roar'),
(954716, 0.15, 0, 0.15, 0, 'WCME: Dragon Roar'),
(954717, 0.15, 0, 0.15, 0, 'WCME: Dragon Roar'),
(954718, 0.15, 0, 0.15, 0, 'WCME: Dragon Roar'),
(954719, 0.15, 0, 0.15, 0, 'WCME: Dragon Roar'),
(954720, 0.15, 0, 0.15, 0, 'WCME: Dragon Roar'),
(997177, 0, 0.04, 0, 0.04, 'WCME: Shattered Veil');
