-- Ability review batch 41 (20 Dec 2026), group A: CODE-NEW rows. Paraphrased; no tooltip text. Coward's Bane, Crimson
-- Defense and Cursed Arrows need the next server build (patch 55's batch 41 group A section) for their main clauses;
-- Crusade Against all Evil's power share is data and works at once, its Sunder Armor needs the build. Crimson Claws
-- (36766) needs nothing here: patch 26 and file 196 already make the frenzied pet's auto attacks hit up to 5 nearby
-- enemies and hold the 15 sec limit.
-- 1. Coward's Bane (talent 37208, 281983; Mystic Enchant 1693123 teaches the same spell; Mystic Enchant copies 81437
--    and 1581525): the client data gives none of the three any proc flags, so they never fired. The proc rows below
--    roll each Warrior ability that lands on an enemy (melee, ranged and spell classes, damage or not; triggered
--    Warrior hits too, as the three auras can proc from procs) at 20% (assumed for 281983, whose data says 100%; the
--    other copies say 20%), and spell_wcme_b41a_cowards_bane lets the Daze land only when that enemy faces away from
--    the caster.
-- 2. Crimson Defense (talent 36635, 273531; Mystic Enchant 1692647): the talent's row fires only on blocked hits
--    (partial or full), so blocking adds a stack of Crimson Defender (273521, up to 3). Crimson Defender's own row
--    sends the caster's own casts; spell_wcme_b41a_crimson_defender spends the 3 stacks on the next Shield Slam,
--    Shield of Righteousness, Judgement or Power Word: Shield and casts that spell's bonus;
--    spell_wcme_b41a_champions_wrath gives the slam bonus its damage (9 per level + 3 times its base + 0.36 of spell
--    power and attack power) and spell_wcme_b41a_crimson_judgement keeps the judged enemy out of the 4 extra hits.
--    The same script on the legendary copy's helper (1572103, Mystic Enchant 1235450, whose own code is in file 021)
--    only stops both helpers losing a charge to every hit taken.
-- 3. Crusade Against all Evil (General ability 37071, 278410; Mystic Enchant 852311 teaches it): the ground's ticks
--    (278411) now take the 0.2364 of spell power and of attack power the text gives (they had none);
--    spell_wcme_b41a_crusade_sunder gives each enemy the ground takes hold of a Sunder Armor (58567) from the caster.
-- 4. Cursed Arrows (talent 37166, 281681; Mystic Enchant 1693099; Mystic Enchant copy 1580604): the proc rows curse the
--    target of 10% of ranged auto attacks that deal damage (281682, 1580605; the copy's data said 100%). The build's
--    death hook raises a Summoned Skeleton (creature 11200) as a guardian of the curse's caster for 30 sec (assumed;
--    the text gives no time).
-- Lead: no 000-reset change. Every binding is spell_wcme_, and the spell_proc and spell_bonus_data rows are listed in
-- wcme_owned (the core has none for these ids). Until the build the bindings name unknown scripts (logged): Coward's
-- Bane then dazes from any side, Crimson Defender gathers stacks that nothing spends and loses a charge on each of
-- the Hero's own casts (gone after 8 casts), and a cursed enemy raises nothing. Safe to run again: this file deletes
-- its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 81437), ('spell_proc', 281983),
    ('spell_proc', 1581525), ('spell_proc', 273531), ('spell_proc', 273521), ('spell_proc', 281681),
    ('spell_proc', 1580604), ('spell_bonus_data', 278411);

