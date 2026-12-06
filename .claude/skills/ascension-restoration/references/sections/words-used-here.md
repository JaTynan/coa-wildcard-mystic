## Words used here
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Word | Meaning |
|---|---|
| Enchant spell | The spell id that *is* the enchant: a passive aura on the player. Column `spell` in the tracker. |
| Placeholder | A spell effect that does nothing by itself (a "dummy"). Ascension's code gave it meaning; ours has none. |
| Twin | The same enchant made for another realm type, under another spell id, that often works. |
| Proc | An aura "firing" on an event (a hit, a cast, a crit). `spell_proc` is the table of when each may fire. |
| `Spell.dbc` / `spell_dbc` | The client's spell list / the server table that overrides or adds to the server's copy of it. |
| Core | The CoA fork of AzerothCore that the server is built from. It has its own partial enchant code. |
| Build | Compiling the server with our `patches/`. Takes about 3½ hours, and runs by itself the evening a patch is merged. SQL needs no build; C++ does. |
| WCME | "Wildcard Mystic Enchants": the prefix that marks rows and tables this repository owns. |
| GM | Game master: an account level that may type dot-commands such as `.aura` in game. |
| DBC | The client's data-table file format (`Spell.dbc` and friends); the server reads its own copies. |

Any other term: `.claude/skills/azerothcore-coa-reference/references/glossary.md`.
