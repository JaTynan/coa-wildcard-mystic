-- Fix wave 1, group A, script part (3 Dec 2026): bindings for the scripts this change adds to
-- patches/55-talent-fixes.ps1 (section "Fix wave 1, group A"), and the proc rows two of them need. NEEDS THE BUILD
-- WITH THAT VERSION OF patches/55-talent-fixes.ps1 (and of mystic-enchants-scripts.patch, for the enchant Dragon Roar
-- gate below). Until that build is installed the server only logs the unknown script names and the scripted parts do
-- nothing. Patch night applies sql/enchants before every start, so these rows also go live on a night the build
-- fails. Slice and Ice's proc row uses the rogue class flags of Sinister Strike and Eviscerate (no tighter mask
-- exists). Other rogue abilities share those flags (Disembowel, Pistol Shot, Thrust, Panache, Stab, Knightly, Talon and Slaying Strike,
-- Sinister Intent, Dark Intent, Sinister Flurry, the elemental Strikes and Finishes), so on a server without the build a critical hit from any of them casts Ice Lance, without the "if you
-- know Ice Lance" check. With the build the script allows only Sinister Strike and Eviscerate (by exact name, every rank
-- and copy the row's flags accept) and adds the check. The Ice Lance energy part is in the build's spell hooks, not this row. The data
-- part is in 212-wave1a-data-fixes.sql. Sources: our client spell data (Spell.dbc) and each spell's own tooltip. Paraphrased.
--
-- Evoker (271706): Frost Evoked (271712) grants Evoker (271714) on each Frostbolt cast (row below); each stack gained
-- has the talent's 15% chance to play back the last 10 Arcane Missiles, Fireball or Frostfire Bolt casts that used
-- Missile Barrage or Brain Freeze. Frost Evoked itself comes from using up Arcane Evoked or Fire Evoked (hook). The
-- old link to Evoker's Mystic Enchant twin 953308 (a different design: +10% chance to both procs) is taken out of 003.
-- Grove Ranger (276890): its buff (276891) brings its helper (276930) at the same stacks, and Wild Growth, Healing
-- Touch or Regrowth uses both up.
-- Slice and Ice (274120): critical Sinister Strikes and Eviscerates cast Ice Lance (984432) if you know Ice Lance;
-- your own critical Ice Lances restore energy (274128, spell hook).
-- Medicinal Sting's heal (276921): of the allies in range, only the lowest-health one is healed.
-- Beacon of Shadow (276960): one ally at a time, not yourself; Mind Flay ticks and Shadow Mend heals on others heal it.
-- Devour Mind (285133 ranks): each channel tick adds 2 sec to your Devour Mind disease on the target (285134).
-- Disembowel (273872 ranks) and Serpent Venom (275658 ranks), every copy: the attack power and spell power part of each
-- tick, per combo point.
-- Align (276343 and copies): the energy drain only if you know Temporal Distortion or Eternity; an extra Temporal
-- Distortion stack when the ally has your Time-bound.
-- Dragon Roar: the stun helper 271899 stuns only at 3 stacks of Dragon Fury. Fix wave 1 group B (PR #395) owns the
-- stun for Dragon Roar 271895 and 271912-271916 (its script stops them casting 271899 and casts the stun itself at 3
-- stacks); this gate covers the other copy that casts 271899 (993053). Without B's change it also runs for those
-- ranks: they then stun at 3 stacks of either the talent's Dragon Fury or the enchant's (954253).
-- The stun is an area spell, which the core casts in the launch step; both gates (ours, and the Dragon Warrior
-- enchant's spell_wcme_dragon_roar_stun on 954251 in mystic-enchants-scripts.patch) now check in both launch steps.
-- Ours uses up whichever Dragon Fury stacks gave the stun (the talent's 271896 or the enchant's 954253).
-- A roar with fewer than 3 stacks still uses up the talent's Dragon Fury (its tooltip ties it to the next roar).
-- Serpent Form (275656): attack power from the tooltip (level plus 25% of Agility) instead of the cat form formula.
-- Hooks with no rows (in the same section): Holy Ascension's Ascended on instant Smites, Booming Thunder and Volcanic
-- Tempest against monsters, Volcanic Tempest used up by Lava Lash, Lightning Blade's Thunder Clap bonus, Disembowel's
-- Mutilate bonus, Deconstruct with a two-hander, Vampire Lord, Focused Burst with Piercing Shots and 10% less per
-- later hit, Shadow Infusion's debuff no longer left on yourself.
--
-- Safe to run again: 000-reset removes every owned spell_proc row and every spell_wcme_ binding first. Not tested in
-- game: unverified until a player report or an automated test.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 271712), ('spell_proc', 274120);
DELETE FROM `spell_proc` WHERE `SpellId` IN (271712, 274120);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(271712, 0, 3, 32, 0, 0, 65536, 0, 1, 0, 0, 0, 0, 100, 0, 0),
(274120, 0, 8, 131074, 0, 0, 16, 1, 2, 2, 0, 0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (271712, 276891, 274120, 276960, 285134, 271899, 275656, 276921, 276343, 986163, 1576837, 273872, 273873, 273874, 273875, 273876, 273877, 273878, 273879, 273880, 273881, 273882, 273883, 947470, 947471, 947472, 947473, 947474, 947475, 947476, 947477, 947478, 947479, 947480, 947481, 1572620, 1572621, 1572622, 1572623, 1572624, 1572625, 1572626, 1572627, 1572628, 1572629, 1572630, 1572631, 273887, 990240, 1572638, 275658, 275676, 275677, 275684, 275685, 275686, 275687, 275688, 275689, 275690, 275691, 275660, 997746, 997747, 997748, 997749, 997750, 997751, 997752, 997753, 997754, 997763, 1575408, 1575409, 1575410, 1575411, 1575412, 1575413, 1575414, 1575415, 1575416)
    AND `ScriptName` LIKE 'spell\_wcme\_w1a\_%';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(271712, 'spell_wcme_w1a_frost_evoked'),
(276891, 'spell_wcme_w1a_grove_ranger'),
(274120, 'spell_wcme_w1a_slice_and_ice'),
(276960, 'spell_wcme_w1a_beacon_of_shadow'),
(285134, 'spell_wcme_w1a_devour_mind_extend'),
(271899, 'spell_wcme_w1a_dragon_roar_stun'),
(275656, 'spell_wcme_w1a_serpent_form'),
(276921, 'spell_wcme_w1a_medicinal_heal'),
(276343, 'spell_wcme_w1a_align'),
(986163, 'spell_wcme_w1a_align'),
(1576837, 'spell_wcme_w1a_align'),
(273872, 'spell_wcme_w1a_combo_dot'),
(273873, 'spell_wcme_w1a_combo_dot'),
(273874, 'spell_wcme_w1a_combo_dot'),
(273875, 'spell_wcme_w1a_combo_dot'),
(273876, 'spell_wcme_w1a_combo_dot'),
(273877, 'spell_wcme_w1a_combo_dot'),
(273878, 'spell_wcme_w1a_combo_dot'),
(273879, 'spell_wcme_w1a_combo_dot'),
(273880, 'spell_wcme_w1a_combo_dot'),
(273881, 'spell_wcme_w1a_combo_dot'),
(273882, 'spell_wcme_w1a_combo_dot'),
(273883, 'spell_wcme_w1a_combo_dot'),
(947470, 'spell_wcme_w1a_combo_dot'),
(947471, 'spell_wcme_w1a_combo_dot'),
(947472, 'spell_wcme_w1a_combo_dot'),
(947473, 'spell_wcme_w1a_combo_dot'),
(947474, 'spell_wcme_w1a_combo_dot'),
(947475, 'spell_wcme_w1a_combo_dot'),
(947476, 'spell_wcme_w1a_combo_dot'),
(947477, 'spell_wcme_w1a_combo_dot'),
(947478, 'spell_wcme_w1a_combo_dot'),
(947479, 'spell_wcme_w1a_combo_dot'),
(947480, 'spell_wcme_w1a_combo_dot'),
(947481, 'spell_wcme_w1a_combo_dot'),
(1572620, 'spell_wcme_w1a_combo_dot'),
(1572621, 'spell_wcme_w1a_combo_dot'),
(1572622, 'spell_wcme_w1a_combo_dot'),
(1572623, 'spell_wcme_w1a_combo_dot'),
(1572624, 'spell_wcme_w1a_combo_dot'),
(1572625, 'spell_wcme_w1a_combo_dot'),
(1572626, 'spell_wcme_w1a_combo_dot'),
(1572627, 'spell_wcme_w1a_combo_dot'),
(1572628, 'spell_wcme_w1a_combo_dot'),
(1572629, 'spell_wcme_w1a_combo_dot'),
(1572630, 'spell_wcme_w1a_combo_dot'),
(1572631, 'spell_wcme_w1a_combo_dot'),
(273887, 'spell_wcme_w1a_combo_dot'),
(990240, 'spell_wcme_w1a_combo_dot'),
(1572638, 'spell_wcme_w1a_combo_dot'),
(275658, 'spell_wcme_w1a_combo_dot'),
(275676, 'spell_wcme_w1a_combo_dot'),
(275677, 'spell_wcme_w1a_combo_dot'),
(275684, 'spell_wcme_w1a_combo_dot'),
(275685, 'spell_wcme_w1a_combo_dot'),
(275686, 'spell_wcme_w1a_combo_dot'),
(275687, 'spell_wcme_w1a_combo_dot'),
(275688, 'spell_wcme_w1a_combo_dot'),
(275689, 'spell_wcme_w1a_combo_dot'),
(275690, 'spell_wcme_w1a_combo_dot'),
(275691, 'spell_wcme_w1a_combo_dot'),
(275660, 'spell_wcme_w1a_combo_dot'),
(997746, 'spell_wcme_w1a_combo_dot'),
(997747, 'spell_wcme_w1a_combo_dot'),
(997748, 'spell_wcme_w1a_combo_dot'),
(997749, 'spell_wcme_w1a_combo_dot'),
(997750, 'spell_wcme_w1a_combo_dot'),
(997751, 'spell_wcme_w1a_combo_dot'),
(997752, 'spell_wcme_w1a_combo_dot'),
(997753, 'spell_wcme_w1a_combo_dot'),
(997754, 'spell_wcme_w1a_combo_dot'),
(997763, 'spell_wcme_w1a_combo_dot'),
(1575408, 'spell_wcme_w1a_combo_dot'),
(1575409, 'spell_wcme_w1a_combo_dot'),
(1575410, 'spell_wcme_w1a_combo_dot'),
(1575411, 'spell_wcme_w1a_combo_dot'),
(1575412, 'spell_wcme_w1a_combo_dot'),
(1575413, 'spell_wcme_w1a_combo_dot'),
(1575414, 'spell_wcme_w1a_combo_dot'),
(1575415, 'spell_wcme_w1a_combo_dot'),
(1575416, 'spell_wcme_w1a_combo_dot');
