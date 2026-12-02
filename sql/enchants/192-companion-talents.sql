-- Companion talents (Mystic, Smoldering, Glacial, Voltaic, Adumbral Companion; pet audit group 5, 2 Dec 2026). The
-- talents and their twins carry the same periodic effect as the Mystic Enchant versions (81418-81422) but the script
-- that turns the pet's auto attacks to the talent's school was bound only to the enchants (file 048). This binds it to
-- the talents. With today's build it works for tamed pets; the build with patches/24-pet-companions-all-kinds.ps1 makes
-- it work for every permanent pet and gives the talents the enchants' 10% auto-attack cost (James, 2 Dec). The talent
-- spells are also seasonal Epic enchants; binding the script lets them into scroll rolls, now on equal terms. Safe to run again; 000-reset removes every spell_wcme_ binding first.
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_companion' AND `spell_id` IN
    (281958, 281963, 281968, 281973, 281978, 1581425, 1581445, 1581465, 1581485, 1581505);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(281958, 'spell_wcme_companion'), (281963, 'spell_wcme_companion'), (281968, 'spell_wcme_companion'),
(281973, 'spell_wcme_companion'), (281978, 'spell_wcme_companion'), (1581425, 'spell_wcme_companion'),
(1581445, 'spell_wcme_companion'), (1581465, 'spell_wcme_companion'), (1581485, 'spell_wcme_companion'),
(1581505, 'spell_wcme_companion');
