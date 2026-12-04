---
name: wildcard-architecture-contract
description: START HERE when new to James's Wildcard WoW server project (coa-wildcard-mystic). The whole system on one page (GitHub repo, Actions build, releases, the Windows VM, CF-Server-Manager, world and auth servers, MySQL, patch night, settings kit, SQL fixes, addons, client patch, launcher, site, sign-up and status services, Ollama bot chat), the load-bearing design decisions and why they were made, the numbered invariants that must keep holding with a check for each (check_contract.py), known violations and weak points with severity, and a decision table for which layer a change belongs in. Load it when asked "I am new, where do I start", "how does this all fit together", "which layer does this belong in", "why is it built this way", "is it safe to change how patch night, the build, the SQL reset or the settings kit works", or before designing or reviewing a change that crosses layers. Not a how-to for any single layer; for the date a merged change goes live, load wildcard-run-and-operate.
---


# Wildcard architecture contract

What the system is, why it is shaped this way, and what must stay true. Read it before you change anything that
touches more than one layer. Facts are from the checkout at `fcfee51` (PR #232's head: `62a26e4`, the #230 merge,
plus two commits adding `.claude/agents/` and `docs/agents/`) and `origin/main` `d3e030f` (#231, which differs only
under `signup/`), on 22 Nov 2026, unless a line says otherwise. Nothing here was re-checked on the live VM on 2026-11-22; every claim about the VM comes from the scripts
that run there.

**Before changing server behaviour: classify with `wildcard-change-control` first. James merges.** Changes to patch
night, the build workflow, the installer or rollback are a hard stop (always HIGH, never automatic;
`docs/agents/context/change-risk.md`, hard stop 5). `docs/agents/*` and `.claude/agents/*`
came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and are on `main`: what rests on them is **DOCTRINE**. Status words are defined in `wildcard-change-control`, section 1.

## When NOT to use this skill
| You need | Use instead |
|---|---|
| To decide whether a change may go ahead, its risk class, who merges | `wildcard-change-control` |
| A symptom looked up, or a failing build, start or patch night diagnosed | `wildcard-debugging-playbook` |
| The story of a past investigation, revert or dead end | `wildcard-failure-archaeology` |
| How AzerothCore or CoA works inside (spells, procs, hooks, the databases, bots) | `azerothcore-coa-reference` |
| To restore an enchant or write an enchant SQL file | `ascension-restoration` |
| A setting's name, default, file or the checklist for adding one | `wildcard-settings-and-flags` |
| The build step by step, how to trigger or watch it, build failures | `wildcard-build-and-env` |
| To write or port a patch script, or pre-flight anchors without a build | `wildcard-patch-authoring` |
| To run, restart, roll back or inspect the server; the VM file map | `wildcard-run-and-operate` |
| To measure something (logs, counters, timing) | `wildcard-diagnostics-and-tooling` |
| What counts as tested; how to add a check or a smoke test | `wildcard-validation-and-qa` |
| Doc templates, house style, what may be published | `wildcard-docs-and-publishing` |
| Launcher, site, sign-up, client patch and addon how-to | `wildcard-client-and-web` |
| The lag spike investigation | `wildcard-lag-spike-campaign` |
| Analysis method or open research problems | `wildcard-analysis-and-method`, `wildcard-frontier` |

## Start here
1. New to the project: read section 2 (the system on one page), then section 3 (how a change reaches a player).
2. Deciding where a change belongs: section 8, first row that fits.
3. About to change patch night, the build, the SQL reset or the settings kit: sections 4 to 7, then run
   `python3 -I .claude/skills/wildcard-architecture-contract/scripts/check_contract.py` (exit 0 = no new FAIL).
4. Then classify with `wildcard-change-control`. James merges.

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [1. Words used here](references/sections/1-words-used-here.md) | Word Meaning |
| [2. The system on one page](references/sections/2-the-system-on-one-page.md) | UPSTREAM (not ours, pinned per manager release) GITHUB: JaTynan/coa-wildcard-mystic (PUBLIC) |
| [3. From a merged pull request to a player's screen](references/sections/3-from-a-merged-pull-request-to-a-player-s-scree.md) | Know which one your change is on before you promise anyone a date. |
| [4. Load-bearing decisions and why](references/sections/4-load-bearing-decisions-and-why.md) | Each of these holds something up. |
| [5. Invariants](references/sections/5-invariants.md) | Each is a statement you can test. |
| [6. Known violations as of 2026-11-22](references/sections/6-known-violations-as-of-2026-11-22.md) | Found by running the static check on the checkout of 2026-11-22 (it prints these as KNOWN, and exits 1 only for a |
| [7. Known weak points](references/sections/7-known-weak-points.md) | Severity: High = can take the server down or expose something, with no automatic guard. |
| [8. Boundaries: which layer does my change belong in?](references/sections/8-boundaries-which-layer-does-my-change-belong-i.md) | Pick the first row that fits. |
| [9. Provenance and maintenance](references/sections/9-provenance-and-maintenance.md) | Written 2026-11-22 from the checkout at fcfee51 (PR #232's head on 62a26e4; |
