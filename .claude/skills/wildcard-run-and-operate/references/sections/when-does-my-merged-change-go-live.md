## When does my merged change go live?
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


This table is the library's single home for the question; other skills keep a two-line summary and point here.

**A merge to `main` is a deployment.** "Next run" means the next time `PatchNight.ps1` runs: the daily 3:30 am
patch night, a by-hand run, or `Start-Server.cmd`. Every run downloads `main` first. A start from the manager's
own Start button applies none of this.

| Layer | Repository path | Goes live | Notes |
|---|---|---|---|
| Settings | `server-settings/server-settings.txt` | Next run, at the restart. Normally 4:00 am. | Removing a line does not undo it. See the settings rollback runbook. |
| SQL fixes | `sql/enchants/*.sql` | Next run, just before the world starts | All files run again every start, in name order, after `000-reset.sql`. |
| Our addons | `addon/<folder>` | Copied to `F:\CoAClient\Interface\AddOns` at the start of the next run | Players get them when their launcher next syncs. See `wildcard-client-and-web`. |
| Third-party addons | `addon/third-party-addons.txt` | Next run, only when a pinned commit changed, a folder is missing, or an `off` addon's .toc lacks `DefaultState: disabled` | |
| Site and launcher | `launcher/` | Next run, published after the world is up | Only if `F:\wildcard-site` exists. |
| Sign-up and status service | `signup/` | Start of the next run. The task is stopped, the files replaced, the task started | Does not wait for the restart. |
| Patch-night scripts | `patch-night/`, `server-settings/*.ps1` | **The same run that downloads them. There is no night of grace.** | The run copies the new scripts over the live ones and, when `PatchNight.ps1` itself changed, re-runs itself as the new copy at once (`PatchNight.ps1:742-754`, since `0a04f12`). The only guard is a parse check: if any downloaded `.ps1` does not parse, all the old copies are kept (`:326-335`). The script's own log line says "used from the next run"; that wording is stale, the code does not wait. So a merged `patch-night/` change (hard stop 5) runs unattended at the next 3:30 am. |
| Installer | `vm/Install-WildcardServer.ps1` | Next install | Patch night uses the copy from `main`, not the one in the zip. |
| C++ patches | `patches/` | After the automatic evening build, at the next 3:30 am run | See below. |
| Client files | our addons, `patch-ZZW.MPQ`, anything in `F:\CoAClient` | After the run that follows the file landing in `F:\CoAClient`: the site's `manifest.json` is republished, and each friend's launcher fetches the differences the next time it is opened | Addons are copied by `FetchRepo`. The client patch is built and copied into `F:\CoAClient\Data` by hand (James; see `wildcard-client-and-web`). |
| The launcher itself | `launcher/WildcardLauncher.ps1`, `.py` | As client files, and only if its version number was raised (`$LauncherVersion`, `LAUNCHER_VERSION`): a launcher updates itself only to a higher number | Details: `wildcard-client-and-web`. |

**C++ patches need two things.**

1. **A build.** Since PR #241 (23 Nov 2026) the daily workflow rebuilds by itself whenever `patches/`, the
   workflow file or `scripts/resolve_release.py` changed since the commit the newest `wcme-<tag>-` release was built
   from (`.github/workflows/build-worldserver.yml`, step `decide`). Nobody ticks **rebuild**. The cron is
   `17 3 * * *` UTC, but GitHub starts scheduled runs late: observed starts were 8:37 to 10:50 pm Sydney time. A
   build takes about 3½ hours (runs 61 to 74: 3h30 to 3h45; one outlier, run 62, took 6h11). Runs queue rather
   than cancel (`concurrency: build-worldserver`), so a scheduled run behind a by-hand one waits, then usually
   finds nothing changed and skips (run 75 on 24 Nov). A merge that lands after the evening run's checkout waits a
   day. Ticking **rebuild** by hand is still possible and is still a deployment step: James starts it, or a session
   he has told to (hard stop 5; see `wildcard-build-and-env`, which owns the build).
2. **An install.** Every patch-night run installs when the chosen release's tag differs from
   `Core\worldserver.patched-release.txt`. So a build that finishes before 3:30 am Sydney time is live at 4:00 am;
   one that finishes later waits for the next night. Example: build 74 was installed on 24 Nov at 04:04, core
   `c3f2fd4b2395`.

**Do not run patch night by hand while a build is still running** if the point is to ship a merged patch: the run
installs nothing new, and the SQL that goes with the patch is applied without the code it needs.

**Which release patch night chooses** (`PatchNight.ps1:857-866`): it walks the repository's releases newest
first, skips drafts, and takes the first whose notes carry a `Core:` line with the commit of the core that is
installed. Nothing else is checked. **The branch the build ran on does not matter**: a build started from a
feature branch is as eligible as one from `main`. That is why starting a `rebuild` run, and deleting a release
or marking it as a draft (which changes what is chosen), are hard stop 5 decisions for James.

Build details belong to `wildcard-build-and-env`.

A setting for a patch that is not in the installed build is ignored by the server. It shows up as unknown in
`server-settings\settings-report.txt`.
