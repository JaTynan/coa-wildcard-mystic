-- Crimson Claws (talent 275093, pet buff 275102; pet audit group 6, 2 Dec 2026): binds the pet buff to its script, so
-- the pet's auto attacks hit up to 5 other nearby enemies for 20% of their damage while the buff lasts, and binds the
-- talent's 15-sec cooldown aura (275098) to a script that stops it being recast while it is still on you. The script is in
-- the build with patches/26-crimson-claws.ps1; on an older build the binding names a script the server does not have
-- (it logs that once at start and ignores the row). Safe to run again; 000-reset removes every spell_wcme_ binding first.
DELETE FROM `spell_script_names` WHERE (`spell_id`, `ScriptName`) IN ((275102, 'spell_wcme_crimson_claws'),
    (275098, 'spell_wcme_crimson_claws_limit'));
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (275102, 'spell_wcme_crimson_claws'),
    (275098, 'spell_wcme_crimson_claws_limit');
