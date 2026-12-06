## 7. Performance-relevant settings
<!-- checked: 2026-11-24 d0ae2bd -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Current values and where they came from. Full history per option is in catalogue section 3; the measurements are
in docs/performance.md and the commits named. The lag-spike campaign (skill wildcard-lag-spike-campaign) links here
for values; how to measure belongs to wildcard-diagnostics-and-tooling.

| Setting | Value (2026-11-22) | Upstream default | History and evidence |
|---|---|---|---|
| `MapUpdate.Threads` | 6 | 1 | 4 on 7 Nov (`70f055b`, #49: 1,000 bots went from 33 to 50 ticks/s, docs/performance.md); 6 on 8 Nov (`61a5be9`, #77). Comment: "Back to 1 if anything odd shows up." |
| `AiPlayerbot.MinRandomBots` / `MaxRandomBots` | 750 / 750 | 500 / 500 | 1000 (`7a90659`, 6 Nov, #46) -> 1500 (`2ce36a4`, #53) -> 1250 (`aca9022`, 7 Nov, #57) -> 1000 (`ff00757`, 9 Nov, #113: 99% 147 ms, worst 1.3 s with 3 players) -> 750 (`6a3e017`, 21 Nov, #217: median 36 ms, worst ticks 2-5 s with 2 players) |
| `AiPlayerbot.BotActiveAlone` | 5 | 60 | 15 -> 5 on 7 Nov (`240d773`, #59). Percent of bots awake away from real players. |
| `AiPlayerbot.BotActiveAloneForceWhenInZone` | 1 | 1 | Set to 0 on 8 Nov (`e608f61`, #88), back to 1 the same day (`c02ba12`, #95): with zone waking off, bots near players froze for 20 minutes or more. Cause not understood; the comment says so. |
| `AiPlayerbot.BotActiveAloneForceWhenInRadius` | 300 | 150 | `e608f61`, #88. |
| SmartScale (`AiPlayerbot.botActiveAloneSmartScale`, `...DiffLimitfloor`, `...DiffLimitCeiling`) | **not in the file** | 1, 50, 200 | Never set here, so the VM runs whatever its `playerbots.conf` holds. docs/performance.md describes it as on, starting at 50 ms and fully paused at 200 ms, which matches the upstream defaults. Note the lower-case `b` in the names. |
| `AiPlayerbot.DisabledWithoutRealPlayer`, `RandomBotConcentrateInPlayerZone` | 1, 1 | 0, 0 | Since the first file (`2b882b7`, 30 Oct). Bots log in with the first player and gather in players' zones. |
| `Log.Async.Enable`, `Logger.coa`, `Logger.module.coa_challenges` | 1; `4,Server`; `3,Console Server` | 0; `4,Console Server`; not in a template | 20 Nov (`f9dc45a`, #204): with about 880 bots every roll and challenge packet was written to the console in line with the world update; the console log had reached 2.9 GB; 99th percentile tick 586 ms, worst 2.9 s. Shipped 20 Nov; no after-measurement; `world-console.log` was 2.99 GB on 22 Nov, and that day's server start (08:53) predates the merges of #229 to #231, so the console-log clear/rotation had not run yet; status OPEN. |
| `CharacterDatabase.WorkerThreads` / `SynchThreads`, `LoginDatabase.WorkerThreads` | 4 / 2, 2 | 1 / 1, 1 | 8 Nov (`0cce098`, #75): player requests queued behind bot logins and saves. `WorldDatabase.WorkerThreads` is not set (default 1). |
| `Visibility.Distance.Continents` | 100 | 100 | 150 was merged and backed out the same day, 9 Nov (`7001de0` #111, `ff00757` #113). 75 exists only on the unmerged branch `perf-visibility-react` (`0cd1413`, 8 Nov). |
| `RecordUpdateTimeDiffInterval`, `MinRecordUpdateTimeDiff`, `Appender.Timing`, `Logger.time.update` | 60000; 0; `2,4,1,Timing.log,a`; `4,Console Server Timing` | 300000; 100; none; `4,Console Server` | 21 Nov (`9ba9f45`, #225). Measuring only: one tick-time line a minute to `Logs\Timing.log`. |
| `AuctionHouseBot.ItemsPerCycle`, `*.MinItems` / `MaxItems` | 600; 12000 per house | 100; 1200-1400 | 21 Nov (`7949d1d`, #223). Comment: "If searches start to lag, lower this first." |
| `Respawn.DynamicRateCreature` / `DynamicMinimumCreature` | 0.3 / 90 | 1 / 10 | 7 Nov (#67); minimum 60 -> 90 on 8 Nov (`5247909`, #94). More live creatures near players. |

Two code-side notes for the lag work, both **candidates, cost never measured**:

- Catalogue section 3b lists 7 `GetOption` reads directly inside `OnPlayerUpdate`, which upstream calls for every
  player object on every tick (`PlayerUpdates.cpp:324`), bots included. Most sit behind a race check.
- `46-play-time-rewards.ps1` calls its `Interval()` helper (two `GetOption` reads) at the top of `OnPlayerUpdate`,
  **before** the check that skips bots (lines 43-46 and 66-71), so it runs for every bot on every tick.
