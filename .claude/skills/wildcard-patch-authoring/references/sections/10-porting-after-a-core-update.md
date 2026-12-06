## 10. Porting after a core update
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


A new manager release changes the commits `scripts/resolve_release.py latest` returns, and the daily build
(03:17 UTC) builds it with whatever is on `main`. The job called "patch porter" in `docs/agents/README.md` is
Stage 2 and **NOT BUILT YET**: today this is done by hand, like this.

1. `preflight.py latest` (or the new tag by name). PASS: nothing to port.
2. FAIL: sort the failures (`references/reading-preflight-output.md`, part 4): `*.patch` files first, then the
   lowest-numbered script whose message does not name an earlier script. Fix one, run again; knock-on failures
   disappear by themselves.
3. For each root failure, look at what upstream did to that place. The cache holds both cores:
   ```bash
   C=~/.cache/wildcard-preflight/Corfirean__azerothcore-wotlk-coa.git
   git -C $C diff <old core sha> <new core sha> -- src/server/game/Entities/Unit/Unit.cpp
   git -C $C grep -n 'CanDefendDuringChannel' <new core sha> -- src/server
   ```
   (old sha: `python3 -I scripts/resolve_release.py server-0.261119.114` prints `core_sha=` for any release;
   our builds are tagged `wcme-<release>-buildNN`, see `git tag -l 'wcme-server-*'`).
4. Decide which case it is:
   - **The text moved or was re-worded, the logic is the same**: re-anchor. If the patch must fit both the old
     and the new core for a while, accept either form, as commit c4b6718 did for script 60.
   - **Upstream fixed the same thing**: delete our part and its CHANGES.md row (CHANGES.md, "How changes are
     made": "its patch stops fitting, the build says so, and we delete it").
   - **The logic itself changed** (a function was split, a rule now works differently, our inserted code would
     compile but mean something else): stop. Do not force the anchor. Write it up as a case file
     (`docs/agents/case-file-template.md`) for a Fable ruling, as `docs/agents/README.md` assigns
     ("Fable takes the ones where core logic changed"), and tell James.
5. A re-anchored patch is a patch change: classify with wildcard-change-control, pre-flight PASS in the PR,
   reviewer, James merges. Why `main` and `for-083` carry different patches: **wildcard-build-and-env**.
