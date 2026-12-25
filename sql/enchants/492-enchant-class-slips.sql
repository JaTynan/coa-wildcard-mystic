-- Enchants that changed a whole class, or left a fire pool under every enemy (25 Dec 2026, found by the combat sim).
-- Paraphrased. A modifier without a class flag counts for every spell of its class unless a list below names spells.
-- A modifier whose spell is its own enchant touches nothing (as in file 370).
-- 1. Forbidden Technique (954326): 150% more critical strike chance on every Rogue spell. The text gives no such
--    bonus; what it does give is in its script. Off.
-- 2. Fury of the Titans (977810): 2,000 more on the third effect of every Rogue spell. It stands for the 300 maximum
--    rage, which the build already gives (wcme_rage_cap). Off.
-- 3. Blighted Edge (288987): 15% more damage for every Death Knight spell, where the text names Scourge Strike. File
--    313 gives Scourge Strike its 15% already, so that strike got it twice. Off; the rules of 313 stay.
-- 4. Lone Wolf (1180030): 2 more threat on every Hunter spell, not in the text. Off.
-- 5. Steady Pace (1569166): 100% more chance for every Hunter effect that has a chance. The text names Improved
--    Steady Shot: only its three ranks and their copies now.
-- 6. Templar of Flame (954424): double threat for every Mage spell. The text gives it to Dragon's Breath and Blast
--    Wave: only their ranks now. With the build (patch F3) it counts for the next one after a Judgement, as written.
-- 7. Molten Earth (Legendary 965307, Epic and talent 272623, and copies): the text leaves one pool for each Lava Lash.
--    Lava Sweep, which counts as Lava Lash, left one for every enemy it hit, and every pool burned them all. One pool
--    for each cast now: half a second must pass between two pools.
-- Data only; read at server start. Safe to run again. Replayed in the sim, not tested in game.
DELETE FROM `wcme_spellaffect_dbc` WHERE `ID` BETWEEN 1010600 AND 1010656;
INSERT INTO `wcme_spellaffect_dbc` (`ID`, `ModifierSpellID`, `AffectedSpellID`) VALUES
(1010600, 954326, 954326), (1010601, 977810, 977810), (1010602, 288987, 288987), (1010603, 1180030, 1180030),
(1010604, 1569166, 53221), (1010605, 1569166, 53222), (1010606, 1569166, 53224), (1010607, 1569166, 1153221),
(1010608, 1569166, 1153222), (1010609, 1569166, 1153224), (1010610, 1569166, 1253221), (1010611, 1569166, 1253222),
(1010612, 1569166, 1253224), (1010613, 954424, 11113), (1010614, 954424, 11114), (1010615, 954424, 13018),
(1010616, 954424, 13019), (1010617, 954424, 13020), (1010618, 954424, 13021), (1010619, 954424, 27133),
(1010620, 954424, 31661), (1010621, 954424, 31681), (1010622, 954424, 31712), (1010623, 954424, 33041),
(1010624, 954424, 33042), (1010625, 954424, 33043), (1010626, 954424, 33933), (1010627, 954424, 42944),
(1010628, 954424, 42945), (1010629, 954424, 42949), (1010630, 954424, 42950), (1010631, 954424, 84500),
(1010632, 954424, 84501), (1010633, 954424, 84502), (1010634, 954424, 84503), (1010635, 954424, 84504),
(1010636, 954424, 84505), (1010637, 954424, 983211), (1010638, 954424, 983213), (1010639, 954424, 1111113),
(1010640, 954424, 1113018), (1010641, 954424, 1113019), (1010642, 954424, 1113020), (1010643, 954424, 1113021),
(1010644, 954424, 1127133), (1010645, 954424, 1131661), (1010646, 954424, 1133041), (1010647, 954424, 1133042),
(1010648, 954424, 1133043), (1010649, 954424, 1133933), (1010650, 954424, 1142944), (1010651, 954424, 1142945),
(1010652, 954424, 1142949), (1010653, 954424, 1142950), (1010654, 954424, 1211113), (1010655, 954424, 1231661),
(1010656, 954424, 1432161);

INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 272623),
('spell_proc', 272628),
('spell_proc', 901011),
('spell_proc', 901015),
('spell_proc', 965307),
('spell_proc', 983776),
('spell_proc', 1570823);
DELETE FROM `spell_proc` WHERE `SpellId` IN (272623, 272628, 901011, 901015, 965307, 983776, 1570823);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`,
    `SpellFamilyMask2`, `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`,
    `DisableEffectsMask`, `ProcsPerMinute`, `Chance`, `Cooldown`, `Charges`) VALUES
(272623, 0, 11, 0, 0, 4, 16, 1, 2, 0, 0, 0, 0, 100, 500, 0),
(272628, 0, 11, 0, 0, 4, 16, 1, 2, 0, 0, 0, 0, 100, 500, 0),
(901011, 0, 11, 0, 0, 4, 16, 1, 2, 0, 0, 0, 0, 100, 500, 0),
(901015, 0, 11, 0, 0, 4, 16, 1, 2, 0, 0, 0, 0, 100, 500, 0),
(965307, 0, 11, 0, 0, 4, 16, 1, 2, 0, 0, 0, 0, 100, 500, 0),
(983776, 0, 11, 0, 0, 4, 16, 1, 2, 0, 0, 0, 0, 100, 500, 0),
(1570823, 0, 11, 0, 0, 4, 16, 1, 2, 0, 0, 0, 0, 100, 500, 0);
