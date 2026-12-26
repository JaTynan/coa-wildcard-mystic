-- Balance cut from the combat sim (26 Dec 2026, James approved): the part of Holy Ascension that is a rule. The numbers
-- per buff are in 496 (client-patch/tuning_rows.py). Light of the Ascended strengthens Smite by 10% for everyone:
-- rule 251 stays, the 20% more against monsters (rule 250) goes.
-- Needs file 510. Read at server start, needs no build. Safe to run again. Fought on the test server, not in game.
DELETE FROM `coa_mystic_enchant_bonus` WHERE `enchant_spell` = 965858 AND `rule` = 250 AND `self_aura` = '983993'
    AND `comment` LIKE 'WCME:%';
