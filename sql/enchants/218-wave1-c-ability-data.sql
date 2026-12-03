-- Fix wave 1, group C (3 Dec 2026): the data half of the class abilities and talents the website's example builds use.
-- The C++ half is the "Fix wave 1, group C" section at the end of patches/55-talent-fixes.ps1; its script bindings are
-- in sql/enchants/219-wave1-c-ability-scripts.sql. James, 3 Dec 2026: fix every clause the tooltip promises.
-- Source for every number: our client spell data (Spell.dbc); conflict rule: client tooltip first.
--
-- 1. Circle of Healing: the classless Glyph of Circle of Healing (118174) also applies the stock glyph's aura
--    (55675), which is what the core's Circle of Healing script looks for before healing a sixth target.
-- 2. Black Arrow (3674, 3675, 63668-63672): each tick gains 10% of spell power and 10% of ranged attack power, as the
--    tooltip's per-tick formula says (the core gave 2% of ranged attack power per tick and no spell power).
--    Replaces the core's rows for those ranks.
-- 3. Missile Barrage (44404 and its ranks): any Arcane direct damage spell or ability can grant the buff, at the talent
--    rank's own chance; Fire and Frost stay on the companions of file 142, so Fireball and Frostbolt no longer roll
--    twice. Replaces the core's proc row -44404. The core's script on it keeps its Arcane Thunder check; patch 55
--    removes its "Arcane Blast always, everything else half" rule (needs the build; until then other Arcane spells
--    proc at half the chance).
-- 4. Beacon of Light: any direct heal its caster casts on someone in range copies to the Beacon, not only Holy Light,
--    Flash of Light, Holy Shock and Lay on Hands. Replaces the core's proc row 53651 (its family filter is dropped;
--    the rest is the core's own row).
-- 5. Hammer of the Righteous (53595): 4 times main-hand damage per second, as the tooltip says (the data gave 3; the
--    CoA copy 1153595 already gives 4).
-- 6. Halo: its "healing taken from the caster" aura is made a healing aura (the data used a damage-from-caster
--    aura, which never touches heals, the same remap the core does for 271315), on every Halo heal (954875,
--    955004-955008, 955013-955016). Halo's growing ring: the stacks Halo builds on its caster every 0.3 sec while the
--    ring expands (954879, +20% each, up to 5) now raise Halo's heals, so allies further away, reached later, are
--    healed for more. The stack aura had no spell list, so it raised nothing.
-- 7. Gloomblade (760050): while Gloomblade is on the target, your melee abilities on it deal the extra Shadow damage
--    (760193). The caster's proc aura (760188) had no proc settings, so it never fired; the action table now fires
--    it when the target carries your Gloomblade (760187). The extra damage gains 7.79% of attack power and of spell
--    power, from the tooltip.
-- 8. Enhanced Weapon Mastery, Unending Fury, Answered Prayers, Blessed Weapons, Blood Gorged and Blood Presence: their
--    all-damage increases do not stack; only the highest counts (one spell group, the core's "same effect" rule, as
--    the core did for the critical damage talents). Their other effects are untouched.
-- 9. Unending Fury rank 3: while Bloodrage's rage-over-time buff is on you, Fear durations on you are 30% shorter (the
--    unused helper 954114, granted through the aura link table while the buff lasts).
-- 10. Dark Apotheosis: the form's helper (275587) no longer cuts all armor from gear; its shield-armor effect is
--    removed (shields cannot be worn in the form). Its block removal and the form's threat are untouched.
-- 11. Colossus Smash (86361, 93924-93928): the armor bypass debuff now helps all of the caster's attacks, auto attacks
--    included (it named Colossus Smash only), and the smash itself ignores armor (custom attribute).
--
-- Already fixed, nothing added here: Chaos Bolt and Soul Fire (the core's rev_20261023_96 gives 0.69 spell power plus
-- 0.4485 and 0.45 attack power, as their tooltips say).
--
-- Rows the reset cannot put back (sql/enchants/000-reset.sql removes ours, not the core's originals): Black Arrow's
-- bonus rows for 3674 and 63668-63672, the proc rows -44404 and 53651. To undo, delete this file and write the core's
-- rows back in a new file. Data only for this file: no build. Safe to run again: 000-reset removes everything here
-- first. Not tested in game: unverified until a player report or an automated test.

-- Rebuilt spells (R8): the server's own copy of each spell with one value changed (strings left empty keep the
-- client data's strings).
CREATE TEMPORARY TABLE `wcme_new_spell` (`id` INT NOT NULL PRIMARY KEY);
INSERT INTO `wcme_new_spell` VALUES (53595), (954879), (954875), (955004), (955005), (955006), (955007), (955008),
(955013), (955014), (955015), (955016), (275587), (86361), (93924), (93925), (93926), (93927), (93928);
DELETE FROM `wcme_new_spell` WHERE `id` IN (SELECT `ID` FROM `spell_dbc`);
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) SELECT 'spell_dbc', `id` FROM `wcme_new_spell`;
DROP TEMPORARY TABLE `wcme_new_spell`;
-- 53595: effect 3 base 3 (4 times weapon damage per second). 954879: effect 1 spell list = Halo's heals.
-- 954875, 955004-955008, 955013-955016: effect 2 aura 283 (healing taken from the caster) instead of 271.
-- 275587: effect 2 (base armor -101%, meant for shields) removed. 86361, 93924-93928: effect 2's spell list cleared.
INSERT IGNORE INTO `spell_dbc` VALUES
(53595, 0, 0, 0, 327680, 512, 1073741824, 0, 262144, 0, 256, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6000, 0, 0, 0, 0, 0, 101, 0, 60, 40, 40, 0, 0, 0, 0, 0, 0, 2, 35.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 41105, 0, 2, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 0, 119, 3, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11927, 0, 3023, 0, 0, 'Hammer of the Righteous', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 6, 133, 1500, 0, 10, 0, 262144, 0, 0, 2, 2, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(954879, 0, 0, 0, 256, 268435456, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 327, 0, 0, 0, 0, 0, 13, 0.0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 0, 1, 1, 1, 0.0, 0.0, 0.0, 19, -1, -1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 108, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 5687, 0, 0, 'Halo stacks', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 0, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(954875, 0, 0, 0, 0, 0, 1073741828, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 49, 40, 40, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 64, 14, 1, 1, 1.36, 0.0, 0.0, 89, 7, -1, 0, 0, 0, 57, 57, 57, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 300024, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955004, 0, 0, 0, 0, 0, 4, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 49, 40, 40, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 17, 1, 1, 1.6, 0.0, 0.0, 105, 7, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955005, 0, 0, 0, 0, 0, 4, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 59, 50, 50, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 20, 1, 1, 2.0, 0.0, 0.0, 127, 7, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955006, 0, 0, 0, 0, 0, 4, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 69, 60, 60, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 23, 1, 1, 2.5, 0.0, 0.0, 149, 7, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955007, 0, 0, 0, 0, 0, 4, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 75, 68, 68, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 33, 1, 1, 4.0, 0.0, 0.0, 278, 7, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955008, 0, 0, 0, 0, 0, 4, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 82, 76, 76, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 75, 1, 1, 6.0, 0.0, 0.0, 385, 7, -1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955013, 0, 0, 0, 0, 0, 1073741828, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 59, 50, 50, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 17, 1, 1, 1.105, 0.0, 0.0, 108, 7, -1, 0, 0, 0, 57, 57, 0, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955014, 0, 0, 0, 0, 0, 1073741828, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 69, 60, 60, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 20, 1, 1, 2.125, 0.0, 0.0, 127, 7, -1, 0, 0, 0, 57, 57, 0, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955015, 0, 0, 0, 0, 0, 1073741828, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 75, 68, 68, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 28, 1, 1, 3.4, 0.0, 0.0, 236, 9, -1, 0, 0, 0, 57, 57, 0, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(955016, 0, 0, 0, 0, 0, 1073741828, 128, 0, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 60000, 0, 0, 0, 0, 0, 101, 0, 82, 76, 76, 31, 0, 0, 0, 0, 0, 13, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 10, 6, 0, 64, 1, 1, 5.1, 0.0, 0.0, 327, 9, -1, 0, 0, 0, 57, 57, 0, 0, 0, 0, 0, 0, 0, 0, 283, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22023, 0, 5687, 0, 0, 'Halo', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 15, 133, 1500, 0, 6, 0, 0, 33554432, 0, 1, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(275587, 0, 0, 0, 2147484096, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 101, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 1, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 6, 0, 6, 1, 0, 1, 0.0, 0.0, 0.0, -1, 0, -101, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 79, 0, 51, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 127, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 'Dark Apotheosis - Shield Armor and Block Removal | Damage Done', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 1.0, 1.0, 1.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1.0, 0.0, 0.0, 0, 0),
(86361, 3, 0, 0, 327696, 134218240, 4096, 1152, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 38, 30, 30, 32, 1, 200, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 149, 29, -1, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20207, 0, 6067, 0, 0, 'Colossus Smash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 0, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(93924, 3, 0, 0, 327696, 134218240, 4096, 1152, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 48, 40, 40, 32, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 149, 29, -1, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20207, 0, 6067, 0, 0, 'Colossus Smash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 0, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(93925, 3, 0, 0, 327696, 134218240, 4096, 1152, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 58, 50, 50, 32, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 149, 29, -1, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20207, 0, 6067, 0, 0, 'Colossus Smash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 0, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(93926, 3, 0, 0, 327696, 134218240, 4096, 1152, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 68, 60, 60, 32, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 149, 29, -1, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20207, 0, 6067, 0, 0, 'Colossus Smash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 0, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(93927, 3, 0, 0, 327696, 134218240, 4096, 1152, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 78, 70, 70, 32, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 149, 29, -1, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20207, 0, 6067, 0, 0, 'Colossus Smash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 0, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0),
(93928, 3, 0, 0, 327696, 134218240, 4096, 1152, 0, 0, 33554432, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 30000, 30000, 0, 0, 0, 0, 0, 0, 0, 80, 80, 32, 1, 150, 0, 0, 0, 2, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 31, 6, 121, 1, 1, 1, 0.0, 0.0, 0.0, 149, 29, -1, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 338, 0, 0, 0, 0, 0.0, 0.0, 0.0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20207, 0, 6067, 0, 0, 'Colossus Smash', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', 16712190, 0, 133, 1500, 0, 4, 0, 0, 8388608, 0, 2, 2, 0, 1.0, 0.0, 0.0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0.0, 0.0, 0.0, 0, 0);

-- Proc rows.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', -44404), ('spell_proc', 53651), ('spell_proc', 760188);
DELETE FROM `spell_proc` WHERE `SpellId` IN (-44404, 53651, 760188);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
-- Missile Barrage: Arcane school, any spell family; damage done by spells and abilities; on hit; chance 0 = each rank's
-- own chance from the spell data. Triggered spells (Arcane Missiles' bolts) cannot proc it.
(-44404, 64, 0, 0, 0, 0, 69904, 1, 2, 0, 0, 0, 0, 0, 0, 0),
-- Light's Beacon: the core's row without its family filter (any heal, triggered heals such as Holy Shock's included).
(53651, 0, 0, 0, 0, 0, 0, 2, 0, 0, 2, 0, 0, 0, 0, 0),
-- Gloomblade's caster aura: melee abilities done, on hit, with damage; the action rule below checks the target.
(760188, 0, 0, 0, 0, 0, 16, 1, 2, 0, 0, 0, 0, 100, 0, 0);

DELETE FROM `wcme_enchant_action` WHERE `enchant_spell` = 760188;
INSERT INTO `wcme_enchant_action` (`enchant_spell`, `rule`, `spells`, `school_mask`, `target_aura`, `requires_aura`, `chance`, `cooldown_ms`, `action`, `action_spells`, `amount`, `comment`) VALUES
(760188, 0, '', 0, '760187', '', 100, 0, 'cast_target', '760193', 0, 'Gloomblade: melee abilities on a target with your Gloomblade deal its extra Shadow damage');
DELETE FROM `spell_script_names` WHERE `spell_id` = 760188 AND `ScriptName` = 'spell_wcme_enchant_action';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (760188, 'spell_wcme_enchant_action');

-- Spell power and attack power coefficients.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 3674), ('spell_bonus_data', 3675),
('spell_bonus_data', 63668), ('spell_bonus_data', 63669), ('spell_bonus_data', 63670), ('spell_bonus_data', 63671),
('spell_bonus_data', 63672), ('spell_bonus_data', 760193);
DELETE FROM `spell_bonus_data` WHERE `entry` IN (3674, 3675, 63668, 63669, 63670, 63671, 63672, 760193);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(3674, 0, 0.1, 0, 0.1, 'WCME: Black Arrow rank 1, per tick'),
(3675, 0, 0.1, 0, 0.1, 'WCME: Black Arrow rank 2, per tick'),
(63668, 0, 0.1, 0, 0.1, 'WCME: Black Arrow rank 3, per tick'),
(63669, 0, 0.1, 0, 0.1, 'WCME: Black Arrow rank 4, per tick'),
(63670, 0, 0.1, 0, 0.1, 'WCME: Black Arrow rank 5, per tick'),
(63671, 0, 0.1, 0, 0.1, 'WCME: Black Arrow rank 6, per tick'),
(63672, 0, 0.1, 0, 0.1, 'WCME: Black Arrow rank 7, per tick'),
(760193, 0.0779, 0, 0.0779, 0, 'WCME: Gloomblade extra Shadow damage');

-- Circle of Healing: the classless glyph carries the stock glyph's aura.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 118174 AND `spell_effect` = 55675;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(118174, 55675, 2, 'WCME: classless Glyph of Circle of Healing applies the stock glyph aura (sixth target)');

-- Unending Fury rank 3: Fear durations 30% shorter while Bloodrage's buff (stock, CoA and Wildcard copies) lasts.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('aura_link', 56930);
DELETE FROM `coa_mystic_enchant_aura_link` WHERE `enchant_spell` = 56930;
INSERT INTO `coa_mystic_enchant_aura_link` (`enchant_spell`, `aura`, `grant_spell`, `comment`) VALUES
(56930, '29131 1129131 1569254', 954114, 'WCME: Unending Fury rank 3: shorter Fears while Bloodrage lasts');

-- The all-damage talents that do not stack: one group, only the strongest all-damage increase counts.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_group', 9029082);
DELETE FROM `spell_group` WHERE `id` = 9029082;
INSERT INTO `spell_group` (`id`, `spell_id`) VALUES
-- First ranks only: the core adds the later ranks of each chain itself (and refuses a later rank listed here).
(9029082, 29082), (9029082, 56927), (9029082, 18160), (9029082, 20196), (9029082, 50096), (9029082, 48266);
DELETE FROM `spell_group_stack_rules` WHERE `group_id` = 9029082;
INSERT INTO `spell_group_stack_rules` (`group_id`, `stack_rule`, `description`) VALUES
(9029082, 3, 'WCME: all-damage talents (Enhanced Weapon Mastery, Unending Fury and the rest): only the highest counts');

-- Colossus Smash ignores armor on its own hit.
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_custom_attr', 86361), ('spell_custom_attr', 93924),
('spell_custom_attr', 93925), ('spell_custom_attr', 93926), ('spell_custom_attr', 93927), ('spell_custom_attr', 93928);
DELETE FROM `spell_custom_attr` WHERE `spell_id` IN (86361, 93924, 93925, 93926, 93927, 93928);
INSERT INTO `spell_custom_attr` (`spell_id`, `attributes`) VALUES
(86361, 32768), (93924, 32768), (93925, 32768), (93926, 32768), (93927, 32768), (93928, 32768);
