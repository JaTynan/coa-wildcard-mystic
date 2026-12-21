-- Ability review batch 64 (21 Dec 2026), group A: CODE-NEW rows (Paladin). Paraphrased; no tooltip text. The scripts
-- named here come with the next server build (patch 55's batch 64 group A section); until then their bindings are
-- only logged.
-- 1. Holy Guidance (talent 40779, 31837-31839): rank 3 (31839) now carries its capstone companions 831839 and 831840
--    (aura links). With these rows, after a restart, your Holy Shock damage (any rank, stock or CoA) puts Guiding
--    Strike (831841: 5% more spell crit taken, 20 sec; like the other such debuffs only the largest one counts) on the
--    enemy, and your Holy Shock heal puts Guiding Heal (831842, 20 sec) on the ally. Guiding Heal is a dummy aura: its
--    5% higher chance that direct heals on the ally crit comes with the build (wcme_b64a_hooks); before the build it
--    only shows. The CoA ranks 1131837-1131841 have no capstone in their text.
-- 2. Improved Concentration Aura (talent 40663, 20254-20256; CoA 1120254-1120256; Mystic Enchant 1320256) and
--    Improved Devotion Aura (talent 40648, 20138-20140; CoA 1120138-1120140; Mystic Enchant 1320140): code only for the
--    talents. With the build their silence and interrupt cut (63510) and healing bonus (63514) reach anyone under any
--    of your paladin auras, not only Concentration or Devotion Aura. The CoA Devotion ranks and 1320140 are bound to
--    spell_wcme_b64a_devotion_healing_copy: with the build their healing bonus goes out through 1163514 under any of
--    your auras (before: the CoA ranks gave it to everyone in range, 1320140 only under the CoA Devotion Aura). 1320256
--    is bound to spell_wcme_b64a_concentration_copy: with the build it casts 1163510, so its silence and interrupt
--    cut works at all. Armor and Concentration Aura parts are unchanged (already live). Both Mystic Enchants stay
--    idle (no armor, aura strength, healing or silence part) while any rank of the matching talent, stock or CoA,
--    is held; the talent ranks are bound to spell_wcme_b64a_crossover_talent, which re-checks them when the talent
--    is learned or removed. Before the build both still apply wherever they already work.
-- 3. Lay on Hands (ability 40046, 633 ranks): code only (spell_pal_lay_on_hands, already bound). With the build the
--    stock ranks heal by the caster's maximum health and give any target Forbearance; the CoA ranks are unchanged.
-- 4. Benediction (talent 40644, 20101-20103): the capstone's party restore (411116; also the unused variant 820105) is
--    bound to spell_wcme_b64a_benediction_party: with the build only party members below half their mana get mana.
--    Before the build every party member in range still gets it.
-- Every row added here is listed in wcme_owned or marked WCME: (the core has none for these ids). No core row is
-- changed. Safe to run again: 000-reset removes owned spell_proc rows, WCME: links and every spell_wcme_ binding;
-- this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 831839), ('spell_proc', 831840);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 31839 AND `spell_effect` IN (831839, 831840) AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(31839, 831839, 2, 'WCME: Holy Guidance rank 3: Holy Shock damage marks the enemy (Guiding Strike)'),
(31839, 831840, 2, 'WCME: Holy Guidance rank 3: Holy Shock heal marks the ally (Guiding Heal)');

DELETE FROM `spell_proc` WHERE `SpellId` IN (831839, 831840);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(831839, 0, 10, 0x200000, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(831840, 0, 10, 0x0, 0x10000, 0x0, 0x4000, 0x2, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b64a_devotion_healing_copy',
    'spell_wcme_b64a_concentration_copy', 'spell_wcme_b64a_crossover_talent', 'spell_wcme_b64a_benediction_party');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1120138, 'spell_wcme_b64a_devotion_healing_copy'),
(1120139, 'spell_wcme_b64a_devotion_healing_copy'),
(1120140, 'spell_wcme_b64a_devotion_healing_copy'),
(1320140, 'spell_wcme_b64a_devotion_healing_copy'),
(1320256, 'spell_wcme_b64a_concentration_copy'),
(20138, 'spell_wcme_b64a_crossover_talent'),
(20139, 'spell_wcme_b64a_crossover_talent'),
(20140, 'spell_wcme_b64a_crossover_talent'),
(1120138, 'spell_wcme_b64a_crossover_talent'),
(1120139, 'spell_wcme_b64a_crossover_talent'),
(1120140, 'spell_wcme_b64a_crossover_talent'),
(20254, 'spell_wcme_b64a_crossover_talent'),
(20255, 'spell_wcme_b64a_crossover_talent'),
(20256, 'spell_wcme_b64a_crossover_talent'),
(1120254, 'spell_wcme_b64a_crossover_talent'),
(1120255, 'spell_wcme_b64a_crossover_talent'),
(1120256, 'spell_wcme_b64a_crossover_talent'),
(411116, 'spell_wcme_b64a_benediction_party'),
(820105, 'spell_wcme_b64a_benediction_party');

