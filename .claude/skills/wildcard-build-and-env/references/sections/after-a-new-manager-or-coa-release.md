## After a new manager or CoA release
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


1. Detect. The schedule picks it up the next day. To know sooner, run
   `python3 -I scripts/resolve_release.py latest` and compare the tag with the newest
   `wcme-` release.
2. Check before the build does. Run `check_patch_files.py --modules` and the patch script
   pre-flight against the new release. Read the resolver output for new keys or a "build
   recipe needs checking" message. Both upstream recipe changes so far arrived this way
   (the SQUID patch and Dungeon Clear in `.114`).
3. If nothing was checked, the build will tell you, one failure per run: step 4 ("no longer
   fits release"), step 7, step 9 ("... changed: ...") and then step 15.
4. Port. `wildcard-patch-authoring` owns how to refresh a patch file and re-anchor a script.
   The first port, `.83` to `.90`, is commit `f83171d` (PR #29).
5. Classify the port with `wildcard-change-control`. James merges.
6. Build from `main`. With the fix merged, the evening schedule builds a release that has no build
   yet, and rebuilds one whose patches changed. Ticking `rebuild` is rarely needed now.
7. The server changes release only when James clicks **Update** in the manager. If he updates
   before a build for the new core exists, patch night logs "No patched build for core ...
   yet; the official server keeps running (no Mystic Enchants on Wildcard)"
   (`PatchNight.ps1:879`). **Proposed practice (not yet adopted by James):** do not click
   Update until `gh release list` shows a `wcme-` build for the new release. Purpose: avoid a
   night on the official server. Motivating case: the `.114` release, whose first build
   (build 57) did not start and whose next attempt stopped partway through compiling.
