## 9. Measuring discipline
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


The full method (evidence bar, predicting numbers before running, trying to refute your own result) is in
`wildcard-analysis-and-method`. The lag-spike work itself is run from `wildcard-lag-spike-campaign`. The
minimum for any before/after claim:

1. **Baseline first.** Capture the "before" numbers before the change goes in. `Timing.log` is appended for
   ever, so the baseline usually already exists: find the window, do not rely on memory.
2. **Write the prediction down first**: which number moves, which way, roughly how far.
3. **Same conditions.** Same hours of the day, same number of real players (`--min-players`/`--max-players`),
   same bot count (`AiPlayerbot.MinRandomBots`/`MaxRandomBots`, 750 since 21 Nov), same build, same map threads.
   Skip the warm-up after a start. If a condition differs, say so next to the number.
4. **One change at a time.** Two changes in one restart cannot be told apart. (CHANGES.md says one PR per patch
   night; history shows many merges on some days. Either way, plan the measurement around what actually went
   live together.)
5. **Enough data.** One evening with one player is an observation. Say how many minutes and how many players.
6. **Report p95 and the spikes, with coverage**, never the mean alone.
7. **Record it** in `docs/performance.md` (a doc of record: change it by PR, see `wildcard-docs-and-publishing`).

The table in `docs/performance.md` has these columns. Template row, with where each cell comes from:

```
| Setup | Ticks/s | Average | 95% under | Peak | VM memory |
| --- | --- | --- | --- | --- | --- |
| 750 bots, 6 map threads, 1 player, 22 Nov 14:36-16:32 | 21 | 47 ms | 94 ms | 5,397 ms | ~11.7 GB |
```

| Column | Take it from |
|---|---|
| Setup | Bot count, map threads, players, date and hours, build tag if relevant |
| Ticks/s | `timing_summary.py` column "ticks/s" (1000 / average mean) |
| Average | column "avg mean ms" |
| 95% under | column "window p95: p50" (the typical per-minute p95). The 7 Nov rows were read off the manager panel, one window at one moment; say which you used |
| Peak | column "worst tick ms" |
| VM memory | The 7 Nov rows do not say how it was read. From the counters: 18 GB minus the "Free memory" median (the example uses 6,310 MB free between 15:00 and 16:00) |

The example row is real (22 Nov reference run) but is **not yet in** `docs/performance.md`; adding it is a PR.

**Proposed practice (not yet adopted by James; the home for the proposed row shape is `wildcard-docs-and-publishing`,
`references/templates.md`, template E):** add two columns, "minutes with a pass >= 1 s" and "covered",
to that table. *Purpose:* the existing columns cannot show the failure players report; on 22 Nov "95% under" was
94 ms (borderline) while 66% of minutes had a pass over a second. *Motivating incident:* commit 6a3e017
("worst ticks of 2-5 seconds with 2 players on (median 36 ms)").
