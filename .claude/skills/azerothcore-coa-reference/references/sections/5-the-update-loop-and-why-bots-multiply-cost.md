## 5. The update loop and why bots multiply cost
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


```
world thread:  loop { diff = ms since last pass
                      packets of every session
                      MapMgr::Update -> each map on a worker thread (MapUpdate.Threads = 6 here) -> WAIT for all
                      battlegrounds, LFG, database callbacks, console commands, module world scripts }
map thread:    Map::Update -> every Player::Update (OnPlayerUpdate, bot AI), creatures, spells, auras
```

- **tick** = one pass; **diff** = how long the last one took. A long diff is the lag players feel.
- One map, one thread. A continent full of bots is one busy thread no matter how many cores exist
  (`docs/performance.md`).
- The tick waits for the slowest map, so one slow hook stalls every map.
- Hooks on different maps run at the same time on different threads: shared `static` state in a patch needs a lock
  (`47-leaderboards.ps1` uses a `std::mutex`) or must live on the `Player`.
- A synchronous database query (`CharacterDatabase.Query`, `WorldDatabase.Query`) blocks its thread until MySQL
  answers. Our patches query at start-up, login or rare events, and write with the queued `Execute`.
- A SQUID bot is a `Player`. With 750 bots and a median tick of 36 ms (`server-settings.txt:506`), one
  `OnPlayerUpdate` script is called about 21,000 times a second. Sleeping bots still take a basic update.

This is why the risk matrix scores "every tick, every packet, or for all 750 bots" highest for likelihood
(`docs/agents/context/change-risk.md`, L3).
