## Triggers, and when a fix goes live
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Trigger | What it does |
|---|---|
| Schedule, `17 3 * * *` | 03:17 UTC every day by the cron line, but GitHub starts scheduled runs late: observed starts were 8:37 to 10:50 pm Sydney time (runs up to 75). Uses the workflow and patches on `main`, release `latest`, rebuild off. |
| Run workflow (`workflow_dispatch`) | Inputs `release` (default `latest`) and `rebuild` (tick box, default off). Can run from any branch. |

Concurrency group `build-worldserver` with `cancel-in-progress: false`. A second run waits for
the first instead of cancelling it. GitHub's own documented behaviour (not something in this
repository) is that only one run can wait in a group, so starting a third replaces the waiting
one.

The `check` job (ubuntu, 10 minute limit) runs first and decides (step `decide`; rule since PR #241, 23 Nov
2026, James):

- If `rebuild` is ticked, build.
- Otherwise find the newest release whose tag starts with `wcme-<manager tag>-`. None: build ("has no build
  yet").
- Otherwise compare the commit that release was built from (`target_commitish`) with `HEAD`, for
  `patches/`, `.github/workflows/build-worldserver.yml` and `scripts/resolve_release.py` only. Any change: build,
  printing "Changed since `<tag>`:" and a diff summary. No change: print "is already built and the patches have not
  changed since; nothing to do." and skip the build job. The run still ends green in about a minute and uses up a
  run number.
- If GitHub cannot be asked, the step fails red. If the built commit cannot be fetched, it builds "to be safe".

Consequences:

1. **A merged patch is built the same evening** with nobody ticking anything, provided it was on `main` when the
   scheduled run checked out. Scheduled runs start about 8:37 to 10:50 pm Sydney, so a patch merged later than
   that waits for the next evening. SQL, settings, addons, docs and skills never cause a build.
2. **Runs queue.** A scheduled run that waits behind a by-hand run usually finds nothing changed and skips (run 75
   waited behind build 74 on 24 Nov, then skipped). Starting a run by hand in the afternoon therefore replaces
   that evening's scheduled build rather than adding to it.
3. **The schedule only ever builds `latest`.** If the server is on an older release, its builds must be started by
   hand with that release typed in.
4. **A failed build publishes nothing, so the next evening builds again** (the newest release still predates the
   change) until one passes. A broken patch fails nightly until it is fixed on `main`.
5. **Building does not install.** The daily 3:30 am patch night installs the newest matching release (until 23 Nov
   only the weekly Tuesday run did; the nightly run had `-NoInstall`). `Run-PatchNight-Now.cmd` installs too
   (James's call).

So for a C++ change the path to live is: merged to `main`, the evening build (about 3½ hours), then the next 3:30 am
patch night. A build that finishes after 3:30 am Sydney waits a night. Settings and SQL changes need no build. The
rebuild rule above is this skill's own fact; the one table of when every kind of merged change goes live is in
`wildcard-run-and-operate`, "When does my merged change go live?".

Check whether a commit is in a published build:

```bash
python3 -I .claude/skills/wildcard-build-and-env/scripts/which_build.py <commit>
```

Exit code 1 and "is in no published build yet" means the evening build has not run or has not finished. Example:
patch 96 (`13a03d3`) was merged on 21 Nov, under the old rule, and stayed unbuilt until build 74 (24 Nov).
