# Work board

The lead session keeps this current. One line per stream: where it is, what happens next, and what (if anything)
is waiting on James. Order is priority order. Last updated 3 Dec 2026.

| # | Stream | State | Next step (lead session) | Waiting on James |
|---|---|---|---|---|
| 1 | Lag since the 19 Nov update | Readout of 3 Dec (player-online minutes, Timing.log): 2 s+ freezes 20% (28 Nov), 1.7% (29 Nov baseline), 0.8% (30 Nov, build 82, 2 h), 3.9% (1 Dec, build 83), 5.3% (2 Dec, bot economy back on). The worst freeze per evening fell from 4.4-6.9 s to 2.4-3.4 s. The average tick went back from 21 ms (29 Nov) to about 40 ms from 30 Nov, with no settings change: a suspect in builds 82-83 or more bots near the player. With no player online: 4 ms every morning. Incident file: `docs/incidents/2026-11-19-lag-after-update.md` | One more evening with the economy on to confirm the 5%; compare builds 82 and 83 for new per-tick work | Play as normal |
| 2 | VM crash 30 Nov (MySQL error 1450, whole VM at 100% CPU) | Cause unknown. Per-process performance counters are back on since 1 Dec | Read the counters if it recurs; 7 Dec optimisation review | Event Viewer, 30 Nov 1:05-1:12 pm (Resource-Exhaustion-Detector, ID 2004) when convenient |
| 3 | Wildcard rolls | #350 (synergy 62 / related 0 / tooltip 40) live 2 Dec; #351 (talent rank best of two) merged, in the build of 2 Dec night, live 3 Dec 3:30 am | After a day of play: talent split per 80 rolls against the prediction (27 tooltip-named, 25 linked, 7 tag, 21 none, 30 random); after 3 Dec: full-rank shares (3-rank about 56%) | Nothing |
| 4 | Ability and talent audit | 2,111 of 2,874 audited (#330). Paused for usage: batches 112-117 remain (112-114 restart from scratch) | Resume after the usage reset; then class-by-class review and grouped fixes (false spell-modifier links included, which also skew rolls) | In-game tests when a batch is ready |
| 5 | Player-reported issues | #343-#349 added by hand 1 Dec (no in-game pipeline yet) | `ability-auditor` on them after the usage reset | Nothing |
| 6 | Small agreed changes | #352 permanent Mystic Altar in Stormwind and Orgrimmar; #341 item 1 (enchant reveal favours the build 33% to 60%, a small patch) | #352: SQL once positions arrive. #341 item 1: patch after the roll changes settle | `.gps` at the two altar spots |
| 7 | Balance pass | Reviewer in use (racials, roll changes). Class-by-class pass waits for the audit | Outlier list after stream 4 | Decisions on outliers |
| 8 | Website | Build tools merged (#312), not independently checked | `work-verifier` on #312 after the usage reset | Nothing |

Parked ideas (after stability and core abilities): #339 dungeon heirlooms, #340 prestige essence, #341 items 2-3
(dungeon enchant farming, auction house scroll share), #342 level 70.

Rules for this board: lag keeps first call on any night's test slot. Balance never runs ahead of the audit: a
number is not tuned before it is known to work. One decision at a time goes to James, the most blocking first.
