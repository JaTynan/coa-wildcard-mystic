## 11. What cannot be measured yet
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Not recorded today: when within a minute a spike happened; which part of the pass was slow; per-map pass time;
per-bot cost; how many bots were awake; packet counts; database queue depth or statements per second; which
thread was busy; host-level pressure over time. `references/gaps-and-candidate-instruments.md` lists each gap
and six candidate instruments checked against the pinned sources (read it when the logs cannot answer your
question and you are about to propose a new measurement). Three of them exist in the code already and are
simply off: a shorter record interval, the core's `Metric.*` timers (per part of the pass and per map; needs an
InfluxDB server), and SQUID's `playerbots pmon` performance monitor. All are design proposals (NOT BUILT YET,
need James's OK), and each changes the server: **classify with wildcard-change-control first** (none is a
standard change: the settings' comments state no range).
