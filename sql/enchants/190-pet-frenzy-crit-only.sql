-- Frenzy on every pet kind procs on critical hits only (pet audit group 3, 2 Dec 2026; pairs with
-- patches/22-pet-talents-all-kinds.ps1). The hunter talent Frenzy raises the proc chance of a pet's "passive 07", which
-- grants Frenzy Effect. The beast passive 20784 fires only on crits because the core ships a spell_proc row for it
-- (hit mask 2 = critical). Its copies for tamed demons, undead, elementals, dragonkin, treants and quilboar have no row,
-- so once patch 22 lets Frenzy reach them they would fire on every hit. These rows copy 20784's settings. Data only;
-- harmless before the build with patch 22 (the copies' own chance is 0). Safe to run again; 000-reset removes rows
-- listed in wcme_owned first.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 80241), ('spell_proc', 80259), ('spell_proc', 93540), ('spell_proc', 93592), ('spell_proc', 93671), ('spell_proc', 106926), ('spell_proc', 109374), ('spell_proc', 282921), ('spell_proc', 1583039);
DELETE FROM `spell_proc` WHERE `SpellId` IN (80241,80259,93540,93592,93671,106926,109374,282921,1583039);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(80241, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(80259, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(93540, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(93592, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(93671, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(106926, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(109374, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(282921, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0),
(1583039, 0, 0, 0, 0, 0, 0, 1, 2, 2, 0, 0, 0, 0, 0, 0);
