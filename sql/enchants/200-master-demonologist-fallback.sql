-- Master Demonologist for every pet (James, 2 Dec 2026: "just give non-demons the same as enslaved demons"; pet audit
-- group 7). The talent (23785, 23822-23825) gives you and your pet a bonus that depends on the demon: one row per demon
-- entry in spell_pet_auras (Imp, Voidwalker, Succubus, Felhunter, Felguard). Its tooltip also names a bonus for
-- enslaved demons (more damage done, less damage taken: 92629-92633, one per rank) that no row ever gave. A row with
-- pet 0 is the core's fallback for any pet the per-demon rows don't name, so every other permanent pet (tamed beasts
-- and other kinds, the ghoul, the water elemental) now gets the enslaved-demon bonus; the five demons keep their own.
-- CoA's own copies of the talent (1123785 onward) already have a fallback row. Data only; read at server start. Pet
-- auras reach permanent pets only. Safe to run again: the DELETE touches only the pet-0 rows this file adds.
-- Deliberately NOT listed in wcme_owned: 000-reset's spell_pet_auras line (PR #366) deletes every row of an owned
-- spell, which here would take the core's own per-demon rows with it. To remove this change, replace the file with a
-- DELETE of these five rows.
DELETE FROM `spell_pet_auras` WHERE `spell` IN (23785, 23822, 23823, 23824, 23825) AND `effectId` = 0 AND `pet` = 0;
INSERT INTO `spell_pet_auras` (`spell`, `effectId`, `pet`, `aura`) VALUES
(23785, 0, 0, 92629), (23822, 0, 0, 92630), (23823, 0, 0, 92631), (23824, 0, 0, 92632), (23825, 0, 0, 92633);
