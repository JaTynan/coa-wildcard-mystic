## Provenance and maintenance
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the checkout `fcfee51` (PR #232's head on `62a26e4`, #230) and `origin/main` at `d3e030f`
(#231). `PatchNight.ps1` was last changed by `759c7b6`, `f5d6cf5` and `ba59783`
on 2026-11-22, and is unchanged at `ed97e40` (2026-11-24). Line numbers refer to that version. Re-verify anything that may have drifted:

```bash
# Has the operating code changed since this was written?
git log d3e030f..origin/main --oneline -- patch-night vm server-settings/Apply-ServerSettings.ps1 docs/agents/context/patch-night.md .claude/agents/patch-night-checker.md
# The agent docs on main (PR #232, merged 22 Nov 2026)
git ls-tree --name-only origin/main docs/agents/
# The self-restart and the release choice (go-live table)
sed -n 742,754p patch-night/PatchNight.ps1; sed -n 857,866p patch-night/PatchNight.ps1
# Task names, days, times, switches as registered by the script
grep -n "Register-ScheduledTask\|Nightly Restart\|\$Time\|WarnMinutes\|LogonType\|ScheduledTaskSettingsSet" patch-night/Register-PatchNight.ps1
# Every log line and outcome the script can write
grep -n "Log '\|Log \"\|Finish '\|Finish \"" patch-night/PatchNight.ps1
# What StartAndCheck checks
sed -n '/^function StartAndCheck/,/^}/p' patch-night/PatchNight.ps1
# What a run downloads from main
sed -n '/^function FetchRepo/,/^}/p' patch-night/PatchNight.ps1
# The automatic rebuild rule (what changed since the newest build) and the rebuild input
grep -n "INPUTS=\|rebuild\|already built" .github/workflows/build-worldserver.yml
# Is a 4:37 check or a smoke test built yet?
git grep -n "4:37\|smoke" -- . ':!.claude/skills'
# Launcher verbs and the realm guard in the bridge
grep -n "stop-all\|REALM_DATABASES\|def prepare" patch-night/launcher_bridge.py
```

On the VM, the scheduled-task query near the top of this file is the check for what is really registered.
