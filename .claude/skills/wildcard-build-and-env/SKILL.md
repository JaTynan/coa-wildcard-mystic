---
name: wildcard-build-and-env
description: How the patched Wildcard world server is built on GitHub Actions, and how to stop a 3½ hour build failing late. Covers build-worldserver.yml step by step (what fails where, with the error text), scripts/resolve_release.py and the pinned commits, release tags wcme-server-X-buildN, the automatic rebuild rule (a build whenever patches/ changed) and the rebuild tick box, starting and watching a build, the catalogue of past build failures, quick pre-push checks (check_patch_files.py, which_build.py), proposed workflow improvements, the for-083 branch story, and what to do after a new CoA or manager release. Load it when "the build failed" at any step ("Apply our patches", "Configure", "Build worldserver", "Publish as a release"), before starting a build, when asked "is my fix in a build yet" or "why did the nightly build do nothing", when a new manager release appears, or before touching .github, scripts/resolve_release.py or vm/. If the failed step is "Apply our patch scripts" (a moved anchor), fix it with wildcard-patch-authoring.
---


# Wildcard build and environment

Builds are the most expensive routine event in this project. One takes about 3½ hours on GitHub
(builds 61 to 74: 3h30 to 3h45, one outlier at 6h11; README.md's "about 1.5-3 hours" is out of
date; the job is allowed 340 minutes), and most failures show
up only after a long wait. That is normal for this build. Do not call a build of that length
slow or stuck. The useful work is catching the failure before the build starts, which is what
most of this skill is about.

All facts below are as of 2026-11-22, `origin/main` at `d3e030f`, unless a line says otherwise.
`docs/agents/*` and `.claude/agents/*` (hard stops, the risk matrix)
came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and are on `main`: what rests on them is **DOCTRINE**. Status words are defined in `wildcard-change-control`, section 1.

## When NOT to use this skill
| You want to | Use instead |
|---|---|
| Write, port or pre-flight a patch script or patch file; a build that stopped at "Apply our patch scripts" (tie-break: this skill says what failed and how to rerun; that one fixes the script) | `wildcard-patch-authoring` |
| Decide whether a change may go ahead, or who merges | `wildcard-change-control` |
| Understand patch night, rollback, the VM's files; the table of when each kind of merged change goes live | `wildcard-run-and-operate` |
| Diagnose a server that built fine but misbehaves, lags or crashes | `wildcard-debugging-playbook`, `wildcard-diagnostics-and-tooling` |
| Change a setting or add one | `wildcard-settings-and-flags` (no build needed for a value change) |
| Fix an enchant with SQL | `ascension-restoration` (no build needed) |
| Learn what the C++ being compiled does | `azerothcore-coa-reference` |
| Decide what counts as tested | `wildcard-validation-and-qa` |
| Read the full story of a past incident | `wildcard-failure-archaeology` |

## Start here
- A build failed: find the step in "The step sequence", then `references/failure-catalogue.md`.
- About to push under `patches/` or start a build: "Shift-left: catch it before the 3 hours".
- "Is my fix in a build?": `python3 -I .claude/skills/wildcard-build-and-env/scripts/which_build.py <commit>`.
- A new manager release appeared: "After a new manager or CoA release".

## Rules before you touch anything
1. The build workflow, the installer in `vm/` and rollback are hard stop 5 in
   `docs/agents/context/change-risk.md`. Any change to them is HIGH and waits for James.
   Classify with `wildcard-change-control` first. This skill gives you proposals to put in
   front of him, not permission.
2. Starting a build is a deployment step, not a test. A finished build is published as a
   release, and the next 3:30 am patch night installs the newest release that matches the server's
   core (`patch-night/PatchNight.ps1:859-863`). It does not check which branch the build came
   from. **Proposed practice (not yet adopted by James):** build only from `main`, after
   James has merged, and only on his say-so (he starts the run, or tells a session to).
   Purpose: an unreviewed branch build would otherwise be installed at the next patch
   night. No incident of this kind is recorded. It follows from reading the code. This rule
   is the home for "who starts a rebuild"; deleting or drafting a release is the same kind
   of act (it decides what patch night installs) and is James's too.
3. James merges pull requests. Nothing here merges, cancels or installs for him.
4. `for-083` and `main` are never merged into each other (README.md "Branches").

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [Words used here](references/sections/words-used-here.md) | Word Meaning |
| [What a build is](references/sections/what-a-build-is.md) | The tag points at the commit of this repository that was Covers: resolve_release.py. |
| [Triggers, and when a fix goes live](references/sections/triggers-and-when-a-fix-goes-live.md) | Concurrency group build-worldserver with cancel-in-progress: false. |
| [The step sequence](references/sections/the-step-sequence.md) | Phase tells you how deep into the run a failure in that step appears. |
| [Trigger and watch a build](references/sections/trigger-and-watch-a-build.md) | From the website: Actions tab, Build patched worldserver, Run workflow, pick the |
| [The cost model](references/sections/the-cost-model.md) | Boost and MySQL folders (key winbuild-deps:boost-1.87.0:mysql-8.4.9). |
| [Shift-left: catch it before the 3 hours](references/sections/shift-left-catch-it-before-the-3-hours.md) | Run these in order before pushing a change under patches/, before starting a build, and when Covers: check_patch_files.py; Syntax-only compile (candidate). |
| [Proposals for the workflow](references/sections/proposals-for-the-workflow.md) | All of these change hard stop 5 files. |
| [Recreate the environment](references/sections/recreate-the-environment.md) | The workflow file is the whole build machine. Covers: (a) The GitHub side; (b) A local Windows build (roadmap item 1); (c) Installing a built zip on the VM. |
| [for-083 and main](references/sections/for-083-and-main.md) | The branch still exists (last commit 9 Nov) although the server has moved on; |
| [After a new manager or CoA release](references/sections/after-a-new-manager-or-coa-release.md) | Read the resolver output for new keys or a "build |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from the repository at origin/main d3e030f (and PR #232's head fcfee51 |
