## 8. GM and console commands used on this project
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Only commands evidenced in this repository or verified in the pinned core. Giving, removing or changing GM
access, and anything that hands out items or currency on the live realm, are hard stops in
`docs/agents/context/change-risk.md` (items 1 and 2): these are for a GM test character, as
`docs/enchant-restoration.md` describes.

| Command | Where typed | What it does | Evidence |
|---|---|---|---|
| `.aura <spell>` | In game, GM, with a target (target yourself) | Puts the aura on the target: tests an enchant without a scroll. Our patch also teaches the enchant's taught spell then | `docs/enchant-restoration.md`; `core:.../Commands/cs_misc.cpp` |
| `.unaura <spell>` | In game | Removes it | Same |
| `.list auras` | In game | Lists the target's auras; a linked twin shows here | `core:.../cs_list.cpp` |
| `.learn <spell>` | In game | Teaches an ability to trigger an enchant with | `core:.../cs_learn.cpp` |
| `.lookup spell id <spell>` | In game or console | Prints the spell with a clickable link, to read the tooltip | `core:.../cs_lookup.cpp` |
| `.additem <item> [count]` | In game or console | Gives an item, for example an enchant's scroll (IDs in `enchants/tracker.csv`) | `core:.../cs_misc.cpp` |
| `.legendary` | In game, any player | Reopens the owed Legendary Enchant choice | `patches/49-prestigious-legendary.ps1` |
| `.mastery` | In game, any player | Shows Profession Mastery | `patches/51-profession-mastery.ps1` |
| `.racial` | In game, any player | Shows what the signature racial is doing now | `patches/80-racial-status-command.ps1` |
| `.dc` (or `dc` in party chat) | In game | Drives Dungeon Clear | `server-settings.txt:415` |
| `.manastorm enter 1`, `next`, `leave`, `status` | In game | Manastorm controls | `core:docs/coa/manastorm.md` (UNVERIFIED in use here) |
| `server info` | Console / RA | Players online and uptime. Patch night and the status page poll it | `patch-night/PatchNight.ps1:894` |
| `announce <text>` | Console / RA | Server-wide chat line (restart countdown) | `patch-night/PatchNight.ps1:911` |
| `server shutdown 1s 0` | Console / RA | Stops the world server after 1 second with exit code 0 | `patch-night/PatchNight.ps1:158` |
| `character erase <guid>` | Console / RA | Deletes a character. Used once by `Rebuild-WildcardBots.cmd` on non-Hero bot characters. Player data: hard stop | `patch-night/PatchNight.ps1:796` |

In game a command starts with a dot; on the console and through RA it does not. Scripts reach the console through
the manager's bridge: `Ra 'server info'` calls the verb `ra-once` (`patch-night/PatchNight.ps1:122`).
`.aura`, `.unaura`, `.list auras` and `.learn` are marked `Console::No` in the core: they need a character in the
world.

**What needs a restart?**

| You changed | To take effect |
|---|---|
| A config value read with `GetOption` each time, or a reloadable core option | `.reload config` (`server-settings.txt:7`: "or .reload config for most of them") |
| A config value a patch reads once (comment says "read at server start") | Restart |
| `spell_proc` | `.reload spell_proc` exists in the core. UNVERIFIED on this server |
| `spell_linked_spell` | `.reload spell_linked_spell` exists in the core. UNVERIFIED on this server |
| `spell_dbc`, `wcme_spellaffect_dbc`, any DBC-backed data | Restart (loaded with the DBC stores) |
| `spell_script_names` | Restart (no reload command at the pin) |
| `wcme_enchant_teach`, `wcme_enchant_override`, `wcme_enchant_action`, `coa_mystic_enchant_*` | Restart (read in start-up code) |
| `wcme_proc_target_cooldown` | Restart (read once, at the first proc) |
| Anything in `patches/` | A build (automatic that evening, about 3½ hours) and the next 3:30 am install |

In practice the project does not hot-reload: SQL is applied by patch night just before the world server starts,
and `000-reset.sql` must never run against a live world. Treat the reload rows as knowledge for a test realm.
