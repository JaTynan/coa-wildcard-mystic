## What is built and what is not (as of 2026-11-22)
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Read this table before believing any document that describes the pipeline. `change-risk.md` describes a target, and
its own table header says "Phase 1 (now)", but several parts of the LOW path do not exist.

| Thing a document mentions | Reality | Evidence |
|---|---|---|
| Risk matrix, `change-risk-analyst`, `patch-reviewer`, `patch-night-checker` | Written, and on `main` since PR #232 merged on 22 Nov 2026 | `git cat-file -e origin/main:docs/agents/README.md` fails; commits 6504f6f, fcfee51 |
| Fable ledger | Empty: zero calls recorded | `docs/agents/fable-ledger.md` has a header row only |
| Issue pipeline (triage, fix, classify) | **NOT BUILT YET** (Stage 2) | `docs/agents/README.md` roles table |
| In-game Report Bug to GitHub issue relay | Built and merged | `signup/WildcardSignup.py` `report_issue`, `bug_report_relay`; settings `CoABugReport.*` |
| "Build and smoke test" | The build exists. The only runtime check is `worldserver.exe --version` | `.github/workflows/build-worldserver.yml`, step "Check it starts and reports its revision" |
| Any check on a pull request | **None.** The one workflow runs on a daily timer or by hand | same file, `on:` has `schedule` and `workflow_dispatch` only |
| "Installed at the next nightly restart" | True for settings, SQL, addons, site. True for C++ since 23 Nov 2026 once the evening build has finished (PRs #240, #241); before that the nightly task passed `-NoInstall` | `patch-night/Register-PatchNight.ps1` (one daily task); workflow step `decide` |
| "Checked at 4:37 am" | **NOT BUILT YET.** Exactly two scheduled tasks are registered, neither is a 4:37 check | `Register-PatchNight.ps1` |
| "Rolled back if the check fails" | Partly. If the patched server does not come up, the **official** server is put back (all patches lost). No rollback of settings, SQL or addons, and no "previous good build" | `PatchNight.ps1` section "5. The patched server did not come up" |
| "One automatic change per night" | **NOT BUILT YET.** Nothing merges automatically and nothing counts | no code |
| Automated tests | **None** in this repository | no test files; the workflow above |
| Log and crash triage, crash and lag investigator, patch porter | **NOT BUILT YET** (Stage 2) | `docs/agents/README.md` |
| Weekly data pack, balance review, ability pass, ability arbiter | **NOT BUILT YET** (Stage 3) | same |
| Build on the VM (roadmap item 1) | **Not started** in this repository | `docs/roadmap.md` item 1; no commit mentions it |

A doc-versus-practice difference to keep in view, not to resolve silently: `CHANGES.md` ("How changes are made")
says changes go in as **one PR per patch night**; history shows many merged PRs a day (31 on 8 Nov, 23 on 21 Nov,
205 merged between 30 Oct and 22 Nov). Several proposals below (last-good pin, one automatic change per night) only
work if "what changed since last night" is a short, known list.
