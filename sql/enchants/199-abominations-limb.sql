-- Abomination's Limb (Wildcard ability 288830; pet audit group 6, 2 Dec 2026): binds the ability to its script, so your
-- permanent pet (any kind) grips up to 8 nearby enemy monsters within 15 yards to itself. The script is in the build
-- with patches/29-abominations-limb.ps1; on an older build the binding names a script the server does not have (it
-- logs that once at start and ignores the row). Safe to run again; 000-reset removes every spell_wcme_ binding first.
DELETE FROM `spell_script_names` WHERE `spell_id` = 288830 AND `ScriptName` = 'spell_wcme_abominations_limb';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (288830, 'spell_wcme_abominations_limb');
