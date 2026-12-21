-- Ability review batch 72 (21 Dec 2026), group A: wave 1 re-check. Paraphrased; no tooltip text.
-- 1. Fel Domination (talent ability 40592, 18708; copies 1118708, 1468708, 1218708): the stock spell and 1118708 have
--    core proc rows that spend the single charge when the summon is cast, so only the next demon summon is faster and
--    cheaper. 1468708 and 1218708 had none: the default the core builds waits for a hit on a unit, which a summon never
--    has, so those copies made every summon in their 15 seconds faster and cheaper. These rows copy the stock row
--    (warlock summon flag, cast phase, only when the modifier was used). Data only: live at the next start.
-- 2. Fel Armor (42061), Improved Health Funnel (40590): code in patch 55's batch 72 group A section (next build):
--    Fel Armor's Spirit share also raises healing; Improved Health Funnel's cost cut also lowers the per-second health
--    cost, and its Mystic Enchant (1318704) gives the pet rank 2's damage reduction. Before the build: Spirit share for
--    damage only, per-second cost unchanged, the Mystic Enchant gives no pet damage reduction. No rows.
-- 3. Health Funnel (40060), Improved Healthstone (40587): no change here.
-- Safe to run again: 000-reset removes owned spell_proc rows first; this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 1468708), ('spell_proc', 1218708);

DELETE FROM `spell_proc` WHERE `SpellId` IN (1468708, 1218708);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1468708, 0, 5, 0x20000000, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x8, 0x0, 0, 0, 0, 0),
(1218708, 0, 5, 0x20000000, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x8, 0x0, 0, 0, 0, 0);
