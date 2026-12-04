---
name: wildcard-change-control
description: Change control for James's Wildcard server repo (coa-wildcard-mystic) - the gate every change passes. How a change is classified (eight hard stops, impact and likelihood checks, the LOW/MEDIUM/HIGH matrix), which path it takes (automatic, James merges, Fable review), the route for each of the three sources of change (James asks, a player issue, an agent-proposed technical change), branch, PR and merge rules, rollback authority, the non-negotiables with their incidents, the pre-merge checklist, and the register of proposed practices. Load it before opening, reviewing or merging any PR; before any step that changes server behaviour (settings, SQL, patches, addons, patch night, sign-up, launcher); FIRST when "a player reported a bug" or a GitHub issue needs triage; when asked "is this safe to merge", "what risk is this", "who approves this", "can this go in tonight", "who may roll this back"; and before proposing a new process or rule. It classifies only; the fix is in the skill for that layer.
---


# Wildcard change control

Facts here are as of 2026-11-22. Checked at `fcfee51` (PR #232's head: `62a26e4`, the #230 merge, plus two commits
adding `.claude/agents/` and `docs/agents/`) and at `origin/main` `d3e030f` (#231, which adds only
`signup/WildcardConsole.py` and three lines of `signup/WildcardSignup.py`, and is not in that checkout).
`docs/agents/*` and `.claude/agents/*`
came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and are on `main`: what rests on them is **DOCTRINE**. Re-checked 24 Nov 2026. Volatile facts are date-stamped; re-check commands
are at the end.

This skill classifies a change and names its path. It never authorises a change by itself. James merges.

## When NOT to use this skill
| You need | Use instead |
|---|---|
| To find out why something is broken | `wildcard-debugging-playbook` |
| The history of an investigation or a rejected fix | `wildcard-failure-archaeology` |
| Why the layers are built the way they are | `wildcard-architecture-contract` |
| AzerothCore or CoA internals to judge a diff | `azerothcore-coa-reference` |
| How to restore an enchant, the conflict rule, tracker conventions | `ascension-restoration` |
| A setting's meaning, default or how to add one | `wildcard-settings-and-flags` |
| Build steps, triggering or watching a build, build failures | `wildcard-build-and-env` |
| Writing a patch, anchors, the pre-flight procedure itself | `wildcard-patch-authoring` |
| Patch night anatomy, the go-live table, restore and snapshot procedures on the VM | `wildcard-run-and-operate` |
| Measuring anything (logs, timing, slow queries) | `wildcard-diagnostics-and-tooling` |
| What counts as evidence, how to test, the pre-merge check set, the smoke-test design | `wildcard-validation-and-qa` |
| PR and commit wording, the PR template, public-repo rules in detail, licences | `wildcard-docs-and-publishing` |
| Launcher, site, sign-up service, the bug-report relay internals and its defects | `wildcard-client-and-web` |
| The lag spikes | `wildcard-lag-spike-campaign` |
| Analysis method, experiment design | `wildcard-analysis-and-method` |
| Building the automatic issue pipeline (goal A) | `wildcard-frontier` |

Any term not explained here: `.claude/skills/azerothcore-coa-reference/references/glossary.md`.

## 1. Read this first: what is doctrine and what is not
| Label used in this skill | Meaning |
|---|---|
| **DOCTRINE** | Written in the repo on `main`: `README.md`, `CHANGES.md`, `docs/*`. Follow it. |
| (retired) **INTENDED DOCTRINE** | Used until 24 Nov for the risk matrix, the agents and the context packs (`docs/agents/*`, `.claude/agents/*`) while PR #232 was open. PR #232 merged on 22 Nov 2026 (`0802d4f`), so they are DOCTRINE; the label is no longer used. |
| **PRACTICE** | What git history shows actually happens. |
| **NOT BUILT YET** | Described in a document, but no script, workflow or agent in the repo does it. |
| **Proposed practice (not yet adopted by James)** | A suggestion in section 9, or in another skill and indexed in `references/proposed-practices.md`. Never present one as a rule. James has said there are no firm unwritten rules and that he is open to best-practice suggestions with a stated purpose. |
| **UNVERIFIED** | Could not be checked from the repository; the sentence says how to check it. |
| **OPEN** | A question or fault with no confirmed answer yet. |

This table is the one glossary of status words for the whole skill library.

Three plain facts decide everything below:

1. **A merge to `main` is a deployment.** Patch night downloads `main` as a zip at every run
   (`patch-night/PatchNight.ps1`, function `FetchRepo`) and applies it. There is no second gate after the merge.
2. **James merges.** All 205 merged PRs on `main` (30 Oct to 22 Nov 2026) were merged by JaTynan through GitHub.
   Nothing in the repo merges automatically.
3. **No automated tests exist.** The only CI is `.github/workflows/build-worldserver.yml`. Its only runtime check
   is that the built program starts and prints its version.

### When a merged change goes live

Settings, SQL, addons, launcher, sign-up and patch-night scripts go live at the next patch-night run (daily,
countdown from 3:30 am, restart 4:00 am). C++ under `patches/` goes live only after a build that contains it (the
daily workflow rebuilds by itself when `patches/` changed, since PR #241; it starts about 8:30-11 pm Sydney and
takes about 3½ hours) and then the next 3:30 am run. **A merged `patch-night/*` change runs the same night with no night of grace:**
the run downloads `main` and restarts itself as the new copy (`PatchNight.ps1:742-754`), guarded only by a check
that every `.ps1` parses. The one table, with times and sources: `wildcard-run-and-operate`, "When does my merged
change go live?".

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [2. Classify the change (DOCTRINE: PR #232, merged 22 Nov 2026)](references/sections/2-classify-the-change-doctrine-pr-232-merged-22.md) | Source: docs/agents/context/change-risk.md, reproduced here in full so this skill stands alone. Covers: Step 1: hard stops (any one = HIGH and never automatic, whatever the scores); Step 2: impact (if it goes wrong, how bad?). Score each 1-3; impact = the HIGHEST score; Step 3: likelihood (how likely is it to go wrong?). Score each 1-3 and ADD them; Step 4: the matrix; Step 5: confidence. |
| [3. What of this is NOT BUILT YET (verified 2026-11-22)](references/sections/3-what-of-this-is-not-built-yet-verified-2026-11.md) | Do not tell anyone a step ran unless it exists. |
| [4. The three sources of change and the route each takes](references/sections/4-the-three-sources-of-change-and-the-route-each.md) | Every route ends at the same gate: classify (section 2), then the path. Covers: 4.1 James asks (chat, or his own PR); 4.2 A player files an issue; 4.3 An agent proposes a technical change. |
| [5. Branch, PR and merge rules](references/sections/5-branch-pr-and-merge-rules.md) | History follows the README: 205 PRs merged in 24 days, with |
| [6. Non-negotiables, with the reason and the incident](references/sections/6-non-negotiables-with-the-reason-and-the-incide.md) | Each was checked in git history. Covers: Rollback authority. |
| [7. Pre-merge checklist](references/sections/7-pre-merge-checklist.md) | Run through this for every PR. |
| [8. What a reviewer (James) must see](references/sections/8-what-a-reviewer-james-must-see.md) | In the PR description, in plain English, in this order: |
| [9. Proposed practices (not yet adopted by James)](references/sections/9-proposed-practices-not-yet-adopted-by-james.md) | That file also holds the index of every proposal made in the other skills |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from README.md, CHANGES.md, docs/agents/, .claude/agents/*.md, |
