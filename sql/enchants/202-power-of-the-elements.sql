-- Power of the Elements for every pet (James, 2 Dec 2026: use the general fallback for any pet; pet audit group 7). The
-- shaman talent (423785, 423822-423825) had no pet aura rows, so it did nothing. A row with pet 0 is the core's fallback
-- for any pet, so each rank now gives every permanent pet (and an enslaved creature) its "other elementals" buff
-- (420140-420144: less damage taken, more damage done, on you and the pet). With patches/31-power-of-the-elements.ps1
-- an elemental pet gets its element's buff of the same rank instead (fire 420100+, water 420110+, air 420120+, earth
-- 420130+); on an older build every pet gets the general buff. Data only; read at server start. Safe to run again: the
-- DELETE touches only these five pet-0 rows (the core has no rows for these spells). Not listed in wcme_owned, for the
-- same reason as file 200: to remove the change, replace the file with a DELETE of these rows.
DELETE FROM `spell_pet_auras` WHERE `spell` IN (423785, 423822, 423823, 423824, 423825) AND `effectId` = 0 AND `pet` = 0;
INSERT INTO `spell_pet_auras` (`spell`, `effectId`, `pet`, `aura`) VALUES
(423785, 0, 0, 420140), (423822, 0, 0, 420141), (423823, 0, 0, 420142), (423824, 0, 0, 420143), (423825, 0, 0, 420144);
