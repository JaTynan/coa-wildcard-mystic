# Incident: lag and freezes since the 19 Nov update

Status: OPEN. Last updated 29 Nov 2026, 1:30 pm. Owner: the lead session. Full review of the update:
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
| 29 Nov evening (brought forward a day: James ran patch night at 1:11 pm, all 31 settings confirmed applied) | Baseline: economy, souls, CoA World, CoA Live and bot chat off; stock 4,000; rebuilds and refreshes capped at 1 per tick (#314, #315) | cap: fewer 2 s+ freezes. Features off: average back towards 33 to 40 ms | read out Monday 7 am |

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

## Suspects, most likely first (none proven)

1. Bot rebuilds and refreshes with no per-tick cap (about 70 ms each by the author's note). Capped 30 Nov.
2. Bot auction visits: whole-house scans twice a visit, two visits a tick. Off 30 Nov.
3. Teleport spot lookups and the levelling filter.
4. Bot souls. Off 30 Nov.
5. The economy's auction house bot at 12,000 items (unlikely: clean mornings).

Ruled out as the cause of the freezes: CoA Live, the CoA World systems, the bot manager's timing.

## Next step, already chosen

- Baseline clearly better: features come back in halves (economy first), cap stays at 1; a night with the cap at
  0 at the end shows what the cap alone did.
- Freezes gone, average still high: bring the economy back first and watch the average.
- No better: `CoaWorld.AiBudgetMs` at about 40, with `DpsTargetCache` and `TrainerDedup` in the same night, then
  review the parts not yet read: the CoA bot module, the core's own .95 to .114 changes, mod-dungeon-clear.
