-- Fix wave 2, data batch 5 (6 Dec 2026): script bindings for file 246. The rule engine (spell_ascension_mystic_enchant_proc) is the
-- core's own script, listed in wcme_owned as core_script. Boundless Salvation (278343), Magical Ammunition (277515) are already bound
-- by the core and are not listed. Safe to run again: 000-reset removes every core_script listed in wcme_owned. Not tested in
-- game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('core_script', 283192),
('core_script', 283209),
('core_script', 1583876),
('core_script', 281591);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (283192, 283209, 1583876, 281591) AND `ScriptName` = 'spell_ascension_mystic_enchant_proc';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(283192, 'spell_ascension_mystic_enchant_proc'),
(283209, 'spell_ascension_mystic_enchant_proc'),
(1583876, 'spell_ascension_mystic_enchant_proc'),
(281591, 'spell_ascension_mystic_enchant_proc');
-- Fix wave 2, code batch 05 (7 Dec 2026, in patch 55): Coldstrike Marksmanship's buff (277500) and I'm a Fan of Knives' buff
-- (277613) gain one charge per proc, up to 6 and 3. Needs the build with that section; until then the name is unknown and only
-- logged, and each proc gives one charge as above. 000-reset removes every spell_wcme_ binding.
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_charge_stack';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(277500, 'spell_wcme_charge_stack'),
(277613, 'spell_wcme_charge_stack');
