## 9. Provenance and maintenance
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the checkout at `fcfee51` (PR #232's head on `62a26e4`; `origin/main` is `d3e030f`). Sources read in full: the build workflow, `scripts/resolve_release.py`,
`patch-night/PatchNight.ps1` (988 lines), `Register-PatchNight.ps1`, `launcher_bridge.py`,
`server-settings/Apply-ServerSettings.ps1`, `vm/Install-WildcardServer.ps1`, `launcher/Publish-WildcardSite.ps1`,
`Setup-WildcardSite.ps1`, `signup/Register-WildcardSignup.ps1`, the READMEs, `CHANGES.md`, `docs/roadmap.md`,
`docs/performance.md`, `docs/agents/`. The launcher and sign-up programs were read at their headers only. Line numbers
drift; search for the quoted function name if a number is off.

Re-verify with (repo root, read-only):

```bash
# Every static invariant and the violations list
python3 -I .claude/skills/wildcard-architecture-contract/scripts/check_contract.py     # exit 0 = no FAIL beyond the KNOWN list
# Newest manager release and its pinned commits (needs the network)
python3 -I scripts/resolve_release.py latest
# Schedules
grep -n "cron:" .github/workflows/build-worldserver.yml
grep -n "Time = \|WarnMinutes = \|Daily\|Nightly Restart" patch-night/Register-PatchNight.ps1
# The build decides by what changed since the newest build; no task passes -NoInstall any more
grep -n "INPUTS=\|already built" .github/workflows/build-worldserver.yml
grep -n "NoInstall" patch-night/PatchNight.ps1 patch-night/Register-PatchNight.ps1   # expect the script only
# What FetchRepo copies; the start-up check; the fall-back
grep -n "^function FetchRepo" -A 122 patch-night/PatchNight.ps1
grep -n "^function StartAndCheck" -A 40 patch-night/PatchNight.ps1
grep -n "back to the official one" -A 9 patch-night/PatchNight.ps1
# The mod-ollama-chat pin
grep -rn "906eb2a" .github ollama-chat/README.md
# Counts: patch scripts, SQL files, settings lines
ls patches/*.ps1 | wc -l; ls sql/enchants/*.sql | wc -l
grep -c "^[^#|]*|[^=]*=" server-settings/server-settings.txt
# Patch commits no build contains (V1)
newest=$(git tag -l 'wcme-server-*' | awk -F-build '{print $2, $0}' | sort -n | tail -1 | cut -d' ' -f2)
git log --oneline "$newest"..origin/main -- patches/
# Merges per day (V9)
git log origin/main --first-parent --merges --format=%ad --date=short | sort | uniq -c | sort -rn | head -3
```

When a violation is fixed, delete its row here and re-run the static check. When a new invariant is agreed, add the
row, add a check to `scripts/check_contract.py`, and run it before claiming a status.
