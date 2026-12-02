-- Master of Ghouls (52143; pet audit group 6, 2 Dec 2026): while your permanent ghoul is out and within 100 yards, you
-- gain 5% Strength and take 5% less damage, as the tooltip says. The buff (299170, an aura the ghoul spreads to its
-- owner) was cast by nothing. A spell_pet_auras row makes the talent's placeholder effect (effect 1, a dummy aura) put
-- 299170 on the Raise Dead ghoul (creature 26125). Pet auras reach permanent pets only: a death knight's ghoul with the
-- talent, and a Wildcard Hero's from the build with patches/19-pets-reach-all.ps1. Data only; read at server start.
-- Safe to run again; 000-reset removes spell_pet_auras rows listed in wcme_owned first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_pet_auras', 52143);
DELETE FROM `spell_pet_auras` WHERE `spell` = 52143 AND `effectId` = 1 AND `pet` = 26125;
INSERT INTO `spell_pet_auras` (`spell`, `effectId`, `pet`, `aura`) VALUES (52143, 1, 26125, 299170);
