## Provenance and maintenance
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the repository at PR #232's head `fcfee51` (which sits on `62a26e4`, #230; `origin/main`
is `d3e030f`, #231, one merge ahead, adding `signup/WildcardConsole.py`), the pinned core `c3f2fd4b2395`, SQUID playerbots v3.0 (`4ef5ed9e`), the manager
source at `10cfdcf5`, and a read-only copy of the server's `Core\Logs` taken at 16:33 that day.
Not seen that day: `patch-night.log`, `settings-report.txt`, `Core\Crashes`, the live config files, the VM's
Python version, the DBC folder. Statements about those come from the code that writes them.

Re-check when something may have drifted (run from the repo root unless a path says otherwise):

```
# Scripts still work
python3 -I -B .claude/skills/wildcard-diagnostics-and-tooling/scripts/selftest.py
# Timing settings unchanged
grep -nE "RecordUpdateTimeDiffInterval|MinRecordUpdateTimeDiff|Appender.Timing|Logger.time.update" server-settings/server-settings.txt
# Logging settings (async, quiet categories)
grep -nE "Log.Async.Enable|Logger.coa|Logger.module.coa_challenges" server-settings/server-settings.txt
# Bots are logged out when nobody is on (what "nobody online" means)
grep -n "DisabledWithoutRealPlayer" server-settings/server-settings.txt
# Counter list, interval, retention
grep -nE "typeperf|'-si'|AddDays\(-14\)|Processor\(\*\)" patch-night/PatchNight.ps1
# Slow-log threshold and path
cat sql/enchants/095-slow-query-log.sql
# Run marker lines and the downtime line
grep -nE "^Log '----|patch night finished|Downtime:" patch-night/PatchNight.ps1
# Console log rotation, and the once-only console history
grep -n -A 12 "function RotateConsoleLogs" patch-night/PatchNight.ps1
grep -n -A 6 "function SaveConsoleHistory" patch-night/PatchNight.ps1
# Thresholds in the docs
cat docs/performance.md
git show origin/main:docs/agents/context/patch-night.md | grep -nE "Downtime|5 minutes"
# Bot count and map threads
grep -nE "MinRandomBots|MaxRandomBots|MapUpdate.Threads" server-settings/server-settings.txt
# Pinned core revision
python3 -I scripts/resolve_release.py latest
# Enchant tool arguments
sed -n 1,22p enchants/enchant_audit.py; sed -n 1,12p enchants/export_spell_data.py; grep -n "add_argument" scripts/legendary_history.py
```

In a clone of the core (after a core update), the timing line text:
`grep -n 'LOG_INFO("time.update"' src/server/game/Time/UpdateTime.cpp; grep -n "AVG_DIFF_COUNT" src/server/game/Time/UpdateTime.h`.
In a clone of the manager, that the panel still reads `server info`: `grep -nE "ticks_per_sec|strip_prefix" crates/coa-core/src/ra.rs`.
In a clone of SQUID playerbots, the SmartScale defaults: `grep -n "SmartScale" conf/playerbots.conf.dist`.
On the VM: run each script and read its first two lines (lines read, lines skipped).

When a format changes: fix the parser, add the new shape to `samples/make_synthetic_samples.py`, regenerate,
update `selftest.py`, and add a dated reference run beside `references/reference-run-2026-11-22.md` rather than
overwriting it.
