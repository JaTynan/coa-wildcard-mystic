## Phase 5: if nothing discriminates, add instruments
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Each is a change: classify first. Listed cheapest first. None exists on the VM today.

| Instrument | Tells you | Status |
|---|---|---|
| `RecordUpdateTimeDiffInterval = 17000` (full coverage), or `1000` with `MinRecordUpdateTimeDiff = 500` (every tick over 500 ms, exact time). **Do this first**: it is measuring only | spike times and periods straight from Timing.log | Proposed practice; existing settings whose comment states no range, so scored (Phase 1 step 4) |
| SQUID's performance monitor: `AiPlayerbot.PerfMonEnabled = 1`, then James runs `playerbots pmon` on the console (a console command: hard stop 1) | time per named bot operation, including the manager's cycle and logins | in the pinned sources; UNVERIFIED on this VM |
| Timestamps on `Server.log` and `Playerbots.log` (appender flag 1, as `Appender.Timing` has) | bot logins, logouts and module messages on the same clock as the spikes | Proposed practice; exact lines need checking against the VM's `worldserver.conf` |
| `typeperf` at 1 s instead of 5 s (the `-si` value in `StartDiagnostics`) | separates a busy thread from a wait for 1-2 s ticks, in the steady state too | Proposed practice; touches PatchNight.ps1, hard stop 5: James |
| A patch that logs any tick over N ms with the time spent in each phase of `World::Update` and in each map | which thread, which phase, which map | NOT BUILT YET; per-tick C++: HIGH. The core already has the timing points (`METRIC_TIMER`), sent only to InfluxDB (`Metric.Enable`, no InfluxDB set up) |
| A stack sample of the world server during a long tick (Windows Performance Recorder, or Sysinternals ProcDump with a hang trigger) | the function that is running | UNVERIFIED on this VM: not installed, never tried; needs the build's symbol files to be useful |
