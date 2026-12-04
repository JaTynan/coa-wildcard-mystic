---
name: wildcard-analysis-and-method
description: First-principles analysis recipes and the research method for the Wildcard server (CoA / AzerothCore 3.3.5a, about 750 bots). Load when a task needs to prove a cause or justify a number before changing anything ("prove it before changing it", "is this number justified") - proc rate and buff uptime arithmetic, an effect applied twice, a number chosen by analogy with a similar ability, tick budget and bot capacity, why averages hide spikes, a query that scans a whole table, a file or counter that grows or overflows, finding which layer owns a bug by swapping one, reading a patch diff for per-tick cost, drop-rate and XP sums. Also for turning a hunch into an accepted change - writing the prediction down before running, the evidence bar, one change at a time, a reviewer told to break the claim, preparing a Fable case file, retiring a failed idea in writing. Each recipe has a worked example from this repository. Not for running measuring tools, the lag campaign or acceptance thresholds.
---


# Wildcard: analysis recipes and research method

**Purpose.** Stop two failures that cost this project the most: a change shipped on a guess that later has to be
undone, and a 3½ hour build spent to learn something a sum on paper would have told you. Part A is eleven
ways to work a problem out first. Part B is the method that turns a hunch into a change James can accept.

Everything dated "as of 2026-11-22" was checked against the repository on that day. Numbers quoted from the live
server come from commit messages, settings comments and docs in the repo, not re-verified on the VM on 2026-11-22.

## When NOT to use this skill
| You need | Use instead |
|---|---|
| How to read Timing.log, Logs/perf CSVs, mysql-slow.log, the settings report; analysis scripts for them | `wildcard-diagnostics-and-tooling` |
| The step-by-step plan for the live lag spikes | `wildcard-lag-spike-campaign` |
| Pass/fail thresholds, what counts as tested, the test inventory | `wildcard-validation-and-qa` |
| Risk class, hard stops, who merges | `wildcard-change-control` |
| The full list of past investigations and dead ends | `wildcard-failure-archaeology` |
| Symptom to first check, across all layers | `wildcard-debugging-playbook` |
| How procs, auras and `spell_proc` work in the core | `azerothcore-coa-reference` |
| The enchant source hierarchy, recipes and tracker conventions | `ascension-restoration` |
| Writing the patch once the analysis is done | `wildcard-patch-authoring` |

**Change control comes first.** Nothing here authorises a change. Any step that changes server behaviour
(a setting, SQL, a patch, an addon): classify with `wildcard-change-control` first, respect the hard stops, and
James merges. Analysis and read-only measurement need no classification.

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [When to use this skill](references/sections/when-to-use-this-skill.md) | Use it when there is a symptom with more than one possible cause, a number to choose or defend, a patch or case |
| [Words used here](references/sections/words-used-here.md) | Term Meaning |
| [The calculator](references/sections/the-calculator.md) | It reads nothing from the server. |
| [Recipe 1. Proc rate and uptime](references/sections/recipe-1-proc-rate-and-uptime.md) | Never paste tooltip text into the repo. |
| [Recipe 2. Double application](references/sections/recipe-2-double-application.md) | The core added the 20 straight onto the 0.8 multiplier (figures from the header of |
| [Recipe 3. A number by analogy](references/sections/recipe-3-a-number-by-analogy.md) | The repo names this "the conflict rule" |
| [Recipe 4. Tick capacity and throughput](references/sections/recipe-4-tick-capacity-and-throughput.md) | An idle server spins at about 250 ticks/s (docs/performance.md). |
| [Recipe 5. Tail analysis](references/sections/recipe-5-tail-analysis.md) | The mean moves from 36 to 37.9 ms. |
| [Recipe 6. Query cost](references/sections/recipe-6-query-cost.md) | The wait was still there at 08:31, when a temporary slow-query log over 1 s went in (cc145e5, PR #82). |
| [Recipe 7. Growth arithmetic](references/sections/recipe-7-growth-arithmetic.md) | Divide growth by cycles: 21.8 MB over 16 writes would be 1.4 MB |
| [Recipe 8. Overflow and units](references/sections/recipe-8-overflow-and-units.md) | The fix casts both sides to double (99f4fa7, PR #73). |
| [Recipe 9. Differential diagnosis by layer swap](references/sections/recipe-9-differential-diagnosis-by-layer-swap.md) | Pick the swap that halves the list and costs least: settings and SQL cost |
| [Recipes 10 and 11. Reading a diff for hot-path cost; rate and economy sums](references/sections/recipes-10-and-11-reading-a-diff-for-hot-path-co.md) | Full text, with the worked examples, at the end of references/worked-examples.md ("Recipe 10", "Recipe 11"). |
| [What is doctrine and what is proposed](references/sections/what-is-doctrine-and-what-is-proposed.md) | DOCTRINE (written in README, CHANGES.md or docs on main , including the rows whose source is |
| [B1. The evidence bar](references/sections/b1-the-evidence-bar.md) | A mechanism that needs a second story for any of these is not the cause. |
| [B2. Predict the number before you run](references/sections/b2-predict-the-number-before-you-run.md) | The wake-radius change stated its theory ("each extra player costs a |
| [B3. Assigned adversarial refutation](references/sections/b3-assigned-adversarial-refutation.md) | Proposed practice (not yet adopted by James) for everything else that claims a cause (a |
| [B4. One change at a time, baseline first, reversible first](references/sections/b4-one-change-at-a-time-baseline-first-reversibl.md) | Proposed practice (not yet adopted by James). *Purpose:* be able to say which change did what. |
| [B5 to B7. The idea lifecycle, where good ideas came from, patterns to avoid](references/sections/b5-to-b7-the-idea-lifecycle-where-good-ideas-cam.md) | All three are Proposed practice (not yet adopted by James) and live in full, with their evidence, in |
| [B8. How this plugs into change control and the Fable budget](references/sections/b8-how-this-plugs-into-change-control-and-the-fa.md) | Likelihood totals 6 to 8 are low, 9 to 12 medium, 13 to 18 high. |
| [Checklist before you claim a cause or propose a number](references/sections/checklist-before-you-claim-a-cause-or-propose-a.md) | [ ] One mechanism, written as a sentence that could be false |
| [References](references/sections/references.md) | references/worked-examples.md : read when applying a recipe for the first time, or when you need the |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from the repository checkout fcfee51 (PR #232's head: 62a26e4, the #230 merge, plus two |
