-- Soul Harvest (the Wildcard ability, 86395) shares its damage bonus with your pet (pet audit group 4, 2 Dec 2026). The
-- pet share is in the script spell_wcme_soul_harvest, which was bound only to the Mystic Enchant copy 1436395 (file
-- 029). This binds it to 86395 as well. With today's build the pet gets the talent's own magic-only bonus; the build with
-- patches/23-pet-scripts-all-kinds.ps1 gives the pet the all-schools copy instead. Safe to run again; 000-reset removes
-- every spell_wcme_ binding first.
DELETE FROM `spell_script_names` WHERE `spell_id` = 86395 AND `ScriptName` = 'spell_wcme_soul_harvest';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (86395, 'spell_wcme_soul_harvest');
