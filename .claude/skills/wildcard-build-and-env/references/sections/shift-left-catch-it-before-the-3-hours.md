## Shift-left: catch it before the 3 hours
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Run these in order before pushing a change under `patches/`, before starting a build, and when
a new manager release appears. Each takes minutes or less. `check_patch_files.py` is the fast
check of the `*.patch` files only; the authority for "the patches apply" is `preflight.py` in
`wildcard-patch-authoring`; the full pre-merge check set is in `wildcard-validation-and-qa`.

| # | Check | Catches | Command | Status |
|---|---|---|---|---|
| 1 | Release lookup | Unknown release, a moved or missing repository, new module patches | `python3 -I scripts/resolve_release.py latest` | Works. Run on Linux, 2026-11-22. |
| 2 | Patch files fit the pinned core | Step 4 failures | `python3 -I .claude/skills/wildcard-build-and-env/scripts/check_patch_files.py` | Shipped and tested 2026-11-22. |
| 3 | Official module patches: checksum and fit | Step 7 failures | same script with `--modules` | Shipped and tested 2026-11-22. |
| 4 | Patch scripts against the pinned sources | Step 9 failures: moved anchors, script order, a missing line break | Owned by `wildcard-patch-authoring` (its pre-flight). Needs PowerShell 7 (`pwsh`). | See that skill. |
| 5 | Syntax-only compile of the files a patch touches | Typos, undeclared names, wrong namespaces | No script in this repository. | Candidate, NOT BUILT YET. |
| 6 | Is the fix actually in the build | A rebuild that was never started | `which_build.py <commit>` | Shipped and tested 2026-11-22. |

### check_patch_files.py

It repeats steps 4 and 7 of the build without Windows. It fetches each pinned commit without
file contents, applies the patches to a temporary index, and lets git download only the files
the patches touch. First run: about 12 seconds and under 3 MB on a Linux machine. Later runs: under a second.
It changes nothing in the repository.

```bash
S=.claude/skills/wildcard-build-and-env/scripts
python3 -I $S/check_patch_files.py                        # newest release
python3 -I $S/check_patch_files.py --modules              # plus the official module patches
python3 -I $S/check_patch_files.py --release server-0.261108.95
python3 -I $S/check_patch_files.py --patches /some/other/patches
```

Exit code 0 means every patch fits, 1 means at least one does not (each is named, with git's
own "patch failed: file:line"), 2 means the check could not run. It keeps going after a
failure so you see every patch that needs work, which the build never shows you in one run.

What it proved on 2026-11-22: main's five patch files fit `.114`, `.95` and `.90`, and two of
them do not fit `.83` (which is why `for-083` existed). The index method gives byte-identical
files to a normal `git apply` in a working folder, compared on all 11 touched files.

What a pass does not prove: anything about the 56 patch scripts, compiling, linking or start-up.

### Syntax-only compile (candidate)

Several commit messages record an ad hoc check of this kind done in a work session, for example
"Compiles with -Wall -Wextra against core c3f2fd4b2395 with our patches" (`5c2a489`) and
"Syntax-checked against the core" (`273d36d`). No script for it is in the repository, so
treat it as a technique someone has to set up again each time.

Two recorded lessons limit how far to trust it:

- It ran with a Linux compiler. The real build uses Microsoft's. `SYNCHRONIZE` is a macro in
  Windows headers only, so a constant with that name passed locally and broke the Windows
  build (`a4048e7`). Avoid ALL_CAPS names that Windows might define.
- The check must use the exact text the script inserts. In `e0cc2f5` the local check added a
  line break the script did not, passed, and the real build failed.
