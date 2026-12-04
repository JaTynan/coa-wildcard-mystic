---
name: wildcard-diagnostics-and-tooling
description: How to MEASURE the Wildcard server instead of eyeballing it. Inventory of every diagnostic file on the VM (Timing.log, Logs/perf Windows counter CSVs, mysql-slow.log, console-history.txt, patch-night.log, settings-report.txt, Server.log, Errors.log, console logs, squidbot run logs), exact line formats, what each number means, and how the manager's World speed panel relates to Timing.log. Ships tested Python parsers (timing_summary, perf_csv_summary, slow_query_summary, patch_night_summary, errors_log_groups) and a reference run on the logs of 22 Nov 2026. Load when asked "how laggy is it, in numbers", "compare before and after", "what does this log line mean", "summarise last night's patch-night log", "which queries are slow", to record numbers in docs/performance.md, or to propose a new instrument. This skill reads and measures only. For WHY the server lags or what to try next, load wildcard-lag-spike-campaign first; for a fault that is not slowness, wildcard-debugging-playbook.
---


# Wildcard diagnostics and tooling

Use this skill to turn "it feels laggy" into numbers, and to compare two numbers honestly.

Status words used here: DOCTRINE (written in README, CHANGES.md or docs on `main`, including `docs/agents/` since PR #232 merged on 22 Nov 2026), PRACTICE, NOT BUILT YET, Proposed practice (not yet adopted by James), UNVERIFIED, OPEN.
`docs/agents/*` (hard stops, "healthy or wrong" for patch night) is cited below; it came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and is on `main`: what rests on it is **DOCTRINE**.

Terms used here, defined once:
- **Pass** (the repo also says "tick" or "update"): one trip round the world server's main loop. Its length in
  milliseconds is the **update time** or **diff**.
- **Window**: the last 500 passes, the only history the server keeps of its own speed.
- **p95 / p99**: the value 95% / 99% of passes were faster than. The manager calls p95 "95% under".
- **Spike**: one pass far longer than the rest. Players feel spikes, not averages.
- **VM**: the Windows 11 machine the server runs on. Server folder `C:\Games\CoA Server`.
- Any other term: `.claude/skills/azerothcore-coa-reference/references/glossary.md`.

## 1. Start here (five minutes)
**Where the logs are.** On the game VM, in `Core\Logs` under the server folder: `C:\Games\CoA Server\Core\Logs`
(the folder a chat session linked to the VM connects to). `patch-night.log` and `settings-report.txt` are in
`patch-night\` and `server-settings\` under the same server folder (section 4 lists every file).

**Where the scripts run.** They need Python 3.8 or newer and nothing else. Pick one of two ways:

- **A. On the VM, against the live files** (read-only, safe while the server runs). Python is the manager's own:
  `"C:\Games\CoA Server\Runtime\python\python.exe"`. The skill folder must be on the VM first:
  - once this skill is merged to `main`, patch night's download of `main` holds it, under
    `C:\Games\CoA Server\patch-night\work\repo\` in the one folder that is there (its name is UNVERIFIED on the
    VM: `dir "C:\Games\CoA Server\patch-night\work\repo"`); then `.claude\skills\wildcard-diagnostics-and-tooling\scripts`;
  - until then (the skills are not on `main` as of 2026-11-22), copy this skill's `scripts` folder to any folder
    on the VM outside the server folder, for example `C:\Temp\wildcard-diag\scripts`. Copying a read-only tool
    changes nothing the server uses.
- **B. From a session that has the logs staged** (a copy of `Core\Logs` attached to the session, or copied to
  another machine: section 3). Run from the repository root with `python3 -I -B` and give the path of the copy.

1. Get the shape of the day. On the VM (way A), with `SCRIPTS` standing for the scripts folder:
   ```
   cd /d "SCRIPTS"
   "C:\Games\CoA Server\Runtime\python\python.exe" -I -B timing_summary.py "C:\Games\CoA Server\Core\Logs\Timing.log"
   ```
   On staged copies (way B), with `LOGS` standing for the folder of the copy:
   ```
   python3 -I -B .claude/skills/wildcard-diagnostics-and-tooling/scripts/timing_summary.py LOGS/Timing.log
   ```
2. If there are spikes, ask what moved with them (way A shown; way B is the same two scripts with `LOGS/...`):
   ```
   "C:\Games\CoA Server\Runtime\python\python.exe" -I -B perf_csv_summary.py "C:\Games\CoA Server\Core\Logs\perf" --timing "C:\Games\CoA Server\Core\Logs\Timing.log" --spike-ms 1000 --min-players 1 --detail 3
   "C:\Games\CoA Server\Runtime\python\python.exe" -I -B slow_query_summary.py "C:\Games\CoA Server\Core\Logs\mysql-slow.log" --utc-offset-hours 11 --by-hour
   ```
3. Compare what you see with `references/reference-run-2026-11-22.md` (the same commands on a known day).
4. For what the numbers mean for the lag spikes and what to try next: `wildcard-lag-spike-campaign`.
5. Before you change anything to "fix" what you found, go to section 9 (measuring discipline). Any change to how
   the server behaves: **classify with wildcard-change-control first**; James merges.

These scripts only read. Nothing in this skill changes the server. Way A was written from the scripts and paths
in the repository and has not been executed on the VM as of 2026-11-22; way B is how every script was tested.

## When NOT to use this skill
| You want to | Use instead |
|---|---|
| Work the lag spikes step by step (hypotheses, gates, what to try next) | `wildcard-lag-spike-campaign` |
| Design an experiment, judge evidence, or decide whether a result is real | `wildcard-analysis-and-method` |
| The lag pass/fail numbers (the proposed exit metric) | `wildcard-lag-spike-campaign`, Phase 1 step 5 (its single home) |
| Decide what else counts as "good enough", or add a check or test | `wildcard-validation-and-qa` |
| Go from a symptom ("server will not start", "patch night failed") to a cause | `wildcard-debugging-playbook` |
| Know what was already tried and what it showed | `wildcard-failure-archaeology` |
| Run, stop, restart or roll back anything; what patch night does step by step | `wildcard-run-and-operate` |
| Change a setting, including the diagnostic ones | `wildcard-settings-and-flags`, after `wildcard-change-control` |
| Understand the world loop, map threads or bots in the core | `azerothcore-coa-reference` |
| Fix or test a Mystic Enchant | `ascension-restoration` |
| Record results in a doc or PR | `wildcard-docs-and-publishing` |

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [2. The scripts](references/sections/2-the-scripts.md) | Python 3.8+, standard library only, pathlib paths (Windows and Linux). |
| [3. Where the files are, and getting them](references/sections/3-where-the-files-are-and-getting-them.md) | The files live on the VM. |
| [4. Inventory of diagnostic sources](references/sections/4-inventory-of-diagnostic-sources.md) | "Cost" is the cost of leaving it on. |
| [5. Reading pass times: Timing.log and the World speed panel](references/sections/5-reading-pass-times-timing-log-and-the-world-sp.md) | 2026-11-22 14:49:03 Update time diff: 59ms with 1 players online <- the latest single pass; |
| [6. Reading the Windows counters](references/sections/6-reading-the-windows-counters.md) | No adopted threshold for any counter - propose via wildcard-validation-and-qa. |
| [7. Reading the slow query log](references/sections/7-reading-the-slow-query-log.md) | slow_query_summary.py groups statements by shape (values replaced by ? ). Read the columns like this: |
| [8. Reading patch night, settings, errors, and live status](references/sections/8-reading-patch-night-settings-errors-and-live-s.md) | ---- patch night started ---- (or the Start-Server / Rebuild-bots variants) and |
| [9. Measuring discipline](references/sections/9-measuring-discipline.md) | The full method (evidence bar, predicting numbers before running, trying to refute your own result) is in |
| [10. Enchant tooling](references/sections/10-enchant-tooling.md) | These measure the Mystic Enchant data, not server speed. |
| [11. What cannot be measured yet](references/sections/11-what-cannot-be-measured-yet.md) | Not recorded today: when within a minute a spike happened; |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from the repository at PR #232's head fcfee51 (which sits on 62a26e4, #230; |
