-- Enchants and talents whose trigger list left out another version of the ability it names. Most abilities exist more
-- than once on this realm (Charge 100 and its Reborn copy 1100100, for example). Patch I2 adds the later RANKS of each
-- listed ability by itself, but not a separate version. As in files 170 and 351, each row is a copy of the enchant's
-- own rule (same effect, event, chance, cooldown and conditions) with a number of its own and the missing spells. No
-- other row is touched, and an effect fires once at most for each event.
-- Battle Fervor (270704): the other versions of Charge and Battle Charge, whose text says it uses Charge modifiers.
-- Agile Coordination (275090) and Chasin' the Rush (983553): Roll the Bones, a finishing move.
-- Data only, read when the server starts. Safe to run again: 000-reset removes every row of this table whose comment
-- starts with WCME:.

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND
    ((`rule` = 250 AND `enchant_spell` IN (275090, 983553)) OR (`rule` = 200 AND `enchant_spell` = 270704));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(275090, 1, 250, 'cast', 0,
    '760080',
    0, 0, '', '', '', '', '', 0, 5,
    'WCME: Agile Coordination: Roll the Bones'),
(983553, 0, 250, 'cast', 0,
    '760080',
    0, 0, '', '', '', '', '983555 983554', 0, 3,
    'WCME: Chasin'' the Rush: Roll the Bones'),
(270704, 0, 200, 'cast', 0,
    '270697 954617 983854 984466 984467 984468 984469 984470 984471 984472 984473 1100100 1106178 1111578 1567884',
    100, 6000, '', '', '', '', '', 0, 0,
    'WCME: Battle Fervor: the other versions of Charge, and Battle Charge');
