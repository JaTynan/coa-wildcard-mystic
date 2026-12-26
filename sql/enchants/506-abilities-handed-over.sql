-- Enchants whose text shows an ability the player never got, and swaps that stayed at the first rank (26 Dec 2026).
-- wcme_enchant_swap: original > 0 = the ability shows as its replacement, 0 = the ability is taught; both at the rank
-- that fits the level.
-- It is read from the build with patches/H0-abilities-handed-over.ps1; older servers ignore it.
-- With it, what those abilities lacked: Totemic Shatter (92274) breaks the totem and strikes, Festering Strike (81399)
-- spreads Infected Blood and Rabies and builds Blightheart, Ice Shock (978229) grows with combo points, Razzashi Talon
-- (983070) hits harder for each bleed, every rank of Dark Transfusion (978209) has its charges and its bonuses, Ebon
-- Dawn (984060) and its talent build Light and Shadow, Ghostly Blow (983240) shortens Ghostly Strike, and Mass
-- Razorlash, Ebon Dawn and Arcane Bullet take the shares of attack power and spell power in their texts.
-- Read at server start. Safe to run again. Replayed on the test server, not tested in game.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_proc', 983240), ('spell_proc', 984060), ('spell_proc', 985273),
    ('spell_proc', 985274), ('spell_proc', 285411), ('spell_bonus_data', 92276),
    ('spell_bonus_data', 92277), ('spell_bonus_data', 92278), ('spell_bonus_data', 92279),
    ('spell_bonus_data', 978643), ('spell_bonus_data', 978862), ('spell_bonus_data', 978863),
    ('spell_bonus_data', 978864), ('spell_bonus_data', 978865), ('spell_bonus_data', 978866),
    ('spell_bonus_data', 978867), ('spell_bonus_data', 978868), ('spell_bonus_data', 978869),
    ('spell_bonus_data', 978870), ('spell_bonus_data', 982450), ('spell_bonus_data', 982451),
    ('spell_bonus_data', 984061);

DELETE FROM `wcme_enchant_swap` WHERE `enchant_spell` IN
    (81399, 92274, 977906, 978209, 978227, 978229, 982375, 982448, 983070, 983240, 984060, 984165);
INSERT INTO `wcme_enchant_swap` (`enchant_spell`, `original`, `replacement`, `comment`) VALUES
(81399, 6807, 84443, 'Plague Bearer: Maul becomes Festering Strike'),
(92274, 0, 92487, 'Totemic Shatter: teaches Totemic Shatter: Magmatic Outburst'),
(92274, 0, 92488, 'Totemic Shatter: teaches Totemic Shatter: Savage Barbs'),
(92274, 0, 92489, 'Totemic Shatter: teaches Totemic Shatter: Boundless Thunder'),
(92274, 0, 92490, 'Totemic Shatter: teaches Totemic Shatter: Frigid Rain'),
(977906, 2098, 273872, 'Blood and Guts: Eviscerate becomes Disembowel'),
(978209, 15237, 978640, 'Dark Surgeon: Holy Nova becomes Holy Nova (Dark Transfusion)'),
(978227, 19434, 978862, 'Arcane Gunslinger: Aimed Shot becomes Arcane Bullet'),
(978229, 8056, 978643, 'Elemental Assassin: Frost Shock becomes Ice Shock'),
(982375, 0, 982377, 'Nesingwary''s Big Game Shot: teaches Big Game Shot'),
(982448, 954507, 982451, 'Razorlash: Mass Entanglement becomes Mass Razorlash'),
(983070, 1329, 983071, 'Blood for the Blood God: Mutilate becomes Razzashi Talon'),
(983240, 14251, 983241, 'Ghostly Blow: Riposte becomes Ghostly Blow'),
(984060, 2812, 984061, 'Ebon Dawn: Holy Wrath becomes Ebon Dawn'),
(984165, 845, 984167, 'Fel Corruption: Cleave becomes Fel Cleave');

DELETE FROM `spell_script_names` WHERE `spell_id` IN
    (-978643, 84443, 92278, 92487, 92488, 92489, 92490, 285411, 978920, 978921, 978922, 978923, 978924, 978925,
    978926, 978928, 978929, 978930, 978931, 978932, 978933, 978934, 978935, 978936, 983240, 984060, 985273,
    985274);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(-978643, 'spell_wcme_ice_shock_hit'),
