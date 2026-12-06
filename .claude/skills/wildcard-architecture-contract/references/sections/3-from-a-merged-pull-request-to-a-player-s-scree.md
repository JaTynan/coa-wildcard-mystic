## 3. From a merged pull request to a player's screen
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


There are four speeds. Know which one your change is on before you promise anyone a date. The one table of what
goes live when, with times, sources and the log line that proves it: `wildcard-run-and-operate`, "When does my
merged change go live?". In two lines: settings, SQL, addons, site, sign-up and patch-night scripts arrive at the
next restart (a merged `PatchNight.ps1` runs that same night); C++ arrives only after a build that contains it
(the daily workflow rebuilds by itself when `patches/` changed; it starts about 8:30-11 pm Sydney and takes about
3½ hours) and then the next 3:30 am patch night. Two rows that table may not carry, kept here because they are architecture:

| Layer | Goes live when | Check it arrived |
|---|---|---|
| **Client files** (addons, `patch-ZZW.MPQ`, anything in `F:\CoAClient`) | After the server start that follows the file landing in `F:\CoAClient`: patch night republishes `manifest.json`; each friend's launcher fetches the differences the next time they open it. Addons are copied by `FetchRepo`; the client patch is built and copied into `F:\CoAClient\Data` **by hand** (`docs/enchant-restoration.md`, "Client patch"). | `F:\wildcard-site\manifest.json`; the friend's `launcher.log`. |
| **Launcher itself** (`launcher/WildcardLauncher.ps1`, `.py`) | As client files, but only if its version number was raised (`$LauncherVersion`, `LAUNCHER_VERSION`); the launcher updates itself only to a higher number. | `launcher.json` on the site. |

Two consequences people get wrong:

1. **A fix that needs both a patch and SQL can go live in two steps.** The SQL arrives at the next run; the C++
   arrives only once a build containing it has finished. When the evening build finishes before 3:30 am both land
   together; when it does not (a late merge, a late start, a failed build) the SQL runs a night or more ahead of
   its code. Write the SQL so the *old* build ignores it. The repo does this
   already: tables "read by the patched world server ... Servers without the patch ignore it" (`000-reset.sql`).
2. **`CHANGES.md` describes `main`, not the running server.** A row there can be merged but unbuilt (see Known
   violations, V1).

What one patch night run does, in order (`PatchNight.ps1`, main path from line 832):

1. `FetchRepo`. If that brought a newer `PatchNight.ps1`, the script restarts itself as the new copy (lines 742-754).
2. Reads the installed core from the official server's `--version`, cross-checked against `authserver.exe` (838-854).
3. Picks the newest GitHub release whose notes name that core (856-867).
4. Announces the restart in game, then prepares **while the server is still up**: downloads and unpacks the build,
   writes the settings (888-932).
5. Stops only the world server (`StopWorld`, line 153); MySQL and the auth server keep running.
6. Only when a new build exists (and the run was not given the old `-NoInstall` switch, which no task passes now): runs the installer, then the
   settings again so the list has the last word (951-968).
7. `StartAndCheck` (694-734): `start-mysql`; refuses to go on if the config points at the wrong realm's databases;
   runs every SQL file; `start-all`; restores the realm address; waits for "World Initialized In" in `Server.log`
   from the expected core; checks the process is still alive 60 s later; then publishes the site.
8. If that fails and the patched server was live: copies the official server back and starts that (979-988).

For the function-by-function runbook use `wildcard-run-and-operate`.
