-- Fix wave 1, group B (3 Dec 2026): the data half of the General abilities and talents used by the website's example
-- builds. James, 3 Dec 2026: fix every part of each tooltip. Sources: our client spell data (Spell.dbc, each spell's
-- own tooltip), the core, and the ability ledger (docs/audits/ability-ledger.csv). The scripts these abilities also
-- need are in patches/55-talent-fixes.ps1 and bound in file 217; rebuilt spell rows are in file 216.
--
-- Spell power and attack power coefficients from the tooltips, where the data had none (or a different one):
--   Shadow Crash 273455 (0.2 and 0.13, shared between the enemies hit: the talent's tooltip; James 14 Dec, the
--   damage spell's own text had 3.5 and 2.275), Dark Intent's two hits 275496 and 275503 (0.1
--   each: the talent's own tooltip), Devil's Ignition 274357 and its ranks (0.398 and 0.259; replaces the data's 0.857
--   spell power only), Fel Infused Weapon's hit 276075 (0.05 each), Ground Slam 276115 and ranks (0.4 each), Shadow
--   Artillery 276816 and ranks (0.4 on the hit, 0.03 per tick, of spell power and of ranged attack power: patch 55
--   makes the core read ranged attack power for it; before that build it reads melee attack power), Shadow Mend's
--   heal 276996 (0.064 per tick), Storm Smash 277079 and ranks (0.2475 each), Trapped Spirits 280921 (Voice of
--   Bwonsamdi, 0.1 each), Wrath of the Plague's disease 284745 (0.05 and 0.0325 per tick), Dragon Charge's cone 271902
--   (0.1 each). Ranked spells take the first rank's row (the core looks it up through the rank chain).
--   Time-bound 276360 (Time-bind's heal-back): the tooltip says healing power raises it but gives no number. Assumed
--   0.188 per tick (2 ticks over 6 sec), half the rate of Renew, whose modifiers it uses. Educated guess.
--
-- Devil's Ignition 274357 (10 ranks): each cast now takes 3 sec off Cat-a-clysm's cooldown (274383, every rank of
--   Cat-a-clysm through its chain). Nothing granted the cooldown helper before.
-- Serpent Strike 275655 (9 ranks): each cast now awards its combo point (275653) and grants the Serpent Strike buff
--   (275670, more poison damage, up to 10 stacks). Neither was cast by anything. Note: the buff's data asks for
--   Serpent Form (982401); a linked cast ignores that, as the tooltip names no form. Check with James if it should.
-- One With The Light 275358: its Holy strike (275359) now comes only from Crusader Strike and Divine Storm (every
--   version that carries their class flags), at most once a second so Divine Storm's several hits fire it once; it
--   fired on every melee ability. Hammer of the Righteous shares a class flag with a CoA Crusader Strike, so the mask
--   still names it; the script in patch 55 (bound in 217) turns it away. While it is on, physical damage done is 15%
--   lower (275369, which nothing applied; rebuilt in file 216 without its dead 30-second trigger of a spell that does
--   not exist). Against players the cut is 30% (patch 55). Cast it to turn it on, click the buff off to turn it off.
-- Thunder Hide 277080 (11 ranks): at most one strike back every 3 sec (the tooltip's limit; every hit used a charge),
--   with the core's Lightning Shield row as the model. Proc flags set to the being-hit bits only (139944: melee,
--   ranged and spell attacks taken): the spell's own flags (139964) also hold the wearer's own melee swings and
--   melee abilities, and the tooltip strikes back only when the wearer is hit. Creatures-only damage reduction:
--   patch 55. The CoA copy 1578581-1578591 (its own rank chain, same flags) gets the same row. It has no
--   SkillLineAbility row, so it may never reach players.
-- Voice of Bwonsamdi 280920: your periodic damage now sets off Trapped Spirits (280921) at the ticking enemy, as the
--   Witch Doctor version does. It never fired (no proc flags). The tooltip gives no chance or cooldown, so it copies
--   the Witch Doctor version (801716): every periodic tick, triggered DoTs included, no cooldown (ability review
--   batch 6, 16 Dec 2026, replaced the 3 Dec guess of once a second). It is a 15 sec buff on a 5 min
--   cooldown, so the burst is short.
-- Storm Smash 277079 (9 ranks): extra threat. The tooltip gives no amount, so 40% more threat (rulebook, 7 Dec 2026;
--   ability review batch 5 replaced the 3 Dec guess of 1.5 times, copied from Swipe).
--
-- Data only: no build for this file. Safe to run again: 000-reset removes everything here first (owned spell_proc,
-- spell_bonus_data and spell_threat rows; WCME: links). Not tested in game: unverified.

-- Coefficients, only where the core has no row of its own.
CREATE TEMPORARY TABLE `wcme_new_bonus` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `direct_bonus` FLOAT NOT NULL,
    `dot_bonus` FLOAT NOT NULL, `ap_bonus` FLOAT NOT NULL, `ap_dot_bonus` FLOAT NOT NULL, `comments` VARCHAR(255));
INSERT INTO `wcme_new_bonus` VALUES
(273455, 0.2, 0, 0.13, 0, 'WCME: Shadow Crash (enchant version)'),
(275496, 0.1, 0, 0.1, 0, 'WCME: Dark Intent crit hit'),
(275503, 0.1, 0, 0.1, 0, 'WCME: Dark Intent hit'),
(274357, 0.398328, 0, 0.258888, 0, 'WCME: Devil''s Ignition (all ranks)'),
(276075, 0.05, 0, 0.05, 0, 'WCME: Fel Infused Weapon hit'),
(276115, 0.4, 0, 0.4, 0, 'WCME: Ground Slam (all ranks)'),
(276816, 0.4, 0.03, 0.4, 0.03, 'WCME: Shadow Artillery (all ranks)'),
(276996, 0.064064, 0, 0, 0, 'WCME: Shadow Mend heal'),
(277079, 0.2475, 0, 0.2475, 0, 'WCME: Storm Smash (all ranks)'),
(280921, 0.1, 0, 0.1, 0, 'WCME: Voice of Bwonsamdi, Trapped Spirits'),
(284745, 0, 0.05, 0, 0.0325, 'WCME: Wrath of the Plague disease'),
(271902, 0.1, 0, 0.1, 0, 'WCME: Dragon Charge cone'),
(276360, 0, 0.188, 0, 0, 'WCME: Time-bound heal-back (assumed)');
DELETE FROM `wcme_new_bonus` WHERE `entry` IN (SELECT `entry` FROM `spell_bonus_data`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_bonus_data', `entry` FROM `wcme_new_bonus`;
INSERT IGNORE INTO `spell_bonus_data` SELECT * FROM `wcme_new_bonus`;
DROP TEMPORARY TABLE `wcme_new_bonus`;

-- Proc rules: One With The Light, Thunder Hide (every rank, and every rank of CoA copy 1578581), Voice of Bwonsamdi.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 275358), ('spell_proc', -277080), ('spell_proc', -1578581),
    ('spell_proc', 280920);
DELETE FROM `spell_proc` WHERE `SpellId` IN (275358, -277080, -1578581, 280920);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(275358, 0, 10, 0, 425984, 0, 16, 1, 2, 0, 0, 0, 0, 100, 1000, 0),
(-277080, 0, 0, 0, 0, 0, 139944, 1, 0, 0, 2, 0, 0, 0, 3000, 0),
(-1578581, 0, 0, 0, 0, 0, 139944, 1, 0, 0, 2, 0, 0, 0, 3000, 0),
(280920, 0, 0, 0, 0, 0, 262144, 1, 2, 0, 2, 0, 0, 100, 0, 0);

-- Links: Devil's Ignition's cooldown cut, Serpent Strike's combo point and buff (cast with each rank), One With The
-- Light's physical damage cut (on while it is on).
DELETE FROM `spell_linked_spell` WHERE `comment` LIKE 'WCME: wave 1 B:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(274357, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(274403, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(274404, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(274405, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(274397, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(274398, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(274399, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(274400, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(274401, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(274402, 274383, 0, 'WCME: wave 1 B: Devil''s Ignition cuts Cat-a-clysm''s cooldown'),
(275655, 275653, 0, 'WCME: wave 1 B: Serpent Strike awards its combo point'),
(275675, 275653, 0, 'WCME: wave 1 B: Serpent Strike awards its combo point'),
(275663, 275653, 0, 'WCME: wave 1 B: Serpent Strike awards its combo point'),
(275664, 275653, 0, 'WCME: wave 1 B: Serpent Strike awards its combo point'),
(275665, 275653, 0, 'WCME: wave 1 B: Serpent Strike awards its combo point'),
(275666, 275653, 0, 'WCME: wave 1 B: Serpent Strike awards its combo point'),
(275667, 275653, 0, 'WCME: wave 1 B: Serpent Strike awards its combo point'),
(275668, 275653, 0, 'WCME: wave 1 B: Serpent Strike awards its combo point'),
(275669, 275653, 0, 'WCME: wave 1 B: Serpent Strike awards its combo point'),
(275655, 275670, 0, 'WCME: wave 1 B: Serpent Strike grants its buff'),
(275675, 275670, 0, 'WCME: wave 1 B: Serpent Strike grants its buff'),
(275663, 275670, 0, 'WCME: wave 1 B: Serpent Strike grants its buff'),
(275664, 275670, 0, 'WCME: wave 1 B: Serpent Strike grants its buff'),
(275665, 275670, 0, 'WCME: wave 1 B: Serpent Strike grants its buff'),
(275666, 275670, 0, 'WCME: wave 1 B: Serpent Strike grants its buff'),
(275667, 275670, 0, 'WCME: wave 1 B: Serpent Strike grants its buff'),
(275668, 275670, 0, 'WCME: wave 1 B: Serpent Strike grants its buff'),
(275669, 275670, 0, 'WCME: wave 1 B: Serpent Strike grants its buff'),
(275358, 275369, 2, 'WCME: wave 1 B: One With The Light lowers physical damage while on');

-- Storm Smash's extra threat (every rank), only where the core has no row of its own.
CREATE TEMPORARY TABLE `wcme_new_threat` (`entry` INT UNSIGNED NOT NULL PRIMARY KEY, `flatMod` INT, `pctMod` FLOAT NOT NULL,
    `apPctMod` FLOAT NOT NULL);
INSERT INTO `wcme_new_threat` VALUES
(277079, 0, 1.4, 0), (277089, 0, 1.4, 0), (277090, 0, 1.4, 0), (277091, 0, 1.4, 0), (277092, 0, 1.4, 0),
(277093, 0, 1.4, 0), (277094, 0, 1.4, 0), (277095, 0, 1.4, 0), (277096, 0, 1.4, 0);
DELETE FROM `wcme_new_threat` WHERE `entry` IN (SELECT `entry` FROM `spell_threat`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_threat', `entry` FROM `wcme_new_threat`;
INSERT IGNORE INTO `spell_threat` SELECT * FROM `wcme_new_threat`;
DROP TEMPORARY TABLE `wcme_new_threat`;
