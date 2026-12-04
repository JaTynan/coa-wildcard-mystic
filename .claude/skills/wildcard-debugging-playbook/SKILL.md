---
name: wildcard-debugging-playbook
description: Triage and symptom lookup for the Wildcard private WoW server (CoA AzerothCore fork). Load it first whenever something is broken or behaving oddly and the layer at fault is not yet known - a failed GitHub build (anchor "Core changed", "SQUID changed", compile or CreateProcess errors), the world server not starting or crashing ("Duplicate blank sub-command"), patch night failing or falling back to the official server, a setting that does not take effect, SQL or database errors (MySQL 1046, slow character list), a Mystic Enchant that never fires, fires on every hit or applies twice, addon or tooltip faults, client crashes, bots frozen or spamming whispers, launcher or download site errors, sign-up or website pages blank. Gives a first-five-minutes triage with the file to read per layer, a 90-row symptom, cause, check and fix table citing commits and PRs, experiments that split competing explanations, and traps that cost real time. Not for lag or tick-time problems.
---


# Wildcard debugging playbook

Use this when something is wrong and you do not know why yet. It tells you **which layer is broken, how to prove
it, and what was done the last time it happened**. Every row comes from this repository's own history: commit
messages, script comments and docs. Facts are as of 2026-11-22 (`origin/main` at `d3e030f`, #231).
`docs/agents/*` and `.claude/agents/*` are cited below; they
came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and are on `main`: what rests on them is **DOCTRINE**. Status words (DOCTRINE, PRACTICE, NOT BUILT YET, OPEN ...)
are defined in `wildcard-change-control`, section 1.

Three ground rules:

1. **Look before you touch.** Every check in the triage and in the lookup table is read-only. Reading logs, config
   files and git history needs no approval.
2. **Anything that changes the live server, a setting, SQL, a patch or a script: classify with
   wildcard-change-control first.** Patch night, the build workflow, the installer and rollback are hard stops in
   `docs/agents/context/change-risk.md` (always James). James merges.
3. **A build takes about 3½ hours. That is normal.** Do not describe a running build as slow or stuck, and do not
   "try a rebuild" as a diagnostic step when a cheaper check exists.

VM paths below are the ones the repo's scripts and docs use (`patch-night/PatchNight.ps1`,
`docs/agents/context/patch-night.md`). **They are from the repo and were not re-verified on the VM on 2026-11-22.**
The PowerShell lines in this file were written but not executed on 2026-11-22.

## When NOT to use this skill
| You have | Use instead |
|---|---|
| Lag, slow world updates, long ticks, "the server stutters" | wildcard-lag-spike-campaign |
| A need to measure something (timing log, counters, slow queries, reading logs in depth) | wildcard-diagnostics-and-tooling |
| A wish for the full story of an investigation, dead end or revert | wildcard-failure-archaeology (this skill keeps the short lookup; that one keeps the stories) |
| A cause already known, and you need to write the fix | wildcard-patch-authoring (C++ patches), ascension-restoration (enchant SQL), wildcard-settings-and-flags (settings), wildcard-build-and-env (the build), wildcard-client-and-web (launcher, site, sign-up) |
| A question of what risk class a fix is, or who may run it | wildcard-change-control |
| A question of how patch night works step by step, or how to roll back | wildcard-run-and-operate |
| A need to prove a fix works | wildcard-validation-and-qa |

## First five minutes
### Step 1: write down four facts (2 minutes, all read-only)

Run on the VM in PowerShell:

```powershell
$s = 'C:\Games\CoA Server'
Get-Content "$s\patch-night\last-run.txt"                       # outcome of the last patch night or restart
Get-Content "$s\Core\worldserver.patched-release.txt"           # installed build tag, e.g. wcme-server-0.261119.114-build70
Get-Content "$s\Core\Logs\Server.log" -TotalCount 1             # core revision of the program running now
Select-String -Path "$s\patch-night\patch-night.log" -Pattern '\[(WARN|FAIL)\]' | Select-Object -Last 30
```

And in the repo:

```bash
git log origin/main --first-parent --merges --since='3 days ago' --format='%h %ad %s' --date=format:'%m-%d %H:%M'
git tag -l 'wcme-server-*' | tail -5        # newest builds (run after a fetch; a fetch is James's or the main session's call)
```

Now you know: did the last restart succeed, which build is installed, which core is running, and what changed
recently. Note on "what changed": `CHANGES.md` says changes go in as one PR per patch night; in practice up to 31 PRs
were merged in a day (8 Nov) and 23 on 21 Nov. So "last night's change" is usually a list, not one thing. Read the list.

### Step 2: find the layer

Work down this table and stop at the first row whose sign matches.

