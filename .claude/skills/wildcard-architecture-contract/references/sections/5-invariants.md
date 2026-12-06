## 5. Invariants
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Each is a statement you can test. "Static check" means
`python3 -I .claude/skills/wildcard-architecture-contract/scripts/check_contract.py` from any folder (reads only;
tested 2026-11-22). Its output tags each line with the invariant number.

| # | Invariant | How to check | 2026-11-22 |
|---|---|---|---|
| I1 | `main`'s patches fit the newest manager release. | `python3 -I scripts/resolve_release.py latest` for the pinned commits, then for the `.patch` files `git apply --check` in name order on a clean core at `core_sha`. For the `.ps1` anchors use the pre-flight in `wildcard-patch-authoring`. Final proof is a green build. | `.patch` files: hold (applied in order to core c3f2fd4b). `.ps1`: 55 of 56 proven by build 70; `96-` never built (V1). |
| I2 | Patch scripts run exactly once, on a clean tree, in name order, and each stops the build when an anchor is missing. | Static check. The order is `Sort-Object Name` in the workflow (lines 96 and 182). `.patch` files run first and can only touch the core, because the modules are checked out after them. | Holds. 6 scripts never check "exactly once" (W9). |
| I3 | Every file in `patches/` has a row in `CHANGES.md`, and the docs name no patch that is gone. | Static check. | `CHANGES.md` holds. README violated (V2). |
| I4 | Every setting a patch reads is in `server-settings.txt`. | Static check (71 names read literally; 8 names built at run time are listed for a check by eye). | Holds. |
| I5 | `server-settings.txt` has one line per setting per file and names its realm. | Static check. | Holds (273 lines: 270 settings plus `realm` and two `realmlist`; no repeats). |
| I6 | SQL files run in name order with `000-reset.sql` first, and every file can run at every start. | Static check for order. Re-runnability needs MySQL: run the folder twice against a copy of the world database and compare. | Order holds. Re-run: UNVERIFIED here (no database). |
| I7 | Every row our SQL adds or changes is put back by `000-reset.sql` when its file is deleted. | Static check. | Violated in known ways (V3-V5). |
| I8 | The repository contains no client data. | Static check (no game binaries, no archive link). Text needs a human: see V7. | Binaries hold. V6, V7, V8 open. |
| I9 | The repository contains no secrets. | Static check (token shapes only; it cannot recognise every secret). | Holds. |
| I10 | Third-party code is pinned to a full commit. | Static check. | Holds for `mod-ollama-chat` and the 11 addons. Actions are pinned by tag only (W12). |
| I11 | Our own spells exist identically on both sides: client (`client-patch/custom_spells.py`) and server (`150-custom-spells.sql`). | Static check compares the id sets. Field equality: `python3 -I client-patch/custom_spells.py \| diff -q - sql/enchants/150-custom-spells.sql` (the usage line names a `<Spell.dbc>` argument the code does not read; no client file is needed). | Ids hold (68 each). Fields hold (output identical to file 150 on 2026-11-22). |
| I12 | Every release patch night can install was built from `main`; `for-083` and `main` are never merged into each other. | Static check. | Holds today. One old release was built from `for-083` (W6). |
| I13 | The patched server is only ever installed over the core it was built for, and the official copy is kept. | On the VM: `Core\worldserver.official.exe` exists; `worldserver.official.exe --version` shows the same revision as `Server.log` line 1. | From the code. Not re-checked on the VM. |
| I14 | Every patch commit on `main` is in a published build. | Static check (compares `main` with the newest `wcme-server-*` tag). | Violated (V1). |
| I15 | A start opens the active realm's databases only. | `patch-night.log` line "Databases: world acore_world_wildcard, characters acore_characters_wildcard." after each start. | From the code. Not re-checked on the VM. |
| I16 | Whatever is on `main` at 3:30 am is safe to run on the VM unattended. | No automatic check exists beyond "the PowerShell parses" (D16). This is the invariant change control exists to protect. | Cannot be proven; see W1, W4. |
