---
name: wildcard-frontier
description: ADVANCED. Open problems where James's Wildcard server project (coa-wildcard-mystic) can advance - eleven frontiers covering the lag budget, minutes-not-hours C++ feedback, a self-proving overnight deploy with rollback, the player-issue-to-automatic-fix pipeline (goal A), bots as testers, completing Mystic Enchant restoration (B), data-driven re-balancing (C), retention features (D), the custom launcher (E), no-behaviour-change technical reviews, and sustainability. For each - what exists today with evidence, what blocks it, the project's asset, the first three small PRs in this repo with a risk-class estimate, and a falsifiable milestone. Load when asked "what should we build next" or "what is not built yet", how to plan or sequence the roadmap, how to make the LOW automatic path real, how to speed up or pre-check builds, how to design the issue pipeline, telemetry, balance review, retention measures or launcher work. Everything forward-looking here is a proposal until James OKs it.
---


# Wildcard frontier: where the project can advance, and the first steps

**Status of this document.** Every forward-looking item below is a **Proposed practice (not yet adopted by James)**;
the designs are **design proposals (NOT BUILT YET, need James's OK)**. The facts under "Where the project stands"
were checked against the repository on 2026-11-22 and carry their source. Nothing here is a rule. The rules are in
`README.md` and `CHANGES.md` (DOCTRINE) and in `docs/agents/context/change-risk.md`, which is **DOCTRINE (PR #232, merged 22 Nov 2026)**: the matrix, the hard stops and the agent roles cited below are not on `main`
yet. Status words: DOCTRINE / PRACTICE / NOT BUILT YET / Proposed practice (not yet adopted
by James) / UNVERIFIED / OPEN.

**No step in this skill may be executed without change control.** Before any step that changes what the server,
patch night, the build, the site or the agents do: **classify with `wildcard-change-control` first**, respect the hard
stops, and remember that James merges. The "class estimate" given for each step is this skill's reading of the
matrix, to help planning. The `change-risk-analyst` (or James) decides.

## When NOT to use this skill
| You want to ... | Use instead |
|---|---|
| Classify a change, check a hard stop, or learn how PRs and merges work | `wildcard-change-control` |
| Hunt the lag spikes that are happening now | `wildcard-lag-spike-campaign` |
| Diagnose a failed build, a failed start or a failed patch night | `wildcard-debugging-playbook` |
| Find out whether something was already tried and why it was dropped | `wildcard-failure-archaeology` |
| Know what counts as evidence, or how to test a layer today | `wildcard-validation-and-qa` |
| Analyse a log or a measurement, or run an experiment properly | `wildcard-analysis-and-method` |
| Read logs and counters on the VM (`Timing.log`, `Logs\perf`) | `wildcard-diagnostics-and-tooling` |
| Work on the launcher, site, sign-up or relay as they are today | `wildcard-client-and-web` |
| Write or publish documentation, or check the public-repo rules | `wildcard-docs-and-publishing` |
| Fix one enchant or write one patch | `ascension-restoration` (one enchant) or `wildcard-patch-authoring` (one patch); this skill only says what is worth doing next |
| The lag pass/fail numbers | `wildcard-lag-spike-campaign`, Phase 1 step 5 (their single home) |
| Start, watch or fix a build | `wildcard-build-and-env` |
| Add or change a setting | `wildcard-settings-and-flags` |

Do not use this skill as authority that something exists. If a frontier file says NOT BUILT YET, check again before
relying on that too: the repo moves at up to 30 merged PRs a day.

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [Words used here](references/sections/words-used-here.md) | Word Meaning |
| [James's priority order (his decision)](references/sections/james-s-priority-order-his-decision.md) | The frontiers and the order of the first ten PRs below follow it: the lag campaign's measuring and its first |
| [What is built and what is not (as of 2026-11-22)](references/sections/what-is-built-and-what-is-not-as-of-2026-11-22.md) | Read this table before believing any document that describes the pipeline. |
| [The project's assets (what makes these frontiers reachable)](references/sections/the-project-s-assets-what-makes-these-frontiers.md) | Asset Why it matters Source |
| [The frontiers](references/sections/the-frontiers.md) | Each has its own file with the same eight parts: goal and owner, where it stands, why it falls short, the asset, |
| [Sequencing: what unlocks what (one page)](references/sections/sequencing-what-unlocks-what-one-page.md) | Lag campaign: measure-only step, then E1 (wildcard-lag-spike-campaign) ── first, before everything below Covers: Suggested order of the first ten PRs (Proposed practice, not yet adopted by James). |
| [What NOT to start yet (Proposed practice, not yet adopted by James)](references/sections/what-not-to-start-yet-proposed-practice-not-yet.md) | Do not start Until Why |
| [Scripts](references/sections/scripts.md) | This skill ships no scripts of its own (two prototypes were removed on 2026-11-22 as duplicates). |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from the repository at PR #232's head (fcfee51: 62a26e4, the #230 merge, plus two commits |
