## Phase 1: establish the baseline
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Do this at the start of every session, even if a baseline exists: one more evening may change the ranking.

**22 Nov is not the baseline for what runs next.** That day's only server start was at 08:53-08:56. #229, #230
and #231 merged at 08:59, 09:21 and 15:43 that day, after the start, so none of them was live in the 22 Nov
data (not the staged restart, not the console-log rotation, not the four core options of #230). The first full
evening after the next restart differs from 22 Nov by those merges as well as by any experiment: treat it as a
**new baseline**, and do not compare it one-to-one with 22 Nov.

1. **Get the files** from the game VM, folder `C:\Games\CoA Server\Core\Logs\`: `Timing.log`, the newest
   `perf\perf-*.csv` files (one per server start), `mysql-slow.log`, and once `console-history.txt` (copy it,
   never delete or move it: it cannot be rebuilt). Work on copies outside the repository.
2. **Record the conditions**, or the numbers cannot be compared later:
   - installed build: `Core\worldserver.patched-release.txt`; restarts: `patch-night\patch-night.log`;
   - **when the server last started, against when each PR merged** (a merge after the start is not live):
     `git log origin/main --first-parent --merges --since="3 days ago" --format="%h %ad %s" --date=iso-local`;
   - bot count and SmartScale as the VM has them: `findstr /B "AiPlayerbot.MinRandomBots AiPlayerbot.botActiveAloneSmartScale" "C:\Games\CoA Server\Core\configs\modules\playerbots.conf"`
     (SmartScale is not in `server-settings.txt`, so the VM runs whatever that file holds);
   - who played, how many at once, and where (zone, city, dungeon). Ask James; the logs only give the count
     (Dungeon Clear runs are in `Logs\squidbot\runs.jsonl`). The number of bots awake is logged nowhere.
3. **Summarise** with the sibling skill's parsers (`.claude/skills/wildcard-diagnostics-and-tooling/scripts/`;
   that skill says how to run them on the VM or on staged copies): `timing_summary.py`, `perf_csv_summary.py`,
   `slow_query_summary.py`. Then run this skill's gate script (Python 3.8+, standard library, read-only). Run
   from the repository root and give full paths to the log copies; on the VM use
   `"C:\Games\CoA Server\Runtime\python\python.exe" -I -B` in place of `python3 -I -B`:

   ```
   python3 -I -B .claude/skills/wildcard-lag-spike-campaign/scripts/spike_gates.py sessions Timing.log --spike-ms 1000
   python3 -I -B .claude/skills/wildcard-lag-spike-campaign/scripts/spike_gates.py cycle perf-DATE_TIME.csv --timing Timing.log --from "EVENING START"
   python3 -I -B .claude/skills/wildcard-lag-spike-campaign/scripts/spike_gates.py perf-at Timing.log perf-DATE_TIME.csv --spike-ms 2000 --top 25
   python3 -I -B .claude/skills/wildcard-lag-spike-campaign/scripts/spike_gates.py metric Timing.log --min-players 1 --evening 18 24
   ```

   Run `cycle` on the steady state only: start it at least 25 minutes after the first login (on 22 Nov:
   `--from "2026-11-22 15:00"`). Expected on an unchanged server (22 Nov values): `sessions` shows 0 spikes per
   100 records with 0 players and about 66 with 1; `cycle` shows a best period of 20.0-20.1 s explaining about
   0.3 with controls under 0.1; `perf-at` shows "one-thread" on the largest login-ramp spikes, "mysql-busy" on
   two of them, and never "disk", "paging" or "sampler-gap". `metric` with the default evening prints **no row
   and exits 2** for 22 Nov (the log ends at 16:32); with `--evening 15 24` it prints FAIL and exits 1.
4. **Know what Timing.log cannot see** (details: `references/engine-and-timers.md` section 2 and evidence B):
   - each record covers only `500 x mean tick`: about 40% of the time with a player on, 13% over the whole day;
   - the records are 60 s apart and the beat is 20 s, so every record lands on the same point of the beat.
     "Share of minutes with a spike" is therefore a property of the sampling. Never report it as a rate.
   - **Proposed practice (not yet adopted by James; score it first, the setting's comment states no range):**
     `RecordUpdateTimeDiffInterval = 17000` instead of 60000. Purpose: full coverage with a player on (a window
     is 20-28 s) and a spacing that is not a multiple of 20 s, so periods can be read from Timing.log itself.
     Cost: about 3.5 times the lines in Timing.log, Server.log and the console. Measuring only; the setting is
     already in `server-settings.txt`.
   - **Alternative, a spike-only log (same two settings, also a Proposed practice):**
     `RecordUpdateTimeDiffInterval = 1000` with `MinRecordUpdateTimeDiff = 500`. The core writes a record only
     when the current tick is longer than the minimum and the interval has passed
     (`WorldUpdateTime::RecordUpdateTime`), so this logs **every tick over 500 ms with its exact time** (at most
     one a second). Catch: no long ticks means no records at all, so medians, p95 and the exit metric cannot be
     computed from those nights. Use it for a few nights to time the spikes exactly, not as the permanent
     setting. These two are the only tick-logging options this core has.
5. **The exit metric. Proposed practice (not yet adopted by James).** This is the library's single home for lag
   pass/fail numbers; wildcard-validation-and-qa and wildcard-frontier point here and state none of their own.
   Purpose: one agreed test of "not laggy" so fixes can be accepted or rejected. Anchored to
   `docs/performance.md` ("95% under" about 50 ms is smooth; 100 ms and up feels laggy). An evening **passes**
   when, over the records between 18:00 and midnight with at least 2 real players on (at least 30 such records,
   coverage 90% or more):
   - no window has a tick of 500 ms or more;
   - the worst window p99 is under 150 ms;
   - at least 95% of windows have p95 at or under 50 ms.

   The campaign **exits** after 7 passing evenings in a row at the target bot count. `spike_gates.py metric`
   prints the verdict per evening and the current run (exit code 0 PASS, 1 FAIL, 2 no evening with enough
   records). On 22 Nov with `--min-players 1 --evening 15 24`: 91 of 93 windows over 500 ms, worst p99 225 ms,
   0% of windows with p95 at or under 50 ms: FAIL. If James plays alone most evenings, use `--min-players 1` and
   say so. A night with nobody on gives **no verdict**: the world is empty then (bots logged out), so it can
   never fail.