(-978643, 'spell_wcme_ice_shock_tick'),
(84443, 'spell_wcme_festering_strike'),
(92278, 'spell_wcme_boundless_thunder'),
(92487, 'spell_wcme_totemic_shatter'),
(92488, 'spell_wcme_totemic_shatter'),
(92489, 'spell_wcme_totemic_shatter'),
(92490, 'spell_wcme_totemic_shatter'),
(285411, 'spell_wcme_dusk_and_dawn'),
(978920, 'spell_wcme_dark_transfusion'),
(978921, 'spell_wcme_dark_transfusion'),
(978922, 'spell_wcme_dark_transfusion'),
(978923, 'spell_wcme_dark_transfusion'),
(978924, 'spell_wcme_dark_transfusion'),
(978925, 'spell_wcme_dark_transfusion'),
(978926, 'spell_wcme_dark_transfusion'),
(978928, 'spell_wcme_dark_transfusion'),
(978929, 'spell_wcme_dark_transfusion_heal'),
(978930, 'spell_wcme_dark_transfusion_heal'),
(978931, 'spell_wcme_dark_transfusion_heal'),
(978932, 'spell_wcme_dark_transfusion_heal'),
(978933, 'spell_wcme_dark_transfusion_heal'),
(978934, 'spell_wcme_dark_transfusion_heal'),
(978935, 'spell_wcme_dark_transfusion_heal'),
(978936, 'spell_wcme_dark_transfusion_heal'),
(983240, 'spell_wcme_enchant_action'),
(984060, 'spell_wcme_dusk_and_dawn'),
(985273, 'spell_wcme_enchant_action'),
(985274, 'spell_wcme_blightheart');

