-- Ability review batch 96 (22 Dec 2026). Paraphrased; no tooltip text.
-- Eviscerate (40132, 2098 and its ranks) and its six Finish copies (first ranks 904840, 904860, 904880, 904900, 904920
-- and 904940): the text gives a share of attack power plus spell power that grows with the combo points, and the core
-- does exactly that. The client data also holds a spell power multiplier of 1.0, and with no row here the core added
-- your whole spell power a second time on every use. A row of zeroes stops that. It is on the first rank: the core uses
-- it for every rank of the chain.
-- Same decision as Solar Strike and Panache (batch 85).
-- Code only (patch 55, next build): Scourge Strike, Summon Gargoyle, Overkill. No change: Unholy Blight, Wandering
-- Plague, Deadly Throw, Expose Armor, Mutilate, Rupture.
-- Safe to run again: 000-reset removes owned rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
    ('spell_bonus_data', 2098), ('spell_bonus_data', 904840), ('spell_bonus_data', 904860),
    ('spell_bonus_data', 904880), ('spell_bonus_data', 904900), ('spell_bonus_data', 904920),
    ('spell_bonus_data', 904940);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (2098, 904840, 904860, 904880, 904900, 904920, 904940);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(2098, 0, 0, 0, 0, 'WCME: Rogue - Eviscerate (spell power is in the combo point formula)'),
(904840, 0, 0, 0, 0, 'WCME: Rogue - Arcane Finish (spell power is in the combo point formula)'),
(904860, 0, 0, 0, 0, 'WCME: Rogue - Ghostly Finish (spell power is in the combo point formula)'),
(904880, 0, 0, 0, 0, 'WCME: Rogue - Holy Finish (spell power is in the combo point formula)'),
(904900, 0, 0, 0, 0, 'WCME: Rogue - Blazing Finish (spell power is in the combo point formula)'),
(904920, 0, 0, 0, 0, 'WCME: Rogue - Freezing Finish (spell power is in the combo point formula)'),
(904940, 0, 0, 0, 0, 'WCME: Rogue - Shocking Finish (spell power is in the combo point formula)');
