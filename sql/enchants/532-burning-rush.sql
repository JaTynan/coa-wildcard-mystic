-- Burning Rush (954806, and 2304806 of the Artifact enchant): the script that takes health on each tick. Casting Fire
-- spells on the move is in patch J2 and the client patch (client-patch/burning_rush.py).
-- Safe to run again. Needs the server build with patch J2; an older build names the missing script in its log and the
-- ability stays as it was.

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_burning_rush';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(954806, 'spell_wcme_burning_rush'),
(2304806, 'spell_wcme_burning_rush');
