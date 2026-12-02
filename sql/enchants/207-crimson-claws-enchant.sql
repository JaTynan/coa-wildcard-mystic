-- Crimson Claws, the Mystic Enchant version (300186; James, 3 Dec 2026: "fix the leftover enchant copies of ... crimson
-- claws"). It works like the talent (275093, fixed by file 196 and patches/26-crimson-claws.ps1) but through its own
-- spells: Crimson Tempest rolls cast its cooldown aura 300187, which puts its own pet buff 300221 on your pet. Neither
-- had a script, so the pet's auto attacks hit nothing extra and the 15 sec limit was not kept. Both now use the
-- talent's scripts: while 300221 is on the pet (any kind), each auto attack also hits up to 5 other enemies within 8
-- yards for 20% of its damage (the enchant's own text says up to 5), and 300187 cannot be recast while it is on you.
-- Needs the build with patch 26 (in every build since 2 Dec). Safe to run again; 000-reset removes every spell_wcme_
-- binding first.
DELETE FROM `spell_script_names` WHERE (`spell_id`, `ScriptName`) IN ((300221, 'spell_wcme_crimson_claws'),
    (300187, 'spell_wcme_crimson_claws_limit'));
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (300221, 'spell_wcme_crimson_claws'),
    (300187, 'spell_wcme_crimson_claws_limit');
