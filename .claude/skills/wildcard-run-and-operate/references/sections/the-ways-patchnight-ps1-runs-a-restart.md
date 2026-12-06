## The ways PatchNight.ps1 runs a restart
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


One script does everything. The switches decide how much.

| Run | How it starts | Switches | Countdown | Installs a new build |
|---|---|---|---|---|
| Patch night, every night | Task `CoA Patch Night`, daily 3:30 am | `-Unattended -WarnMinutes 30` | Always 30 minutes, restart at 4:00 am | Yes |
| By hand | `patch-night\Run-PatchNight-Now.cmd` | none, so `-WarnMinutes 10` | 10 minutes, skipped if nobody is online | Yes |

Every run downloads `main`, applies settings, SQL fixes, addons and the site, installs a new build when one matches
the installed core, and restarts the world server.

**History (since 23 Nov 2026, James).** Until then there were two tasks: a weekly patch night (Tuesday 11 pm) that
installed builds, and a daily 3:30 am "nightly restart" that ran with `-NoInstall` and left a new build alone. Running
`Register-PatchNight.cmd` now registers the one daily task and removes the old `CoA Nightly Restart` task.

`-NoInstall` still exists in `PatchNight.ps1` (line 28) and still logs `Nightly restart: the new build is left for the
weekly patch night.` (line 875), but no task passes it. If that line appears in `patch-night.log`, someone ran the
script by hand with the switch, or the old task is still registered on the VM.

**Known stale text in the script (checked on `main` 2026-11-24).** The header comment of `PatchNight.ps1` (lines
4-5 and 27) still describes the two-task model, and the in-game announcements still say "Nightly restart". Wording
only; fixing it is a `patch-night/` change (hard stop 5).

Two more modes skip the release lookup: `Start-Server.cmd` (`-StartOnly`) and `Rebuild-WildcardBots.cmd`
(`-RebuildWildcardBots`). Both are covered below.

### What Register-PatchNight.ps1 registers

Read from `patch-night/Register-PatchNight.ps1` on `main`, 2026-11-24:

| Task name | Trigger | Players see | World stops at about |
|---|---|---|---|
| `CoA Patch Night` | Daily, 3:30 am | Warnings at 30, 15, 10, 5 and 1 minutes | 4:00 am |

Times are the VM's local clock. The task runs `powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden
-File "<folder>\PatchNight.ps1" -Unattended -WarnMinutes 30`. The script takes `-Time` and `-WarnMinutes`. Task
settings: start when available after a missed time, 3 hour limit, a second copy is not started while one runs.

**It runs only while James is signed in on the VM.** The principal is the user who ran the register script, logon
type Interactive, not elevated. Signed out means no run and no log lines.

The repository describes what the register script *would* set. Someone can edit the task in Task Scheduler, or the
script may not have been re-run since 23 Nov, so check the VM before relying on a time (read-only):

```powershell
Get-ScheduledTask -TaskName 'CoA Patch Night','CoA Nightly Restart' -ErrorAction SilentlyContinue | ForEach-Object {
  $_.TaskName; $_.State
  $_.Triggers | Format-List DaysOfWeek, StartBoundary, Enabled
  $_.Actions.Arguments
  $_ | Get-ScheduledTaskInfo | Format-List LastRunTime, LastTaskResult, NextRunTime
}
```

```cmd
schtasks /query /tn "CoA Patch Night" /v /fo list
```

If `CoA Nightly Restart` still shows up, `Register-PatchNight.cmd` has not been run since the change. A third task,
`Wildcard Sign-up`, starts the sign-up and status service at sign-in. It belongs to `wildcard-client-and-web`.
