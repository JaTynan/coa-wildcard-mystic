## 4. Inventory of diagnostic sources
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Paths are under `C:\Games\CoA Server`. "Cost" is the cost of leaving it on. Exact line shapes, the code that
writes each, and traps: `references/formats.md` (read this when a parser stops matching or you need to know what
one number means). Sizes are from the copy of 22 Nov 2026.

| Source | Measures | Format | Kept | Written by | Since | Cost |
|---|---|---|---|---|---|---|
| `Core\Logs\Timing.log` | Pass time: one 5-line record a minute summarising the last 500 passes, with real players online | Timestamped text, 5 lines per record, **lines may be out of order** | For ever (appended, nothing rotates it) | The world server (stock feature; 4 settings in `server-settings.txt`) | 9ba9f45, PR #225, 21 Nov 2026 | About 360 KB a day measured (the settings comment says about 100 KB) |
| `Core\Logs\perf\perf-<date>_<HHmm>.csv` | Windows counters every 5 s: per-core CPU, processor queue, context switches, memory, paging, disk latency/queue/idle, worldserver and mysqld CPU and memory | typeperf "PDH-CSV 4.0", quoted cells, blank = `" "` | 14 days; one file per server start | `typeperf.exe`, started by `StartDiagnostics` in `PatchNight.ps1` | 9ba9f45 | About 8.5 MB a day; one small background process |
| `Core\Logs\perf\counters.txt` | The counter list given to typeperf | One counter path per line | Rewritten each start | `StartDiagnostics` | 9ba9f45 | None |
| `Core\Logs\mysql-slow.log` | Every SQL statement slower than 0.5 s: time taken, lock wait, rows read and sent | MySQL slow log; **times in UTC** | For ever | MySQL, via `sql/enchants/095-slow-query-log.sql` | 9ba9f45 | Nothing on a quiet day (33 entries on 22 Nov) |
| `Core\Logs\console-history.txt` | Start banners, "World Initialized" and slow-pass lines pulled from the old console log | `<console line number>: <line>`; no timestamps | Written once, never updated. **Never delete it: it cannot be rebuilt** (copy it aside before working on it) | `SaveConsoleHistory` in `PatchNight.ps1` | 9ba9f45 (function split out in 759c7b6) | None (165 KB) |
| `patch-night\patch-night.log` | Every patch-night, nightly-restart and start-server run: steps, warnings, outcome, downtime | `yyyy-MM-dd HH:mm:ss [LEVEL] message` | For ever | `Log` in `PatchNight.ps1` | From the first patch night; `Downtime:` line from 759c7b6 (22 Nov) | Small |
| `patch-night\last-run.txt` | Outcome of the latest run | One line | Overwritten | `Finish` in `PatchNight.ps1` | as above | None |
| `server-settings\settings-report.txt` | Which settings the server knows, unknown ones, options left on defaults, the server's own "Missing property" / "Bad value" warnings | Text sections | Rewritten each apply, then appended at start | `Apply-ServerSettings.ps1`, then `ReportConfigWarnings` | ba59783 (22 Nov) for the knows/unknown check | None |
| `Core\Logs\Server.log` | Everything the world server logs, this start only; line 1 = core revision; also the timing lines without timestamps | Plain text, no timestamps | Overwritten at each start | The world server | Stock | 21 MB a start |
| `Core\Logs\Errors.log` | Errors, this start only (mostly data checks while the world loads) | Plain text, no timestamps | Overwritten at each start | The world server | Stock | 3.8 MB a start |
| `Core\Logs\world-console.log`, `auth-console.log` | The console windows' full output | Plain text | Appended for ever until `RotateConsoleLogs` (759c7b6): cleared once, then dated per run, newest 3 kept | The manager | Manager | **High if chatty**: 2.9 GB by 20 Nov; commit f9dc45a gives "writing it slowed the world" as its reason. The logging change shipped 20 Nov; no after-measurement; `world-console.log` was 2.99 GB on 22 Nov, and the 22 Nov server start (08:53) predates the merges of #229-#231, so the console-log clear/rotation had not run yet; status OPEN |
| `Core\Logs\Auth.log` | The login server's log, this start | Plain text | Overwritten at each start | The auth server | Stock | Small |
| `Core\Logs\squidbot\runs.jsonl` | One line per Dungeon Clear run: dungeon, start/end, result, bosses, group | JSON lines | Turned over to `.1` | mod-dungeon-clear | Module | Small |
| `Core\Logs\squidbot\events.jsonl` | World events for a dashboard (not performance) | JSON lines | Turned over at 5 MB | SQUID playerbots | Module | Small |
| `Core\Crashes\` | One `.txt` + `.dmp` per crash | Text + dump | For ever | The world server | Stock | Only on a crash |
| `patch-night\signup.log` | Accounts created, refusals, bug-report issue numbers (never passwords) | Text | For ever | `signup/WildcardSignup.py` (`log_file`) | see `signup/README.md` | Small |
| `patch-night\work\callN.in` / `.out` / `.err` | What patch night fed to, and got back from, each helper it ran (MySQL client, manager launcher): N counts up within a run. The place to look when a `[WARN]` line quotes only part of an error | Raw text | Overwritten by the next run's call of the same number | `Invoke-Quiet` in `PatchNight.ps1` | From early patch night | Small |
| `launcher.log` (on each **player's** PC, next to the launcher) | Every step and error of the friends' launcher: not a server file | Text | On the player's machine | `launcher/WildcardLauncher.py` (`LOG_FILE`) and `WildcardLauncher.ps1` | Launcher | None on the server. Home: `wildcard-client-and-web` |
| Manager "World speed" panel | Live pass time (section 5) | On screen | Not stored | The manager, from `server info` | Manager | None |
| Status board / `/api/status` | Live: servers up on their ports, players, characters in world (bots included), uptime, build, last run, last downtime | Console window / JSON | Not stored | `signup/WildcardStatus.py`; board in `signup/WildcardConsole.py` | Board: PR #231, 22 Nov (on `main`) | One `server info` a minute |

Empty on 22 Nov and not traced to a writer: `Core\Logs\coa_bot_fleet_N.log` (21 files), `Core\Logs\supervisor.log`.

Not diagnostics but they shape what you measure: `sql/enchants/090-mysql-tuning.sql` (4 GB buffer pool,
`performance_schema` off) and `EnsureCharacterSpellIndexes` in `PatchNight.ps1` (the index that took the
character list from 40 s to instant). Home for both: `wildcard-run-and-operate`.
