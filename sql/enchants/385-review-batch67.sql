-- Ability review batch 67, group A (21 Dec 2026; CODE-NEW rows). The C++ is batch 67 group A at the end of
-- patches/55-talent-fixes.ps1. Paraphrased; no tooltip text.
--
-- 1. Tidal Waves (talent 40949; 51562, 51563, 51564; buff 53390): bindings spell_wcme_b67a_tidal_waves (talent) and
--    spell_wcme_b67a_tidal_waves_charges (buff). With the build a Chain Heal proc leaves 3 charges of Tidal Waves and
--    a Riptide proc 2, each Healing Wave or Lesser Healing Wave spends one, and the buff's per-charge stacks drop to
--    the charges left, so the bonus counts down 30/20/10%. The CoA copy's buff (1153390) ends after two Healing Waves
--    or Lesser Healing Waves. Before the build the bindings are only logged: each proc adds one stack (at most 3) and
--    resets the buff to 2 charges; each heal spends a charge but no stack (the Ascension stack removal 986131 resolves
--    to 0), so the buff ends after two heals at whatever stacks it had.
-- 2. Totemic Focus (talent 40487; 16173, 16222-16225): binding spell_wcme_b67a_totemic_focus. With the build the
--    haste and critical strike rating buff 238437 holds one stack per active totem (at most four). Before the build
--    nothing grants it. The mana cost part and the CoA and Mystic Enchant copies (cost only) already work.
-- 3. Fear (Warlock): C++ only (6 sec limit against players). No rows.
-- 4. Fel Concentration (talent 40565; capstone ranks 17784, 17785): a proc row on periodic magic damage done
--    (triggered DoTs too) and spell_wcme_b67a_fel_concentration. With the build, while a damaging spell is being cast
--    or channelled, each tick heals for 817786's percent of the damage, at most 5% of maximum health. Before the
--    build the row is harmless: the procs do nothing (pushback and haste effects only).
-- 5. Ritual of Souls (ability 40253; 29890, CoA 1129893): helpers 1190811 and 1190812 create the two Improved
--    Healthstone Major Healthstones (19012, 19013; copies of 34146, which makes 9421). The build's Soulwell script
--    uses them; before the build they are unused and the rank 1 Soulwell still gives nothing.
-- Every row added here is listed in wcme_owned (the core has none for these ids). No core row is changed. Safe to run
-- again: 000-reset removes owned spell_dbc and spell_proc rows and every spell_wcme_ binding; this file deletes its
-- own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190811), ('spell_dbc', 1190812),
    ('spell_proc', 17784), ('spell_proc', 17785);

DELETE FROM `spell_dbc` WHERE `ID` IN (1190811, 1190812);
INSERT INTO `spell_dbc` VALUES
(1190811, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 12, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 24, 0, 0,
1, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 19012,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9043, 0, 284, 0, 0,
'Create Major Healthstone', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 1, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190812, 0, 0, 0, 65536, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101,
0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 12, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 24, 0, 0,
1, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 19013,
0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9043, 0, 284, 0, 0,
'Create Major Healthstone', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '',
'', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '',
16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 1, 0, 0,
1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_proc` WHERE `SpellId` IN (17784, 17785);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(17784, 126, 0, 0x0, 0x0, 0x0, 0x40000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0),
(17785, 126, 0, 0x0, 0x0, 0x0, 0x40000, 0x1, 0x2, 0x0, 0x2, 0x0, 0, 100, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b67a_tidal_waves',
    'spell_wcme_b67a_tidal_waves_charges', 'spell_wcme_b67a_totemic_focus', 'spell_wcme_b67a_fel_concentration');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(51562, 'spell_wcme_b67a_tidal_waves'), (51563, 'spell_wcme_b67a_tidal_waves'), (51564, 'spell_wcme_b67a_tidal_waves'),
(53390, 'spell_wcme_b67a_tidal_waves_charges'),
(16173, 'spell_wcme_b67a_totemic_focus'), (16222, 'spell_wcme_b67a_totemic_focus'),
(16223, 'spell_wcme_b67a_totemic_focus'), (16224, 'spell_wcme_b67a_totemic_focus'),
(16225, 'spell_wcme_b67a_totemic_focus'),
(17784, 'spell_wcme_b67a_fel_concentration'), (17785, 'spell_wcme_b67a_fel_concentration');

-- Ability review batch 67 (21 Dec 2026), group B: CODE-NEW rows (Warlock and Warrior). Paraphrased; no tooltip text.
-- The scripts named here come with the next server build (patch 55's batch 67 group B section); until then their
-- bindings are only logged.
-- 1. Empowered Imp (talent 40935, 47220-47223): no rows. It already works: the imp learns its proc aura 54278 as a
--    family passive and the talent's modifiers give it its 33/66/100% chance.
-- 2. Improved Soul Leech (talent 40894, 54117, 54118): no rows; the change is C++ only. With the build each Soul Leech
--    heal gives the warlock and the demon the rank's percent of their own missing mana and Replenishment at the
--    rank's 50/100% chance (CoA ranks 1154117/1154118: percent of maximum mana, their own Replenishment). Before the
--    build rank 1 gives about 7% of maximum mana and a 2% Replenishment chance, rank 2 4% of maximum mana and no
--    Replenishment.
-- 3. Deep Wounds (talent 40349, 12834 chain): no rows; the change is C++ only. With the build the bleed can crit
--    while one two-handed weapon is wielded (also for the Mystic Enchant 1312867); before it the bleed never crits.
-- 4. Shattering Throw (ability 40300, 64382; Reborn copy 1164382): both bound to spell_wcme_b67b_shattering_throw.
--    With the build the armor debuff lands only when the target had no invulnerability to remove (when cast or when
--    the throw hits), and then 64382's cooldown is 30 sec shorter. Before the build the debuff always lands and the
--    cooldown stays whole.
-- 5. Sword Specialization (talent 40350, 12281-12815): its extra hit (16459) is bound to
--    spell_wcme_b67b_sword_specialization: with the build it deals 40% more with one two-handed weapon and nothing in
--    the off hand. Before the build the extra hit is never raised.
-- No core row is changed. Safe to run again: 000-reset removes every spell_wcme_ binding; this file deletes its own
-- rows before inserting. Not tested in game: unverified.

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b67b_shattering_throw',
    'spell_wcme_b67b_sword_specialization');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(64382, 'spell_wcme_b67b_shattering_throw'),
(1164382, 'spell_wcme_b67b_shattering_throw'),
(16459, 'spell_wcme_b67b_sword_specialization');
