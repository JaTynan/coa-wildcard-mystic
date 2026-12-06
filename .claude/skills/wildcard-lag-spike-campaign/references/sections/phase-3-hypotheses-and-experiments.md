## Phase 3: hypotheses and experiments
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


The menu, with mechanism (verified file and function), predictions, experiments, fix options and what must be
shown before a fix is adopted: `references/hypotheses.md`. Order of work as of 2026-11-22 (every row is a
change: classify first, James merges):

| Step | Experiment | One-line prediction to write down | If confirmed | If refuted |
|---|---|---|---|---|
| 1 | **E1**: `AiPlayerbot.RandomBotUpdateInterval = 30` for one evening | steady-state beat moves from 20.03 s to 30.0-30.2 s (about 15 s during the login ramp, while under 90% of the bots are online); long ticks per hour fall by about a third | the bot manager's cycle is the place (H1): step 2 | beat still 20 s **with the live value confirmed as 30**: step 3 |
| 2 | **E2**: interval back to 20, `AiPlayerbot.RandomBotsPerInterval = 20` | beat stays 20 s; median of window maxima falls from about 1,200 ms towards a third | cost is per bot processed: tune batch size (fix a), then E3 to find which work | cost is fixed per cycle: Phase 5 instrumentation, case file |
| 3 | `AiPlayerbot.CoaLive.Enable = 0` for one evening | 20 s beat and long ticks gone | H2: decide with James whether to keep the feature off, report upstream | neither H1 nor H2: Phase 5 |
| 4 | Official-server evening (James only: hard stop 5) | same beat on the manager's own build | upstream: report it; settings-level mitigation | ours: bisect the switches (procedure in hypotheses.md) |
| any time | bots 750 -> 500 (**not** a standard change: the comment states no range; score it) | median and p95 fall about in proportion; beat unchanged | load lever for H5, independent of the long ticks | - |

**Before calling E1 refuted**, confirm the value was live that evening: on the VM
`findstr /B AiPlayerbot.RandomBotUpdateInterval "C:\Games\CoA Server\Core\configs\modules\playerbots.conf"` must
print 30, `settings-report.txt` must not list the name as unknown, and the server must have restarted after the
merge. Run `cycle` with `--from` set at least 25 minutes after the first login, so the 15-second ramp cycle is
not in the range.

All three settings in steps 1-3 are SQUID's, exist in its `playerbots.conf.dist` at the pinned commit, and are not
yet in `server-settings.txt`; adding a line follows the checklist in wildcard-settings-and-flags (the settings
check reports unknown names). Undo is not "delete the line": the config file on the VM keeps the last value
written until something writes the default back, so the undo PR must **set the default explicitly** (20, 60, 1).
