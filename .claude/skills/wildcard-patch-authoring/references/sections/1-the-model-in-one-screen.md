## 1. The model in one screen
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


The build is `.github/workflows/build-worldserver.yml`, job `build`. The part that matters to a patch author:

The full step table has one home: **wildcard-build-and-env**, "The step sequence" (its numbers are used here).
Two of its steps apply our work:

- **Step 4, "Apply our patches"** (workflow lines 91-105): every `patches/*.patch`, in name order, with
  `git apply --check --whitespace=nowarn` then `git apply`, **inside `core/`**. The modules are checked out
  after it (steps 5 to 8).
- **Step 9, "Apply our patch scripts"** (lines 178-186): every `patches/*.ps1`, `Sort-Object Name`, run with
  PowerShell 7 (`pwsh`) **from the workspace root**; the first one that throws stops the build.

Consequences you must hold in your head:

- A `*.patch` file can only touch the core, and its paths start at the core's root (`a/src/server/...`). The
  modules do not exist yet when it is applied.
- A `*.ps1` script runs from the workspace root, so its paths start with `core/`: `core/src/server/...`,
  `core/modules/mod-playerbots/src/...`, `core/modules/mod-dungeon-clear/src/...`,
  `core/modules/mod-ollama-chat/src/...`. Modules that ship inside the core repository are patched the same way
  (`core/modules/mod-destiny-weaver/...` in script 95, `core/modules/mod-manastorm-endless/...` in 84).
- A script may build on text a `*.patch` added (64, 49 and 78 do). Never the other way round.
- Scripts are applied exactly once to freshly checked out sources. Many would insert their code a second time
  without any error if run twice (section 6).
- The CoA bots module and Content Scaling arrive after the scripts, and no script patches them.
