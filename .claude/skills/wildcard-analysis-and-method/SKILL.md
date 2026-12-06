---
name: wildcard-analysis-and-method
description: Recipes to prove a cause or justify a number before a change (proc and uptime sums, tick budget, double application, which layer owns a bug) and the research method - prediction first, evidence bar, Fable case files.
---


# Wildcard: analysis recipes and research method
<!-- checked: 2026-11-24 3ea4d6a -->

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

| Section | Subsections |
|---|---|
| [When to use this skill](references/sections/when-to-use-this-skill.md) | - |
| [Words used here](references/sections/words-used-here.md) | - |
| [The calculator](references/sections/the-calculator.md) | - |
| [Recipe 1. Proc rate and uptime](references/sections/recipe-1-proc-rate-and-uptime.md) | - |
| [Recipe 2. Double application](references/sections/recipe-2-double-application.md) | - |
| [Recipe 3. A number by analogy](references/sections/recipe-3-a-number-by-analogy.md) | - |
| [Recipe 4. Tick capacity and throughput](references/sections/recipe-4-tick-capacity-and-throughput.md) | - |
| [Recipe 5. Tail analysis](references/sections/recipe-5-tail-analysis.md) | - |
| [Recipe 6. Query cost](references/sections/recipe-6-query-cost.md) | - |
| [Recipe 7. Growth arithmetic](references/sections/recipe-7-growth-arithmetic.md) | - |
| [Recipe 8. Overflow and units](references/sections/recipe-8-overflow-and-units.md) | - |
| [Recipe 9. Differential diagnosis by layer swap](references/sections/recipe-9-differential-diagnosis-by-layer-swap.md) | - |
| [Recipes 10 and 11. Reading a diff for hot-path cost; rate and economy sums](references/sections/recipes-10-and-11-reading-a-diff-for-hot-path-co.md) | - |
| [What is doctrine and what is proposed](references/sections/what-is-doctrine-and-what-is-proposed.md) | - |
| [B1. The evidence bar](references/sections/b1-the-evidence-bar.md) | - |
| [B2. Predict the number before you run](references/sections/b2-predict-the-number-before-you-run.md) | - |
| [B3. Assigned adversarial refutation](references/sections/b3-assigned-adversarial-refutation.md) | - |
| [B4. One change at a time, baseline first, reversible first](references/sections/b4-one-change-at-a-time-baseline-first-reversibl.md) | - |
| [B5 to B7. The idea lifecycle, where good ideas came from, patterns to avoid](references/sections/b5-to-b7-the-idea-lifecycle-where-good-ideas-cam.md) | - |
| [B8. How this plugs into change control and the Fable budget](references/sections/b8-how-this-plugs-into-change-control-and-the-fa.md) | - |
| [Checklist before you claim a cause or propose a number](references/sections/checklist-before-you-claim-a-cause-or-propose-a.md) | - |
| [References](references/sections/references.md) | - |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | - |
