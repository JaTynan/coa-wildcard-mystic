## Provenance and maintenance
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the repository checkout `fcfee51` (PR #232's head: `62a26e4`, the #230 merge, plus two
commits adding `.claude/agents/` and `docs/agents/`; `origin/main` is `d3e030f`, #231) and its full history. Live
numbers are quoted from the repo; the first day of instrument readings (22 Nov) is in `wildcard-lag-spike-campaign`. Re-verify before relying on anything
that drifts (run from the repository root):

```
cat docs/performance.md                                   # the table and thresholds
grep -nE "RandomBots|BotActiveAlone|MapUpdate.Threads|Visibility.Distance|Log.Async|Logger.coa" server-settings/server-settings.txt
grep -nE "CardDrop|Rate.XP|Rate.Rest|PriceMultiplier|KillXPPercent" server-settings/server-settings.txt
cat docs/agents/context/change-risk.md                    # L1-L6, I1-I4, bands, paths (on `main` since PR #232 merged on 22 Nov:
                                                          # git show origin/main:docs/agents/context/change-risk.md)
cat .claude/agents/patch-reviewer.md docs/agents/README.md
ls docs/agents/cases; tail -3 docs/agents/fable-ledger.md # still no cases, no ledger rows?
cut -d, -f4 enchants/legendary-history.csv | sort | uniq -c | sort -rn | head -4   # untested counts (rough)
git show -s --format='%h %ad %s%n%b' --date=short HASH  # any commit cited here
git log origin/main --merges --ancestry-path HASH..origin/main --format='%h %s' | tail -1   # its PR
git log origin/xp-kill-rate -1 --format='%h %ad %s' --date=short        # unmerged idea branches
git log origin/perf-visibility-react -1 --format='%h %ad %s' --date=short
git log origin/main --first-parent --merges --format=%ad --date=short | sort | uniq -c | sort -rn | head -3
python3 -I .claude/skills/wildcard-analysis-and-method/scripts/wcalc.py jump   # the calculator still runs
```

Maintenance rules: add a worked example only with a commit or file to cite; when an open case here closes (the
lag spikes, the frozen bots near players, kill XP), update its row and say what closed it; when James adopts a
proposed practice, move it to the doctrine table and name the file where he wrote it down.
