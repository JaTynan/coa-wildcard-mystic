---
name: wildcard-run-and-operate
description: How the Wildcard server on the Windows VM is run day to day. Covers the daily patch night (patch-night/PatchNight.ps1 function by function, with the log lines to search for; one scheduled task at 3:30 am since 23 Nov 2026) and the by-hand run, Start-Server.cmd, the installer and Restore-Official.cmd, the VM file map, the go-live table (when a merged setting, SQL file, addon, script or C++ patch reaches players), rollback runbooks (build, settings, SQL, official server, VM snapshot), Rebuild-WildcardBots.cmd, the RA console bridge, and what a healthy run looks like. Load it when asked "did the server update last night", "why did it not restart", "when will my merged change be live", "how do I start, stop, restart, install or roll back the server", "what do I do after a manager Update click or a Windows reboot", "where is that file or log on the VM", or before touching anything under C:\Games\CoA Server. Who may roll back is decided in wildcard-change-control; this skill holds the procedure.
---


# Wildcard: run and operate

Everything here was read from this repository on 2026-11-22: the checkout `fcfee51` (PR #232's head, which sits on
`62a26e4`, the #230 merge) and `origin/main` at `d3e030f` (#231); `patch-night/`, `vm/` and `server-settings/` are
identical in the two. Nothing was re-verified on the VM that day. Where a claim depends on the VM's real state,
the text says so and gives the command to check. **Updated 2026-11-24** against `origin/main` `ed97e40` for the
daily patch night (PR #240) and the automatic rebuild (PR #241); `PatchNight.ps1` itself is unchanged since
`d3e030f`, so its line numbers still hold.

`docs/agents/*` and `.claude/agents/*` are cited below (hard-stop numbers, "healthy or wrong", the
patch-night-checker). They
came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and are on `main`: what rests on them is **DOCTRINE**.

## When NOT to use this skill
| You want to | Use instead |
|---|---|
| Decide whether a change may go ahead, or who merges | `wildcard-change-control` |
| Work out why something is broken from a symptom | `wildcard-debugging-playbook` |
| "It restarted fine but it lags", rubber-banding, long ticks | `wildcard-lag-spike-campaign` |
| Read Timing.log, perf CSVs, the slow query log, or measure something | `wildcard-diagnostics-and-tooling` |
| Understand or change a setting, or the settings file format | `wildcard-settings-and-flags` |
| Trigger, watch or fix the GitHub build (about 3½ hours) | `wildcard-build-and-env` |
| Write or port a C++ patch | `wildcard-patch-authoring` |
| Write an enchant SQL fix, or learn what `000-reset.sql` owns | `ascension-restoration` |
| Launcher, site, sign-up service, bug report relay, client patch | `wildcard-client-and-web` |
| Decide what counts as tested, or design the missing smoke test | `wildcard-validation-and-qa` |
| The history of past incidents | `wildcard-failure-archaeology` |
| GM commands, databases, bot systems in depth | `azerothcore-coa-reference` |

## Start here
| The request | Go to |
|---|---|
| "Did it update last night?" | "Check last night's result (read-only)", then "Healthy or wrong" |
| "When is my merged change live?" | "When does my merged change go live?" (the library's single home for that table) |
| "Roll it back" / "the server is down" | `references/runbooks.md`, table "Which rollback do I need?" (James decides: hard stop 5) |
| "Where is that file on the VM?" | `references/vm-file-map.md` |
| A restore point before a risky change | The manager's own backup is the only tool the repository names; a Proxmox snapshot is James only and has no procedure in the repository: `references/runbooks.md`, "Full VM snapshot rollback on Proxmox" |

## Ground rules before you touch the live server
1. **Classify with `wildcard-change-control` first.** Patch night itself, the installer and rollback are hard stop 5
   in `docs/agents/context/change-risk.md`: always HIGH, never automatic, James decides. Deleting character data is
   hard stop 7.
2. **Read-only checks are always fine.** Reading logs, `last-run.txt`, config files, task definitions and
   `server info` over the console changes nothing.
3. Nothing is edited on the running server by hand (`CHANGES.md`, first paragraph). A hand edit to a config file or
   a database row that this repository owns is overwritten at the next start.
4. Never print `mysql\admin-client.ini`, `patch-night\signup-settings.json` or passwords from config files.

## References in this skill
- `references/patch-night-timeline.md`. Read this when you need the exact function, log line and failure behaviour
  of a phase, or the full list of outcome lines.
- `references/runbooks.md`. Read this before any install, rollback, restore, bot rebuild, or recovery after a manager
  update or a reboot.
- `references/vm-file-map.md`. Read this when you need to know where a file lives on the VM and which script writes it.

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [Words used here](references/sections/words-used-here.md) | Word Meaning |
| [The ways PatchNight.ps1 runs a restart](references/sections/the-ways-patchnight-ps1-runs-a-restart.md) | Every run downloads main, applies settings, SQL fixes, addons and the site, installs a new build when one matches Covers: What Register-PatchNight.ps1 registers. |
| [Patch night in one page](references/sections/patch-night-in-one-page.md) | Full detail, with every log line quoted, is in references/patch-night-timeline.md. Covers: What "up on the right build" means, exactly; Failure handling at a glance. |
| [When does my merged change go live?](references/sections/when-does-my-merged-change-go-live.md) | This table is the library's single home for the question; |
| [Runbooks](references/sections/runbooks.md) | Recovery and rollback runbooks are in references/runbooks.md. Covers: Check last night's result (read-only); Run patch night now; Start the server by hand; Stop the server. |
| [Talking to the server console (RA)](references/sections/talking-to-the-server-console-ra.md) | PatchNight.ps1 never opens a network connection to the console itself. |
| [Healthy or wrong](references/sections/healthy-or-wrong.md) | Only a change in their number matters. Covers: The patch-night-checker report. |
| [Known operational risks and gaps (as of 2026-11-22)](references/sections/known-operational-risks-and-gaps-as-of-2026-11-2.md) | Purpose: an OK outcome does not cover SQL or settings problems. |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from the checkout fcfee51 (PR #232's head on 62a26e4, #230) and origin/main at d3e030f |
