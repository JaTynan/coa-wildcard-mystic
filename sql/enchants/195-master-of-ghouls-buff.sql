-- Master of Ghouls (52143; pet audit group 6, 2 Dec 2026): while your permanent pet is out and within 100 yards, you
-- gain 5% Strength and take 5% less damage, as the tooltip says. The buff (299170, an aura the ghoul spreads to its
-- owner) was cast by nothing. A spell_pet_auras row makes the talent's placeholder effect (effect 1, a dummy aura) put
-- 299170 on your pet: any permanent pet, not only the Raise Dead ghoul (James, 2 Dec: all pets benefit from all pet
-- talents). Pet auras reach permanent pets only (tamed pets now; a Hero's summoned demons, ghoul and water elemental
-- from the build with patches/19-pets-reach-all.ps1). The buff's damage-taken half had no
-- school in its data, so it reduced nothing (the core needs the hit's school in the aura's mask, as with Authority in
-- file 149): our copy of 299170 covers every school, otherwise unchanged. Data only; read at server start.
-- Safe to run again; 000-reset removes spell_pet_auras and spell_dbc rows listed in wcme_owned first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_pet_auras', 52143);
DELETE FROM `spell_pet_auras` WHERE `spell` = 52143 AND `effectId` = 1;
INSERT INTO `spell_pet_auras` (`spell`, `effectId`, `pet`, `aura`) VALUES (52143, 1, 0, 299170);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 299170);
DELETE FROM `spell_dbc` WHERE `ID` = 299170;
INSERT INTO `spell_dbc` VALUES
(299170, 0, 0, 0, 536870912, 0, 0, 268435456, 1048576, 0, 0, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 1, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 143, 143, 0, 1, 1, 0, 0.0, 0.0, 0.0, 4, -6, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 12, 12, 0, 137, 87, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 221, 0, 50, 'Master of Ghouls', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);
