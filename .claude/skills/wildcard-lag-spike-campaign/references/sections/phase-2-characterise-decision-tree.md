## Phase 2: characterise (decision tree)
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Run the gates in order. Each gives the command, what 22 Nov showed, and where to go.

**Gate A. Players or no players?** `spike_gates.py sessions`, table "By real players online".
- Spikes only with players on (22 Nov: 0 against 66 per 100 records) -> the cause needs bots online or players: Gate B.
- Spikes with 0 players too -> something that runs regardless: Auction House bot (60 s), start-up work, the
  host. Go to H4 and Tier 3 in `references/hypotheses.md`. One expected exception, **from the code and not yet
  observed** (the 22 Nov log ends with the player still on): a single huge tick about 5 minutes after the last
  player leaves would be all bots logging out at once (`LogoutAllBots`); nobody is on to feel it.

**Gate B. Login ramp or steady?** Same command, table "Since the session started".
- Rate several times higher in the first 10-20 minutes than later -> the bot login storm dominates: H1 login part.
- Flat (22 Nov: about 60-70 per 100 in every row) -> a steady mechanism as well: Gate C. The **size** can still
  be worst in the ramp (22 Nov: every tick over 3 s came within 20 minutes of login, 14:38-14:56).
- Either way, **judge the two phases separately from here on**: run Gates C and D once on the first 25 minutes
  after login and once on the rest. The ramp has its own signature (Gate D).

**Gate C. Periodic?** `spike_gates.py cycle perf.csv --timing Timing.log --from "START"` on at least 30 minutes
of steady state with players on (a 10-minute range overfits: on the 22 Nov login ramp the controls explained
more than half of what the candidates did).
- A candidate explains at least twice what the controls do (22 Nov: 0.34 at 20.03 s against 0.03-0.06) -> a
  timer. Look the period up in `references/engine-and-timers.md` section 3. 20 s -> H1/H2. 60 s that is not
  just 3 x 20 -> H4. 300 s, 600 s, 900 s -> bot statistics, chat saves, autosaves.
- The "Link to Timing.log" lines say whether a larger worst tick goes with a deeper CPU dip (22 Nov: -0.69;
  controls for windows moved 20-40 s earlier +0.01, -0.10, -0.02, -0.04). Trust it only when it is clearly
  stronger than those controls, and call it a correlation. (An earlier version of this gate also counted where
  in the cycle the lowest sample fell. That test was circular, any 20 s window contains the dip, and has been
  removed.)
- Nothing stands out -> aperiodic: Gate D decides between computing and waiting. If the record spacing has been
  shortened (Phase 1 step 4), `spike_gates.py periodicity Timing.log` tests longer periods (minutes to hours)
  and clock-aligned jobs; with 60 s spacing it cannot see anything at or under a minute.

**Gate D. Computing or waiting?** `spike_gates.py perf-at Timing.log perf.csv --spike-ms 2000 --top 25`.
What 22 Nov printed for its 22 spikes of 2 s or more (a spike can carry two hints): **nothing stood out x10,
one-thread x9, process-dip x4, mysql-busy x2**. Split by phase: all nine "one-thread" and both "mysql-busy" are
in the login ramp (before 15:00); the seven spikes after 15:00 gave "nothing" six times and "process-dip" once.
- "one-thread" (in the seven clearest samples one CPU was at 85-100% and the process at 104-132% against a
  usual 220%) -> a single thread is doing the work at that moment. Not disk. Tier 1.
- "mysql-busy", or process CPU down with **no** busy CPU on many spikes -> waiting on the database: the
  synchronous-query row of Tier 3 is open. **On 22 Nov this applies to the login ramp**: the two mysql-busy
  spikes (14:39:02, 3,460 ms; 14:47:03, 3,581 ms) sit inside a 40-second mysqld pulse of about one core
  (14:37-14:47, 15 times). Read `mysql-slow.log` at those seconds (its times are UTC; Sydney is UTC+11 in
  November): on 22 Nov it has no entry there, so no single statement took over 0.5 s, and a burst of many fast
  queries is what remains. After 14:47 mysqld never passed 33%.
- "process-dip" only, or "nothing" -> cannot tell at 5 s resolution (most steady-state spikes on 22 Nov); rely
  on the correlation in Gate C, or go to Phase 5.
- "disk", "paging", "sampler-gap" -> the matching Tier 3 row is open again.

**Gate E. Scales with what?** Needs several evenings: compare `metric` and the `sessions` tables between
evenings with 1, 2, 3+ players and note zones. Not answerable from 22 Nov (one player).

**Gate F. Worse since 19 Nov?** Already answered as far as the data allows (evidence C): logged slow ticks were
larger on the 19 Nov core than on the one before (14% -> 74% at 500 ms or more with a player on), multi-second
ticks existed on every core back to October, and the official 19 Nov build produced a 2.6 s tick once. On this
VM the new core, SQUID 3.0 and Dungeon Clear arrived together, so the file cannot say which. It has no
timestamps and cannot give rates. Do not spend more time on it.

**Check whether the logging change holds** (f9dc45a; a candidate cause, never confirmed). Status, in the
library's agreed words: shipped 20 Nov; no after-measurement; `world-console.log` was 2.99 GB on 22 Nov, and
the 22 Nov server start (08:53) predates the merges of #229-#231, so the console-log clear/rotation had not run
yet; status **OPEN**. Do not redo the change; measure it:
`findstr /B "Log.Async.Enable Logger.coa Logger.module.coa_challenges" "C:\Games\CoA Server\Core\configs\worldserver.conf"`
must show `1`, `4,Server` and `3,Console Server`; and after the next restart
`dir "C:\Games\CoA Server\Core\Logs\world-console*.log"` should show dated files (since #229 each start's
console log is renamed with the date and the newest 3 kept), and `patch-night.log` should hold "Cleared world-console.log (N MB), once" and no line "Left
world-console.log as it is for now (in use)" (written when the old file could not be removed). Growth of more than a few hundred MB
per day means: find which logger is writing (the file's own lines say) before anything else. (Commands written
for the VM, not executed for this skill.)
