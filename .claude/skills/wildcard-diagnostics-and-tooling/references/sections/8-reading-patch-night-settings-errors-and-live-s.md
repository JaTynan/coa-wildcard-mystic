## 8. Reading patch night, settings, errors, and live status
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Patch night** (`patch_night_summary.py`; tested on synthetic data only). Runs are bracketed by
`---- patch night started ----` (or the Start-Server / Rebuild-bots variants) and
`---- patch night finished ----`; the line before the end is the outcome at `[OK]` or `[FAIL]`
(literal strings from `PatchNight.ps1`). Flags the script raises: `FELL BACK TO OFFICIAL`, `LONG DOWNTIME`
(over 300 s, from the "over 5 minutes" line above), `NO FINISHED LINE`, `BAD SETTING VALUE(S)`,
`INSTALL NOT CONFIRMED`. What counts as healthy or wrong: `docs/agents/context/patch-night.md` (DOCTRINE). No log lines at
the scheduled time means the task did not run (it runs only while James is signed in). Operating patch night:
`wildcard-run-and-operate`.

**Settings report** (`server-settings\settings-report.txt`): look for the `Unknown, in neither the .dist nor the
server program` count and `Values it could not use` (should be 0). The context pack's rule is "0 unknown"
(DOCTRINE), but `wildcard-settings-and-flags` predicts from the code that about 28 working settings can
never pass it, and the refinement `5978ee4` is not on `main` (UNVERIFIED on the VM). **Proposed practice (not yet
adopted by James):** compare the unknown list with the previous run's and flag only NEW names. Settings on
defaults are normal; only a change in their number matters (`patch-night.md`). Home: `wildcard-settings-and-flags`.

**Errors.log** (`errors_log_groups.py`): this start only, no timestamps, tens of thousands of standing
data-check lines. Do not read it top to bottom. Keep yesterday's copy and run `--baseline` to see new kinds;
`patch-night.md` treats "a new kind of line since the last start" as something wrong.

**Server.log**: this start only. Line 1 is the banner with the core revision; `World Initialized In` means the
world is up (patch night's own check). It also holds the timing lines, without timestamps:
`timing_summary.py Server.log` works.

**Live status, without touching the console:** the sign-up service answers `GET /api/status` (JSON: `login`,
`world`, `players`, `characters`, `uptime`, `server` build, cached 30 s; `signup/WildcardStatus.py`). On `main`
(PR #231) its console window is a status board refreshed every 30 s. Both get players and uptime by sending the
read-only `server info` through the manager's `ra-once`. Any other console command is a GM command: hard stop 1
in `docs/agents/context/change-risk.md` (DOCTRINE). Home for these services: `wildcard-client-and-web`.
