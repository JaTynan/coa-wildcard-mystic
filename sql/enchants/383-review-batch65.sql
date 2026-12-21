-- Ability review batch 65 (21 Dec 2026), group A: CODE-NEW rows (Priest). Paraphrased; no tooltip text. Most of this
-- group is code in patch 55's batch 65 group A section and comes with the next server build; the binding below is only
-- logged until then.
-- 1. Twin Disciplines (talent 40902, 47586-47588, 52802, 52803), 2. Divine Providence (talent 40907, 47562-47565) and
--    3. Spiritual Healing (talent 40445, 14898, 15349, 15354-15356): code only. With the build Prayer of Mending's
--    heal gets each talent's bonus once (it was added twice), and the healing bonus of Twin Disciplines and Divine
--    Providence counts for Holy heals only. Twin Disciplines ranks 3 and 4 put all their effects on the caster.
--    Spiritual Healing not stacking with Purification, Gift of Nature and Answered Prayers is file 295 (already live).
-- 4. Blessed Recovery (talent 40689, 27811, 27815, 27816): with the build a further critical strike adds the heal still
--    to come instead of replacing it (core script, already bound). The crossover Mystic Enchant 1327816 had no script
--    and no proc row, so it did nothing on any hit. It now has the talent's proc row (critical hits taken only) and is
--    bound to spell_wcme_b65a_blessed_recovery_enchant: with the build it heals through 1127818 the same way and stays
--    idle while any Blessed Recovery talent rank is known. Before the build it still does nothing.
-- 5. Desperate Prayer (talent 40452, 19236 ranks): code only (wcme_b65a_hooks). With the build a cast below half
--    health always heals critically.
-- Every row added here is listed in wcme_owned (the core has none for 1327816). No core row is changed. Safe to run
-- again: 000-reset removes owned spell_proc rows and every spell_wcme_ binding; this file deletes its own rows before
-- inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 1327816);

DELETE FROM `spell_proc` WHERE `SpellId` = 1327816;
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(1327816, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_wcme_b65a_blessed_recovery_enchant';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1327816, 'spell_wcme_b65a_blessed_recovery_enchant');

-- Ability review batch 65 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 65 group B section); until then their bindings are only logged.
-- 1. Lightwell (ability 40690, 724, 27870, 27871, 28275, 48086, 48087; CoA 1100724, 1127870, 1127871, 1128275,
--    1148086, 1148087): the well's heal 960123 gets no spell power share (its text gives a flat amount) and a script
--    binding. With the build every charge is one direct heal for 290 plus 14.667 per priest level above 20 (about
--    1170 at 80; healing talents and crits still apply) instead of the stock Lightwell Renew, and every CoA rank
--    summons the same self-acting well. Before the build the stock well keeps casting Lightwell Renew, CoA ranks 1-3
--    summon a well that does nothing and CoA ranks 4-6 summon the stock click well; the new row is unused.
-- 2. Psychic Horror (ability 40910, 64044): code only, no row. With the build it cannot miss (immunities still
--    apply).
-- 3. Shadow Word: Death (ability 40261, 32379 chain; CoA 1132379 chain): code only, no row (the core's own binding
--    stays). With the build the backlash comes only if the target lives, for the damage it took.
-- 4. Master Poisoner (talent 40752, 31226, 31227, 58410; CoA 1131226-1158410): its crit debuff (45176, CoA 1145176)
--    joins the core's same-effect group 1058, which already holds Heart of the Crusader 21183, its CoA copy 1121183
--    and Totem of Wrath 30708. Only the highest of them counts against a target, at once (no build needed). Envenom
--    keeping Deadly Poison 33/66/100% of the time already works (the talent's third effect values); unchanged.
-- 5. Seal Fate (talent 40423, 14186, 14190, 14193): Cold Blood (14177, CoA 1114177) gets a second script. With the
--    build, while you have rank 3, a finisher that uses up Cold Blood has 20% per combo point to grant Sealed Fate
--    530922 (+70% movement speed, 4 sec), and the periodic damage bonus no longer reaches Garrote or (rank 2 only)
--    Dispatch, Saber Slash and Bloody Shadows. Before the build nothing changes.
-- Lead: 000-reset must drop the two rows this file adds to core group 1058 (see the batch's reset-line.sql). Every
-- other row is listed in wcme_owned (the core has none for these ids) and bindings are spell_wcme_ names. Safe to run
-- again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 960123);

DELETE FROM `spell_bonus_data` WHERE `entry` = 960123;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(960123, 0, 0, 0, 0, 'Lightwell: charge heal, flat amount from the text (no spell power share)');

DELETE FROM `spell_group` WHERE `id` = 1058 AND `spell_id` IN (45176, 1145176);
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
(1058, 45176),
(1058, 1145176);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b65b_lightwell_heal',
    'spell_wcme_b65b_seal_fate_capstone');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(960123, 'spell_wcme_b65b_lightwell_heal'),
(14177, 'spell_wcme_b65b_seal_fate_capstone'),
(1114177, 'spell_wcme_b65b_seal_fate_capstone');
