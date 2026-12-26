-- Enchants and talents whose trigger list left out a version or a rank of the ability it names. Most abilities exist
-- more than once on this realm (Charge 100 and its Reborn copy 1100100, for example). As in files 170 and 351, each row
-- is a copy of the enchant's own rule (same effect, event, chance, cooldown and conditions) with a number of its own
-- and the spells the rule left out. No other row is touched, and an effect fires once at most for each event.
-- Battle Fervor (270704): the other versions of Charge and Battle Charge, whose text says it uses Charge modifiers.
-- Sword and Thunder (284435): the later ranks of Hammer the Gap. Agile Coordination (275090) and Chasin' the Rush
-- (983553): Roll the Bones; the first also the later ranks of two finishers. Symbiotic Serendipity (983504): the later
-- ranks of Riptide. Ambush Predator (984252): the later ranks of Rake and Rip. Blood Hunting (285068), Beast Shot
-- (983035) and Fetch Me Their Bones! (284454): the Counterattack you can roll (19308 family).
-- Data only, read when the server starts. Safe to run again: 000-reset removes every row of this table whose comment
-- starts with WCME:.

DELETE FROM `coa_mystic_enchant_proc` WHERE `comment` LIKE 'WCME:%' AND
    ((`rule` = 250 AND `enchant_spell` IN (275090, 284435, 284454, 285068, 983035, 983553, 984252)) OR
    (`rule` = 200 AND `enchant_spell` = 270704) OR (`rule` BETWEEN 240 AND 245 AND `enchant_spell` = 983504));
INSERT INTO `coa_mystic_enchant_proc` (`enchant_spell`, `effect`, `rule`, `event`, `school_mask`, `spells`, `chance`,
    `cooldown_ms`, `requires_aura`, `target_aura`, `conditions`, `consume_aura`, `trigger_spells`, `amount_pct`,
    `chance_per_combo`, `comment`) VALUES
(284435, 0, 250, 'cast', 0,
    '277053 277054 277055 277056 277057 277058 277059',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Sword and Thunder: versions and ranks its rule left out'),
(275090, 1, 250, 'cast', 0,
    '760080 1588226 1588227 1588228 1588229 1588230 1588746 1588747 1588748 1588749 1588750',
    0, 0, '', '', '', '', '', 0, 5,
    'WCME: Agile Coordination: versions and ranks its rule left out'),
(983553, 0, 250, 'cast', 0,
    '760080',
    0, 0, '', '', '', '', '983555 983554', 0, 3,
    'WCME: Chasin'' the Rush: versions and ranks its rule left out'),
(983504, 0, 240, 'direct_heal', 0,
    '61310 300910 300911 300912 300913 300914',
    100, 0, '1163737', '', 'stacks:283192=0 stacks:911127=0 stacks:1583831=0', '', '1163734', 0, 0,
    'WCME: Symbiotic Serendipity: every rank of Riptide'),
(983504, 0, 241, 'direct_heal', 0,
    '61310 300910 300911 300912 300913 300914',
    100, 0, '1163733', '', 'stacks:283192=0 stacks:911127=0 stacks:1583831=0', '', '1163735', 0, 0,
    'WCME: Symbiotic Serendipity: every rank of Riptide'),
(983504, 0, 242, 'direct_heal', 0,
    '61310 300910 300911 300912 300913 300914',
    100, 0, '1163730', '', 'stacks:283192=0 stacks:911127=0 stacks:1583831=0', '', '1163731', 0, 0,
    'WCME: Symbiotic Serendipity: every rank of Riptide'),
(983504, 0, 243, 'direct_heal', 0,
    '61310 300910 300911 300912 300913 300914',
    100, 0, '63737', '', 'stacks:283192=0 stacks:911127=0 stacks:1583831=0', '', '63734', 0, 0,
    'WCME: Symbiotic Serendipity: every rank of Riptide'),
(983504, 0, 244, 'direct_heal', 0,
    '61310 300910 300911 300912 300913 300914',
    100, 0, '63733', '', 'stacks:283192=0 stacks:911127=0 stacks:1583831=0', '', '63735', 0, 0,
    'WCME: Symbiotic Serendipity: every rank of Riptide'),
(983504, 0, 245, 'direct_heal', 0,
    '61310 300910 300911 300912 300913 300914',
    100, 0, '63730', '', 'stacks:283192=0 stacks:911127=0 stacks:1583831=0', '', '63731', 0, 0,
    'WCME: Symbiotic Serendipity: every rank of Riptide'),
(984252, 0, 250, 'damage', 0,
    '1080 1081 1826',
    10, 0, '', '', '', '', '', 0, 0,
    'WCME: Ambush Predator: versions and ranks its rule left out'),
(285068, 0, 250, 'critical_damage', 0,
    '19308',
    100, 0, '', '63468', '', '', '', 0, 0,
    'WCME: Blood Hunting: versions and ranks its rule left out'),
(285068, 1, 250, 'critical_damage', 0,
    '19308',
    100, 0, '', '63468', '', '', '983038 983039 983040', 0, 0,
    'WCME: Blood Hunting: versions and ranks its rule left out'),
(983035, 1, 250, 'critical_damage', 0,
    '19308',
    100, 1000, '', '983037', '', '', '983038 983039 983040', 0, 0,
    'WCME: Bloodmage''s Beast Shot: versions and ranks its rule left out'),
(284454, 0, 250, 'damage', 0,
    '19308',
    100, 0, '', '', '', '', '', 0, 0,
    'WCME: Fetch Me Their Bones!: versions and ranks its rule left out'),
(270704, 0, 200, 'cast', 0,
    '270697 954617 983854 984466 984467 984468 984469 984470 984471 984472 984473 1100100 1106178 1111578 1567884',
    100, 6000, '', '', '', '', '', 0, 0,
    'WCME: Battle Fervor: the other versions of Charge, and Battle Charge');
