## Provenance and maintenance
<!-- checked: 2026-12-04 427c234 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from `origin/main` at `d3e030f` (#231, which includes `signup/WildcardConsole.py`; the PR #232
checkout `fcfee51` sits on `62a26e4`, #230, and lacks that file, while `docs/agents/*` is in PR #232 only), the CoA
core at `c3f2fd4b` for the server half of Report Bug, and `git log` for `launcher`, `signup`, `addon` and
`client-patch`. Scripts in `scripts/` were run that day against the repository; nothing was run on the VM, against
the live sites or against GitHub's issue list.

Re-verify what may drift. Run in the repository root; lines marked VM or GitHub run there instead.

```
# everything runbook 6.1 checks
python3 .claude/skills/wildcard-client-and-web/scripts/check_client_web.py
# launcher versions
grep -n '^\$LauncherVersion = ' launcher/WildcardLauncher.ps1; grep -n '^LAUNCHER_VERSION = ' launcher/WildcardLauncher.py
# addon versions
grep -H '## Version' addon/*/*.toc
# realm address, public and home
grep -n '^realmlist' server-settings/server-settings.txt; grep -n '"realm"' launcher/launcher-settings.json
# ports, task, website and firewall rule names
grep -n -e 'Port = ' -e 'TaskName' -e 'DisplayName' -e 'New-Website' launcher/Setup-WildcardSite.ps1 signup/Register-WildcardSignup.ps1
# what publish leaves out of the manifest
grep -n -e 'skipFolders = ' -e "-ieq '" launcher/Publish-WildcardSite.ps1
# sign-up limits and routes
grep -n -e 'PerDay' -e 'self.path' signup/WildcardSignup.py
# what the relay sends, and the sanitising gap
python3 .claude/skills/wildcard-client-and-web/scripts/preview_report_issue.py --hostile
# bug-report settings
grep -n 'CoABugReport' server-settings/server-settings.txt
# the generated SQL still matches its generator
python3 client-patch/custom_spells.py | diff - sql/enchants/150-custom-spells.sql && echo identical
# third-party addon pins
grep -v '^#' addon/third-party-addons.txt
# where patch night copies addons, launcher and sign-up, and when it publishes
grep -n -e 'Interface.AddOns' -e 'localLauncher' -e 'localSignup' -e 'PublishFriendsSite' patch-night/PatchNight.ps1
# history since this was written
git log origin/main --since=2026-11-22 --format='%h %ad %s' --date=short -- launcher signup addon client-patch
# the hard stops are unchanged
sed -n '/Step 1/,/Step 2/p' docs/agents/context/change-risk.md
# VM (PowerShell): the site, the task and the two firewall rules exist
#   Get-Website -Name Wildcard; Get-ScheduledTask -TaskName 'Wildcard Sign-up'; Get-NetFirewallRule -DisplayName 'Wildcard site','Wildcard sign-up'
# GitHub: relay issues and the label (UNVERIFIED on 2026-11-22)
#   gh issue list -R JaTynan/coa-wildcard-mystic --label "player report" --state all
```

Update this skill when: a launcher version changes (section 2 table, 6.7), a route or limit of the sign-up service
changes, the relay's sanitising changes (section 7 and its reference), an addon is added or its version moves, the
client-patch builders gain an input, or James adopts or rejects a proposed practice (move it out of section 10).
