# Incident: lag and freezes since the 19 Nov update

Status: OPEN. Last updated 8 Dec 2026. Owner: the lead session. Full review of the update:
the report "CoA bots 2.9.4 to 3.0: what changed and the lag suspects" (James has it); commit list sent with it.

## The problem in numbers

| Period | Bots | Average tick, player on | Minutes with a 2 s+ freeze | Worst |
|---|---|---|---|---|
| 7 to 9 Nov (release .83) | 1,250 | about 33 ms | none recorded | 1.3 s |
| 22 to 26 Nov (.114) | 750 | 40 to 47 ms | 16 to 28% | |
| 28 Nov (.114, CoA World off) | 750 | 54 ms (61 ms with 2 players) | 17% | 5.2 s |

Only while bots are online: mornings with nobody on run at 4 to 8 ms.

## What changed

- 19 Nov: release .95 to .114. SQUID's bots 2.9.4 to 3.0: 497 commits, 287 new settings, 44 new features on by
  default. Not reviewed before it was installed; reviewed 29 Nov.
- 21 Nov: auction house stock 4,000 to 12,000 per house.
- Bot activity settings: unchanged from the 1,250-bot days, so not a suspect.

## Tests so far

| Night | Change | Prediction | Result |
|---|---|---|---|
| 25 Nov (E1) | Bot manager pass every 30 s | fewer long ticks | no: freezes 26% |
| 26 Nov (E3) | CoA Live off | freezes fall | no: the 10 and 20 s CPU beats went, freezes stayed (18%) |
| 28 Nov (E5) | CoA World systems off | freezes fall | no: 17%, average 54 ms |
| 29 Nov | Performance monitor on | table of slow bot work | LOST: written at 1:12 pm, then emptied when the server restarted. Patch night now keeps a copy (#320). To be run again after the baseline result |
| 29 Nov evening (brought forward a day: James ran patch night at 1:11 pm, all 31 settings confirmed applied) | Baseline: economy, souls, CoA World, CoA Live and bot chat off; stock 4,000; rebuilds and refreshes capped at 1 per tick (#314, #315) | cap: fewer 2 s+ freezes. Features off: average back towards 33 to 40 ms | **yes**: 2 s+ freezes on 1.3% of player-online minutes (was 17%), median per-minute worst 38 ms (was 1,405), average 20 ms (was 54) |
| 30 Nov evening | Same settings; build82 installed that morning (the showcase talents and new cards C++) | like 29 Nov if build82 adds no cost | **yes**: average 36 ms, 2 s+ freezes 0.8% (124 minutes), same as 29 Nov's minutes with bots awake (see 4 Dec) |
| 1 Dec evening (PR to merge) | Bot economy back on; everything else still off, cap at 1 | economy the cause: 2 s+ freezes above 5% | Economy went live 2 Dec, not 1 Dec. 1 Dec (build 83, economy still off): 3.9%, 41 ms. 2 Dec (economy on): 5.3%, 41 ms, 1 to 3 players. Not clearly above 5%; one night, within noise |

## First read of the baseline (29 Nov, 1:26 to 2:18 pm, one player, 53 minutes)

| | Average tick | Minutes with a 0.5 s tick | Minutes with a 2 s tick | Worst |
|---|---|---|---|---|
| First 20 minutes (bots logging in) | 28 ms | 25% | 20% (4 freezes, 2.1 to 2.9 s) | 2.9 s |
| After login (33 minutes) | 44 ms | 6% | 0% | 0.74 s |
| 28 Nov evening, for comparison | 54 ms | 97% | 17% | 5.2 s |

- The 2 s freezes in normal play are gone in this sample, so the cause is among what the baseline switched off
  or capped. Which one is not known: the cap and the features went in together.
- The average after login (44 ms) is not lower than before the baseline. Still above the 33 ms of the 1,250-bot days.
- Bot login is its own problem. For the 12 minutes bots were logging in, MySQL jumped to 66 to 100% of a core
  every 40 seconds exactly (15 times, 1:26:59 to 1:38:41), and all four 2 s freezes fall in minutes with such a
  burst. After login: no bursts, no 2 s freezes. That points at a database job the bot manager runs on a timer
  while it is still bringing bots online, waited for on the world thread. Not yet traced to a line of code.
- Still unexplained: a 0.2 to 0.4 s tick in about a third of minutes after login, and three ticks of 0.5 to 0.75 s.

A short afternoon sample with one player. The evening session of 29 Nov is the real test.

## Baseline evening (29 Nov, 16:00 to 03:00, one player, 452 player-online minutes)

| | 2 s+ freeze minutes | 1 s+ minutes | Median worst per minute | Average tick | Worst |
|---|---|---|---|---|---|
| 29 Nov evening (baseline) | 1.3% (6) | 2.9% | 38 ms | 20 ms | 2.8 s |
| 28 Nov evening (E5) | 17% | 80% | 1,405 ms | 54 ms | 5.2 s |

- The baseline fixed the freezes and the average (20 ms is below the 33 ms of the 1,250-bot days). The cause is among
  what it turned off or capped: the bot economy, bot souls, CoA World, CoA Live, bot chat, the smaller stock, or
  the rebuild cap. They come back one at a time, the economy first.
- From 20:00 the median worst per minute rose from about 27 ms to about 220 ms and stayed there, and all six 2 s
  freezes are after 20:00. Something changed then (a zone move, a dungeon, more bots near the player); still a
  tenth of E5's level. Not yet explained.
- The monitor night did not happen: the by-hand patch night at 1:11 pm on 29 Nov brought the baseline forward and
  turned the monitor off. Its morning table (no player) was emptied by the restart; patch night keeps a copy now.

## Suspects, most likely first (none proven)

1. Bot rebuilds and refreshes with no per-tick cap (about 70 ms each by the author's note). Capped 30 Nov.
2. Bot auction visits: whole-house scans twice a visit, two visits a tick. Off 30 Nov.
3. Teleport spot lookups and the levelling filter.
4. Bot souls. Off 30 Nov.
5. The economy's auction house bot at 12,000 items (unlikely: clean mornings).

Ruled out as the cause of the freezes: CoA Live, the CoA World systems, the bot manager's timing.

## Next step (30 Nov; replaced by the 4 Dec one below)

- Baseline clearly better: features come back in halves (economy first), cap stays at 1; a night with the cap at
  0 at the end shows what the cap alone did.
- Freezes gone, average still high: bring the economy back first and watch the average.
- No better: `CoaWorld.AiBudgetMs` at about 40, with `DpsTargetCache` and `TrainerDedup` in the same night, then
  review the parts not yet read: the CoA bot module, the core's own .95 to .114 changes, mod-dungeon-clear.

## 4 Dec: did build 82 raise the average tick? (read of Timing.log to 4 Dec, 3 am)

**Short answer: no. The 21 ms on 29 Nov was a measuring mistake.** From 2:50 pm to 7:56 pm on 29 Nov a player was
online but the bots were not doing anything: the tick sat at 4 ms (the empty-server level) and the console log went
almost silent, then filled with bot logins at 7:56 pm (a reading: the log has no times, it was lined up with
Timing.log). Those five quiet hours pulled the evening's average down to 21 ms. Counting only minutes with bots
awake, build 77 ran at the same speed as builds 82 and 83:

| Period (player online, bots awake) | Build | Minutes | Average tick | 2 s+ freeze minutes | Worst |
|---|---|---|---|---|---|
| 29 Nov 1:20 to 2:50 pm | 77 | 84 | 42 ms | 4.8% | 2.9 s |
| 29 Nov 7:56 pm to midnight | 77 | 216 | 37 ms | 2.8% | 2.8 s |
| 30 Nov evening | 82 | 124 | 36 ms | 0.8% | 2.4 s |
| 1 Dec | 83 | 466 | 41 ms | 3.9% | 3.0 s |
| 2 Dec (economy on; 1 to 3 players) | 83 | 323 | 41 ms | 5.3% | 3.4 s |
| 3 Dec, whole day | 84/86 | 271 | 44 ms (afternoon 43 to 52, evening 35) | 4.8% (evening alone 6 of 48) | 2.7 s |
| 29 Nov 2:50 to 7:56 pm (bots asleep) | 77 | 306 | 4.5 ms | 0.3% | 2.4 s |

Two earlier conclusions change. The baseline did not bring the average to 20 ms: it brought it from 54 ms (E5) to
about 38 ms, which is inside its own prediction (33 to 40 ms). It did cut the freezes, from 17% to about 3%. Nothing
since has made either clearly worse.

**What went live 29 Nov to 1 Dec.** Settings: none between the 1:11 pm patch night on 29 Nov and 30 Nov (the
baseline and the rebuild cap, #314 and #315, were already live on 29 Nov); 1 Dec added three loot-announcement
chances, the dungeon XP raise and racial changes. SQL: one file for 30 Nov (187, Flamestrike), one for 1 Dec (188).
Builds: 82 added the talent code (about 1,860 lines in patch 55) and the extra-cards loader; 83 added Elune's Veil,
bot enchant queue, bot potion and parry copies. Core and bot module: the same commits in builds 77, 82 and 83, so no
upstream release went live and no upgrade review is needed for this question.

**Code read, ranked by how often it runs** (a reading, not measured): in build 82 the per-hit hooks (Rend and
Rupture, Flare Strike, Fanaticism, Single-Minded Fury, Pack Leader) and the per-cast hooks (Shuriken Toss,
Heavyweight) each leave on their first or second check unless the spell or talent matches; the new loaders run once at
start-up. No grid searches, timers or per-tick work were added. In build 83, Elune's Veil runs on every update of every
night elf, bots included, and reads its setting each time; that read was already there in build 77 and costs
microseconds.

| Suspect | For | Against | Test |
|---|---|---|---|
| Bots awake near the player (the main load) | 4 ms with bots asleep, 37 to 44 ms awake, same build | not a cause by itself: 1,250 bots ran at 33 ms before 19 Nov | bring the features still off back in halves (below) and watch the average |
| Bot economy (freezes) | 5.3% on 2 Dec against 3.9% the day before | one night, 1 to 3 players, within noise; average unchanged | none: switched off for good on 4 Dec (#405) |
| Build 82/83 code | it was the obvious change | no step in the table; code adds nothing per tick | none needed; `Racials.Ambush = 0` would test Elune's Veil if new evidence points there |

Ruled out: build 82 and 83 as the cause of the higher average or of the freezes.

## Next step, already chosen (4 Dec)

- From now on every evening is read only over minutes with bots awake (average tick above about 10 ms), and the
  number of players is shown next to it.
- Changed the same morning: James turned the bot economy off for good ("I prefer having no economy to constant
  gameplay interruptions from lag", #405), because the freezes with it on were noticeable in play. So the economy
  is not tested again; the next evening with it off is the new baseline. Then bring back the first half of what is
  still off: the CoA World systems and CoA Live (both cleared of the freezes in E3 and E5). Prediction:
  freezes stay at or below 5% and the average stays at or below about 45 ms. Above that, that half holds the cause
  and is split. Then the second half: souls, AI chat and the 12,000 stock.

## 5 Dec: the steady spikes follow the level bracket pass (Timing.log and Server.log, 1 to 5 Dec)

James: 2 s spikes about every hour and 1 s spikes every few minutes. Read over minutes with a player on and bots
awake (average above 10 ms), the first 30 minutes after the first player arrives counted apart as the login stretch.

| | Minutes | 1 s+ ticks | 2 s+ ticks |
|---|---|---|---|
| Login stretch (first 30 min) | 410 | | 64 (16%) |
| After it | 1,357 | 97 (7%) | 20 (1.5%) |

- **A 5-minute beat from server start.** Of the 97 steady 1 s+ ticks, 65 fall in the minute of a 5-minute mark of
  uptime (20% expected by chance); of the 26 at 1.8 s or more, 21. Clock minutes show no pattern, so the timer counts
  from start, not from the hour.
- **What runs then:** SQUID's level brackets (`AiPlayerbot.LevelBrackets.Enabled = 1`, `CheckFrequency = 300`,
  `FlaggedProcessLimit = 5`, `FreshStart = 1`; `RandomBotLevelMgr`). The pass only counts bots and queues those in
  over-full brackets (level 60 holds about 50% of bots against 35% wanted). A separate step every 15 s
  (`CheckFlaggedFrequency`) rebuilds up to 5 queued bots in one tick with `PlayerbotFactory::Randomize`, mostly from
  level 1. With a short queue they all go in the first step after the pass, so the rebuilds land on the 5-minute beat. Server.log shows "Wildcard starting abilities" and runs of 10
  or more "Wildcard level roll" lines for one bot in the same minutes as the spikes (5 Dec 21:43, 21:53, 22:08, 22:13,
  22:23): one rebuild of a Wildcard Hero is about 1 s on the world thread. `CoaLive.HeavyRefreshPerTick` (#314) caps
  another path; this one is capped only by `FlaggedProcessLimit`. SQUID turned brackets on by default on 18 Sep (commit c89c6714), so
  most likely they arrived with the 19 Nov update (not checked against 2.9.4).
- **Hourly:** no separate hourly beat in Timing.log, which sees only about a third of each minute. Not ruled out.
- The login stretch is the bot login problem above; the same rebuild lines fill those minutes too.
- Also seen, not a cause: `RandomBotPrintStatsInterval = 300` prints bot stats on the same beat; its loop is cheap.

**Test (James chose hourly over off, 5 Dec):** `AiPlayerbot.LevelBrackets.CheckFrequency = 3600`, and
`FlaggedProcessLimit = 1` so the queued rebuilds go one per 15 s step instead of up to 5 in one tick. Prediction: over
minutes after the login stretch, 1 s+ ticks fall from 7% to 3% or less and no longer gather on the 5-minute marks;
after each hourly pass, spikes of about 1 s (one rebuild each) 15 s apart until the queue is empty, none above
about 1.5 s. If they do not fall, brackets are not the cause, and the
next step is `LevelBrackets.Enabled = 0` for one evening or the spike-only Timing.log (Phase 1 of the campaign skill).

## 8 Dec: result of the bracket test (#436, live from the 7 Dec 3:30 am patch night)

Patch night logged both settings as set (`CheckFrequency = 3600`, `FlaggedProcessLimit = 1`). Read as on 5 Dec: minutes
with a player on and bots awake, the first 30 minutes after the first player counted apart.

| Period | Steady minutes | 1 s+ | 2 s+ | Average tick | Players |
|---|---|---|---|---|---|
| 1 to 7 Dec, before | 2,287 | 147 (6.4%) | 38 (1.7%) | 43 ms | mostly 1, some 2 to 3 |
| 7 Dec, test day | 462 | 11 (2.4%) | 4 (0.9%) | 41 ms | 1 (352 min), 2 (102), 3 (8) |

- **Prediction met on its two counts.** 1 s+ minutes fell from 6.4% to 2.4% (prediction: 3% or less), and they no
  longer gather on the 5-minute marks of uptime: 2 of 11 on a mark, against 100 of 147 before.
- **Not met: the worst ticks.** The prediction said none above about 1.5 s; the day had 4.6 s (15:29), 3.3 s (16:44
  and 17:04) and 2.3 s (22:36). None of them has a bot rebuild ("Wildcard starting abilities", roll runs) in its
  minute of the console log, so they are not the brackets. What those minutes do have: bursts of "Wrong area flag"
  (up to 493 lines in the 4.6 s minute, bots in places their map data does not know) and many bots joining and leaving
  groups with content scaling re-sending their view of the world. A reading, not a cause.
- One day, mostly one player: a small sample. Kept as is; the brackets settings stay.
- Login stretch: 67 minutes, 7 with a 2 s+ tick (85 of 515 before), too few to compare.

**Next:** the monitor day (#437). Its table times every slow bot action, not only rebuilds, so it also covers the
large ticks above.

## 10 Dec: what the monitor day showed (#437, 9 Dec; table in `Logs\perf\bot-performance-2026-12-10_0400.log`)

Bad news first: the monitor day was the laggiest day since the brackets change, and its table did not time the
rebuild steps it was meant to time.

| Period | Steady minutes | 1 s+ | 2 s+ | Average tick |
|---|---|---|---|---|
| 8 Dec, no change | ~460 | 3.1% | 0.7% | 43 ms |
| 9 Dec, monitor on, build 93 | 110 | 17.3% (19) | 2.7% (3) | 173 ms |

- **The average tick quadrupled.** Each Timing.log record now covers more than 60 s (500 ticks at 173 ms), so records
  repeat. Two things arrived the same night: the monitor (`PerfMonEnabled = 1`) and build 93. 10 Dec runs with the
  monitor off and build 93 kept, which separates them.
- **No rebuild rows.** The copy was cut off mid bot-engine section (5 s after `playerbots pmon`, while the world was
  still writing), so no `PlayerbotFactory_*` row reached the file. #487 fixes the copy. The ready-made build pool (#490)
  writes its own step times to `Rebuilds.log` instead.
- **Slow bot actions it did catch** (maximum of one call): `coa buff` 2,556 ms (once in 59,555 calls; the average is
  small), `invite guild` 675 ms, `random bot update` 556 ms (average 157 ms over 47 calls). `coa buff` at 2.6 s is
  the size of the unexplained 2 to 4.6 s ticks of 7 Dec and is the next lead: it walks every known buff and stance
  against every nearby group member.

**Next:** read 10 Dec (monitor off). If the average is back near 43 ms, the monitor caused it and build 93 is clear;
if not, build 93 is the suspect. Then find what made one `coa buff` call take 2.6 s.
