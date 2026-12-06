## Recipe 4. Tick capacity and throughput
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Use when** choosing a bot count, map threads, wake rules or view distance.

**The sums**
- Saturated loop: ticks per second x average ms is about 1,000. Then ticks/s is only 1000 / average and adds
  nothing. An idle server spins at about 250 ticks/s (`docs/performance.md`).
- Cost per bot: average ms / bots. Compare setups by this, not by raw ms.
- Threads: if N threads took a tick from A ms to B ms, the share that did not speed up is
  `(B/A - 1/N) / (1 - 1/N)`. Above about half, more threads or cores buy little.
- Awake bots: every bot in a player's zone stays awake (`AiPlayerbot.BotActiveAloneForceWhenInZone = 1`), so
  awake bots grow with the number of zones players stand in, up to the total bot count.

**Worked example (the 7 Nov table, `docs/performance.md`).**

| Setup | Ticks/s x avg | Per bot | Reading |
|---|---|---|---|
| 1,000 bots, 1 map thread | 33 x 30 = 990 | 30 microseconds | Saturated: one core busy, seven idle |
| 1,000 bots, 4 map threads | 50 x 20 = 1,000 | 20 | 1.5x faster, not 4x: 56% of the tick did not speed up |
| 1,500 bots, 4 map threads | 26 x 38 = 988 | 25 | 1.5x the bots cost 1.9x the time |
| 1,250 bots, 4 map threads | 30 x 33 = 990 | 26 | |

The 56% is the doc's own conclusion in numbers: "one busy thread per map" limits the server, because most bots
are on the two continents and each map is updated by one thread. The 1,250 decision compared tails, not
averages: the 95% figures were 64 and 66 ms, but the peak was 112 against 301 ms, "a third as large" (112 / 301
= 0.37). Worst case in the doc: 10 zones x 200 bots is about 2,000 awake, more than this CPU carries.
**Limits** (state them when you cite the table): one sample per setup and no record of players online, so it
gives direction only. 1,250 became 1,000 on 9 Nov (ff00757) and 750 on 21 Nov (6a3e017).
