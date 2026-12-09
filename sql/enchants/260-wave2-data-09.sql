-- Fix wave 2, data batch 9 (9 Dec 2026): proc rows, two companion passives and one heal coefficient for 23 talents and
-- abilities the audit found broken or half working. Data only: every table here is read at server start (no build).
-- Sources: each spell's own tooltip and data in our client spell data (Spell.dbc), the talent rank chains and the core's migrations
-- (pending ones included); the triage notes were only a start. Three entries need nothing (2, 11, 21 below).
--  1. Tidal Mastery (16194 chain, capstone on rank 3, 16219): the crit and cooldown parts are unchanged. The capstone had no proc
--     data, so it never fired. Now a direct critical Healing Wave or Riptide adds 2 sec to Tidal Force (the amount comes from the
--     capstone itself), a Lesser Healing Wave critical adds 1 sec and a Chain Heal critical 0.5 sec. The last two use the unused
--     helper spells 986108 and 986109, held as passives by rank 3 (companion rows; the build with the companion code is needed).
--     Not covered: the CoA copies carry no capstone.
--  2. Thundering Strikes (16255 chain): no change. The core's migration rev_20261023_98 already gives the rank 5 capstone its row
--     (spell damage, 6 sec lockout, chance from the spell).
--  3. Feral Instinct (16949, rank 3 capstone): Swipe (both forms) and Ravage hits cut the cooldown of Tiger's Fury and Enrage. The
--     proc only listed Swipe and fired once per target hit; Ravage is added and a half second lockout makes a three-target Swipe
--     count once.
--  4. Primal Fury (Blood Frenzy 16952 chain, the combo point half): the proc had no event flags at all, so the extra combo point
--     never happened. Melee and the other done-hit flags (as the CoA Blood Frenzy copy has) now count; the combo point abilities'
--     class flags and the critical hit requirement stay. Replaces the core's row (restored by 000-reset).
--  5. Natural Alacrity (17116): the charge is used by any spell the instant-cast effect applies to (the proc's class flags are now
--     the modifier's own). Before, Entangling Roots, Starsurge and Flourish went instant without using the charge, so the buff never
--     ended. Replaces the core's row (restored by 000-reset).
--  6. Improved Aspect of the Hawk (Aspect of the Hawk 13165 chain, Aspect of the Dragonhawk 61846 chain): the Quick Shots proc
--     also comes from melee and ranged abilities, not only Auto Shot. Replaces two core rows (restored by 000-reset). Not covered:
--     the CoA copy, whose own text names auto attacks only.
--  7. Deflection (20060 chain): the Holy damage proc fires when you parry (it fired on ordinary hits). Not covered: the "does not
--     stack with other Deflection talents" clause is a spell group, which the reset does not undo.
--  8. Redoubt (20127 chain): the strength and damage reduction buff comes from blocking an attack, partial or full (it fired on any
--     hit). Not changed: the talent only works in Righteous Fury form (client data; the text does not say so). The CoA copy keeps
--     its own text (any damaging attack).
--  9. Reckoning (20177 chain): being hit and also having a melee attack dodged, parried, missed or blocked starts the stacks (it
--     needed a normal or critical hit). Replaces the core's row (restored by 000-reset). The helper's 1 sec lockout shared with
--     other extra attack talents is not enforced by the core and stays so. The CoA copy keeps its own text (any damaging attack).
-- 10. Sanctified Light (rank 3 buff 20362): the +100% critical effect from Blinding Light is used up by the next Holy Light, Flash
--     of Light, Holy Shock or Light of Dawn (it lasted 10 sec for every heal). Not covered: the extra critical heal amount applies
--     to all critical heals, not only Holy ones (core code).
-- 11. Nether Protection (30299 chain): no change. The core's migration rev_20261023_96 already gives all three ranks their flags
--     (spell and periodic damage taken), the school filter and the 4 sec lockout.
-- 12. Blade Twisting (31124 chain): the Daze also comes from the Shiv cast itself and from Grappling Hook Follow-Up (neither deals
--     damage in the proc's terms, and the row required damage). The core's script still limits it to those two. Replaces the
--     core's row (restored by 000-reset). The CoA copy has its own row.
-- 13. Holy Concentration (34753 chain): critical Smite and Holy Fire hits give the Spirit buff too (with Flash Heal, Greater Heal and
--     Binding Heal). Replaces the core's row (restored by 000-reset). The Renew extension part is a script and unchanged.
-- 14. Go for the Throat (34950 chain): the focus gain happens at most once every 2 sec. Replaces the core's row (restored by
--     000-reset). The CoA copy has no such limit in its text and is not covered.
-- 15. Serendipity (63730 chain): Smite and Renew casts add a stack too (before only Flash Heal and Binding Heal). Replaces the
--     core's row (restored by 000-reset). Not covered: the CoA copy text names Flash Heal and Binding Heal only.
-- 16. Infected Wounds (48483 chain): Swipe (both forms) applies the wound too. Replaces the core's row (restored by 000-reset).
--     Not covered: the CoA copy text names Shred, Maul and Mangle only.
-- 17. Earth and Moon (48506 chain): Starsurge applies the debuff too. Replaces the core's row (restored by 000-reset).
-- 18. Focused Attacks (51634 chain): critical offensive spells give the energy too, next to melee auto attacks and abilities.
--     Replaces the core's row (restored by 000-reset). Not covered: the CoA copy text says melee crits only.
-- 19. Piercing Shots (53234 chain): all six named shots (Aimed, Steady, Arcane, Chimera, Multi-Shot, Kill Shot) count (the row had
--     three). Replaces the core's row (restored by 000-reset). The CoA copy has its own row.
-- 20. Cobra Strikes (53256 chain): a critical hit with any melee or ranged ability of yours charges the pet (the row had Arcane
--     Shot, Steady Shot and Kill Shot only). Replaces the core's row (restored by 000-reset). Not covered: the CoA copy and the
--     buff's own text name three shots.
-- 21. Improved Shadowburn (17931 chain): no change. The core's migration rev_20261023_96 already gives ranks 1-3 a direct Shadow
--     damage row (rank 3 keeps its skill card script).
-- 22. Seal of Justice (20164): the stun proc has its 10 sec lockout. Replaces the core's row (restored by 000-reset). The CoA copy
--     has its own row.
-- 23. Seal of Light (20165): the heal proc has its 2 sec lockout, and the heal (20167) takes 4.95% of bonus healing and no attack
--     power, as the tooltip says (it took 15% of spell power and 15% of attack power). Replaces the core's proc and bonus rows
--     (restored by 000-reset). The CoA copy has its own rows.
-- Safe to run again: 000-reset removes every owned spell_proc and spell_bonus_data row (restoring the core rows this file replaces)
-- and every companion row. Not tested in game: unverified.


INSERT IGNORE INTO `wcme_owned` (`tbl`, `id`) VALUES
('spell_proc', 16219),
('spell_proc', 986108),
('spell_proc', 986109),
('spell_proc', 16949),
('spell_proc', -16952),
('spell_proc', 17116),
('spell_proc', -13165),
('spell_proc', -61846),
('spell_proc', -20060),
('spell_proc', -20127),
('spell_proc', -20177),
('spell_proc', 20362),
('spell_proc', -31124),
('spell_proc', -34753),
('spell_proc', -34950),
('spell_proc', -63730),
('spell_proc', -48483),
('spell_proc', -48506),
('spell_proc', -51634),
('spell_proc', -53234),
('spell_proc', -53256),
('spell_proc', 20164),
('spell_proc', 20165),
('spell_bonus_data', 20167);
DELETE FROM `spell_proc` WHERE `SpellId` IN (16219, 986108, 986109, 16949, -16952, 17116, -13165, -61846, -20060, -20127, -20177, 20362, -31124, -34753, -34950, -63730, -48483, -48506, -51634, -53234, -53256, 20164, 20165);
INSERT INTO `spell_proc` (`SpellId`, `SchoolMask`, `SpellFamilyName`, `SpellFamilyMask0`, `SpellFamilyMask1`, `SpellFamilyMask2`,
    `ProcFlags`, `SpellTypeMask`, `SpellPhaseMask`, `HitMask`, `AttributesMask`, `DisableEffectsMask`, `ProcsPerMinute`, `Chance`,
    `Cooldown`, `Charges`) VALUES
(16219, 0, 11, 0x40, 0x0, 0x10, 0x4000, 0x2, 0x2, 0x2, 0x0, 0, 0, 100, 0, 0),
(986108, 0, 11, 0x80, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x2, 0x0, 0, 0, 100, 0, 0),
(986109, 0, 11, 0x100, 0x0, 0x0, 0x4000, 0x2, 0x2, 0x2, 0x0, 0, 0, 100, 0, 0),
(16949, 0, 7, 0x10000, 0x100000, 0x400, 0x10, 0x1, 0x2, 0x0, 0x0, 0, 0, 100, 500, 0),
(-16952, 0, 7, 0x39000, 0x400, 0x40000, 0x15550, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(17116, 0, 7, 0x10000261, 0x2000020, 0xA8000, 0x0, 0x7, 0x1, 0x0, 0x8, 0, 0, 0, 0, 0),
(-13165, 0, 0, 0x0, 0x0, 0x0, 0x150, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-61846, 0, 0, 0x0, 0x0, 0x0, 0x150, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-20060, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0, 0, 0, 0, 0, 0),
(-20127, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2040, 0x0, 0, 0, 0, 0, 0),
(-20177, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2077, 0x0, 0, 0, 0, 0, 0),
(20362, 0, 10, 0xC0200000, 0x10000, 0x8000, 0x14000, 0x0, 0x2, 0x0, 0x0, 0, 0, 100, 0, 1),
(-31124, 0, 0, 0x0, 0x0, 0x0, 0x10, 0x5, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-34753, 0, 6, 0x101880, 0x4, 0x1000, 0x14000, 0x0, 0x2, 0x2, 0x2, 0, 0, 0, 1, 0),
(-34950, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x2, 0x0, 0, 0, 0, 2000, 0),
(-63730, 0, 6, 0x8C0, 0x4, 0x0, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 100, 0),
(-48483, 0, 7, 0x8800, 0x100440, 0x400, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-48506, 0, 7, 0x5, 0x0, 0x80000, 0x0, 0x0, 0x2, 0x0, 0x0, 0, 0, 0, 0, 0),
(-51634, 0, 0, 0x0, 0x0, 0x0, 0x10014, 0x1, 0x2, 0x2, 0x2, 0, 0, 0, 0, 0),
(-53234, 0, 9, 0x21800, 0x800001, 0x1, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(-53256, 0, 9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x2, 0x0, 0, 0, 0, 0, 0),
(20164, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 5, 0, 10000, 0),
(20165, 0, 0, 0x0, 0x0, 0x0, 0x0, 0x1, 0x2, 0x0, 0x0, 0, 10, 0, 2000, 0);
DELETE FROM `wcme_spell_companion` WHERE `ability_spell` = 16219 AND `passive_spell` IN (986108, 986109);
INSERT INTO `wcme_spell_companion` (`ability_spell`, `passive_spell`, `flags`, `comment`) VALUES
(16219, 986108, 0, 'Tidal Mastery rank 3: Lesser Healing Wave crits lengthen Tidal Force'),
(16219, 986109, 0, 'Tidal Mastery rank 3: Chain Heal crits lengthen Tidal Force');
DELETE FROM `spell_bonus_data` WHERE `entry` IN (20167);
INSERT INTO `spell_bonus_data` (`entry`, `direct_bonus`, `dot_bonus`, `ap_bonus`, `ap_dot_bonus`, `comments`) VALUES
(20167, 0.0495, 0, 0, 0, 'WCME: Seal of Light heal (tooltip: 4.95% of bonus healing)');
