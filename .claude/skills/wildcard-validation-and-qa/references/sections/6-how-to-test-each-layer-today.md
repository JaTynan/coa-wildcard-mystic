## 6. How to test each layer today
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Step-by-step tables with the rung each step earns: **`references/how-to-test-each-layer.md`** (read it when you have
a change in hand). The shape of it:

| Layer | Fastest useful check | The check people skip and regret |
|---|---|---|
| Settings | Lint, then `settings-report.txt`: no NEW unknown names (the doc says 0; see section 3) and "Values it could not use (0)" after the start | Looking at the effect in game: "0 unknown" proves the name, not the behaviour |
| SQL | Lint, then run **all** files in order **twice** on a scratch database | Reading `patch-night.log` for `Enchant fix ... failed`: it is only a WARN and the run still says OK |
| C++ patch | Lint, pre-flight, compile check, then the build | Trying it with a bot, a class-10 Hero, and the setting off |
| Enchants in game | James's GM character only (GM commands and giving items are hard stops 1 and 2: no session sends them on the live realm without his say-so): `.aura <spell>`, `.list auras`, `.learn`, `.lookup spell id`, `.additem <scroll>` (docs/enchant-restoration.md) | Measuring the number before and after; relogging |
| Addon | Lint (`toc-*`), load on a private client | The heaviest screen (the collection window once froze the game) |
| Client patch | Build from your own client files, start a private client | Opening character creation (it crashed on 7 Nov) |
| Launcher and site | Lint (`launcher-version`), then fetch `manifest.json` and a sample of its files | Checking every changed file answers 200 (the `web.config` 404 of 8 Nov) |
| Sign-up | `GET /api/status` and `/api/pets` after the restart | Nothing automatic may create accounts: hard stop 1 |

The scratch database: the repository evidences a Docker test server (`enchants/enchant_audit.py` looks for
containers `ac-database`, `azerothcore-wotlk-ac-database-1`, `coa-test-ac-database-1`). Where it runs and whether it
still exists is UNVERIFIED. Making a scratch database on the VM's own MySQL is **not** evidenced anywhere and
competes with the live server: ask James first. Details and the exact loop are in the reference.
