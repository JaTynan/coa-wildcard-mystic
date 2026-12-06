## Patch night in one page
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Full detail, with every log line quoted, is in `references/patch-night-timeline.md`. Read that when you need to
explain a specific log line or failure. The short version:

1. **Self-update** (`FetchRepo`). Downloads `main` as a zip. Copies settings, our addons, pinned third-party addons,
   SQL fixes, the launcher and site, the AI chat files, the sign-up service and the patch-night scripts. If
   `PatchNight.ps1` itself changed, the new copy runs straight away. Scripts that do not parse are not used.
2. **Which core is installed** (`OfficialExe`, `Revision`). Compares the world server's revision with the auth
   server's to catch a manager update.
3. **Which build matches** (GitHub Releases API). Picks the first release whose notes name the installed core.
4. **Countdown starts**, and during it the script downloads and unpacks the build and writes the settings. The server
   stays up for all of that. If preparing fails, players are told the restart is off and the server stays up.
5. **Stop the world server only** (`StopWorld`). MySQL and the auth server keep running.
6. **Rotate console logs** (`RotateConsoleLogs`).
7. **Install** the build if it is new (`vm/Install-WildcardServer.ps1`), then apply settings again.
8. **Start and check** (`StartAndCheck`). Runs the database helpers, starts everything, sets the realm address, waits
   for the world, checks the build, then starts the performance counters and republishes the site.
9. **Downtime line and outcome**. Or, if the patched server did not come up, **fall back to the official server**.

### What "up on the right build" means, exactly

`StartAndCheck` (`PatchNight.ps1:694-734`) returns true only when all of these hold:

- `Core\Logs\Server.log` was written after this start began and contains `World Initialized In`.
- Line 1 of that log has `rev. <hex>`, and that revision and the expected one match as prefixes of each other.
- 60 seconds later a `worldserver` process still exists.

It waits up to 30 minutes, checking every 15 seconds. It gives up early if no `worldserver` process exists 2 minutes
after the start.

It does **not** check that anyone can log in, that the auth server answers, that the SQL fixes applied, that
`Errors.log` is quiet, that a crash happens after the first minute, or that any patch works. This is the only
automatic check after a restart. A broader smoke test is NOT BUILT YET. The design gap is owned by
`wildcard-validation-and-qa`. For lag after a healthy restart use `wildcard-lag-spike-campaign`.

### Failure handling at a glance

| When | What you see | What the script does |
|---|---|---|
| GitHub unreachable | `Cannot download from GitHub (...); using the local copies.` | Carries on with the copies already on the VM. |
| A downloaded script does not parse | `... do not read cleanly; keeping the current copies.` | Keeps the old scripts. |
| Preparing fails during the countdown | `Stopped with an unexpected error: ...` | Announces `Nightly restart cancelled: the server stays up.` in game and exits. The server was never stopped. |
| Installer refuses | `The installer refused or failed; continuing with the server as it was.` | Starts the server it had before. |
| One SQL file fails | `Enchant fix <file> failed: ...` | Carries on with the next file and still starts. The outcome can still say OK. |
| Patched server does not pass the check | `Putting the official world server back...` | Stops everything, copies `worldserver.official.exe` over the live one, starts and checks again. |
| Official server fails too | `Patch night FAILED: the server is not up. Start it in the manager and check patch-night.log.` | Stops. A person has to act. |

After a fall-back the script deletes `Core\worldserver.patched-release.txt` (`PatchNight.ps1:985`), so the next
run sees no installed build and installs the same release again. With the daily task that means **a build that
fails its check is retried, and falls back again, every night at 4 am** until a newer release exists or someone
acts. Each attempt costs one failed start (up to 30 minutes) before the official server comes up. Read
`patch-night.log` after any `Patch night FAILED on the patched server` line.
