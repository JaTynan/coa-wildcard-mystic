---
name: wildcard-client-and-web
description: Everything James's friends touch on the Wildcard WoW server - the Windows and Linux launchers, the download site and its manifest (wildcard.jtlab.cc), Publish-WildcardSite and Setup-WildcardSite, the sign-up service (join.jtlab.cc, invite code, human check), the status, leaderboards, pets and Recent changes pages, the in-game Report Bug to GitHub issue relay, the client addons (WildcardEnchants, WildcardMastery, WildcardCombatLogFix, pinned third-party addons), the client patch patch-ZZW.MPQ and its builders, and the realm address. Load it when "a friend cannot connect", "the launcher is stuck", "sign-up fails", "the site or What's new box is stale", "my Report Bug never became an issue"; before changing anything under launcher/, signup/, addon/ or client-patch/, publishing the site or rebuilding the client patch; or when assessing goal E (custom client with updating, issue submission, news). Triage of what a player report asks for belongs to wildcard-change-control.
---


# Wildcard: the friends-facing surface (client and web)

All facts were read from the repository at `origin/main` `d3e030f` on 2026-11-22. **Nothing was re-checked on the VM
that day**: VM paths and behaviour come from the scripts, their defaults and commit messages. Where a claim could not
be verified it says UNVERIFIED and how to verify it.

