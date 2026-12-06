## 5. Reading pass times: Timing.log and the World speed panel
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


A record, as written (`references/formats.md` section 1 has the source for each number):
```
2026-11-22 14:49:03 Update time diff: 59ms with 1 players online      <- the latest single pass; real players only
2026-11-22 14:49:03 Last 500 diffs summary:                           <- everything below covers these 500 passes
2026-11-22 14:49:03 |- Mean: 54ms
2026-11-22 14:49:03 |- Median: 29ms
2026-11-22 14:49:03 |- Percentiles (95, 99, max): 89ms, 169ms, 5397ms
```

**The manager's World speed panel shows the same numbers, live.** In the manager's source
(`Corfirean/coa-server-manager`, `crates/coa-core/src/ra.rs`, checked at `10cfdcf5`, 20 Nov 2026) the panel sends
`server info` to the world console and reads its `Mean`, `Median` and `Percentiles (95, 99, max)` lines, which
the core prints from the same counters as `Timing.log`. So:

| Panel | Timing.log | Note |
|---|---|---|
| "average N ms per tick" | `Mean` | Last 500 passes at the moment you look |
| "95% under N ms" | first number of `Percentiles` | |
| "peak N ms" | third number of `Percentiles` | Worst of the last 500 passes only, so it "forgets" a spike within seconds |
| "N ticks/s" | 1000 / `Mean` | Worked out, not counted. The four rows of `docs/performance.md` fit this (30 ms and 33 ticks/s; 20 ms and 50) |

Which manager version is installed on the VM was not checked on 2026-11-22. The panel is a glance; `Timing.log`
is the record. A number read off the panel is one window at one moment: say so when you quote it.

**Thresholds the repo states. Use these and no others.**

| Statement | Source |
|---|---|
| "95% under" is the figure that matters most: under about **50 ms is smooth**; **100 ms and up feels laggy** | `docs/performance.md`, opening paragraph |
| Ticks per second only means something with bots awake; an idle server spins at about **250** | same (on this server "idle" is an empty world: the bots are logged out when nobody is on) |
| SmartScale puts far bots to sleep first when the tick time rises past **50 ms**, and is fully paused at **200 ms** | `docs/performance.md`, last bullet. In SQUID's source the input is the **worst** pass of the current and previous 500, not the average (`PlayerbotAI::AutoScaleActivity`), settings `AiPlayerbot.botActiveAloneSmartScaleDiffLimitfloor` / `...Ceiling`, not set in `server-settings.txt` so on their defaults |
| A healthy restart: downtime about 2 minutes; over 5 minutes is worth a mention | `docs/agents/context/patch-night.md` |
| Acceptable to James: about 30 minutes downtime, about 15 minutes data loss | Stated by James; home `wildcard-change-control` |

For anything else (how many spike minutes are acceptable, a p99 target, a CPU, memory or disk limit, a
slow-query count): **no adopted threshold.** For lag, the one proposed pass/fail test is the exit metric in
`wildcard-lag-spike-campaign` (Phase 1 step 5; Proposed practice, not yet adopted by James); propose anything
else via `wildcard-validation-and-qa`. The manager's own verdict
(mean up to 50 ms "Smooth", up to 100 "Busy", above "Lagging"; hint "above 20 ticks per second smooth, below 10
it lags") is the manager author's, on the average. It is not this project's bar: on 22 Nov the mean was 47 ms
("Smooth") while two minutes in three had a pass over a second.

**Rules for reading it**

1. Compare like with like. With nobody online the bots are **logged out** (`AiPlayerbot.DisabledWithoutRealPlayer
   = 1`; they log in 30 s after the first player and out 5 minutes after the last), so "idle" here means an
   **empty world**: median pass 2 ms, mean about 4 ms (about 240 passes a second), no spikes (22 Nov). That says
   nothing about play. Filter with `--min-players 1`. The first 20-25 minutes after the first login are the bots
   logging in (the login ramp): summarise them separately (`--skip-warmup-minutes`, or `--from`).
2. A record is the last 500 passes, not the minute (`AVG_DIFF_COUNT = 500` in the core's `UpdateTime.h`; the
   record prints `GetDatasetSize()` passes). The window lasts 500 x the mean pass: about 2 s with the world empty (4 ms), about
   25 s with a player on (50 ms). `timing_summary.py` prints this as "covered" per table row and per spike, and
   warns when most records cover under half their minute: 39% with a player on, 4% with the world empty, on 22 Nov. So each
   record's max and p99 are **floors**, and counts of spike minutes are **under-estimates**.
3. `max` is the worst single pass in the window; `p95` is how the server feels between spikes. Report both. A
   mean hides spikes completely.
4. After a spike SmartScale may put bots to sleep (it keys on the worst recent pass), so the passes right after
   a spike can look better than normal. Do not read that as recovery.
5. `players online` does not count bots, and the number of bots awake is not logged anywhere. It is the main
   uncontrolled variable in every comparison.
6. Measured numbers already in the repo, for context: `docs/performance.md` (7 Nov: 1,000 to 1,500 bots, map
   threads); settings comments (9 Nov: 95% under 74 ms, 99% 147 ms, worst 1.3 s with 3 players; 20 Nov: 95% 69 ms,
   99% 586 ms, worst 2.9 s at about 880 bots); commit 6a3e017 (21 Nov: median 36 ms, worst 2-5 s with 2 players);
   `references/reference-run-2026-11-22.md` (22 Nov: 457 complete records, 458 counting the block cut off at
   16:33:10; 117 with a player; 77 with a pass of 1 s or more; 22 with 2 s or more). The chronicle of what was tried: `wildcard-failure-archaeology`.

`console-history.txt` (older cores) is a list of slow passes only, without timestamps: read
`references/formats.md` section 4 before quoting it.