-- Ability review batch 64 (21 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. The scripts named here
-- come with the next server build (patch 55's batch 64 group B section); until then their bindings are only logged.
-- 1. Righteous Defense (ability 40258, 31789): code only, no row. With the build any ally can receive it (the core
--    asked for an ally already under attack), the paladin alone cannot, and it cannot be cast in a battleground or
--    an arena (the data blocked arenas only). A cast aimed at an enemy goes to that enemy's own target, also for
--    casts the server makes (the client already does this for players). Its threat share stays with batch 56. The
--    Reborn copy 1131789 (same core script name) keeps its old rule: a friendly target that is under attack.
-- 2. Shield of the Templar (talent 41004, rank 3 53711): rank 3 now carries its capstone helper 410017 (a hidden
--    passive, linked here) with a proc row for heals taken (direct and over time, also from triggered spells), once
--    a second. With the build, a heal from anyone else takes 1 sec off every Divine Protection (498, 1100498) and
--    Holy Shield (20925-48952, 1120925-1148952) cooldown you have running. Before the build the helper does nothing.
-- 3. Touched by the Light (talent 40998, 53590-53592): new proc rows for the buff 853590/853594/853595 (your direct
--    heals, the second effect switched off) and for Shroud of Light 853591 (direct hits taken), one charge each, and
--    a 0.1 spell power share for the Shroud heal 853599. With the build the buff raises your direct heals on yourself
--    by 10/20/30% (its effect becomes a dummy that the core reads, so it no longer raises damage you take from
--    yourself); the first such heal uses it up and grants Shroud; Shroud's next direct hit taken (damage after
--    absorbs) heals you for 30% of it (853593) plus 853599's own amount, about 240 at level 80, plus 10% of your
--    spell power, and Shroud ends. The talent grants the buff at most once every 8 sec. Before the build your next
--    direct heal just removes the (inert) buff early; Shroud never appears.
-- 4. Fanaticism (talent 40790, 31879-31881): code only, no row. With the build Crusader Strike, Seals and
--    Judgements deal 7/14/20% more to a target with your Execution Sentence through the talent companion hook
--    alone: the companions (31891, 31894, 31895, linked in file 152) stop raising the debuff's own bonus and rank 3
--    stops casting the core's extra 31882. Until then rank 3 still gets about 1.2 x 1.2 x 1.2 and ranks 1-2 about
--    1.07 x 1.07 and 1.14 x 1.14.
-- Every row added here is listed in wcme_owned (the core has none for these ids); the link is marked WCME:. No core
-- row is changed. Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 410017), ('spell_proc', 853590),
    ('spell_proc', 853591), ('spell_proc', 853594), ('spell_proc', 853595), ('spell_bonus_data', 853599);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 53711 AND `spell_effect` = 410017 AND `type` = 2;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(53711, 410017, 2, 'WCME: Shield of the Templar rank 3 applies its capstone helper');

DELETE FROM `spell_proc` WHERE `SpellId` IN (410017, 853590, 853591, 853594, 853595);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(410017, 0, 0, 0x0, 0x0, 0x0, 0x88800, 0x2, 0x0, 0x0, 0x2, 0x0, 0, 100, 1000, 0),
(853590, 0, 0, 0x0, 0x0, 0x0, 0x4410, 0x2, 0x2, 0x0, 0x2, 0x2, 0, 100, 0, 1),
(853594, 0, 0, 0x0, 0x0, 0x0, 0x4410, 0x2, 0x2, 0x0, 0x2, 0x2, 0, 100, 0, 1),
(853595, 0, 0, 0x0, 0x0, 0x0, 0x4410, 0x2, 0x2, 0x0, 0x2, 0x2, 0, 100, 0, 1),
(853591, 0, 0, 0x0, 0x0, 0x0, 0x222A8, 0x1, 0x0, 0x0, 0x2, 0x0, 0, 100, 0, 1);

DELETE FROM `spell_bonus_data` WHERE `entry` = 853599;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(853599, 0.1, 0, 0, 0, 'Touched by the Light: Shroud of Light heal, the text''s spell power share');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b64b_templar_capstone',
    'spell_wcme_b64b_touched_by_the_light_cooldown', 'spell_wcme_b64b_touched_by_the_light',
    'spell_wcme_b64b_shroud_of_light');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(410017, 'spell_wcme_b64b_templar_capstone'),
(53590, 'spell_wcme_b64b_touched_by_the_light_cooldown'),
(53591, 'spell_wcme_b64b_touched_by_the_light_cooldown'),
(53592, 'spell_wcme_b64b_touched_by_the_light_cooldown'),
(853590, 'spell_wcme_b64b_touched_by_the_light'),
(853594, 'spell_wcme_b64b_touched_by_the_light'),
(853595, 'spell_wcme_b64b_touched_by_the_light'),
(853591, 'spell_wcme_b64b_shroud_of_light');
