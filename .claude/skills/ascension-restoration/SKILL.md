---
name: ascension-restoration
description: Digital-archaeology method and runbook for restoring Ascension's Mystic Enchants, talents and racials on the Wildcard realm. Covers the source hierarchy and conflict rule (client tooltip first), the restoration state with dated counts, the decision tree from a broken enchant to a proven recipe (twin link, school pair, teach table, action table, aura link, rebuilt spell, proc rules), sql/enchants conventions (numbering, WCME marker, wcme_owned, 000-reset, safe to run twice), the tracker and notes files, the per-batch checklist and in-game test commands. Load it when a player or James says "this enchant does nothing", "it procs on every hit", "this talent or racial is broken", "the tooltip says X but it does Y"; when asked to fix, audit, research, test or document an enchant, talent or racial; when writing or reviewing a file in sql/enchants; or when updating enchants/tracker.csv. If it is not yet clear the fault is in the enchant data, start with wildcard-debugging-playbook.
---


# Ascension restoration: Mystic Enchants, talents and racials

**Priority first.** James's order of work is (1) lag spikes, (2) pipeline, testing and validation, (3) broken
enchants **last**. Do enchant work when it is asked for, or when nothing in (1) or (2) is waiting. A complete,
working Mystic Enchant system is still one of the project's end goals.

**What this is.** Ascension, the game these systems come from, is gone: no site, no forums, no server code. Its
Mystic Enchants (passive effects a character collects and slots) exist on our server only as client data, and
most of the clever ones were driven by Ascension's own server code, which nobody has. So each broken enchant is
reconstructed from evidence. This skill is the method, the proven recipes, and the record-keeping.

**Two rules that override everything below.**

1. Any step that changes what the server does: **classify with wildcard-change-control first.** James merges.
2. This repository is public. **Never paste tooltip or description text from the client or the archived builder
   into it**: not in SQL comments, docs, tracker cells, commit messages or pull requests. Paraphrase in your own
   words ("Execute grants a haste buff"), and refer to spells by name and id.

## When NOT to use this skill
| You are doing | Use instead |
|---|---|
| Deciding the risk class, whether James must review, or how to branch and merge | wildcard-change-control |
| Writing or porting the C++ (`patches/*.ps1`, `*.patch`), anchors, pre-flight against the pinned core | wildcard-patch-authoring |
| Needing to understand `spell_proc`, auras, class family flags, spell scripts or core hooks in depth | azerothcore-coa-reference |
| Deciding what counts as proof, or designing a test or check | wildcard-validation-and-qa |
| Patch night, `Start-Server.cmd`, restarts, rollback on the VM | wildcard-run-and-operate |
| Reading `patch-night.log`, `Server.log`, `Errors.log` or measuring anything | wildcard-diagnostics-and-tooling |
| A fix that "does nothing" after a restart and you do not know which layer failed | wildcard-debugging-playbook |
| Building or shipping the client patch, the addon to players, the launcher | wildcard-client-and-web |
| A setting such as `CoA.MysticEnchants.*` or `Wildcard.*`: defaults, which build, how to add one | wildcard-settings-and-flags |
| Public-repo rules, house style, `CHANGES.md` wording | wildcard-docs-and-publishing |
| Re-balancing enchants as a system, or brand-new enchants as a feature | wildcard-frontier |
| Lag, bots, performance | wildcard-lag-spike-campaign |

## Start here
1. Find the enchant in `enchants/tracker.csv` (by name or spell id).
2. Check `enchants/core-overlap-review.csv`: if the core already does it, add nothing.
3. Section 3 picks the recipe; `references/recipes.md` has the exact steps.
4. Section 8 is the per-batch checklist; section 4 the in-game test.
5. Classify with `wildcard-change-control` before the pull request. James merges.

Status words used below (DOCTRINE, PRACTICE, NOT BUILT YET, Proposed practice, UNVERIFIED,
OPEN) are defined in `wildcard-change-control`, section 1. The risk matrix and hard stops come from
`docs/agents/*`: **DOCTRINE (PR #232, merged 22 Nov 2026)**.

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [Words used here](references/sections/words-used-here.md) | Word Meaning |
| [1. The sourcing method](references/sections/1-the-sourcing-method.md) | Watch out: with the WildcardEnchants addon on, about 200 enchants show their twin's text Covers: Source hierarchy (strongest first); Conflict rule (James's decision); What counts as an outlier (stop and ask James); How to record a source and an assumption. |
| [2. Current state](references/sections/2-current-state.md) | Mismatches found on 2026-11-22 (state them; |
| [3. Decision tree: given a broken enchant, which recipe?](references/sections/3-decision-tree-given-a-broken-enchant-which-rec.md) | If it still misbehaves, look in the core-*-gaps.csv files Covers: The pitfalls that have actually bitten. |
| [4. In-game test protocol](references/sections/4-in-game-test-protocol.md) | (including additem through the console) without his say-so: hard stops 1 (GM or console commands) and 2 (gives |
| [5. SQL file conventions (`sql/enchants/`)](references/sections/5-sql-file-conventions-sql-enchants.md) | Numbering, as the 64 files stand on 2026-11-22 (no written rule; |
| [6. When SQL is not enough](references/sections/6-when-sql-is-not-enough.md) | Before proposing new C++, check the doc's "Next candidates": most remaining groups are unlocked by one generic |
| [7. Tracker discipline](references/sections/7-tracker-discipline.md) | (spell, name, quality, scroll item, audit, family, status, fix, twin, fix file, tested, notes). |
| [8. A new batch, end to end](references/sections/8-a-new-batch-end-to-end.md) | Small batches: one recipe, one file. |
| [9. Talents and racials](references/sections/9-talents-and-racials.md) | Talents are restored the same way, in patches/55-talent-fixes.ps1 plus sql/enchants/140-talent-fixes.sql |
| [10. Remaining work](references/sections/10-remaining-work.md) | This table was written on 2026-11-01 and has not been |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from the checkout at fcfee51 (PR #232's head: 62a26e4, the #230 merge, plus two commits |
