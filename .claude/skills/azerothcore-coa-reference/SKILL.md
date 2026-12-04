---
name: azerothcore-coa-reference
description: Domain reference for the game server behind this repository - AzerothCore 3.3.5a, the Conquest of Azeroth (CoA) fork and SQUID's Playerbots, on the Wildcard realm. Explains the spell system (Spell.dbc vs spell_dbc, effects, auras, procs, proc flags, spell_proc columns and AttributesMask 2, spell_linked_spell type 2, SpellAffect and class family flags, spell scripts and spell_script_names), every wcme_ table, the CoA enchant tables, the three databases, the config API sConfigMgr GetOption, the script hooks the repository's patches use, the world update loop, map threads and diff, why per-tick code is costly, Hero class 10 versus CoA classes 12-32, bot guards such as IsBot and IsRealPlayer, GM and console commands, the client MPQ and addon side, and a glossary. Load it when a task mentions any of those terms, when asked "what does this table or column do" or "where does this code run", or before reviewing a patch or enchant SQL. It explains; it holds no fix recipes.
---


# AzerothCore and CoA, as they apply to this server

This is the background a capable engineer lacks on day one here: how the game server works **in the places this
repository touches**, with the file that proves each statement. It is a reference, not a procedure. Nothing in it
changes the server.

How to cite in this skill: `core:` is a path in the pinned CoA core, `squid:` a path in the pinned SQUID bots;
anything else is a path in this repository. Facts were checked on **2026-11-22** against release
`server-0.261119.114` (core `c3f2fd4b`, SQUID `4ef5ed9e`, tag v3.0). Upstream line numbers move with every
release: when one matters, re-find it with the grep commands at the end of each file.

`docs/agents/*` and `.claude/agents/*` are cited below (the hard stops, the risk matrix, the patch rules). They
came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and are on `main`: what rests on them is **DOCTRINE**. Status words are
defined in `wildcard-change-control`, section 1.

## When NOT to use this skill
| You want to... | Use instead |
|---|---|
| Write, port or pre-flight a patch (`patches/NN-name.ps1`, anchors, `Edit-Core`) | `wildcard-patch-authoring` |
| Fix a Mystic Enchant, talent or racial (recipes, tracker, test steps, source hierarchy) | `ascension-restoration` |
| Decide whether a change may go in, and by which path | `wildcard-change-control` (always first for anything that changes server behaviour) |
| Look up one of our settings, its default or which build it needs | `wildcard-settings-and-flags` |
| Diagnose a symptom | `wildcard-debugging-playbook` |
| Measure tick times or read logs | `wildcard-diagnostics-and-tooling` |
| Work the lag spikes | `wildcard-lag-spike-campaign` |
| Understand the build, pins and release tags | `wildcard-build-and-env` |
| Run patch night, start or roll back the server | `wildcard-run-and-operate` |
| Ship a client patch, addon or launcher change | `wildcard-client-and-web` |
| See how the repository's layers fit together | `wildcard-architecture-contract` |

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [Reference files](references/sections/reference-files.md) | File Read this when |
| [Open the pinned sources (read-only)](references/sections/open-the-pinned-sources-read-only.md) | The upstream code is not in this repository. |
| [1. The model in twelve lines](references/sections/1-the-model-in-twelve-lines.md) | Changing any of it means a restart |
| [2. The spell system in brief](references/sections/2-the-spell-system-in-brief.md) | Full detail, with column tables and code references: references/spell-system.md. |
| [3. Our tables](references/sections/3-our-tables.md) | Details, columns and the reset rules: references/wcme-tables.md. |
| [4. Server structure](references/sections/4-server-structure.md) | More, including the per-hook table: references/hooks-config-and-loop.md. |
| [5. The update loop and why bots multiply cost](references/sections/5-the-update-loop-and-why-bots-multiply-cost.md) | MapMgr::Update -> each map on a worker thread (MapUpdate.Threads = 6 here) -> WAIT for all |
| [6. CoA specifics and the module set](references/sections/6-coa-specifics-and-the-module-set.md) | Mystic Enchant code in the core: AscensionMysticEnchant.cpp (state, altar, applying auras), |
| [7. Playerbots](references/sections/7-playerbots.md) | Cost settings (server-settings.txt:467-508): AiPlayerbot.MinRandomBots / MaxRandomBots = 750; |
| [8. GM and console commands used on this project](references/sections/8-gm-and-console-commands-used-on-this-project.md) | Only commands evidenced in this repository or verified in the pinned core. |
| [9. Client side](references/sections/9-client-side.md) | Fact Why it matters |
| [10. Looks like stock AzerothCore knowledge, but is different here](references/sections/10-looks-like-stock-azerothcore-knowledge-but-is.md) | CoA classes are 12 to 32, and their enum names do not match their titles. |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Checked on 2026-11-22 against this repository at fcfee51 and the pinned sources of release |
