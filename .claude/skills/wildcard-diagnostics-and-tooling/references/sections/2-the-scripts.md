## 2. The scripts
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


All in `scripts/`. Python 3.8+, standard library only, `pathlib` paths (Windows and Linux). Each has `--help`
with examples, runs from any folder, and leaves no `__pycache__` behind. Each prints how many lines it could not use, so a format change shows up as a count, not a crash.

| Script | Reads | Gives you | Tested on (2026-11-22) |
|---|---|---|---|
| `timing_summary.py` | `Timing.log`; also `Server.log`, console logs, `console-history.txt` | Per-start and per-hour table (p50/p95/p99/max of the chosen per-minute figure), spike list and episodes, before/after a moment (`--split`), per core revision when the file has start banners | Real `Timing.log` and `console-history.txt` + synthetic |
| `perf_csv_summary.py` | `Logs\perf\perf-*.csv` (a file or the folder) | Per-core CPU and how often one core is pinned while the rest idle; queue, paging, disk latency, worldserver vs mysqld CPU and memory. With `--timing`: which counters moved in spike minutes | Real perf CSV + `Timing.log` + synthetic. The spike table shows worldserver CPU twice: highest and **lowest** in each window (a long pass shows as the lowest falling) |
| `slow_query_summary.py` | `mysql-slow.log` | Queries grouped by shape: count, total/avg/max time, lock time, rows read; `--by-hour`, `--by-minute` | Real `mysql-slow.log` + synthetic |
| `patch_night_summary.py` | `patch-night.log` | One row per run: outcome, downtime, build installed, WARN count, flags (fell back, long downtime, cut off) | **Synthetic only**: the real file was not available. Check the first real run by eye |
| `errors_log_groups.py` | `Errors.log` (any plain log) | Lines grouped by kind and counted; `--baseline` marks kinds that are new | Real `Errors.log` + synthetic |
| `selftest.py` | `samples\SYNTHETIC-*` | 45 checks that every script still finds what was planted in the samples | Linux, Python 3.13: all passed. Not yet run on Windows |

`scripts/samples/` holds small files named `SYNTHETIC-...`, written by `make_synthetic_samples.py`. **Every number
in them is invented.** They exist so the scripts can be tested without the server. Never quote one as a measurement.

After editing a script, or once on the VM to prove its Python runs them:
```
"C:\Games\CoA Server\Runtime\python\python.exe" selftest.py
```
Expect `ALL CHECKS PASSED`.

Flags you will use most:

| Want | Flag |
|---|---|
| Only hours when someone was on | `timing_summary.py ... --min-players 1` |
| A time range | `--from "2026-11-22 19:00" --to "2026-11-22 23:00"` (all scripts) |
| Skip the minutes while bots log in after a start | `timing_summary.py ... --skip-warmup-minutes 20` |
| Before and after a restart that applied a change | `timing_summary.py ... --split "2026-11-23 04:00" --window-hours 20 --min-players 1` |
| Only multi-second spikes | `--spike-ms 1000` (default 100, the "laggy" figure in `docs/performance.md`) |
| MySQL times in local time | `slow_query_summary.py ... --utc-offset-hours 11` (10 outside daylight saving) |
| Last two weeks of restarts | `patch_night_summary.py ... --last 14` |
