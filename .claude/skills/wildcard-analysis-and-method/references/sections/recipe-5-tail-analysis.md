## Recipe 5. Tail analysis
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Use when** players report freezes and the average or median tick looks healthy.

**The sum.** Take a 36 ms typical tick and one 3 s tick a minute. That minute holds about 1,584 ticks, so the
long one is 1 in 1,584 (0.06%). The mean moves from 36 to 37.9 ms. The 95th, 99th and even 99.9th percentiles
do not see it. A player feels a 3 second freeze every minute.

**Steps**
1. Never accept an average as evidence about spikes. Ask for the worst tick and the count of ticks over a
   threshold per hour, with timestamps.
2. Compare the percentile ladder. A 99th percentile many times the 95th means two regimes: something different
   happens in the slow ticks, not "everything is a bit slow".
3. Line the slow ticks up against a clock: what else happened at those seconds (saves, logins, log writes, a
   scheduled task, a backup)?
4. Name one mechanism and write its prediction (Part B) before changing anything.

**Worked example (20 and 21 Nov).** With about 880 bots: 95% under 69 ms, 99th percentile 586 ms, worst 2.9 s.
586 / 69 is 8.5: two regimes. Mechanism proposed: log lines written in line with the world update, the console
taking every bot's rolls and challenge packets, `world-console.log` at 2.9 GB. Fix, settings only:
`Log.Async.Enable = 1` and two logger lines (f9dc45a, PR #204). **What the record does not show:** an
after-measurement. The next day James reported worst ticks of 2 to 5 s with 2 players on and a 36 ms median
(6a3e017). Status in the library's agreed words: shipped 20 Nov; no after-measurement; `world-console.log` was 2.99 GB on 22 Nov, and the 22 Nov server start (08:53) predates the merges of #229-#231, so the console-log clear/rotation had not run yet; status OPEN. Removing synchronous console
logging was a sound thing to try; it has not been shown to be the cause of the spikes. The
response was instruments first (9ba9f45, PR #225, "Nothing changes how the server runs"). Treat the case as
open and go to `wildcard-lag-spike-campaign`.