-- Ghostly Blow: its ticks shorten Ghostly Strike with Deflection. Ebon Dawn and its talent: Light and Shadow.
-- Blightheart: each tick of Infected Blood gives a stack (985273, from Plague Bearer), Faerie Fire (Feral) uses 30.
DELETE FROM `spell_proc` WHERE `SpellId` IN (285411, 983240, 984060, 985273, 985274);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(285411, 34, 0, 0, 0, 0, 87376, 0, 1, 0, 0, 0, 0, 100, 0, 0),
(983240, 0, 0, 0, 0, 0, 0x40000, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(984060, 34, 0, 0, 0, 0, 87376, 0, 1, 0, 0, 0, 0, 100, 0, 0),
(985273, 0, 0, 0, 0, 0, 0x40000, 1, 2, 0, 0, 0, 0, 100, 0, 0),
(985274, 0, 7, 0, 0, 0, 87312, 0, 1, 0, 0, 0, 0, 100, 0, 0);
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 81399 AND `spell_effect` = 985273;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(81399, 985273, 2, 'WCME: Plague Bearer: Infected Blood builds Blightheart');
DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` IN (983240, 985273);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(983240, 0, '983242', 0, '', '13713 13853 13854 1113713 1113853 1113854 1213713 1213853 1213854 1313854', 100, 0,
    'reduce_cooldown', '14278 1114278 1214278 1464278', 1000, 'Ghostly Blow: its ticks shorten Ghostly Strike'),
(985273, 0, '81400', 0, '', '', 100, 0, 'cast_self', '985274', 0,
    'Plague Bearer: Infected Blood ticks build Blightheart');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 983070 AND `rule` = 250;
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(983070, 0, 250, 'damage', '983072 983073 983075 983076 983078 983079 983081 983082 983084 983085 983087 983088', 0, 0,
    '', '', '', 15, '', 4, 1, 'WCME: Razzashi Talon: 4 percent more for each of your bleeds on the target');

DELETE FROM `spell_bonus_data` WHERE `entry` IN
    (92276, 92277, 92278, 92279, 978643, 978862, 978863, 978864, 978865, 978866, 978867, 978868, 978869, 978870,
    982450, 982451, 984061);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(92276, 0.5, 0, 0.5, 0, 'WCME: Totemic Shatter: Magmatic Outburst'),
(92277, 0, 0.15, 0, 0.15, 'WCME: Totemic Shatter: Savage Barbs'),
(92278, 0.5, 0, 0.5, 0, 'WCME: Totemic Shatter: Boundless Thunder'),
(92279, 0.4, 0, 0.4, 0, 'WCME: Totemic Shatter: Frigid Rain'),
(978643, 0, 0, 0, 0, 'WCME: Ice Shock (its scripts add both shares)'),
(978862, 0.72, 0, 0.72, 0, 'WCME: Arcane Bullet, rank 1'),
(978863, 0.648, 0, 0.648, 0, 'WCME: Arcane Bullet, later ranks'),
(978864, 0.648, 0, 0.648, 0, 'WCME: Arcane Bullet, later ranks'),
(978865, 0.648, 0, 0.648, 0, 'WCME: Arcane Bullet, later ranks'),
(978866, 0.648, 0, 0.648, 0, 'WCME: Arcane Bullet, later ranks'),
(978867, 0.648, 0, 0.648, 0, 'WCME: Arcane Bullet, later ranks'),
(978868, 0.648, 0, 0.648, 0, 'WCME: Arcane Bullet, later ranks'),
(978869, 0.648, 0, 0.648, 0, 'WCME: Arcane Bullet, later ranks'),
(978870, 0.648, 0, 0.648, 0, 'WCME: Arcane Bullet, later ranks'),
(982450, 0, 0.05, 0, 0.05, 'WCME: Mass Razorlash: Razorvine'),
(982451, 0.06, 0, 0.06, 0, 'WCME: Mass Razorlash'),
(984061, 0.15, 0, 0.15, 0, 'WCME: Ebon Dawn');

-- The Holy Nova bonuses that already reached Dark Transfusion's first rank, on its other ranks and their heals.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 1010729 AND 1010824;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(1010729, 94018, 978920), (1010730, 94018, 978921), (1010731, 94018, 978922), (1010732, 94018, 978923),
(1010733, 94018, 978924), (1010734, 94018, 978925), (1010735, 94018, 978926), (1010736, 94018, 978928),
(1010737, 94018, 978929), (1010738, 94018, 978930), (1010739, 94018, 978931), (1010740, 94018, 978932),
(1010741, 94018, 978933), (1010742, 94018, 978934), (1010743, 94018, 978935), (1010744, 94018, 978936),
(1010745, 94023, 978920), (1010746, 94023, 978921), (1010747, 94023, 978922), (1010748, 94023, 978923),
(1010749, 94023, 978924), (1010750, 94023, 978925), (1010751, 94023, 978926), (1010752, 94023, 978928),
(1010753, 94023, 978929), (1010754, 94023, 978930), (1010755, 94023, 978931), (1010756, 94023, 978932),
(1010757, 94023, 978933), (1010758, 94023, 978934), (1010759, 94023, 978935), (1010760, 94023, 978936),
(1010761, 94029, 978920), (1010762, 94029, 978921), (1010763, 94029, 978922), (1010764, 94029, 978923),
(1010765, 94029, 978924), (1010766, 94029, 978925), (1010767, 94029, 978926), (1010768, 94029, 978928),
(1010769, 94029, 978929), (1010770, 94029, 978930), (1010771, 94029, 978931), (1010772, 94029, 978932),
(1010773, 94029, 978933), (1010774, 94029, 978934), (1010775, 94029, 978935), (1010776, 94029, 978936),
(1010777, 94030, 978920), (1010778, 94030, 978921), (1010779, 94030, 978922), (1010780, 94030, 978923),
(1010781, 94030, 978924), (1010782, 94030, 978925), (1010783, 94030, 978926), (1010784, 94030, 978928),
(1010785, 94030, 978929), (1010786, 94030, 978930), (1010787, 94030, 978931), (1010788, 94030, 978932),
(1010789, 94030, 978933), (1010790, 94030, 978934), (1010791, 94030, 978935), (1010792, 94030, 978936),
(1010793, 94031, 978920), (1010794, 94031, 978921), (1010795, 94031, 978922), (1010796, 94031, 978923),
(1010797, 94031, 978924), (1010798, 94031, 978925), (1010799, 94031, 978926), (1010800, 94031, 978928),
(1010801, 94031, 978929), (1010802, 94031, 978930), (1010803, 94031, 978931), (1010804, 94031, 978932),
(1010805, 94031, 978933), (1010806, 94031, 978934), (1010807, 94031, 978935), (1010808, 94031, 978936),
(1010809, 94038, 978920), (1010810, 94038, 978921), (1010811, 94038, 978922), (1010812, 94038, 978923),
(1010813, 94038, 978924), (1010814, 94038, 978925), (1010815, 94038, 978926), (1010816, 94038, 978928),
(1010817, 94038, 978929), (1010818, 94038, 978930), (1010819, 94038, 978931), (1010820, 94038, 978932),
(1010821, 94038, 978933), (1010822, 94038, 978934), (1010823, 94038, 978935), (1010824, 94038, 978936);
