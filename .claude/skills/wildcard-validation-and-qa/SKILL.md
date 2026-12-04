---
name: wildcard-validation-and-qa
description: Evidence, testing and validation for the Wildcard (CoA / AzerothCore 3.3.5a) server repository coa-wildcard-mystic. Load this when a task needs to decide whether a change is proven enough to merge or go live; when scoring L4 "proof before going live" in the risk matrix; when asked "has this been tested?" or "what is verified?"; to run the pre-merge check set before a pull request (all nine check scripts and which is the authority for what); when testing a setting, an SQL file, a C++ patch, an addon, the client patch, the launcher or the sign-up service; when recording an in-game test result in the tracker; when designing the smoke test, the 4:37 am check or automatic rollback (NOT BUILT YET, design proposal inside); or when turning a past incident into a regression check. Covers the evidence ladder, proposed acceptance thresholds, the tested inventory, per-layer test steps and how to add a check.
---


# Wildcard validation and QA

This skill answers one question: **what proof do we have, and what proof do we need, before a change goes live?**

The honest starting point, as of 2026-11-22:

- **There are no automated tests.** The only CI is `.github/workflows/build-worldserver.yml`, and its only runtime
  check is `worldserver.exe --version` (step "Check it starts and reports its revision").
- The only systematic test record is for Mystic Enchants: 49 of 6,440 tracker rows have a result, all from three
  sessions (31 Oct, 2 Nov, 3 Nov). 47 of the 61 files in `patches/` have no recorded test of any kind.
- The "smoke test", the "4:37 am check" and "rolled back if the check fails" named in the LOW path of
  `docs/agents/context/change-risk.md` are **NOT BUILT YET**. Patch night has `StartAndCheck` and a fall-back to the
  official world server, and nothing after that.
- A static checker now exists and is tested: `scripts/repo_lint.py` (this skill). On the current repository it
  reports 0 errors and 6 warnings.

Why this matters here more than usual: a build takes about 3½ hours on GitHub Actions and often fails deep inside (a
failed anchor, a compile error, a start-up failure after install). Every failure caught before the build saves
those hours. Pipeline, testing and validation is the owner's second priority, after the lag spikes.

Words used below, once:

- **DOCTRINE**: a rule written in README.md, CHANGES.md or docs/ on `main`. Follow it.
- **DOCTRINE (PR #232, merged 22 Nov 2026)**: anything in `docs/agents/*` or `.claude/agents/*`
  (the risk matrix, hard stops, L4, the LOW path, `patch-night.md`). Those files are not on `main` yet; every
  citation of them below carries this status.
- **PRACTICE**: what the history shows people actually did. Useful, not binding.
- **Proposed practice (not yet adopted by James)**: this skill's suggestion, always labelled so. Other status
  words: NOT BUILT YET, UNVERIFIED, OPEN. James has said there are no
  firm unwritten rules and he is open to best-practice suggestions; a proposal becomes a rule only when he says so.
- **GM**: a game-master account, which can type dot commands such as `.aura` in game.
- **Rung**: a level on the evidence ladder below.
- **Scratch database**: a throwaway copy of the world database that nobody plays on.
- Any other term: `.claude/skills/azerothcore-coa-reference/references/glossary.md`.

## When NOT to use this skill
| You want to | Use instead |
|---|---|
| Classify a change (LOW / MEDIUM / HIGH), know the hard stops, or know who merges | wildcard-change-control. This skill only supplies the evidence for its L4 score |
| Find out why something is broken right now | wildcard-debugging-playbook |
| Read or measure logs: `Timing.log`, perf CSVs, `Errors.log`, `patch-night.log`, slow queries | wildcard-diagnostics-and-tooling (its scripts do the measuring; this skill says what result is acceptable) |
| Check that a patch script applies to the pinned sources before a build | wildcard-patch-authoring (the pre-flight) |
| Understand a build failure, trigger or watch a build | wildcard-build-and-env |
| Write enchant SQL, use the tracker's other columns, find the intended behaviour of an enchant | ascension-restoration |
| Run patch night, restart, restore the official server, roll back by hand | wildcard-run-and-operate |
| Read the full story of a past incident | wildcard-failure-archaeology (this skill keeps only the check each incident suggests) |
| Work on the lag spikes | wildcard-lag-spike-campaign |
| Know the launcher, site and sign-up internals | wildcard-client-and-web |

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [Quick start: before you open a pull request](references/sections/quick-start-before-you-open-a-pull-request.md) | Exit code 0 = no errors, 1 = at least one error, 2 = the tool could not run. |
| [1. The evidence ladder](references/sections/1-the-evidence-ladder.md) | Incident: build 57 passed worldserver.exe --version (rung 4) and stopped at |
| [2. What practice has been (so you can tell it from the proposals)](references/sections/2-what-practice-has-been-so-you-can-tell-it-from.md) | Layer What history shows people did Source |
| [3. Proposed acceptance thresholds (not yet adopted by James)](references/sections/3-proposed-acceptance-thresholds-not-yet-adopted.md) | Everything in this section is a proposal. |
| [4. How this ties to L4 in the risk matrix](references/sections/4-how-this-ties-to-l4-in-the-risk-matrix.md) | Proposed reading of those three lines against what exists on 2026-11-22 (not yet adopted by James; |
| [5. What is recorded as tested (the verified inventory)](references/sections/5-what-is-recorded-as-tested-the-verified-invent.md) | Much of this code is live and used daily, so much of it has been seen working; |
| [6. How to test each layer today](references/sections/6-how-to-test-each-layer-today.md) | Step-by-step tables with the rung each step earns: references/how-to-test-each-layer.md (read it when you have |
| [7. How to record a test result](references/sections/7-how-to-record-a-test-result.md) | Formats in practice: the first four results (31 Oct) are 2026-10-31 pass: Ice Block resets Frost Nova in Covers: Enchants (doctrine: "Write the result and date in the tracker's tested column"); Everything else (proposed, not yet adopted by James). |
| [8. The smoke-test gap and the proposal](references/sections/8-the-smoke-test-gap-and-the-proposal.md) | Read references/smoke-test-spec.md before touching this area. |
| [9. Regression inventory: incidents as checks](references/sections/9-regression-inventory-incidents-as-checks.md) | Proposed practice (not yet adopted by James): every incident becomes a row naming the cheapest check that would |
| [10. How to add a test or a check](references/sections/10-how-to-add-a-test-or-a-check.md) | Error only for a written rule or a near-certain run-time failure; |
| [11. The pre-merge check set](references/sections/11-the-pre-merge-check-set.md) | This is the library's one list of the check scripts and which is the authority for what. |
| [12. Scripts in this skill](references/sections/12-scripts-in-this-skill.md) | All three are Python 3 standard library only, read-only, have --help, leave no __pycache__, and are safe to run anywhere, including on the VM |
| [13. Reference files](references/sections/13-reference-files.md) | File Read it when |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 against the checkout fcfee51 (PR #232's head: 62a26e4, the #230 merge, plus two commits adding |
