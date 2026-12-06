## 6. Reading the Windows counters
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


`perf_csv_summary.py <perf folder>` prints per-core CPU, then one row per counter. What each row can tell you:

| Row | Reading |
|---|---|
| CPU per core, "rows >= 90%" | One core pinned while the "all cores" figure stays low = one thread at its limit. `docs/performance.md`: the limit here is "one busy thread per map", not total CPU, so more vCPUs add little |
| Processor queue | Threads waiting for a processor. Staying above zero means the VM is short of CPU as a whole |
| Free memory, Paging, Page file | Falling free memory with sustained paging = memory pressure. `Pages/sec` has isolated bursts even when healthy |
| Disk read/write latency, queue, idle | Shown in ms. Sustained latency or low idle = the disk (a SATA SSD shared with other VMs, per `090-mysql-tuning.sql`) is in the way |
| worldserver / mysqld CPU | 100 = one full logical processor; the world server normally reads well over 100 |
| worldserver memory | Climbs as bots log in. Read the table row, not the "went from ... to ..." line, across a whole start |

No adopted threshold for any counter - propose via wildcard-validation-and-qa.

**What moved with the spikes** (`--timing Timing.log --spike-ms N --min-players 1`): each timing record becomes
one window; each counter is reduced to its worst value in that window (its highest; its lowest for free memory,
disk idle and the second worldserver CPU row); spike windows are compared with quiet ones. "share above quiet p95" near 5% = no relation; near 100% = moved with the spikes.
- Always use `--min-players 1` (or `--from/--to`). Otherwise quiet windows come from empty hours and everything
  "moves".
- It shows what moved **together**, never the cause. Fewer than 5 spike windows: the script warns; treat the
  table as a pointer.
- The counters are 5 s apart and per logical processor: they cannot say which thread, or what it was doing.

22 Nov result, for orientation (details in the reference run; 5% is chance): the busiest single core rose and the
world server's process total fell ("lowest in window") in 48% of spike windows each. mysqld CPU (21%, all of it
in the bot-login minutes) and disk idle (18%) moved less but above chance: **not ruled out**. Paging, queue,
memory and disk write latency did not move. What that means for the spikes: `wildcard-lag-spike-campaign`
(evidence A7, A8, A14).