DELETE FROM `spell_proc` WHERE `SpellId` IN (81437, 281983, 1581525, 273531, 273521, 281681, 1580604);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(81437, 0, 4, 0x0, 0x0, 0x0, 0x11110, 0x5, 0x2, 0x0, 0x0, 0x0, 0, 20, 0, 0),
(281983, 0, 4, 0x0, 0x0, 0x0, 0x11110, 0x5, 0x2, 0x0, 0x0, 0x0, 0, 20, 0, 0),
(1581525, 0, 4, 0x0, 0x0, 0x0, 0x11110, 0x5, 0x2, 0x0, 0x0, 0x0, 0, 20, 0, 0),
(273531, 0, 0, 0x0, 0x0, 0x0, 0xA8, 0x0, 0x2, 0x2040, 0x2, 0x0, 0, 100, 0, 0),
(273521, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 100, 0, 0),
(281681, 0, 0, 0x0, 0x0, 0x0, 0x40, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 10, 0, 0),
(1580604, 0, 0, 0x0, 0x0, 0x0, 0x40, 0x1, 0x2, 0x0, 0x0, 0x0, 0, 10, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 278411;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(278411, 0, 0.2364, 0, 0.2364, 'Crusade Against all Evil: holy ground tick, spell power and attack power');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (81437, 281983, 1581525, 273521, 1572103, 273526, 273533,
    278411) AND `ScriptName` IN ('spell_wcme_b41a_cowards_bane', 'spell_wcme_b41a_crimson_defender',
    'spell_wcme_b41a_champions_wrath', 'spell_wcme_b41a_crimson_judgement', 'spell_wcme_b41a_crusade_sunder');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(81437, 'spell_wcme_b41a_cowards_bane'),
(281983, 'spell_wcme_b41a_cowards_bane'),
(1581525, 'spell_wcme_b41a_cowards_bane'),
(273521, 'spell_wcme_b41a_crimson_defender'),
(1572103, 'spell_wcme_b41a_crimson_defender'),
(273526, 'spell_wcme_b41a_champions_wrath'),
(273533, 'spell_wcme_b41a_crimson_judgement'),
(278411, 'spell_wcme_b41a_crusade_sunder');

-- Ability review batch 41 (20 Dec 2026), group B: CODE-NEW rows. Paraphrased; no tooltip text. Every entry here needs
-- the next server build (patch 55's batch 41 group B section) for its main clause.
-- 1. Crazy Cultist (talent 36443, 270927; Mystic Enchant 1692895 teaches the same spell): the talent copy joins the
--    shared random class spell script that already ran its rank 5 Mystic Enchant (84529) and Legendary twin
--    (1568195): an offensive Warlock spell cast at an enemy has the spell data's chance (25%) to cast a random damaging
--    Warlock spell the Hero knows at that enemy for free. The C++ adds the talent copy to the script and picks only
--    spells that can be used right now (form, range, line of sight, target state), never finishers, stealth openers,
--    next-swing attacks, auto shots, channels, summons, ground spells or spells with a cooldown of a minute or more.
-- 2. Deranged Druid (talent 36444, 270958; Mystic Enchant 1692896): the same for Druid spells (25%), and its Feral
--    abilities (weapon strikes such as Shred, Claw and Mangle) also count, as for the Legendary twin (1568216).
-- 3. Cursed Effigy (138259, 280915; Mystic Enchant 850157 teaches it): C++ only, no rows here. The effigy's no-crit
--    field reaches 15 yards (it reached 10).
-- 4. Dark Domination (37579, 285158): the Wild Imps the warlock controls (Hand of Gul'dan's 855350 and 855352) get
--    the buff too, with 15% more damage instead of the pet's 30%, for the time the pet's buff has left; new Wild Imps
--    get it while the pet's buff lasts (spell_wcme_b41b_dark_domination and _imp). The pet part already worked.
-- 5. Deathball (138313, 289170; Mystic Enchant 850192 teaches it): it summoned a creature that does not exist; it now
--    launches 3 of the Tinker's Deathballs (226312) in a line (spell_wcme_b41b_deathball). Each explodes on the first
--    enemy it touches for 289171's value plus 35% of ranged attack power (the spell_bonus_data row below; no spell
--    power share) on each enemy within 8 yards, up to double after 40 yards of travel
--    (spell_wcme_b41b_deathball_blast).
-- Lead: no 000-reset change. Every binding is spell_wcme_ (the reset deletes those); the spell_proc and
-- spell_bonus_data rows are listed in wcme_owned (the core has none for these ids).
-- Until the build: the talent copies of Crazy Cultist and Deranged Druid run the old script, which does not know
-- their ids and treats both as Priest copies: they cast a free random Priest spell from offensive Priest casts and
-- nothing from Warlock or Druid casts. The new bindings name unknown scripts (logged), Dark Domination stays
-- pet-only, and Deathball's coefficient row changes nothing (the ball is not summoned).
-- Safe to run again: this file deletes its own rows before inserting. Not tested in game: unverified.

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_proc', 270927), ('spell_proc', 270958),
    ('spell_bonus_data', 289171);

DELETE FROM `spell_proc` WHERE `SpellId` IN (270927, 270958);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(270927, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 0, 0, 0),
(270958, 0, 0, 0x0, 0x0, 0x0, 0x15510, 0x0, 0x1, 0x0, 0x0, 0x0, 0, 0, 0, 0);

DELETE FROM `spell_bonus_data` WHERE `entry` = 289171;
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(289171, 0, 0, 0.35, 0, 'Deathball (Wildcard): explosion, ranged attack power share');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (270927, 270958) AND
    `ScriptName` = 'spell_wcme_random_class_spell';
DELETE FROM `spell_script_names` WHERE `spell_id` IN (285158, 289170, 289171) AND `ScriptName` IN
    ('spell_wcme_b41b_dark_domination', 'spell_wcme_b41b_dark_domination_imp', 'spell_wcme_b41b_deathball',
    'spell_wcme_b41b_deathball_blast');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(270927, 'spell_wcme_random_class_spell'),
(270958, 'spell_wcme_random_class_spell'),
(285158, 'spell_wcme_b41b_dark_domination'),
(285158, 'spell_wcme_b41b_dark_domination_imp'),
(289170, 'spell_wcme_b41b_deathball'),
(289171, 'spell_wcme_b41b_deathball_blast');

-- Lead group: the four Fang Bites. Paraphrased; no tooltip text. Need the next server build for their main clause.
-- 5. Frostfang, Duskfang, Dawnfang and Spellfang Bite (General abilities 2283-2286; ranks 913480-913490, 913491-913501,
--    913502-913512 and 913513-913523; Mystic Enchants 851980-851983 teach rank 1 of each): Ferocious Bite copies in
--    Frost, Shadow, Holy and Arcane. The core adds Ferocious Bite's extra-energy damage and attack power share only
--    for the stock spell's look (SpellEffects.cpp, SpellVisual 6587), so these did base damage per combo point only;
--    ranks 1-8 also took a stray full spell power share from the client's level-based default, ranks 9-11 none. Each
--    rank's text gives the same formula as Charred Bite (file 358): 0.0587 of spell power and of attack power per
--    combo point, then up to 30 extra energy turned into the rank's damage factor plus (attack power + spell power)
--    / 410 each. They join Charred Bite's script (spell_wcme_b40d_charred_bite), which now reads spell power for the
--    spell's own school instead of Fire (Charred Bite itself is Fire, so nothing changes for it). The zero
--    spell_bonus_data rows take away the stray default share; before the build they leave the Bites with base damage
--    only (ranks 1-8 lose their unwritten spell power share until then).
INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES ('spell_bonus_data', 913480), ('spell_bonus_data', 913481), ('spell_bonus_data', 913482), ('spell_bonus_data', 913483),
    ('spell_bonus_data', 913484), ('spell_bonus_data', 913485), ('spell_bonus_data', 913486), ('spell_bonus_data', 913487),
    ('spell_bonus_data', 913488), ('spell_bonus_data', 913489), ('spell_bonus_data', 913490), ('spell_bonus_data', 913491),
    ('spell_bonus_data', 913492), ('spell_bonus_data', 913493), ('spell_bonus_data', 913494), ('spell_bonus_data', 913495),
    ('spell_bonus_data', 913496), ('spell_bonus_data', 913497), ('spell_bonus_data', 913498), ('spell_bonus_data', 913499),
    ('spell_bonus_data', 913500), ('spell_bonus_data', 913501), ('spell_bonus_data', 913502), ('spell_bonus_data', 913503),
    ('spell_bonus_data', 913504), ('spell_bonus_data', 913505), ('spell_bonus_data', 913506), ('spell_bonus_data', 913507),
    ('spell_bonus_data', 913508), ('spell_bonus_data', 913509), ('spell_bonus_data', 913510), ('spell_bonus_data', 913511),
    ('spell_bonus_data', 913512), ('spell_bonus_data', 913513), ('spell_bonus_data', 913514), ('spell_bonus_data', 913515),
    ('spell_bonus_data', 913516), ('spell_bonus_data', 913517), ('spell_bonus_data', 913518), ('spell_bonus_data', 913519),
    ('spell_bonus_data', 913520), ('spell_bonus_data', 913521), ('spell_bonus_data', 913522), ('spell_bonus_data', 913523);

DELETE FROM `spell_bonus_data` WHERE `entry` IN (913480, 913481, 913482, 913483, 913484, 913485, 913486, 913487, 913488, 913489, 913490, 913491, 913492, 913493, 913494, 913495, 913496, 913497, 913498, 913499, 913500, 913501, 913502, 913503, 913504, 913505, 913506, 913507, 913508, 913509, 913510, 913511, 913512, 913513, 913514, 913515, 913516, 913517, 913518, 913519, 913520, 913521, 913522, 913523);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(913480, 0, 0, 0, 0, 'Frostfang Bite rank 1: power shares come from spell_wcme_b40d_charred_bite'),
(913481, 0, 0, 0, 0, 'Frostfang Bite rank 2: power shares come from spell_wcme_b40d_charred_bite'),
(913482, 0, 0, 0, 0, 'Frostfang Bite rank 3: power shares come from spell_wcme_b40d_charred_bite'),
(913483, 0, 0, 0, 0, 'Frostfang Bite rank 4: power shares come from spell_wcme_b40d_charred_bite'),
(913484, 0, 0, 0, 0, 'Frostfang Bite rank 5: power shares come from spell_wcme_b40d_charred_bite'),
(913485, 0, 0, 0, 0, 'Frostfang Bite rank 6: power shares come from spell_wcme_b40d_charred_bite'),
(913486, 0, 0, 0, 0, 'Frostfang Bite rank 7: power shares come from spell_wcme_b40d_charred_bite'),
(913487, 0, 0, 0, 0, 'Frostfang Bite rank 8: power shares come from spell_wcme_b40d_charred_bite'),
(913488, 0, 0, 0, 0, 'Frostfang Bite rank 9: power shares come from spell_wcme_b40d_charred_bite'),
(913489, 0, 0, 0, 0, 'Frostfang Bite rank 10: power shares come from spell_wcme_b40d_charred_bite'),
(913490, 0, 0, 0, 0, 'Frostfang Bite rank 11: power shares come from spell_wcme_b40d_charred_bite'),
(913491, 0, 0, 0, 0, 'Duskfang Bite rank 1: power shares come from spell_wcme_b40d_charred_bite'),
(913492, 0, 0, 0, 0, 'Duskfang Bite rank 2: power shares come from spell_wcme_b40d_charred_bite'),
(913493, 0, 0, 0, 0, 'Duskfang Bite rank 3: power shares come from spell_wcme_b40d_charred_bite'),
(913494, 0, 0, 0, 0, 'Duskfang Bite rank 4: power shares come from spell_wcme_b40d_charred_bite'),
(913495, 0, 0, 0, 0, 'Duskfang Bite rank 5: power shares come from spell_wcme_b40d_charred_bite'),
(913496, 0, 0, 0, 0, 'Duskfang Bite rank 6: power shares come from spell_wcme_b40d_charred_bite'),
(913497, 0, 0, 0, 0, 'Duskfang Bite rank 7: power shares come from spell_wcme_b40d_charred_bite'),
(913498, 0, 0, 0, 0, 'Duskfang Bite rank 8: power shares come from spell_wcme_b40d_charred_bite'),
(913499, 0, 0, 0, 0, 'Duskfang Bite rank 9: power shares come from spell_wcme_b40d_charred_bite'),
(913500, 0, 0, 0, 0, 'Duskfang Bite rank 10: power shares come from spell_wcme_b40d_charred_bite'),
(913501, 0, 0, 0, 0, 'Duskfang Bite rank 11: power shares come from spell_wcme_b40d_charred_bite'),
(913502, 0, 0, 0, 0, 'Dawnfang Bite rank 1: power shares come from spell_wcme_b40d_charred_bite'),
(913503, 0, 0, 0, 0, 'Dawnfang Bite rank 2: power shares come from spell_wcme_b40d_charred_bite'),
(913504, 0, 0, 0, 0, 'Dawnfang Bite rank 3: power shares come from spell_wcme_b40d_charred_bite'),
(913505, 0, 0, 0, 0, 'Dawnfang Bite rank 4: power shares come from spell_wcme_b40d_charred_bite'),
(913506, 0, 0, 0, 0, 'Dawnfang Bite rank 5: power shares come from spell_wcme_b40d_charred_bite'),
(913507, 0, 0, 0, 0, 'Dawnfang Bite rank 6: power shares come from spell_wcme_b40d_charred_bite'),
(913508, 0, 0, 0, 0, 'Dawnfang Bite rank 7: power shares come from spell_wcme_b40d_charred_bite'),
(913509, 0, 0, 0, 0, 'Dawnfang Bite rank 8: power shares come from spell_wcme_b40d_charred_bite'),
(913510, 0, 0, 0, 0, 'Dawnfang Bite rank 9: power shares come from spell_wcme_b40d_charred_bite'),
(913511, 0, 0, 0, 0, 'Dawnfang Bite rank 10: power shares come from spell_wcme_b40d_charred_bite'),
(913512, 0, 0, 0, 0, 'Dawnfang Bite rank 11: power shares come from spell_wcme_b40d_charred_bite'),
(913513, 0, 0, 0, 0, 'Spellfang Bite rank 1: power shares come from spell_wcme_b40d_charred_bite'),
(913514, 0, 0, 0, 0, 'Spellfang Bite rank 2: power shares come from spell_wcme_b40d_charred_bite'),
(913515, 0, 0, 0, 0, 'Spellfang Bite rank 3: power shares come from spell_wcme_b40d_charred_bite'),
(913516, 0, 0, 0, 0, 'Spellfang Bite rank 4: power shares come from spell_wcme_b40d_charred_bite'),
(913517, 0, 0, 0, 0, 'Spellfang Bite rank 5: power shares come from spell_wcme_b40d_charred_bite'),
(913518, 0, 0, 0, 0, 'Spellfang Bite rank 6: power shares come from spell_wcme_b40d_charred_bite'),
(913519, 0, 0, 0, 0, 'Spellfang Bite rank 7: power shares come from spell_wcme_b40d_charred_bite'),
(913520, 0, 0, 0, 0, 'Spellfang Bite rank 8: power shares come from spell_wcme_b40d_charred_bite'),
(913521, 0, 0, 0, 0, 'Spellfang Bite rank 9: power shares come from spell_wcme_b40d_charred_bite'),
(913522, 0, 0, 0, 0, 'Spellfang Bite rank 10: power shares come from spell_wcme_b40d_charred_bite'),
(913523, 0, 0, 0, 0, 'Spellfang Bite rank 11: power shares come from spell_wcme_b40d_charred_bite');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (913480, 913481, 913482, 913483, 913484, 913485, 913486, 913487, 913488, 913489, 913490, 913491, 913492, 913493, 913494, 913495, 913496, 913497, 913498, 913499, 913500, 913501, 913502, 913503, 913504, 913505, 913506, 913507, 913508, 913509, 913510, 913511, 913512, 913513, 913514, 913515, 913516, 913517, 913518, 913519, 913520, 913521, 913522, 913523) AND `ScriptName` = 'spell_wcme_b40d_charred_bite';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(913480, 'spell_wcme_b40d_charred_bite'),
(913481, 'spell_wcme_b40d_charred_bite'),
(913482, 'spell_wcme_b40d_charred_bite'),
(913483, 'spell_wcme_b40d_charred_bite'),
(913484, 'spell_wcme_b40d_charred_bite'),
(913485, 'spell_wcme_b40d_charred_bite'),
(913486, 'spell_wcme_b40d_charred_bite'),
(913487, 'spell_wcme_b40d_charred_bite'),
(913488, 'spell_wcme_b40d_charred_bite'),
(913489, 'spell_wcme_b40d_charred_bite'),
(913490, 'spell_wcme_b40d_charred_bite'),
(913491, 'spell_wcme_b40d_charred_bite'),
(913492, 'spell_wcme_b40d_charred_bite'),
(913493, 'spell_wcme_b40d_charred_bite'),
(913494, 'spell_wcme_b40d_charred_bite'),
(913495, 'spell_wcme_b40d_charred_bite'),
(913496, 'spell_wcme_b40d_charred_bite'),
(913497, 'spell_wcme_b40d_charred_bite'),
(913498, 'spell_wcme_b40d_charred_bite'),
(913499, 'spell_wcme_b40d_charred_bite'),
(913500, 'spell_wcme_b40d_charred_bite'),
(913501, 'spell_wcme_b40d_charred_bite'),
(913502, 'spell_wcme_b40d_charred_bite'),
(913503, 'spell_wcme_b40d_charred_bite'),
(913504, 'spell_wcme_b40d_charred_bite'),
(913505, 'spell_wcme_b40d_charred_bite'),
(913506, 'spell_wcme_b40d_charred_bite'),
(913507, 'spell_wcme_b40d_charred_bite'),
(913508, 'spell_wcme_b40d_charred_bite'),
(913509, 'spell_wcme_b40d_charred_bite'),
(913510, 'spell_wcme_b40d_charred_bite'),
(913511, 'spell_wcme_b40d_charred_bite'),
(913512, 'spell_wcme_b40d_charred_bite'),
(913513, 'spell_wcme_b40d_charred_bite'),
(913514, 'spell_wcme_b40d_charred_bite'),
(913515, 'spell_wcme_b40d_charred_bite'),
(913516, 'spell_wcme_b40d_charred_bite'),
(913517, 'spell_wcme_b40d_charred_bite'),
(913518, 'spell_wcme_b40d_charred_bite'),
(913519, 'spell_wcme_b40d_charred_bite'),
(913520, 'spell_wcme_b40d_charred_bite'),
(913521, 'spell_wcme_b40d_charred_bite'),
(913522, 'spell_wcme_b40d_charred_bite'),
(913523, 'spell_wcme_b40d_charred_bite');
