## Wrong paths already tried (do not repeat without new evidence)
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Path | What happened | Source |
|---|---|---|
| More vCPUs or map threads | 1 -> 4 threads helped (33 -> 50 ticks/s); beyond that "more vCPUs or map threads add little" because one thread per map is the limit. On 22 Nov total CPU was 28% of 10 logical CPUs during the spikes (`docs/performance.md` says 8 vCPUs; that line is stale) | `docs/performance.md`; evidence D |
| Wake bots by radius only (`BotActiveAloneForceWhenInZone = 0`) | bots near players froze for 20+ minutes; cause never found; reverted the same day. An unexplained dead end, **not** an available lever | e608f61 -> c02ba12 (#88, #95), 8 Nov |
| Raising the bot count to see | 1,500 and 1,250 both went back down. Worst ticks were 1.3 s (3 players, read around the cut from 1,250 to 1,000 on 9 Nov) and 2 to 5 s (2 players, read around the cut from 1,000 to 750 on 21 Nov); the record does not say which side of each cut the reading was taken on, so no conclusion about bot count follows | `references/timeline.md`; wildcard-failure-archaeology |
| Wider view distance | 150 yards backed out before going live while chasing spikes | ff00757, 9 Nov |
| Judging by "feels smoother" | every past change was judged from one glance at a 500-tick snapshot; none has a before/after | timeline |
| Several levers at once | 21-22 Nov changed bot count, auction stock, build, diagnostics and four core options within a day; there is no clean "before" | timeline section 3 |
| Reading ticks/s on an empty server | with nobody on the bots are logged out and the server spins freely (22 Nov: median tick 2 ms, mean about 4 ms, about 240 passes a second); it means nothing about load | `docs/performance.md`; evidence A1 |
| Changing console logging again | already changed by settings on 20 Nov (#204) with no after-measurement; the spikes continued the next day; status OPEN. Measure the log growth first (Phase 2, last check) | f9dc45a, 6a3e017 |
| The 40-second character list | an index problem, fixed 8 Nov (#84). Unrelated to ticks | 257158e |
| MySQL tuning as a spike cure | buffer pool, redo log and flush settings went in on 8 Nov with no measurement; on 22 Nov the disk was idle throughout and MySQL was quiet in the steady state (it was **not** quiet in the login ramp: Gate D) | 61a5be9; evidence A9, A10, A14 |
| "It started with the 19 Nov core update" | spikes over a second are in the logs since October and in commits since 9 Nov | evidence C |
