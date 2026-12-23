-- Ability review batch 63 (21 Dec 2026), group A: CODE-NEW rows (Hunter, Mage). Paraphrased; no tooltip text. The
-- scripts named here come with the next server build (patch 55's batch 63 group A section); until then their bindings
-- are only logged.
-- 1. Scatter Shot (ability 40839, 19503; copies 1119503, 1219503, 1469503): code only. With the build the damage of
--    Serpent Sting (every rank and copy) and Piercing Shots (63468, 1163468) no longer ends the disorient; any other
--    damage still does, and those two still break other crowd control. No row here.
-- 2. Arcane Shielding (talent 40344, 11252/12605): rank 2's capstone. Every Mana Shield the Hero can cast (stock ranks
--    1463-43020, CoA ranks 1101463-1143020, 1410693) is bound to spell_wcme_b63a_arcane_shielding. With the build, a
--    Mana Shield used up by damage while you are in Mana-forged Barrier (701463), with less than 20% mana left, casts
--    12604 (5% of maximum mana every second for 5 sec). Before the build Mana Shield behaves as before.
-- 3. Polymorph (ability 40009) and Slow (ability 40763): code only. With the build Polymorph (every rank and form,
--    not the CoA copies, whose text has no player limit) lasts at most 8 sec against players, and Slow (31589 and the
--    enchant copy 1585637) at most 10 sec, with no diminishing. No row here.
-- 4. Burnout (talent 40861, 44449/44469-44472): rank 5's capstone. Rank 5 (44472) now carries the hidden helpers
--    844472 and 844473 (spell_linked_spell). Their proc rows (direct damage you deal, triggered spells included) disable
--    every effect, so before the build they do nothing. With the build spell_wcme_b63a_burnout_capstone checks each
--    hit: with Ignite's final rank (12848, 1112848, 1212848 or the enchant 1312848) and the target burning with your
--    Ignite (12654 or 1112654), direct Fire damage gives you 844475 (3% spell damage, 8 sec) and direct magic damage
--    without Fire sets off 844474 (Fire damage to enemies within 10 yards of the target). The crit damage clause and
--    its spell-school-only mask are already live (file 301 and the core's no-stack group 2106089).
-- Every proc row added here is listed in wcme_owned (the core has none for these ids). Safe to run again: 000-reset
-- removes owned spell_proc rows, WCME spell_linked_spell rows and every spell_wcme_ binding first; this file deletes
-- its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 844472), ('spell_proc', 844473);

DELETE FROM `spell_proc` WHERE `SpellId` IN (844472, 844473);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(844472, 0, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x2, 0x1, 0, 100, 0, 0),
(844473, 0, 0, 0x0, 0x0, 0x0, 0x11110, 0x1, 0x2, 0x0, 0x2, 0x1, 0, 100, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 44472 AND `spell_effect` IN (844472, 844473)
    AND `comment` LIKE 'WCME:%';
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(44472, 844472, 2, 'WCME: Burnout rank 5 capstone: Fire hit helper'),
(44472, 844473, 2, 'WCME: Burnout rank 5 capstone: non-Fire hit helper');

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b63a_arcane_shielding',
    'spell_wcme_b63a_burnout_capstone');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(1463, 'spell_wcme_b63a_arcane_shielding'), (8494, 'spell_wcme_b63a_arcane_shielding'),
(8495, 'spell_wcme_b63a_arcane_shielding'), (10191, 'spell_wcme_b63a_arcane_shielding'),
(10192, 'spell_wcme_b63a_arcane_shielding'), (10193, 'spell_wcme_b63a_arcane_shielding'),
(27131, 'spell_wcme_b63a_arcane_shielding'), (43019, 'spell_wcme_b63a_arcane_shielding'),
(43020, 'spell_wcme_b63a_arcane_shielding'), (1101463, 'spell_wcme_b63a_arcane_shielding'),
(1108494, 'spell_wcme_b63a_arcane_shielding'), (1108495, 'spell_wcme_b63a_arcane_shielding'),
(1110191, 'spell_wcme_b63a_arcane_shielding'), (1110192, 'spell_wcme_b63a_arcane_shielding'),
(1110193, 'spell_wcme_b63a_arcane_shielding'), (1127131, 'spell_wcme_b63a_arcane_shielding'),
(1143019, 'spell_wcme_b63a_arcane_shielding'), (1143020, 'spell_wcme_b63a_arcane_shielding'),
(1410693, 'spell_wcme_b63a_arcane_shielding'),
(844472, 'spell_wcme_b63a_burnout_capstone'), (844473, 'spell_wcme_b63a_burnout_capstone');

