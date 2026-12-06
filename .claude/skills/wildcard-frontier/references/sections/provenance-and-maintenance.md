## Provenance and maintenance
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the repository at PR #232's head (`fcfee51`: `62a26e4`, the #230 merge, plus two commits
adding `.claude/agents/` and `docs/agents/`; `origin/main` is `d3e030f`, #231, and is not in that checkout), the
pinned upstream sources for release `server-0.261119.114` (core `c3f2fd4b`, SQUID bots `4ef5ed9e`), and git history
from 30 Oct to 22 Nov 2026. Nothing here was re-verified on the live server; facts marked "22 Nov logs" come from a read-only copy of that day's logs. The GitHub
API was not reachable either: the open issues (#148 to #151, four warlock talent reports opened 14 Nov) are as read from the issue page on
22 Nov and were not re-checked through the API, and no workflow run results were read (only the release tags).

Re-verify before relying on a fact (run from the repository root):

```bash
# Are the agents and the matrix on main yet?
git cat-file -e origin/main:docs/agents/context/change-risk.md && echo on-main || echo not-on-main
# Does anything run on pull requests? (no output = no)
grep -n 'pull_request' .github/workflows/*.yml
# What does the build check at run time?
grep -n -A6 'Check it starts' .github/workflows/build-worldserver.yml
# Which scheduled tasks exist, and does the nightly one install builds?
grep -n -e 'Register-ScheduledTask' -e 'Nightly Restart' patch-night/Register-PatchNight.ps1
# What does the start check prove?
grep -n -A40 '^function StartAndCheck' patch-night/PatchNight.ps1
# What is the fallback?
grep -n -A9 'did not come up: back to the official' patch-night/PatchNight.ps1
# Has the Fable ledger any rows? (no output = none)
git show origin/main:docs/agents/fable-ledger.md | tail -n +8
# Enchant test coverage
python3 -I -B .claude/skills/ascension-restoration/scripts/tracker_summary.py
python3 -I -B .claude/skills/wildcard-validation-and-qa/scripts/tested_inventory.py
# Are bots still logged out when nobody is on? (why an empty server proves nothing)
grep -n 'DisabledWithoutRealPlayer' server-settings/server-settings.txt
# Pinned upstream commits
python3 -I scripts/resolve_release.py latest
# Merged PRs per day
git log origin/main --first-parent --merges --format=%ad --date=short | sort | uniq -c
# Published builds
git tag -l 'wcme-server-*' | wc -l
# Is roadmap item 1 (build on the VM) started? (no output = no)
git log --all --oneline -i --grep='local build' --grep='incremental' --grep='build on the VM'
# Bot count
grep -n 'RandomBots =' server-settings/server-settings.txt
# Open player issues (needs GitHub access)
gh api 'repos/JaTynan/coa-wildcard-mystic/issues?state=open&labels=player%20report'
```

When a step from a frontier file is adopted and merged, move it from "first three steps" to "where the project
stands" with its PR number and date, and write the next step. When a milestone is met or shown false, say so in the
file with the number that decided it. Retire a frontier in writing rather than deleting it.
