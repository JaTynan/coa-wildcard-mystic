## 10. Looks like stock AzerothCore knowledge, but is different here
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


1. **Class 10 exists and is everyone.** `CLASS_HERO = 10`, `MAX_CLASSES = 33`. Per-class tables and `switch`
   statements often skip it. CoA classes are 12 to 32, and their enum names do not match their titles.
2. **Procs use the `spell_proc` table with generated defaults**, not `spell_proc_event`. `Cooldown` is in
   milliseconds. An aura with flags and no row still procs, unfiltered.
3. **Ascension blanked proc rules in the spell data.** Tooltips promise chances and cooldowns the data does not
   contain. "Stock" assumptions about a spell's `ProcChance` are wrong for enchants.
4. **`SpellAffect.dbc` exists** and decides the targets of mask-less modifiers. Stock 3.3.5 has no such file.
5. **The core has a spell-twin system** that copies `spell_proc`, script and link rows from a source spell to its
   copies, and it is active here because the realm type includes `seasonal`. Our docs use "twin" for something
   else.
6. **Spell IDs go far beyond the stock range**: Reborn copies at +1,100,000, crossover enchants at +1,300,000,
   ours from 9,990,001. Never size anything by "about 80,000 spells".
7. **Some data is read from DBC files raw**, bypassing `*_dbc` tables (`MysticEnchant.dbc`,
   `CharacterAdvancement*.dbc`, the "Teaches you" scan of `Spell.dbc`).
8. **CoA is in the core, not a module** (`src/server/coa/`), yet its settings live in `modules\coa.conf` and
   `modules\wildcard.conf`.
9. **`CoA.RealmType` is not cosmetic**: it decides which client rows are visible and whether enchant twins load.
10. **The client is Ascension's**, with extension opcodes and its own rule copies. A stock 3.3.5a client or addon
    guide is only partly right.
11. **Commands are gated by RBAC permission IDs** in the core's command tables (`rbac::RBAC_PERM_COMMAND_*`); our
    three player commands are registered with `SEC_PLAYER`.
12. **Bots are players.** `PlayerScript` hooks, rewards, mail and login queries all apply to them. There are two
    bot systems, and the manager turns both off on Wildcard when its Start button is used.
13. **Database names are per realm**: `acore_world_wildcard`, `acore_characters_wildcard`. Scripts read the names
    from `worldserver.conf`; do not type `acore_world`.
14. **Our SQL is not in AzerothCore's updater** (`data/sql/updates`). It runs from `sql/enchants/` at every start,
    must be safe to run again, and is undone by `000-reset.sql`.
15. **Config files are regenerated.** The manager rebuilds `worldserver.conf` from a template and patch night
    re-applies `server-settings.txt`. A hand edit on the server lasts until the next start.
16. **`MapUpdate.Threads` is 6, not the default 1**, so hooks really do run concurrently.
17. **The rune item is "Rune of Descension"** (375250) in game and `RUNE_OF_ASCENSION` in the core's source.
18. **Hooks must be enabled by name** in the script's constructor list; older AzerothCore tutorials omit this.