| Layer | The sign | Look here first (exact file or command) | Rows |
|---|---|---|---|
| **Build** | No new release on GitHub; the Actions run is red | The failed step's log in the Actions run "Build patched worldserver" (`.github/workflows/build-worldserver.yml`). The step name tells you the family: "Apply our patches" = a `.patch` file no longer fits; "Apply our patch scripts" = an anchor moved; "Build worldserver" = compile or link error. | B1-B10 |
| **Install** | `patch-night.log` has "installer refused or failed", or the installed tag is older than the newest release for more than a week | `patch-night\patch-night.log`; `Core\worldserver.patched-release.txt` | P2, P3, P10 |
| **Start-up** | "did not come up", "official server is running instead", or the world never prints "World Initialized In" | `Core\Logs\Server.log` (this start only), `Core\Logs\Errors.log` (lines after the last start), newest file in `Core\Crashes\` | S1-S10 |
| **Patch night** | `[FAIL]`, "Patch night FAILED", or no log lines at the scheduled time | `patch-night\last-run.txt`, then `patch-night\patch-night.log` between "---- patch night started ----" and "---- patch night finished ----" | P1-P12 |
| **Settings** | A value in `server-settings.txt` is not what the server does | `server-settings\settings-report.txt` (unknown settings, "Bad value", settings left on defaults); the "Settings:" line in `patch-night.log` | C1-C8 |
| **SQL / database** | "Enchant fix ... failed", a MySQL error number, a page or login that waits on the database | `patch-night.log` lines "Applied enchant fix NNN to DATABASE" or "... failed: ..."; `patch-night\signup.log` for the website's queries | Q1-Q4, P5, P9 |
| **C++ behaviour** | The server runs; one game rule is wrong for everyone, with addons off | Is the patch in the installed build? `CHANGES.md` row for the patch, its setting in `server-settings.txt`, then experiment 3 below | X1-X8 |
| **Mystic Enchant** | One enchant does nothing, fires constantly, or doubles | In game on a GM test character: `.aura SPELL`, `.list auras` (`docs/enchant-restoration.md`); `enchants/tracker.csv`; `enchants/core-overlap-review.csv` | E1-E11 |
| **Addon** | Wrong only in the interface (tooltip text, a window, a meter); goes away with the addon off | The addon's folder under `addon/`; the player's `Interface\AddOns` | A1-A5 |
| **Client patch / client** | The game client itself crashes or shows no name or icon for a spell | Whether `patch-ZZW.MPQ` is in the client's `Data` folder; `client-patch/build_client_patch.py` | K1-K3 |
| **Bots** | Only bots misbehave (frozen, wrong class, whisper spam, missing) | `modules\playerbots.conf` values against `server-settings.txt`; `patches/20-bots.ps1`, `61-`, `87-`, `96-` | R1-R6, S6, S7 |
| **Launcher + site** | A friend cannot install, update or connect | The player's `launcher.log` (next to the launcher; the Log button opens it); on the VM the site folder `F:\wildcard-site` | L1-L8 |
| **Sign-up / web services** | The sign-up page, status, pets or leaderboards are blank or refuse | `patch-night\signup.log`; scheduled task "Wildcard Sign-up" | U1-U2 |
| **Process** | The repo, a merge or a PR is the problem | `git log --merges`, `git diff -w` | G1-G3 |

If the sign is **slowness**, stop here and load wildcard-lag-spike-campaign.

### Step 3: look the symptom up

Open **`references/symptom-table.md`** (read this when you have a symptom and a layer: it holds all 90 rows with
cause, discriminating check, fix route and the commit or PR). Then read the cited commit in full; the messages are
long and precise:

```bash
git log -1 --format=%B <hash>
git log --all --no-merges -i --grep='<two or three words of the symptom>' --format='%h %ad %s' --date=short
```

### Exact messages, and where they are in the table

| Message you see | Row |
|---|---|
| "Core changed: ...", "CoA changed: ...", "SQUID changed: ...", "SQUID's bots changed: ...", "mod-ollama-chat changed: ...", "Battleground Spoils part missing or core changed" (full list: `wildcard-patch-authoring`) | B1 |
| "... no longer fits release ... The patch needs refreshing for this core." | B2 |
| "ninja: fatal: CreateProcess: The parameter is incorrect (is the command line too long?)" | B3 |
| Compile error near `SYNCHRONIZE` or another all-capitals name | B4 |
| `ChatCommandTable` or `Console` not declared | B5 |
| Warning C4067, then a class "undeclared" | B6 |
| "... is already built; nothing to do." | B9 |
| "Duplicate blank sub-command" | S1 |
| "The Wildcard realm is active, but worldserver.conf points at ..." | S3 |
| "The server came up on core X, expected Y." | S4 |
| "The world server stopped within a minute of starting." | S5 |
| "No more unused names left" | S6 |
| "The manager installed core X (auth server), but kept our patched world server from core Y" | P2 |
| "This build is for core A, but the manager installed core B" | P3 |
| "Patch night FAILED on the patched server; the official server is running instead" | P4 |
| MySQL error 1046 | P5 |
| "... from GitHub does not read cleanly; keeping the current copy" | P8 |
| "Enchant fix ... failed: ..." | P9 |
| "Nightly restart: the new build is left for the weekly patch night." (old task still registered) | P10 |
| "repaired: N garbled line(s) in ..." | C1 |
| "the world database did not answer" (website) | Q2 |
| Bot whisper "I have a master already" | R2 |
| Launcher: one file 404 (`web.config`) | L1 |
| Client: "Unable to connect" from outside the home network | L3 |

Normal lines that are **not** faults (`docs/agents/context/patch-night.md`): "No patched build found for this core, but the installed patched server matches it";
settings "on defaults" (only a change in their number matters).

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [Words used here](references/sections/words-used-here.md) | Actions from the same source plus patches/. |
| [Discriminating experiments](references/sections/discriminating-experiments.md) | Each one splits two explanations with a single check. Covers: 1. Is it our patch, or CoA's own core?; 2. Is it a setting, or the build?; 3. Is the fix actually live?; 4. Is it the server, or the client (addon, client patch)?; 5. Is it data (SQL), or code?. |
| [Traps that cost real time](references/sections/traps-that-cost-real-time.md) | The full stories are in wildcard-failure-archaeology. |
| [Proposed practices (not yet adopted by James)](references/sections/proposed-practices-not-yet-adopted-by-james.md) | These are suggestions, not existing rules. |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Sources: git log --all --no-merges (commit subjects and bodies, 30 Oct to 22 Nov 2026), comments in |
