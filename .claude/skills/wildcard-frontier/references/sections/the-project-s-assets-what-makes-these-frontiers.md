## The project's assets (what makes these frontiers reachable)
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Asset | Why it matters | Source |
|---|---|---|
| Everything is re-applied from the repo at every start | Removing a change = deleting or reverting a file, for rows the reset owns; `000-reset.sql` clears those first. Exceptions (files the reset cannot undo, `SET PERSIST`, removed settings lines): `ascension-restoration` section 5 item 3 and `wildcard-settings-and-flags` | `CHANGES.md` intro; `docs/enchant-restoration.md` "How a fix reaches the server" |
| Per-change setting switches | A C++ change with a switch can be turned off at the next restart without a build (impact check I3 = 1) | `CHANGES.md` "Every new code change gets a setting to turn it off where that's practical" |
| Pinned, reproducible build inputs | `python3 -I scripts/resolve_release.py latest` prints every upstream commit; the same inputs can be fetched anywhere | `scripts/resolve_release.py`; workflow job `check` |
| Patches fail loudly | A patch whose anchor is missing throws and names itself; nothing wrong gets built | `docs/agents/context/patches.md` |
| The server reports its own enchant counts at start | `Server.log` lines "Loaded N Mystic Enchant action rows for M enchants", "Mystic enchants left out of rolls: N whose spell does not exist, M whose spell does nothing", "Worldforged enchants working: ..." are free health numbers | `patches/mystic-enchants-actions.patch`, `mystic-enchants-wildcard.patch`, `78-worldforged-enchants.ps1` |
| The core has a `--dry-run` start | `worldserver --dry-run` loads the whole world, then exits 0 (or 1 if a database update failed) | pinned core `src/server/apps/worldserver/Main.cpp` and `src/server/game/World/World.cpp` (search `isDryRun`) |
| The core ships a unit-test target | `unit_tests` (googletest), off by default (`BUILD_TESTING`), about 120 files under `src/test` including spell proc tests | pinned core `src/test/CMakeLists.txt`, `conf/dist/config.cmake` |
| `Timing.log` | Tick statistics once a minute, kept across restarts since 21 Nov | `server-settings/server-settings.txt` "Performance diagnosis"; commit 9ba9f45 |
| `Logs\perf` CSVs, `mysql-slow.log`, `console-history.txt` | Windows counters every 5 s, queries over 0.5 s, old tick lines | commit 9ba9f45; `sql/enchants/095-slow-query-log.sql` |
| 750 bots | A free load generator **only while a real player is online** (`AiPlayerbot.DisabledWithoutRealPlayer = 1`: bots log in 30 s after the first player and out 5 minutes after the last; with nobody on the world is empty). As testers they are unproven (see F5) | `AiPlayerbot.MinRandomBots = 750`; `server-settings.txt:479` |
| The 6,440-row tracker | Every enchant has a status, a fix file and a `tested` column | `enchants/tracker.csv` |
| The risk matrix | A written, scoreable definition of LOW | `docs/agents/context/change-risk.md` |
| VM snapshots on Proxmox | A whole-machine fallback. Never needed so far. Loses data since the snapshot (James accepts about 15 minutes) | James's statement; not in the repo |
| Downtime is measured | "Downtime: N s" in `patch-night.log`; about 2 minutes is healthy | `docs/agents/context/patch-night.md` |
