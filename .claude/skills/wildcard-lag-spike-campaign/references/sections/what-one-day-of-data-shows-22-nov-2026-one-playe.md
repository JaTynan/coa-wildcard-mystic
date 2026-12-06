## What one day of data shows (22 Nov 2026, one player)
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Full table, commands and caveats: `references/evidence-2026-11-22.md`. The sibling skill
wildcard-diagnostics-and-tooling holds its own parser outputs for the same day in
`.claude/skills/wildcard-diagnostics-and-tooling/references/reference-run-2026-11-22.md`; both parsers count 457
complete records (the sibling prints 458 blocks, one of them cut off at the end of the copied file).
Computed from the log files that day:

1. **Nobody on: no long ticks.** 340 records with 0 players, none with a tick of 1 s or more (worst 534 ms,
   median tick 2 ms). The bots are **logged out** when nobody is on (`AiPlayerbot.DisabledWithoutRealPlayer = 1`,
   `server-settings.txt:479`), so this is an empty world, not "bots idling".
2. **One player on: long ticks in nearly every window.** 117 records: a tick of 500 ms or more in 111, 1 s or
   more in 77, 2 s or more in 22; worst 5,397 ms at 14:49.
3. **Two phases, analysed separately:**

   | | Login ramp (14:36-15:00, 24 records) | Steady state (15:00-16:32, 93 records) |
   |---|---|---|
   | What is happening | about 750 bots log in (world server memory climbs 4.4 to 6.3 GiB) | bots all in |
   | Records with a tick of 1 s / 2 s or more | 17 / 15 | 60 / 7 |
   | Worst tick | 5,397 ms (every tick over 3 s of the day is here) | 2,896 ms |
   | Median tick | 12 ms rising to 32 ms | 37 ms ("95% under" 95 ms) |
   | MySQL (mysqld CPU, 100 = one core) | **72-111% once every 40 s, 15 times in a row, 14:37:37 to 14:46:59**; at most 33% after | never above 26% |
   | One logical CPU at 85% or more while the process falls to 104-132% | 7 samples, 14:41-14:52 | none seen at 5 s sampling |
   | Database as a cause | **not ruled out** | no slow statement, mysqld quiet: a slow statement is ruled out; a burst of fast queries is not |

4. **A 20.03-second beat** in the world server's CPU, present only while the player was on (measured 15:00 on;
   nothing like it in the idle hours). The size of a record's worst tick **correlates** (-0.69) with how far the
   process's CPU dips inside that record's window; for the same windows moved 20 to 40 s earlier the figure is
   between -0.10 and +0.01. That is a correlation, not proof that the long ticks are the beat.
5. **In the login ramp the largest ticks look like one thread computing**: one logical CPU at 85-100%, the whole
   process down to about one core, MySQL at 6-9% in those seven samples, disk idle. In the steady state the
   5-second counters are too coarse to show this for any single spike.
6. **Quiet all day:** disk writes, memory, paging, whole-VM stalls, slow SQL statements (none after start-up).
7. **Dungeon Clear runs made no difference** (65% of records with a 1 s tick inside a run, 67% outside).

**Timing.log is a partial view** (each record covers only the last 500 ticks: format and caveat in
wildcard-diagnostics-and-tooling). With a player on that was 20-28 s of each minute (41% of the time after 15:00
on 22 Nov, 13% over the day). So every "worst tick" is a **floor**, and counts of "minutes with a spike" are
biased (Phase 1 step 4).

So: on that day something that runs **every 20 seconds while a real player is on** went with dips in the world
server's CPU and with long ticks. Two pieces of SQUID code run on exactly that schedule on the world thread
(`references/hypotheses.md` H1, H2). Which one, or whether it is a third thing, is what the next experiment
decides. The login ramp may have a second cause of its own (the database pulse).
