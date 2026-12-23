-- Ability review batch 113 (23 Dec 2026), in two parts. Paraphrased; no tooltip text.

-- Part A
-- Ability review batch 113, group A (23 Dec 2026): the elemental Counters, Revenges and Ripostes and the six Blades
-- (copies of Counterattack, Revenge, Riposte and Bladestorm). Paraphrased; no tooltip text.
-- 1. Frost Counter (138043, 911760 to 911766) and Aether Counter (138047, 911840 to 911846): damage took all of your
--    spell power and no attack power. Now 0.39 of attack power plus 0.39 of spell power, as their text says and as the
--    four sister Counters do since file 288. Aether Revenge (138029, 910880 to 910888): the same fault; now 0.19 of
--    attack power and no spell power, as its text says and as its five sisters do. Live at the next start.
-- 2. All six Counters, all six Revenges and all six Ripostes (Flaming 910420, Frozen 910440, Thundering 910460,
--    Shadowed 910480, Dawning 910500, Mystic 910520): enchants and talents that list Counterattack, Revenge or Riposte
--    one by one left the copies out. Each gets one more rule, number 241, with the event, chance, cooldown and
--    conditions of its own rule. Counters: Guerilla Tactics (284026), Fetch Me Their Bones! (284454, 979786, 1587364),
--    Shieldsmasher (284468), Raptor's Fury (284484), Divine Ferocity (299956), Widowmaker (979019), Combat Rhythm
--    (1590263), Deadly Instinct (272361), Fire Watch (274471), Blood Tracker: Deadly Bite (1570395), Pestilent
--    Reprisal (299975, by script). Revenges: the Powerful, Critical, Hasty, Brutal, Accurate and Focused Revenge
--    enchants (91908, 91913, 91917, 91920, 91921, 91928), Glyph of Revenge (118515), Sword and Thunder (284435,
--    1587301), Revengeful Block (1180680), Revitalizing Revenge (1556004). Ripostes: Punisher (283883, 977894),
--    Instigator (977915), Deflection (965835 to 965837). Live at the next start. Until the build a Counter gets Deadly
--    Instinct's damage without using one of its charges. Some of these lists knew only the stock or only the CoA
--    ability. The same rules add the stock Counterattack (Fetch Me Their Bones! 284454 and 1587364, Combat Rhythm),
--    Mongoose Bite (Combat Rhythm), Revenge (Revitalizing Revenge, Sword and Thunder 1587301) and Devastate (Sword and
--    Thunder 1587301), and the CoA Counterattack and Execute (Shieldsmasher) and Revenge (Glyph of Revenge).
-- 3. Blades of Flame, Frost, Lightning, Shadow, Light and Magic (138090 to 138095; 913432 to 913449): being disarmed
--    ends them, as their text says and as Bladestorm does (script of batch 76). Hasty Bladestorm (98273) and A Quick
--    Death (1585060; it reached only the CoA Bladestorm, now the stock one too) count them, and Skull Crusher's cooldown
--    cut (2414045) reaches every Bladestorm. Whirling Bladestorm: the speed is in file 376 (its three links list the
--    Blades now). Live at the next start.
-- With the build (patch 55, batch 113 group A; patch 78): Whirling Bladestorm's knock-up from the Blades, and the enchant
-- scripts that look for Counterattack, Revenge or Riposte by name.
-- Safe to run again: 000-reset removes the owned rows, every WCME: rule, every spell_wcme_ binding, wcme_enchant_action
-- and wcme_spellaffect_dbc first; this file deletes its own rows before inserting. No core row is replaced. Not tested
-- in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_bonus_data', 911760),
('spell_bonus_data', 911761),
('spell_bonus_data', 911762),
('spell_bonus_data', 911763),
('spell_bonus_data', 911764),
('spell_bonus_data', 911765),
('spell_bonus_data', 911766),
('spell_bonus_data', 911840),
('spell_bonus_data', 911841),
('spell_bonus_data', 911842),
('spell_bonus_data', 911843),
('spell_bonus_data', 911844),
('spell_bonus_data', 911845),
('spell_bonus_data', 911846),
('spell_bonus_data', 910880),
('spell_bonus_data', 910881),
('spell_bonus_data', 910882),
('spell_bonus_data', 910883),
('spell_bonus_data', 910884),
('spell_bonus_data', 910885),
('spell_bonus_data', 910886),
('spell_bonus_data', 910887),
('spell_bonus_data', 910888),
('spell_dbc', 2414045);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (
    911760, 911761, 911762, 911763, 911764, 911765, 911766, 911840, 911841, 911842, 911843, 911844, 911845, 911846,
    910880, 910881, 910882, 910883, 910884, 910885, 910886, 910887, 910888);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(911760, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911761, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911762, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911763, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911764, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911765, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911766, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911840, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911841, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911842, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911843, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911844, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911845, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(911846, 0.39, 0, 0.39, 0, 'WCME: School Counter (tooltip: 0.39 of attack power plus spell power)'),
(910880, 0, 0, 0.19, 0, 'WCME: School Revenge (tooltip: 0.19 AP, no spell power)'),
(910881, 0, 0, 0.19, 0, 'WCME: School Revenge (tooltip: 0.19 AP, no spell power)'),
(910882, 0, 0, 0.19, 0, 'WCME: School Revenge (tooltip: 0.19 AP, no spell power)'),
(910883, 0, 0, 0.19, 0, 'WCME: School Revenge (tooltip: 0.19 AP, no spell power)'),
(910884, 0, 0, 0.19, 0, 'WCME: School Revenge (tooltip: 0.19 AP, no spell power)'),
(910885, 0, 0, 0.19, 0, 'WCME: School Revenge (tooltip: 0.19 AP, no spell power)'),
(910886, 0, 0, 0.19, 0, 'WCME: School Revenge (tooltip: 0.19 AP, no spell power)'),
(910887, 0, 0, 0.19, 0, 'WCME: School Revenge (tooltip: 0.19 AP, no spell power)'),
(910888, 0, 0, 0.19, 0, 'WCME: School Revenge (tooltip: 0.19 AP, no spell power)');

-- For the Revenge enchants the target is minus the first rank (every rank of that chain), as an unsigned number.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 980880 AND 980935;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(980880, 91908, 4294056516),
(980881, 91908, 4294056496),
(980882, 91908, 4294056476),
(980883, 91908, 4294056456),
(980884, 91908, 4294056436),
(980885, 91908, 4294056416),
(980886, 91913, 4294056516),
(980887, 91913, 4294056496),
(980888, 91913, 4294056476),
(980889, 91913, 4294056456),
(980890, 91913, 4294056436),
(980891, 91913, 4294056416),
(980892, 91917, 4294056516),
(980893, 91917, 4294056496),
(980894, 91917, 4294056476),
(980895, 91917, 4294056456),
(980896, 91917, 4294056436),
(980897, 91917, 4294056416),
(980898, 91920, 4294056516),
(980899, 91920, 4294056496),
(980900, 91920, 4294056476),
(980901, 91920, 4294056456),
(980902, 91920, 4294056436),
(980903, 91920, 4294056416),
(980904, 91921, 4294056516),
(980905, 91921, 4294056496),
(980906, 91921, 4294056476),
(980907, 91921, 4294056456),
(980908, 91921, 4294056436),
(980909, 91921, 4294056416),
(980910, 91928, 4294056516),
(980911, 91928, 4294056496),
(980912, 91928, 4294056476),
(980913, 91928, 4294056456),
(980914, 91928, 4294056436),
(980915, 91928, 4294056416),
(980916, 98273, 913432),
(980917, 98273, 913435),
(980918, 98273, 913438),
(980919, 98273, 913441),
(980920, 98273, 913444),
(980921, 98273, 913447),
(980922, 1585060, 50622),
(980923, 1585060, 844949),
(980924, 1585060, 913433),
(980925, 1585060, 913434),
(980926, 1585060, 913436),
(980927, 1585060, 913437),
(980928, 1585060, 913439),
(980929, 1585060, 913440),
(980930, 1585060, 913442),
(980931, 1585060, 913443),
(980932, 1585060, 913445),
(980933, 1585060, 913446),
(980934, 1585060, 913448),
(980935, 1585060, 913449);

-- Same event, chance, cooldown and conditions as each enchant's own rule for the original ability.
DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` = 241 AND `comment` LIKE 'WCME:%' AND `enchant_spell` IN (
    118515, 283883, 284026, 284435, 284454, 284468, 284484, 299956, 977894, 979019, 979786, 1180680, 1556004,
    1587301, 1587364, 1590263);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(284026, 0, 241, 'damage', 0,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 911780 '
    '911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 911820 911821 '
    '911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Guerilla Tactics: the elemental Counters count as Counterattack'),
(284454, 0, 241, 'damage', 0,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 '
    '911780 911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 '
    '911820 911821 911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846 '
    '19306 20909 20910 27067 48998 48999', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Fetch Me Their Bones! (talent): the stock and elemental Counterattacks'),
(284468, 0, 241, 'cast', 0,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 '
    '911780 911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 '
    '911820 911821 911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846 '
    '1119306 1120909 1120910 1127067 1148998 1148999 1105308 1120658 1120660 1120661 1120662 1125234 '
    '1125236 1147470 1147471', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Shieldsmasher: the CoA Counterattack and Execute, and the elemental Counters'),
(284484, 0, 241, 'direct_damage', 0,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 911780 '
    '911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 911820 911821 '
    '911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846', 100, 0,
    '', '', '', '', '284485', 0, 0,
    'WCME: Raptor''s Fury: the elemental Counters count as Counterattack'),
(299956, 0, 241, 'cast', 0,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 911780 '
    '911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 911820 911821 '
    '911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Divine Ferocity: the elemental Counters count as Counterattack'),
(979019, 0, 241, 'direct_damage', 0,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 911780 '
    '911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 911820 911821 '
    '911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846', 75.76, 0,
    '', '3674 3675 63668 63669 63670 63671 63672 284129 286172 286269 286387 286442 286443 286444 286445 286446 286447 979087 1590873', '', '', '', 0, 0,
    'WCME: Widowmaker: the elemental Counters count as Counterattack'),
(979786, 1, 241, 'damage', 0,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 911780 '
    '911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 911820 911821 '
    '911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Fetch Me Their Bones! (enchant 3888): the elemental Counters count as Counterattack'),
(1587364, 0, 241, 'damage', 0,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 '
    '911780 911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 '
    '911820 911821 911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846 '
    '19306 20909 20910 27067 48998 48999', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Fetch Me Their Bones! (enchant): the stock and elemental Counterattacks'),
(1590263, 0, 241, 'cast', 0,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 '
    '911780 911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 '
    '911820 911821 911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846 '
    '19306 20909 20910 27067 48998 48999 1495 14269 14270 14271 36916 53339', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Combat Rhythm: the stock Counterattack and Mongoose Bite, and the elemental Counters'),
(118515, 0, 241, 'cast', 0,
    '910780 910781 910782 910783 910784 910785 910786 910787 910788 910800 910801 910802 910803 910804 '
    '910805 910806 910807 910808 910820 910821 910822 910823 910824 910825 910826 910827 910828 910840 '
    '910841 910842 910843 910844 910845 910846 910847 910848 910860 910861 910862 910863 910864 910865 '
    '910866 910867 910868 910880 910881 910882 910883 910884 910885 910886 910887 910888 1106572 1106574 '
    '1107379 1111600 1111601 1125269 1125288 1130357 1157823', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Glyph of Revenge: the CoA and elemental Revenges'),
(284435, 0, 241, 'cast', 0,
    '910780 910781 910782 910783 910784 910785 910786 910787 910788 910800 910801 910802 910803 910804 910805 '
    '910806 910807 910808 910820 910821 910822 910823 910824 910825 910826 910827 910828 910840 910841 910842 '
    '910843 910844 910845 910846 910847 910848 910860 910861 910862 910863 910864 910865 910866 910867 910868 '
    '910880 910881 910882 910883 910884 910885 910886 910887 910888', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Sword and Thunder: the elemental Revenges count as Revenge'),
(1587301, 0, 241, 'cast', 0,
    '910780 910781 910782 910783 910784 910785 910786 910787 910788 910800 910801 910802 910803 910804 '
    '910805 910806 910807 910808 910820 910821 910822 910823 910824 910825 910826 910827 910828 910840 '
    '910841 910842 910843 910844 910845 910846 910847 910848 910860 910861 910862 910863 910864 910865 '
    '910866 910867 910868 910880 910881 910882 910883 910884 910885 910886 910887 910888 6572 6574 7379 '
    '11600 11601 25269 25288 30357 57823 20243 30016 30022 47497 47498', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Sword and Thunder (CoA): the stock Revenge and Devastate, and the elemental Revenges'),
(1180680, 0, 241, 'damage', 0,
    '910780 910781 910782 910783 910784 910785 910786 910787 910788 910800 910801 910802 910803 910804 910805 '
    '910806 910807 910808 910820 910821 910822 910823 910824 910825 910826 910827 910828 910840 910841 910842 '
    '910843 910844 910845 910846 910847 910848 910860 910861 910862 910863 910864 910865 910866 910867 910868 '
    '910880 910881 910882 910883 910884 910885 910886 910887 910888', 100, 0,
    '', '', '', '', '', 0, 0,
    'WCME: Revengeful Block: the elemental Revenges count as Revenge'),
(1556004, 0, 241, 'cast', 0,
    '910780 910781 910782 910783 910784 910785 910786 910787 910788 910800 910801 910802 910803 910804 '
    '910805 910806 910807 910808 910820 910821 910822 910823 910824 910825 910826 910827 910828 910840 '
    '910841 910842 910843 910844 910845 910846 910847 910848 910860 910861 910862 910863 910864 910865 '
    '910866 910867 910868 910880 910881 910882 910883 910884 910885 910886 910887 910888 6572 6574 7379 '
    '11600 11601 25269 25288 30357 57823', 100, 3000,
    '1155694', '', '', '', '', 0, 0,
    'WCME: Revitalizing Revenge: the stock and elemental Revenges'),
(1556004, 1, 241, 'cast', 0,
    '910780 910781 910782 910783 910784 910785 910786 910787 910788 910800 910801 910802 910803 910804 '
    '910805 910806 910807 910808 910820 910821 910822 910823 910824 910825 910826 910827 910828 910840 '
    '910841 910842 910843 910844 910845 910846 910847 910848 910860 910861 910862 910863 910864 910865 '
    '910866 910867 910868 910880 910881 910882 910883 910884 910885 910886 910887 910888 6572 6574 7379 '
    '11600 11601 25269 25288 30357 57823', 100, 3000,
    '1155694', '', '', '', '', 0, 0,
    'WCME: Revitalizing Revenge, second effect: the stock and elemental Revenges'),
(283883, 0, 241, 'hit', 0,
    '910420 910440 910460 910480 910500 910520', 100, 20000,
    '', '', 'target_player', '', '', 0, 0,
    'WCME: Punisher, players: the elemental Ripostes count as Riposte'),
(283883, 2, 241, 'hit', 0,
    '910420 910440 910460 910480 910500 910520', 100, 20000,
    '', '', 'target_not_player', '', '', 0, 0,
    'WCME: Punisher, others: the elemental Ripostes count as Riposte'),
(977894, 0, 241, 'hit', 0,
    '910420 910440 910460 910480 910500 910520', 100, 20000,
    '46860 973827', '', 'target_player', '', '', 0, 0,
    'WCME: Punisher (enchant 3745): the elemental Ripostes count as Riposte');

DELETE FROM `coa_mystic_enchant_bonus` WHERE `rule` = 241 AND `comment` LIKE 'WCME:%' AND
    `enchant_spell` IN (272361, 977915);
INSERT INTO `coa_mystic_enchant_bonus` (`enchant_spell`, `effect`, `rule`, `kind`, `spells`, `school_mask`, `use_mask`,
    `self_aura`, `target_aura`, `count_aura`, `count_mechanic`, `conditions`, `amount`, `multiplier`, `comment`) VALUES
(272361, 0, 241, 'damage',
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 911780 '
    '911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 911820 911821 '
    '911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846', 0, 0,
    '', '', '', 0, 'target_monster', 15, 1,
    'WCME: Deadly Instinct, more on monsters: the elemental Counters count as Counterattack'),
(272361, 1, 241, 'damage',
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 911780 '
    '911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 911820 911821 '
    '911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846', 0, 0,
    '', '', '', 0, '', 0, 1,
    'WCME: Deadly Instinct: the elemental Counters count as Counterattack'),
(977915, 0, 241, 'damage',
    '910420 910440 910460 910480 910500 910520', 0, 0,
    '', '', '', 0, 'target_health>75', 0, 1,
    'WCME: Instigator: the elemental Ripostes count as Riposte');

DELETE FROM `wcme_enchant_action` WHERE `rule` = 241 AND `enchant_spell` IN (274471, 965835, 965836, 965837, 1570395);
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(274471, 241,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 911780 '
    '911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 911820 911821 '
    '911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846', 0, '', '', 100, 0,
    'cast_target', '274476', 0,
    'WCME: Fire Watch: the elemental Counters count as Counterattack'),
(1570395, 241,
    '911740 911741 911742 911743 911744 911745 911746 911760 911761 911762 911763 911764 911765 911766 911780 '
    '911781 911782 911783 911784 911785 911786 911800 911801 911802 911803 911804 911805 911806 911820 911821 '
    '911822 911823 911824 911825 911826 911840 911841 911842 911843 911844 911845 911846', 0, '', '', 100, 0,
    'cast_target', '1570396', 0,
    'WCME: Blood Tracker: Deadly Bite: the elemental Counters count as Counterattack'),
(965835, 241,
    '910420 910440 910460 910480 910500 910520', 0, '', '', 33, 0,
    'reduce_cooldown', '14278 865819 965819 980664 982165 1114278 1214278 1398241 1464278', 3000,
    'WCME: Deflection rank 1: the elemental Ripostes count as Riposte'),
(965836, 241,
    '910420 910440 910460 910480 910500 910520', 0, '', '', 66, 0,
    'reduce_cooldown', '14278 865819 965819 980664 982165 1114278 1214278 1398241 1464278', 3000,
    'WCME: Deflection rank 2: the elemental Ripostes count as Riposte'),
(965837, 241,
    '910420 910440 910460 910480 910500 910520', 0, '', '', 100, 0,
    'reduce_cooldown', '14278 865819 965819 980664 982165 1114278 1214278 1398241 1464278', 3000,
    'WCME: Deflection rank 3: the elemental Ripostes count as Riposte');

-- Skull Crusher: its cooldown cut reaches every Bladestorm and every Death Wish by class flag (each named one version).
DELETE FROM `spell_dbc` WHERE `ID` = 2414045;
INSERT INTO `spell_dbc` VALUES
(2414045, 0, 0, 0, 2214592896, 0, 0, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 13, 0.0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 197, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, -4001, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1048576, 16384, 0, 21233, 0, 5848, 0, 0, 'Skull crusher cdr delayed CDR payload', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b76a_bladestorm_disarm' AND `spell_id` IN (
    913432, 913435, 913438, 913441, 913444, 913447, 913433, 913436, 913439, 913442, 913445, 913448);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(913432, 'spell_wcme_b76a_bladestorm_disarm'),
(913435, 'spell_wcme_b76a_bladestorm_disarm'),
(913438, 'spell_wcme_b76a_bladestorm_disarm'),
(913441, 'spell_wcme_b76a_bladestorm_disarm'),
(913444, 'spell_wcme_b76a_bladestorm_disarm'),
(913447, 'spell_wcme_b76a_bladestorm_disarm'),
(913433, 'spell_wcme_b76a_bladestorm_disarm'),
(913436, 'spell_wcme_b76a_bladestorm_disarm'),
(913439, 'spell_wcme_b76a_bladestorm_disarm'),
(913442, 'spell_wcme_b76a_bladestorm_disarm'),
(913445, 'spell_wcme_b76a_bladestorm_disarm'),
(913448, 'spell_wcme_b76a_bladestorm_disarm');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b58a_bladestorm_knock' AND `spell_id` IN (
    913433, 913434, 913436, 913437, 913439, 913440, 913442, 913443, 913445, 913446, 913448, 913449);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(913433, 'spell_wcme_b58a_bladestorm_knock'),
(913434, 'spell_wcme_b58a_bladestorm_knock'),
(913436, 'spell_wcme_b58a_bladestorm_knock'),
(913437, 'spell_wcme_b58a_bladestorm_knock'),
(913439, 'spell_wcme_b58a_bladestorm_knock'),
(913440, 'spell_wcme_b58a_bladestorm_knock'),
(913442, 'spell_wcme_b58a_bladestorm_knock'),
(913443, 'spell_wcme_b58a_bladestorm_knock'),
(913445, 'spell_wcme_b58a_bladestorm_knock'),
(913446, 'spell_wcme_b58a_bladestorm_knock'),
(913448, 'spell_wcme_b58a_bladestorm_knock'),
(913449, 'spell_wcme_b58a_bladestorm_knock');

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b50o_pestilent_counterattack' AND `spell_id` IN (
    911740, 911741, 911742, 911743, 911744, 911745, 911746, 911760, 911761, 911762, 911763, 911764, 911765, 911766,
    911780, 911781, 911782, 911783, 911784, 911785, 911786, 911800, 911801, 911802, 911803, 911804, 911805, 911806,
    911820, 911821, 911822, 911823, 911824, 911825, 911826, 911840, 911841, 911842, 911843, 911844, 911845, 911846);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(911740, 'spell_wcme_b50o_pestilent_counterattack'),
(911741, 'spell_wcme_b50o_pestilent_counterattack'),
(911742, 'spell_wcme_b50o_pestilent_counterattack'),
(911743, 'spell_wcme_b50o_pestilent_counterattack'),
(911744, 'spell_wcme_b50o_pestilent_counterattack'),
(911745, 'spell_wcme_b50o_pestilent_counterattack'),
(911746, 'spell_wcme_b50o_pestilent_counterattack'),
(911760, 'spell_wcme_b50o_pestilent_counterattack'),
(911761, 'spell_wcme_b50o_pestilent_counterattack'),
(911762, 'spell_wcme_b50o_pestilent_counterattack'),
(911763, 'spell_wcme_b50o_pestilent_counterattack'),
(911764, 'spell_wcme_b50o_pestilent_counterattack'),
(911765, 'spell_wcme_b50o_pestilent_counterattack'),
(911766, 'spell_wcme_b50o_pestilent_counterattack'),
(911780, 'spell_wcme_b50o_pestilent_counterattack'),
(911781, 'spell_wcme_b50o_pestilent_counterattack'),
(911782, 'spell_wcme_b50o_pestilent_counterattack'),
(911783, 'spell_wcme_b50o_pestilent_counterattack'),
(911784, 'spell_wcme_b50o_pestilent_counterattack'),
(911785, 'spell_wcme_b50o_pestilent_counterattack'),
(911786, 'spell_wcme_b50o_pestilent_counterattack'),
(911800, 'spell_wcme_b50o_pestilent_counterattack'),
(911801, 'spell_wcme_b50o_pestilent_counterattack'),
(911802, 'spell_wcme_b50o_pestilent_counterattack'),
(911803, 'spell_wcme_b50o_pestilent_counterattack'),
(911804, 'spell_wcme_b50o_pestilent_counterattack'),
(911805, 'spell_wcme_b50o_pestilent_counterattack'),
(911806, 'spell_wcme_b50o_pestilent_counterattack'),
(911820, 'spell_wcme_b50o_pestilent_counterattack'),
(911821, 'spell_wcme_b50o_pestilent_counterattack'),
(911822, 'spell_wcme_b50o_pestilent_counterattack'),
(911823, 'spell_wcme_b50o_pestilent_counterattack'),
(911824, 'spell_wcme_b50o_pestilent_counterattack'),
(911825, 'spell_wcme_b50o_pestilent_counterattack'),
(911826, 'spell_wcme_b50o_pestilent_counterattack'),
(911840, 'spell_wcme_b50o_pestilent_counterattack'),
(911841, 'spell_wcme_b50o_pestilent_counterattack'),
(911842, 'spell_wcme_b50o_pestilent_counterattack'),
(911843, 'spell_wcme_b50o_pestilent_counterattack'),
(911844, 'spell_wcme_b50o_pestilent_counterattack'),
(911845, 'spell_wcme_b50o_pestilent_counterattack'),
(911846, 'spell_wcme_b50o_pestilent_counterattack');

-- Part B
-- Ability review batch 113, group B (23 Dec 2026): Mystic Shield Slam, the six Flurries, Boltripper, Arcane Bullet and
-- Frostbound Shot, elemental copies of Shield Slam, Fan of Knives, Rip and Aimed Shot. Paraphrased; no tooltip text.
-- 1. Mystic Shield Slam (138035, 911000 to 911007; Mystic Enchant 852134 teaches it): it made no extra threat, nor did
--    Lightbound Shield Slam (910980 to 910987). Both make 40% more now (assumed: the text gives no number), as Blazing,
--    Glacial, Tempest and Umbral Shield Slam do since file 288. Damage with block value, the dispel and the cooldown
--    were right. Live at the next start.
-- 2. Flurry of Fire, Ice, Lightning, Shadow, Light and Magic (138060 to 138065, 913050 to 913055; Mystic Enchants
--    852153 to 852158): only the main-hand weapon was thrown. The client's own off-hand throws (913044 to 913049) go
--    out with them now, as Fan of Knives' does (core link 51723 to 52874): 45% of the off-hand weapon, half as much
--    again with a dagger. Subtle Fan of Knives (101047) lowers their threat too. The Fan of Knives that Soul of The
--    Warden (81168) teaches (81257) had the same gap; its off-hand throw (84474) follows the level like the main hand.
--    Live at the next start.
-- 3. Boltripper (50005, 904100 to 904110; Mystic Enchant 852020): each tick had only the rank's flat damage. It takes
--    1.28% of attack power plus spell power for each combo point now, by the script its five sisters use since batch
--    31 (file 350). That script is in patch 55 already; live at the next start of any server build that has it.
-- 4. Arcane Bullet (50036, 904720 to 904728; Mystic Enchant 852051) and Frostbound Shot (50040, 904800 to 904808;
--    852055): the healing reduction joins the group that does not stack (1061), live at the next start. The 20% of
--    ranged attack power that the text adds needs the build (patch 55), for Stormbound Shot (904820) as well.
-- 5. Enchants and talents that list Shield Slam, Rip or Aimed Shot spell by spell left the elemental copies out, all
--    six of each kind. They count now, live at the next start:
--    Shield Slam: the Powerful, Critical, Hasty, Brutal, Accurate and Focused enchants (95579, 95584, 95588, 95591,
--    95592, 95599), Wind Slam, Fiery Bash, Shield of the Emperor, Stormgarde, Revengeful Sentinel, Enduring Aegis.
--    Rip: the Accurate, Accrual and Focused enchants (88486, 88492, 88493), Bathe in Blood, Fury of the King, Fangs of
--    Ashamane, Guile of Elune, Primal Frenzy, Omen of Fatality.
--    Aimed Shot: the Powerful, Critical, Hasty, Concentrated, Brutal, Accurate and Focused enchants (95865, 95870,
--    95874, 95876, 95877, 95878, 95885), Arcane Shelling, Trick Shot, Engaging Shots, Empowered Light, Grove Ranger,
--    Enhanced Marksmanship, Rune-etched Bullets, Fetch Me Their Bones!, Blood Hunting, Consecrated Target, Widowmaker,
--    Arctic Stalker, Power Through, Nesingwary's Big Game Shot.
--    Revengeful Sentinel also counts the CoA Shield Slam, which its list lacked.
--    With the build (patches 55 and 78): Relentless, Controlled Aggression, Shield Finesse, Crimson Defender, Spartan
--    Smash, Savage Momentum, Fiery Shrapnel, Tundra Tracker, Wild Wrath and the worldforged enchants.
-- Safe to run again: 000-reset removes the WCME: links and rules, the owned rows, wcme_enchant_action and
-- wcme_spellaffect_dbc first; this file deletes its own rows before inserting. No core row is replaced.
-- Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_threat', 910980), ('spell_threat', 910981), ('spell_threat', 910982), ('spell_threat', 910983),
('spell_threat', 910984), ('spell_threat', 910985), ('spell_threat', 910986), ('spell_threat', 910987),
('spell_threat', 911000), ('spell_threat', 911001), ('spell_threat', 911002), ('spell_threat', 911003),
('spell_threat', 911004), ('spell_threat', 911005), ('spell_threat', 911006), ('spell_threat', 911007),
('spell_group', 904720), ('spell_group', 904800), ('spell_dbc', 84474);

-- 1. Mystic and Lightbound Shield Slam: 40% more threat, as their four sisters (file 288).
DELETE FROM `spell_threat` WHERE `entry` BETWEEN 910980 AND 910987 OR `entry` BETWEEN 911000 AND 911007;
INSERT INTO `spell_threat` (`entry`, `flatMod`, `pctMod`, `apPctMod`) VALUES
(910980, 0, 1.4, 0),
(910981, 0, 1.4, 0),
(910982, 0, 1.4, 0),
(910983, 0, 1.4, 0),
(910984, 0, 1.4, 0),
(910985, 0, 1.4, 0),
(910986, 0, 1.4, 0),
(910987, 0, 1.4, 0),
(911000, 0, 1.4, 0),
(911001, 0, 1.4, 0),
(911002, 0, 1.4, 0),
(911003, 0, 1.4, 0),
(911004, 0, 1.4, 0),
(911005, 0, 1.4, 0),
(911006, 0, 1.4, 0),
(911007, 0, 1.4, 0);

-- 2. The off-hand throws of the Flurries and of Soul of The Warden's Fan of Knives (type 0: cast with the ability).
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (913050, 913051, 913052, 913053, 913054, 913055, 81257) AND
    `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(913050, 913044, 0, 'WCME: Flurry of Fire: the off-hand weapon is thrown too'),
(913051, 913045, 0, 'WCME: Flurry of Ice: the off-hand weapon is thrown too'),
(913052, 913046, 0, 'WCME: Flurry of Lightning: the off-hand weapon is thrown too'),
(913053, 913047, 0, 'WCME: Flurry of Shadow: the off-hand weapon is thrown too'),
(913054, 913048, 0, 'WCME: Flurry of Light: the off-hand weapon is thrown too'),
(913055, 913049, 0, 'WCME: Flurry of Magic: the off-hand weapon is thrown too'),
(81257, 84474, 0, 'WCME: Fan of Knives (81257): the off-hand weapon is thrown too');

-- 84474: the off-hand throw, 10% plus 1% a level like 81257 (it was a flat 70%).
DELETE FROM `spell_dbc` WHERE `ID` = 84474;
INSERT INTO `spell_dbc` VALUES
(84474, 0, 0, 0, 65552, 16, 1073741824, 83886592, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 2, 18.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 41105, 0, 31, 0, 0, 1, 0, 0, 1.0, 0.0, 0.0, 9, 0, 0, 0, 0, 0, 18, 0, 0, 16, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12318, 0, 2904, 0, 0, 'Fan of Knives', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 8, 0, 262144, 0, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- 3. Boltripper: the attack power and spell power per combo point of its five sisters (file 350).
DELETE FROM `spell_script_names` WHERE `spell_id` = -904100 AND `ScriptName` = 'spell_wcme_b31a_ripper';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (-904100, 'spell_wcme_b31a_ripper');

-- 4. Arcane Bullet and Frostbound Shot: the group of healing reductions that do not stack.
DELETE FROM `spell_group` WHERE `id` = 1061 AND `spell_id` IN (904720, 904800);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES (1061, 904720), (1061, 904800);

-- Modifiers that name their spells one by one. The target is minus the first rank (every rank of that chain), written
-- as an unsigned number; the off-hand throws have no ranks.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 981180 AND 981299;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(981180, 95579, 4294056396),
(981181, 95579, 4294056376),
(981182, 95579, 4294056356),
(981183, 95579, 4294056336),
(981184, 95579, 4294056316),
(981185, 95579, 4294056296),
(981186, 95584, 4294056396),
(981187, 95584, 4294056376),
(981188, 95584, 4294056356),
(981189, 95584, 4294056336),
(981190, 95584, 4294056316),
(981191, 95584, 4294056296),
(981192, 95588, 4294056396),
(981193, 95588, 4294056376),
(981194, 95588, 4294056356),
(981195, 95588, 4294056336),
(981196, 95588, 4294056316),
(981197, 95588, 4294056296),
(981198, 95591, 4294056396),
(981199, 95591, 4294056376),
(981200, 95591, 4294056356),
(981201, 95591, 4294056336),
(981202, 95591, 4294056316),
(981203, 95591, 4294056296),
(981204, 95592, 4294056396),
(981205, 95592, 4294056376),
(981206, 95592, 4294056356),
(981207, 95592, 4294056336),
(981208, 95592, 4294056316),
(981209, 95592, 4294056296),
(981210, 95599, 4294056396),
(981211, 95599, 4294056376),
(981212, 95599, 4294056356),
(981213, 95599, 4294056336),
(981214, 95599, 4294056316),
(981215, 95599, 4294056296),
(981216, 88486, 4294063296),
(981217, 88486, 4294063276),
(981218, 88486, 4294063256),
(981219, 88486, 4294063236),
(981220, 88486, 4294063216),
(981221, 88486, 4294063196),
(981222, 88492, 4294063296),
(981223, 88492, 4294063276),
(981224, 88492, 4294063256),
(981225, 88492, 4294063236),
(981226, 88492, 4294063216),
(981227, 88492, 4294063196),
(981228, 88493, 4294063296),
(981229, 88493, 4294063276),
(981230, 88493, 4294063256),
(981231, 88493, 4294063236),
(981232, 88493, 4294063216),
(981233, 88493, 4294063196),
(981234, 983095, 4294063296),
(981235, 983095, 4294063276),
(981236, 983095, 4294063256),
(981237, 983095, 4294063236),
(981238, 983095, 4294063216),
(981239, 983095, 4294063196),
(981240, 95865, 4294062576),
(981241, 95865, 4294062556),
(981242, 95865, 4294062536),
(981243, 95865, 4294062516),
(981244, 95865, 4294062496),
(981245, 95865, 4294062476),
(981246, 95870, 4294062576),
(981247, 95870, 4294062556),
(981248, 95870, 4294062536),
(981249, 95870, 4294062516),
(981250, 95870, 4294062496),
(981251, 95870, 4294062476),
(981252, 95874, 4294062576),
(981253, 95874, 4294062556),
(981254, 95874, 4294062536),
(981255, 95874, 4294062516),
(981256, 95874, 4294062496),
(981257, 95874, 4294062476),
(981258, 95876, 4294062576),
(981259, 95876, 4294062556),
(981260, 95876, 4294062536),
(981261, 95876, 4294062516),
(981262, 95876, 4294062496),
(981263, 95876, 4294062476),
(981264, 95877, 4294062576),
(981265, 95877, 4294062556),
(981266, 95877, 4294062536),
(981267, 95877, 4294062516),
(981268, 95877, 4294062496),
(981269, 95877, 4294062476),
(981270, 95878, 4294062576),
(981271, 95878, 4294062556),
(981272, 95878, 4294062536),
(981273, 95878, 4294062516),
(981274, 95878, 4294062496),
(981275, 95878, 4294062476),
(981276, 95885, 4294062576),
(981277, 95885, 4294062556),
(981278, 95885, 4294062536),
(981279, 95885, 4294062516),
(981280, 95885, 4294062496),
(981281, 95885, 4294062476),
(981282, 274589, 4294062576),
(981283, 274589, 4294062556),
(981284, 274589, 4294062536),
(981285, 274589, 4294062516),
(981286, 274589, 4294062496),
(981287, 274589, 4294062476),
(981288, 979211, 4294062576),
(981289, 979211, 4294062556),
(981290, 979211, 4294062536),
(981291, 979211, 4294062516),
(981292, 979211, 4294062496),
(981293, 979211, 4294062476),
(981294, 101047, 913044),
(981295, 101047, 913045),
(981296, 101047, 913046),
(981297, 101047, 913047),
(981298, 101047, 913048),
(981299, 101047, 913049);

-- Rules that list their spells: the same rule once more for the elemental copies. The engine takes the first rule that
-- fits; these spells are in none of the earlier lists.
DELETE FROM `coa_mystic_enchant_proc` WHERE `rule` BETWEEN 220 AND 229 AND `comment` LIKE 'WCME:%' AND
    `enchant_spell` IN (
    284261, 284690, 284794, 982670, 1588133, 284979, 982875, 1588604, 299130, 1584825, 278660, 278665, 965207,
    965209, 1584951, 1590210, 272141, 275361, 276890, 277863, 278250, 284454, 1587364, 285068, 1588872, 299926,
    979019, 299920, 1180230);
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(284261, 0, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 0, '', '', '', '284261', '284263', 0, 0,
    'WCME: Wind Slam (284261): the elemental Shield Slams'),
(284690, 0, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Fiery Bash (284690): the elemental Shield Slams'),
(284794, 0, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Shield of the Emperor (284794): the elemental Shield Slams'),
(284794, 1, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Shield of the Emperor (284794): the elemental Shield Slams'),
(982670, 0, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Shield of the Emperor (982670): the elemental Shield Slams'),
(982670, 1, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Shield of the Emperor (982670): the elemental Shield Slams'),
(1588133, 0, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Shield of the Emperor (1588133): the elemental Shield Slams'),
(284979, 0, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 2000, 
    '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 '
    '1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281',
    '', '', '', '', 0, 0,
    'WCME: Stormgarde (284979): the elemental Shield Slams'),
(284979, 1, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 2000, 
    '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 '
    '1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281',
    '', '', '', '', 0, 0,
    'WCME: Stormgarde (284979): the elemental Shield Slams'),
(982875, 0, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 2000, 
    '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 '
    '1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281',
    '', '', '', '', 0, 0,
    'WCME: Stormgarde (982875): the elemental Shield Slams'),
(982875, 1, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 2000, 
    '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 '
    '1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281',
    '', '', '', '', 0, 0,
    'WCME: Stormgarde (982875): the elemental Shield Slams'),
(1588604, 0, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 2000, 
    '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 '
    '1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281',
    '', '', '', '', 0, 0,
    'WCME: Stormgarde (1588604): the elemental Shield Slams'),
(1588604, 1, 220, 'direct_damage', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 2000, 
    '324 325 905 945 8134 10431 10432 25469 25472 49280 49281 688216 688217 688218 688219 1100324 1100325 '
    '1100905 1100945 1108134 1110431 1110432 1125469 1125472 1149280 1149281',
    '', '', '', '', 0, 0,
    'WCME: Stormgarde (1588604): the elemental Shield Slams'),
(299130, 0, 220, 'cast', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007 1123922 1123923 1123924 1123925 1125258 1130356 1147487 1147488',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Revengeful Sentinel (299130): the CoA and elemental Shield Slams'),
(1584825, 0, 220, 'cast', 0,
    '910900 910901 910902 910903 910904 910905 910906 910907 910920 910921 910922 910923 910924 910925 910926 '
    '910927 910940 910941 910942 910943 910944 910945 910946 910947 910960 910961 910962 910963 910964 910965 '
    '910966 910967 910980 910981 910982 910983 910984 910985 910986 910987 911000 911001 911002 911003 911004 '
    '911005 911006 911007',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Enduring Aegis (1584825): the elemental Shield Slams'),
(278660, 0, 220, 'cast', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    100, 0, '50334 1150334', '', '', '', '', 0, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 1, 220, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    20, 0, '', '', 'stacks:278661>=1', '', '', 0, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 220, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    100, 0, '', '', 'target_player stacks:278661>=5', '', '278662', 25, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 221, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    80, 0, '', '', 'target_player stacks:278661=4', '', '278662', 25, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 222, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    60, 0, '', '', 'target_player stacks:278661=3', '', '278662', 25, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 223, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    40, 0, '', '', 'target_player stacks:278661=2', '', '278662', 25, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 224, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    20, 0, '', '', 'target_player stacks:278661=1', '', '278662', 25, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 225, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    100, 0, '', '', 'target_not_player stacks:278661>=5', '', '278662', 100, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 226, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    80, 0, '', '', 'target_not_player stacks:278661=4', '', '278662', 100, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 227, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    60, 0, '', '', 'target_not_player stacks:278661=3', '', '278662', 100, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 228, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    40, 0, '', '', 'target_not_player stacks:278661=2', '', '278662', 100, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278660, 2, 229, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    20, 0, '', '', 'target_not_player stacks:278661=1', '', '278662', 100, 0,
    'WCME: Fury of the King (278660): the elemental Rips'),
(278665, 0, 220, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    100, 3000, '', '', '', '', '', 0, 0,
    'WCME: Fangs of Ashamane (278665): the elemental Rips'),
(965207, 0, 220, 'critical_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Guile of Elune (965207): the elemental Rips'),
(965209, 0, 220, 'critical_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Guile of Elune (965209): the elemental Rips'),
(1584951, 0, 220, 'damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Primal Frenzy (1584951): the elemental Rips'),
(1590210, 0, 220, 'periodic_damage', 0,
    '904000 904001 904002 904003 904004 904005 904006 904007 904008 904009 904010 904020 904021 904022 904023 '
    '904024 904025 904026 904027 904028 904029 904030 904040 904041 904042 904043 904044 904045 904046 904047 '
    '904048 904049 904050 904060 904061 904062 904063 904064 904065 904066 904067 904068 904069 904070 904080 '
    '904081 904082 904083 904084 904085 904086 904087 904088 904089 904090 904100 904101 904102 904103 904104 '
    '904105 904106 904107 904108 904109 904110',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Omen of Fatality (1590210): the elemental Rips'),
(272141, 0, 220, 'cast', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 1000, '', '', 'target_not_player', '', '', 0, 0,
    'WCME: Engaging Shots (272141): the elemental Aimed Shots'),
(272141, 0, 221, 'cast', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 1000, '', '', 'target_player', '', '272144', 0, 0,
    'WCME: Engaging Shots (272141): the elemental Aimed Shots'),
(275361, 0, 220, 'cast', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Empowered Light (275361): the elemental Aimed Shots'),
(276890, 0, 220, 'cast', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Grove Ranger (276890): the elemental Aimed Shots'),
(277863, 0, 220, 'damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Enhanced Marksmanship (277863): the elemental Aimed Shots'),
(278250, 0, 220, 'cast', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Rune-etched Bullets (278250): the elemental Aimed Shots'),
(284454, 0, 220, 'damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Fetch Me Their Bones! (284454): the elemental Aimed Shots'),
(1587364, 0, 220, 'damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Fetch Me Their Bones! (1587364): the elemental Aimed Shots'),
(285068, 0, 220, 'critical_damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '63468', '', '', '', 0, 0,
    'WCME: Blood Hunting (285068): the elemental Aimed Shots'),
(285068, 1, 220, 'critical_damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '63468', '', '', '983038 983039 983040', 0, 0,
    'WCME: Blood Hunting (285068): the elemental Aimed Shots'),
(1588872, 0, 220, 'critical_damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '63468', '', '', '983038 983039 983040', 0, 0,
    'WCME: Blood Hunting (1588872): the elemental Aimed Shots'),
(299926, 0, 220, 'damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Consecrated Target (299926): the elemental Aimed Shots'),
(979019, 0, 220, 'direct_damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    75.76, 0, '', 
    '3674 3675 63668 63669 63670 63671 63672 284129 286172 286269 286387 286442 286443 286444 286445 286446 '
    '286447 979087 1590873',
    '', '', '', 0, 0,
    'WCME: Widowmaker (979019): the elemental Aimed Shots'),
(299920, 0, 220, 'damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Arctic Stalker (299920): the elemental Aimed Shots'),
(1180230, 0, 220, 'damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Power Through (1180230): the elemental Aimed Shots'),
(1180230, 1, 220, 'damage', 0,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Power Through (1180230): the elemental Aimed Shots');

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 982375 AND `rule` = 220;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`,
    `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(982375, 220,
    '904720 904721 904722 904723 904724 904725 904726 904727 904728 904740 904741 904742 904743 904744 904745 '
    '904746 904747 904748 904760 904761 904762 904763 904764 904765 904766 904767 904768 904780 904781 904782 '
    '904783 904784 904785 904786 904787 904788 904800 904801 904802 904803 904804 904805 904806 904807 904808 '
    '904820 904821 904822 904823 904824 904825 904826 904827 904828',
    0,
    '1130 14323 14324 14325 31615 53338 56303 304264 355253 1101130 1114323 1114324 1114325 1131615 1153338 '
    '1156303 2125948',
    '', 100, 0, 'cast_self', '982376', 0,
    'WCME: Nesingwary''s Big Game Shot: the elemental Aimed Shots');
