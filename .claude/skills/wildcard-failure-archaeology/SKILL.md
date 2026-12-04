---
name: wildcard-failure-archaeology
description: The dated chronicle of every investigation, dead end, revert, retry and rejected fix in the coa-wildcard-mystic repository (30 Oct to 24 Nov 2026), each with symptom, root cause, evidence (commit, PR, file), what was tried and rejected, status and lesson. Load it before repeating a fix or experiment that feels familiar, or changing a value that looks odd, to check whether it was already tried (bot count 1000/1500/1250/1000/750, view distance 75/150, zone waking, logging, twin links, Arcane Charge, dud filter, runaway procs, core overlap review). Load it when asked "why is X set this way", "was this tried before", "why was this reverted", "what happened with for-083", "which branches are unmerged or abandoned", "what is still an open question", or when adding a new entry after an incident. Covers builds and core updates (.83 to .114), patch night and settings kit, performance and bots, enchants and spells, client patch, launcher and site, unmerged branches and lost commits. Not for quick symptom lookup.
---


# Wildcard failure archaeology

The chronicle of what has already been fought over on James's Wildcard server project, so that nobody re-fights
a settled battle or mistakes an abandoned experiment for a new idea.

It covers the whole history of the repository: 30 October to 22 November 2026, every branch. Each entry was read
out of a commit message, a file comment, a tracker or a document in this repository, and cites it. **Nothing in
it was re-checked on the server VM, and nothing was re-tested in game.** Where history does not state a cause,
the entry says "not known" and stops. It does not guess.

## When NOT to use this skill
| You want | Use instead |
|---|---|
| "I have this symptom right now, what do I check?" | `wildcard-debugging-playbook` (symptom to triage table). This chronicle is organised by story and date, not by symptom. |
| To decide whether a change may be made, and by which path | `wildcard-change-control`. Nothing here authorises a change. Any step that changes server behaviour: classify with `wildcard-change-control` first; James merges. |
| The step-by-step plan for the lag spikes | `wildcard-lag-spike-campaign`. This skill only records what was already tried and measured. |
| How the layers fit together, and why | `wildcard-architecture-contract` |
| How AzerothCore, CoA spells, procs and bots work | `azerothcore-coa-reference` |
| What counts as tested, and how to test | `wildcard-validation-and-qa` |
| How the launcher, site and services work today | `wildcard-client-and-web` |

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [When to use this skill](references/sections/when-to-use-this-skill.md) | Before you propose a fix, a setting change or an experiment: check whether it was tried, |
| [How to use it (two minutes)](references/sections/how-to-use-it-two-minutes.md) | 1. Find the theme in the table below and open that one reference file. Do not |
| [Words used in every file](references/sections/words-used-in-every-file.md) | Status words: fixed (a commit says so; |
| [Index of entries](references/sections/index-of-entries.md) | ### Builds and core updates ( references/build-and-core-updates.md ) Covers: Builds and core updates (`references/build-and-core-updates.md`); Patch night and settings (`references/patch-night-and-settings.md`); Performance and bots (`references/performance-and-bots.md`); Enchants and spells (`references/enchants-and-spells.md`); Client, launcher, site (`references/client-launcher-site.md`). |
| [Settled battles: do not re-fight these](references/sections/settled-battles-do-not-re-fight-these.md) | Each line is a thing that looks like a good idea and has a recorded outcome. |
| [Open questions history leaves unanswered](references/sections/open-questions-history-leaves-unanswered.md) | Each is something a reader will want to know and the repository does not say. Covers: Lag spikes (the top priority); Enchants; Builds, patch night, client; Branches and process. |
| [Patterns that repeat across themes](references/sections/patterns-that-repeat-across-themes.md) | These are observations from the entries, not rules. |
| [How to add an entry](references/sections/how-to-add-an-entry.md) | Add an entry when an investigation closes, a fix is reverted, a test result is recorded, or an experiment ends |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from the repository alone, at origin/main = d3e030f (710 commits, 205 merged pull |
