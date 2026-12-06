## 1. The model in twelve lines
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


1. Two programs: `authserver` (login, port 3724) and `worldserver` (the game, port 8085). Three MySQL databases:
   auth, characters, world.
2. The world server is AzerothCore 3.3.5a, forked as Conquest of Azeroth (CoA) to re-create Ascension's systems
   for Ascension's client. CoA's code is in `core:src/server/coa/`.
3. This repository never edits the running server. C++ patches are applied at build time, settings and SQL at
   every start (CHANGES.md, first table).
4. Almost everything in the game is a **spell**. A lasting spell effect on someone is an **aura**. An aura that
   reacts to events is a **proc**.
5. Spell data is read once at start-up: `Spell.dbc` file, then the `spell_dbc` table on top, then code fixes,
   then side tables (`spell_proc`, `spell_linked_spell`, `spell_script_names`). Changing any of it means a restart
   unless a reload command exists.
6. The **client has its own copy** of the spell data and never sees the server's tables. They can disagree.
7. A **Mystic Enchant** is a spell applied to the player as an aura. Many are **placeholders**: the real
   behaviour lived in Ascension's server, which no longer exists.
8. Every character here is a **Hero, class 10**, in **Wildcard** mode. Class-indexed code often has no entry
   for 10.
9. About 750 **bots** are real player objects. Any code that runs "for each player" runs for them.
10. The world advances in **ticks**. One thread updates one map; the tick waits for the slowest map. Slow code in
    a per-tick or per-hit hook is felt by everyone as lag.
11. Config is one flat namespace of `Name = value` read with `sConfigMgr->GetOption<T>(name, default)`.
12. Our additions are prefixed **wcme** (tables `wcme_*`, scripts `spell_wcme_*`, SQL marker `WCME:`).
