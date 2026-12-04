---
name: wildcard-patch-authoring
description: Writing, changing, porting and pre-flighting the server C++ patches of coa-wildcard-mystic - the patches/NN-name.ps1 scripts and *.patch files the 3½ hour build applies to the CoA core and the bot modules. Load it before creating or editing anything under patches/, before pushing a branch that touches patches/, when the build stops at the step "Apply our patch scripts" or "Apply our patches", when a build log says "Core changed", "CoA changed", "SQUID changed", "was not found exactly once" or "no longer fits release", when a new CoA core release needs the patches re-anchored, or when mystic-enchants-scripts.patch must be regenerated. Covers the Edit-Core contract, choosing anchors, script order and numbering, where new code goes, the bots / Wildcard Hero class 10 / null / database / Windows-compile checklists, the CHANGES.md row, setting line and SQL companion, and scripts/preflight.py, which proves in about a minute, with no build, that every patch applies to the pinned sources.
---


# Wildcard patch authoring

A **patch** here is C++ that we add to somebody else's source code at build time. Nothing under `patches/` is
compiled as it stands: the build checks out CoA's code for one release, lays our edits on top, and compiles the
result. One build takes about 3½ hours on GitHub, and an edit that no longer fits is found partway into it. This
skill is how to write those edits so they fit, and how to prove that they fit in about a minute before you push.

All facts below were checked on 2026-11-22 against `origin/main` (`d3e030f`) and manager release
server-0.261119.114 (core c3f2fd4b2395, SQUID v3.0 4ef5ed9ebe75). File:line references to upstream code are for
those commits. `docs/agents/*` and `.claude/agents/*`
came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and are on `main`: what rests on them is **DOCTRINE**.

## When NOT to use this skill
| You want to | Use instead |
|---|---|
| Decide whether a change is a patch, a setting or SQL; understand the layers | wildcard-architecture-contract |
| Score the risk, find the path, know who may merge | wildcard-change-control |
| Add or change a setting, or find a setting's default | wildcard-settings-and-flags |
| Fix an enchant, talent or racial with data (SQL), or learn the restoration method | ascension-restoration |
| Understand AzerothCore/CoA internals (hooks, spell scripts, procs, the three databases) | azerothcore-coa-reference |
| Trigger or watch a build, or diagnose a build that failed after the patch steps (configure, compile, link, package). Tie-break for the two patch steps: that skill says what failed and how to rerun; this one fixes the patch | wildcard-build-and-env |
| Find out whether this patch or fix was tried before, and how it went | wildcard-failure-archaeology |
| Diagnose a symptom on the running server | wildcard-debugging-playbook |
| Test a built patch, or decide what counts as evidence | wildcard-validation-and-qa |
| Install a build, patch night, rollback | wildcard-run-and-operate |
| Change the client patch, addons, launcher or site | wildcard-client-and-web |
| Write the CHANGES.md row or PR text in house style | wildcard-docs-and-publishing |

## Start here
1. New patch: sections 2 to 8, then run the pre-flight (section 9) before you push.
2. Build stopped at "Apply our patch scripts" or "Apply our patches": section 9, then
   `references/reading-preflight-output.md`; after a core update, section 10.
3. Classify with wildcard-change-control before the pull request. James merges.

Any term not explained here: `.claude/skills/azerothcore-coa-reference/references/glossary.md`. Status words
(DOCTRINE, PRACTICE, NOT BUILT YET ...): wildcard-change-control, section 1.

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [1. The model in one screen](references/sections/1-the-model-in-one-screen.md) | The build is .github/workflows/build-worldserver.yml, job build. |
| [2. Before you write a patch](references/sections/2-before-you-write-a-patch.md) | Use the layer table in sibling skill |
| [3. Anatomy of a patch script](references/sections/3-anatomy-of-a-patch-script.md) | $ErrorActionPreference = 'Stop' # every error ends the script, so the build stops Covers: The Edit-Core contract. |
| [4. Choosing anchors](references/sections/4-choosing-anchors.md) | The anchor is the only thing tying your code to code that changes every week. |
| [5. Order, numbers and names](references/sections/5-order-numbers-and-names.md) | No number is used twice on main. |
| [6. Where new code goes](references/sections/6-where-new-code-goes.md) | Write a new header like this (script 96): Set-Content "$dir/Name.h" $header.Replace("rn", "n") -NoNewline. |
| [7. The three things that ship with a patch](references/sections/7-the-three-things-that-ship-with-a-patch.md) | 55-talent-fixes.ps1 (the class spell_wcme_backdraft) is paired with sql/enchants/140-talent-fixes.sql; |
| [8. Mandatory checklists](references/sections/8-mandatory-checklists.md) | Go through every list for every patch. |
| [9. Pre-flight: prove it applies before you push](references/sections/9-pre-flight-prove-it-applies-before-you-push.md) | It compiles nothing and runs no |
| [10. Porting after a core update](references/sections/10-porting-after-a-core-update.md) | A new manager release changes the commits scripts/resolve_release.py latest returns, and the daily build |
| [11. The `*.patch` files](references/sections/11-the-patch-files.md) | Five ordinary git diff files against the core; |
| [12. After the pre-flight passes](references/sections/12-after-the-pre-flight-passes.md) | 1. Open the pull request: what and why in plain words, the checklist answers, the pre-flight |
| [13. Proposal: make the pre-flight a required check on pull requests](references/sections/13-proposal-make-the-pre-flight-a-required-check.md) | Motivation, stated exactly: the context pack's rule "test the script against the |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from: .github/workflows/build-worldserver.yml, all 56 patches/*.ps1 and 5 *.patch, |