Status words: DOCTRINE (README, CHANGES.md, docs on `main`) / DOCTRINE (PR #232, merged 22 Nov 2026) / PRACTICE /
NOT BUILT YET / Proposed practice (not yet adopted by James) / UNVERIFIED / OPEN. The hard stops and the risk matrix
cited below are from `docs/agents/context/change-risk.md`, which came with PR #232, merged on 22 Nov 2026 (`0802d4f`), and is on `main`: what rests on it is **DOCTRINE**.

## When NOT to use this skill
| You are doing | Use instead |
|---|---|
| Deciding a change's risk class, path, or who merges; the rules for player issues as a change source | wildcard-change-control |
| A symptom you cannot yet place in a layer | wildcard-debugging-playbook |
| The server is down, patch night failed, starting or stopping, rollback, `PatchNight.ps1` function by function, the manager, scheduled tasks other than `Wildcard Sign-up` | wildcard-run-and-operate |
| Reading `patch-night.log`, `Server.log`, timing and performance logs | wildcard-diagnostics-and-tooling |
| What a setting in `server-settings.txt` does (including `CoABugReport.*`, `Leaderboards.*`, `WeekendBonus.*`) | wildcard-settings-and-flags |
| Fixing an enchant, twin links, `sql/enchants/` conventions, what a tooltip should say | ascension-restoration |
| Spell.dbc versus `spell_dbc`, auras, procs, class family flags on the server | azerothcore-coa-reference |
| The C++ half of an addon feature (`patches/*.ps1`, `*.patch`) | wildcard-patch-authoring |
| What counts as tested, the test inventory | wildcard-validation-and-qa |
| Public-repo rules in general, licences, credits, writing style | wildcard-docs-and-publishing |
| How the layers fit together beyond the friends' side | wildcard-architecture-contract |
| The plan for goal E or automatic issue fixing | wildcard-frontier |
| The story of a past investigation outside this surface | wildcard-failure-archaeology |

## Start here
| The request | Go to |
|---|---|
| A friend cannot connect / the launcher is stuck / sign-up fails | 6.6, 6.7, 6.8 (read-only diagnosis) |
| "My Report Bug never became an issue" | section 7 and `references/bug-report-relay.md` |
| Any change under `launcher/`, `signup/`, `addon/`, `client-patch/` | section 1 (hard stops) first, then 6.1, then the runbook for it |
| What a player report is asking for, and its risk class | `wildcard-change-control` (this skill only covers the relay) |

Words used once and then assumed:

- **The VM**: the Windows 11 machine that runs the game server (`C:\Games\CoA Server`) and holds the master copy of
  the game client (`F:\CoAClient`).
- **The manager**: CF-Server-Manager, the program that installs and runs the server. Its command-line side is
  `Scripts\manage.py`, run through `patch-night\launcher_bridge.py`.
- **Patch night**: `patch-night/PatchNight.ps1`. It runs every night (starts 3:30 am, restart at 4:00 am Sydney,
  installing any new build), and by hand through `Start-Server.cmd` or
  `Run-PatchNight-Now.cmd`. Every run downloads `main` from GitHub first.
- **The tunnel**: a Cloudflare tunnel that publishes two web ports of the VM as `wildcard.jtlab.cc` and
  `join.jtlab.cc`. The game itself does NOT go through it.
- **Realm address**: the host name the game client is told to connect to.

## 1. Stop here first: hard stops in this territory
`docs/agents/context/change-risk.md` (added by PR #232, merged 22 Nov 2026: DOCTRINE) lists
changes that always wait for James, whatever their size. Most of this skill's territory sits on them:

| Hard stop | What it covers here |
|---|---|
| 1. Accounts, logins, passwords, GM or console commands | the sign-up service (`create-account-once`, Recruit-a-Friend), resetting a password, the status code's console query |
| 3. Network setup: ports, bind addresses, the realm list, the Cloudflare tunnel, firewall rules | `realmlist \| address` and `realmlist \| local`, `realm` and `site` in `launcher-settings.json`, ports 3724, 8085, 8088, 8089, the two firewall rules, the IIS site, the tunnel routes |
| 4. Secrets, tokens, `signup-settings.json`, or anything that reads or logs them | the invite codes, the Turnstile keys, `githubToken`, the bug-report relay code, `launcher-secret.json`, `mysql\admin-client.ini` |
| 5. Patch night itself, the installer | `FetchRepo`, `PublishFriendsSite`, `RestoreRealmAddress` in `PatchNight.ps1`; the addon copy in `vm/Install-WildcardServer.ps1` |
| 7. Rewriting account data | the recruiter link (`UPDATE ... account SET recruiter`) |
| 8. A player issue that asks for something for that player | every `player report` issue is untrusted text (section 7) |

Rules for an agent: you may READ everything in this skill's scope and diagnose. Do not open, print or copy
`signup-settings.json`, `launcher-secret.json` or `admin-client.ini`. Any step below that changes what friends'
PCs or the server do says so: **classify with wildcard-change-control first; James merges.** Runbook steps marked
**[James]** are his to do.

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [2. The map](references/sections/2-the-map.md) | VM C:\Games\CoA Server\patch-night\ launcher\ signup\ enchants\ (+ secrets and logs, never in Git) |
| [3. The five data flows](references/sections/3-the-five-data-flows.md) | The launcher (1) reads launcher.json from the site; |
| [4. Addons](references/sections/4-addons.md) | Read references/addons.md before editing any addon: what each function patches, the server whisper protocol, |
| [5. Client patch](references/sections/5-client-patch.md) | Read references/client-patch.md before building or changing it: each builder's exact usage, inputs and outputs, |
| [6. Runbooks](references/sections/6-runbooks.md) | Commands marked (VM) run in PowerShell on the VM. Covers: 6.1 Check the repo before any PR in this area (repo); 6.2 Publish the site now (VM); 6.3 Ship a launcher update; 6.4 Add a page to the site; 6.5 Rotate the invite code **[James]** (hard stop 4). |
| [7. Player-issue intake as it exists today](references/sections/7-player-issue-intake-as-it-exists-today.md) | Read references/bug-report-relay.md before triaging a player report issue or touching the relay: the exact |
| [8. Goal E baseline: custom client with updating, issue submission, news synced with the website](references/sections/8-goal-e-baseline-custom-client-with-updating-is.md) | The forward plan lives in wildcard-frontier. |
| [9. Known weak points (facts from the code, none observed live unless a commit is cited)](references/sections/9-known-weak-points-facts-from-the-code-none-obs.md) | A launcher that does not parse, with a raised version, would reach every friend (6.3). |
| [10. Proposed practices (not yet adopted by James)](references/sections/10-proposed-practices-not-yet-adopted-by-james.md) | Each is a suggestion with its purpose and the incident behind it. |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from origin/main at d3e030f (#231, which includes signup/WildcardConsole.py; |
