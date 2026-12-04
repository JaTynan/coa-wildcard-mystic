## Provenance and maintenance

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the repository alone, at `origin/main` = `d3e030f` (710 commits, 205 merged pull
requests), with all remote branches and `wcme-server-*` tags. The reading covered: every commit subject on every
branch (515 non-merge commits) and the bodies of all of them; `README.md`, `CHANGES.md`, `docs/*.md`,
`docs/agents/**` (then on PR #232's branch; merged on 22 Nov 2026, so DOCTRINE), `enchants/*.csv` headers and both notes headers, comments
in `server-settings/server-settings.txt`, `patch-night/PatchNight.ps1`,
`server-settings/Apply-ServerSettings.ps1`, the build workflow and `sql/enchants/09x-*.sql`.

Not used, and therefore not verified here: the server VM (logs, live config, installed build), GitHub pull
request and issue pages (descriptions, open or closed state), any in-game test.

`scripts/chronicle_scan.py` was run against this repository on 2026-11-22 (`pr`, `fixes`, `branches`). It only
reads git history.

Re-verify the things that drift:

```bash
# Is main still where this was written? New commits since then are not in the chronicle.
git rev-parse --short origin/main                       # d3e030f on 2026-11-22
git log --oneline d3e030f..origin/main | wc -l

# Unmerged branches, and commits pushed after a merge (section 2 of the unmerged file)
python3 -I .claude/skills/wildcard-failure-archaeology/scripts/chronicle_scan.py branches

# The four lost changes: each prints 0 or nothing while still missing from main
git show origin/main:server-settings/server-settings.txt | grep -c 'Manastorm.ExperienceRate'
git grep -n 'ShareRange' origin/main -- patches
git grep -n 'prestige/i' origin/main -- launcher
git merge-base --is-ancestor 5978ee4 origin/main && echo "settings-check refinement is on main"

# Current values of the settings whose history is in the performance file
grep -n -E 'RandomBots|MapUpdate.Threads|Visibility.Distance|BotActiveAlone|Log.Async' server-settings/server-settings.txt

# Has anyone recorded a result from the 21 Nov measurements?
git log --all --oneline --since=2026-11-22 -i --grep='Timing.log\|perf\|slow quer\|spike\|tick'

# Newest in-game test date in the trackers (was 2026-11-03)
grep -o '2026-1[0-2]-[0-9][0-9]' enchants/tracker.csv | sort | tail -1

# Release tags (which release was built when)
git tag -l 'wcme-server-*' --format='%(refname:short) %(creatordate:short)' | sort -t- -k4 -V

# PR #232 (docs/agents) merged on 22 Nov 2026; non-zero confirms
git ls-tree --name-only origin/main docs/ | grep -c agents
```