-- Ability review batch 63 (21 Dec 2026), group B: CODE-NEW rows (Mage). Paraphrased; no tooltip text. The scripts and
-- hooks named here come with the next server build (patch 55's batch 63 group B section); until then their bindings
-- are only logged.
-- 1. Arctic Winds (talent 40772, 31674-31676): rank 3's capstone. With the build a Deep Freeze you cast (44572,
--    44665-44668, CoA 1144572) also stuns up to 4 more frozen enemies within 8 yd of its target with 844572, or deals
--    the rank's stun-immune damage (71757, 71790-71793, 1171757) to creatures immune to stuns
--    (spell_wcme_b63b_arctic_winds_deep_freeze).
--    The extra stuns are triggered, so Fingers of Frost still loses only the one charge the cast takes.
-- 2. Chilled to the Bone (talent 40866, 44566-44568): helpers 1190741-1190743 (one per rank, linked to it; hidden
--    passive, first effect -4 / -7 / -10 to the second effect of Mage spells with the Frozen Orb class bit) deepen the
--    Frozen Orb pulse's slow, which the talent's own modifier missed. Live after a restart. With the build the
--    talent's modifier stops lowering the orb pulse's damage and stops deepening Frostfire Bolt's slow (the text names
--    Frostbolt, Cone of Cold and Frozen Orb), and rank 3's capstone works: Frostbolt or Ice Lance you cast at a
--    creature cuts Deep Freeze's cooldown by 2 sec and Frozen Orb's by 1 sec (code only, no row).
-- 3. Empowering Frostbolt (talent 40773, 31682-31684): code only. With the build the buff 831682 gets the talent's
--    amounts once (7/14/20% crit damage bonus, 3/5/7% Frost damage), not twice.
-- 4. Fingers of Frost (talent 40863, 44543, 44545): new proc rows: any direct Frost damage from a spell you cast (any
--    class's spell, Frost in its school), at 7% / 15%, on hit. Assumed: damage from triggered spells (Blizzard ticks,
--    weapon procs) does not count, as with the old rows. The rows disable the second effect, so Fingers of Death
--    (978425) stops coming with Fingers of Frost at once, for everyone. Before the build Ice Lance and Ice Spear can
--    grant Fingers of Frost too, and the Legendary Fingers of Death (978208) owners get no 978425 from it. With the
--    build spell_wcme_b63b_fingers_of_frost keeps Ice Lance and Ice Spear out and grants 978425 with Fingers of Frost
--    only while you have 978208.
-- 5. Permafrost (talent 40330, 11175, 12569, 12571): code only. With the build its duration, slow and healing cut
--    also reach Frost Shock (stock 8056-49236 and CoA 1108056-1149236 ranks) and the Chilled (1107321) of the CoA Ice
--    Armor ranks (1107302, 1107320, 1110219, 1110220, 1127124, 1143008).
-- 6. Deep Freeze, CoA copy (1144572; extra fix found with Arctic Winds): its only effect is a dummy that nothing
--    handled, so its target was never stunned. With the build spell_wcme_b63b_coa_deep_freeze stuns the target with
--    844572 (5 sec), or deals 1171757 to creatures immune to stuns, as the stock ranks do.
-- Rows added here are listed in wcme_owned. The proc rows of 44543 and 44545 replace core rows: 000-reset puts the
-- core's rows back with the core's own values. Safe to run again: this file deletes its own rows before inserting.
-- Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_dbc', 1190741), ('spell_dbc', 1190742),
    ('spell_dbc', 1190743), ('spell_proc', 44543), ('spell_proc', 44545);

DELETE FROM `spell_dbc` WHERE `ID` IN (1190741, 1190742, 1190743);
INSERT INTO `spell_dbc` VALUES
(1190741, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 134217728, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Chilled to the Bone', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190742, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 134217728, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Chilled to the Bone', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(1190743, 0, 0, 0, 464, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 0, 0, 0.0, 0.0, 0.0, -11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 107, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 134217728, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Chilled to the Bone', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

DELETE FROM `spell_linked_spell` WHERE `spell_trigger` IN (44566, 44567, 44568) AND
    `spell_effect` IN (1190741, 1190742, 1190743);
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(44566, 1190741, 2, 'WCME: Chilled to the Bone rank 1 applies its Frozen Orb slow companion'),
(44567, 1190742, 2, 'WCME: Chilled to the Bone rank 2 applies its Frozen Orb slow companion'),
(44568, 1190743, 2, 'WCME: Chilled to the Bone rank 3 applies its Frozen Orb slow companion');

DELETE FROM `spell_proc` WHERE `SpellId` IN (44543, 44545);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(44543, 16, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x2, 0, 7, 0, 0),
(44545, 16, 0, 0x0, 0x0, 0x0, 0x10000, 0x1, 0x2, 0x0, 0x0, 0x2, 0, 15, 0, 0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_wcme_b63b_arctic_winds_deep_freeze',
    'spell_wcme_b63b_coa_deep_freeze', 'spell_wcme_b63b_fingers_of_frost');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(44572, 'spell_wcme_b63b_arctic_winds_deep_freeze'), (44665, 'spell_wcme_b63b_arctic_winds_deep_freeze'),
(44666, 'spell_wcme_b63b_arctic_winds_deep_freeze'), (44667, 'spell_wcme_b63b_arctic_winds_deep_freeze'),
(44668, 'spell_wcme_b63b_arctic_winds_deep_freeze'), (1144572, 'spell_wcme_b63b_arctic_winds_deep_freeze'),
(1144572, 'spell_wcme_b63b_coa_deep_freeze'),
(44543, 'spell_wcme_b63b_fingers_of_frost'), (44545, 'spell_wcme_b63b_fingers_of_frost');
