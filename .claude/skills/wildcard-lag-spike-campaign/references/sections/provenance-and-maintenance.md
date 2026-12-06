## Provenance and maintenance
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the repository checkout `fcfee51` (PR #232's head: `62a26e4`, the #230 merge, plus two
commits adding `.claude/agents/` and `docs/agents/`; `origin/main` is `d3e030f`, #231), the pinned upstream
sources (read, never built), and one day of the server's logs. Every 22 Nov number was recomputed with the
corrected `spike_gates.py` on 2026-11-22. Volatile facts and how to re-check them (run in the repository root):

```
# Pinned commits (core c3f2fd4b, SQUID v3.0 4ef5ed9e, Dungeon Clear 6efb59ea)
python3 -I scripts/resolve_release.py latest
# Ollama chat pin 906eb2a4
grep -n -A5 "mod-ollama-chat" .github/workflows/build-worldserver.yml
# Timing settings (60000 / 0) and the three logging lines
grep -nE "RecordUpdateTimeDiffInterval|MinRecordUpdateTimeDiff|Appender.Timing|Log.Async.Enable|Logger.coa|Logger.module.coa_challenges" server-settings/server-settings.txt
# Bot count 750 and its comment (still no range?), zone waking on, radius 300, BotActiveAlone = 5, bots logged out when nobody is on
grep -nE -B2 "MinRandomBots" server-settings/server-settings.txt
grep -nE "MaxRandomBots|BotActiveAlone|DisabledWithoutRealPlayer" server-settings/server-settings.txt
# E1-E3 settings still absent from the settings file (no output = absent)
grep -nE "RandomBotUpdateInterval|RandomBotsPerInterval|CoaLive.Enable|SmartScale|PerfMonEnabled" server-settings/server-settings.txt
# Counter list and 5 s sampling
grep -nE "typeperf|'-si'" patch-night/PatchNight.ps1
# Slow-query threshold 0.5 s
cat sql/enchants/095-slow-query-log.sql
# Merge times against the server start (what was live on a given day)
git log origin/main --first-parent --merges --format="%h %ad %s" --date=iso-local -6
# Hard stops and standard changes
git show origin/main:docs/agents/context/change-risk.md | sed -n 7,16p
# Lag investigator still NOT BUILT YET (Status column)
git show origin/main:docs/agents/README.md | grep -n "lag investigator"
# docs/performance.md still out of date (7 Nov 2026 when written)
git log -1 --format=%ad -- docs/performance.md
# The script still parses the logs ("Records: 0" means the line format changed)
python3 -I -B .claude/skills/wildcard-lag-spike-campaign/scripts/spike_gates.py sessions PATH/TO/Timing.log
```

The 20 s and 10 s cycle, the 500-tick table and every timer in the timer table: commands at the end of
`references/engine-and-timers.md` (re-run after every core or SQUID update: a new release can change any of them).

When an experiment gives a verdict: update the state-of-knowledge paragraph at the top (with the date), move the
hypothesis in `references/hypotheses.md`, and add a dated evidence file next to `evidence-2026-11-22.md` rather
than editing that one.
