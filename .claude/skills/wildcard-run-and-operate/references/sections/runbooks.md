## Runbooks
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Short ones are here. Recovery and rollback runbooks are in `references/runbooks.md`. Read that before any rollback,
after a manager Update click, after a reboot, or before `Rebuild-WildcardBots.cmd`.

PowerShell below was written from the scripts and not executed on the VM on 2026-11-22.

### Check last night's result (read-only)

```powershell
$pn  = 'C:\Games\CoA Server\patch-night'
Get-Content "$pn\last-run.txt"
$log = "$pn\patch-night.log"
$start = (Select-String -Path $log -Pattern '---- patch night started ----' | Select-Object -Last 1).LineNumber
Get-Content $log | Select-Object -Skip ([math]::Max(0, $start - 40))
Select-String -Path $log -Pattern '\[WARN\]|\[FAIL\]|Downtime:|failed' | Select-Object -Last 30
Get-Content 'C:\Games\CoA Server\Core\worldserver.patched-release.txt'
Get-Content 'C:\Games\CoA Server\Core\Logs\Server.log' -TotalCount 1
```

The 40 extra lines matter. The download step logs before the `---- patch night started ----` line.
Then judge the run with "Healthy or wrong" below. The `patch-night-checker` agent does this same check.

### Run patch night now

Classify with `wildcard-change-control` first. Patch night itself is hard stop 5: **James runs it, or says go.** It
restarts the live server and installs any newer matching build. Read-only checks are always fine.

1. Confirm no scheduled run is close. The script has no lock of its own, so a by-hand run can overlap a task.
2. Double-click `C:\Games\CoA Server\patch-night\Run-PatchNight-Now.cmd` on the VM. The window stays open.
3. If players are online it warns at 10, 5 and 1 minutes. If the console reports 0 players it logs
   `No players online.` and restarts at once. Whether bots count as connected players is UNVERIFIED. Read the
   `Players online:` line of a past run to see.
4. Wait for the outcome line. Press Enter to close. Then run the check above.

### Start the server by hand

Classify with `wildcard-change-control` first. Patch night itself is hard stop 5: **James decides.** This start also
deploys whatever is on `main` (settings, SQL, scripts). Read-only checks are always fine.

Use `C:\Games\CoA Server\patch-night\Start-Server.cmd`. Do not use the manager's Start button on the Wildcard realm.
The manager switches both bot systems off on Wildcard whenever its own Start is used (README, "SQUID's bots on
Wildcard"; commit `465c928`). `Start-Server.cmd` applies the settings, which turn SQUID's bots back on, then starts
through the same launcher the manager uses and runs the same `StartAndCheck`.

- It refuses if a world server is already running: `The server is already running. Stop it in the manager first to restart it with bots.`
- It also downloads `main` first, so merged settings and SQL go live with this start.
- Success reads `Server started on core <rev> with your settings.`

### Stop the server

Classify with `wildcard-change-control` first. Patch night itself is hard stop 5: **James decides.** Read-only checks
are always fine.

Use the manager's Stop All. That is what the repository's own instructions say ("Stop the server in the manager",
README and `vm/Install-WildcardServer.ps1`). There is no stop script in the repository. Two things to know:

- Nothing warns players unless you announce it yourself.
- A stopped server does not stay stopped. If the world is not running when a task fires, the script skips the
  countdown and starts it. To keep it down past 3:30 am, James has to disable the `CoA Patch Night` task.
