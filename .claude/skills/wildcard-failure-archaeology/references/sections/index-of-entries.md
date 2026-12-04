## Index of entries

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


### Builds and core updates (`references/build-and-core-updates.md`)

| ID | Date | One line | Status |
|---|---|---|---|
| B-01 | 31 Oct | Workflow actions on a retiring Node.js | fixed |
| B-02 | 1 Nov | Patches rebuilt for release .90 | fixed |
| B-03 | 1 Nov | Release list lagged a release behind | fixed |
| B-04 | 5 Nov | `main` and `for-083` merged into each other; undone in `ebc3c3d` | fixed, branch retired |
| B-05 | 5 Nov | mod-ollama-chat did not compile (`IsHeadless` is `IsBot`) | fixed |
| B-06 | 9 Nov | Inline workflow steps became numbered scripts in `patches/` | adopted |
| B-07 | 10 Nov | Release .95 reset the level cap to 80, blocking prestige | fixed |
| B-08 | 12 Nov | `.legendary` command did not compile | fixed |
| B-09 | 15 Nov | Patch 60 made to fit the next core's changed function | fixed ahead of time |
| B-10 | 16 Nov | `SYNCHRONIZE` clashes with a Windows macro | fixed |
| B-11 | 17 Nov | Iron Guard patch would have doubled the core | fixed |
| B-12 | 19 Nov | Release .114: Wildcard started on the wrong databases (pointer to P-11) | fixed |
| B-13 | 19 Nov | Build 57 stopped at start-up: "Duplicate blank sub-command" | fixed |
| B-14 | 19 Nov | Build stopped at 1288/3197: command line too long | fixed |
| B-15 | 19 to 22 Nov | Five things the core changed, or did differently from what we assumed | four fixed, one lost (U-03) |
| B-16 | 21 Nov | Patch 90: a missing line break hid an include | fixed |
| B-17 | 23 Nov | Merged patches waited for a by-hand rebuild | adopted: automatic rebuild |

### Patch night and settings (`references/patch-night-and-settings.md`)

| ID | Date | One line | Status |
|---|---|---|---|
| P-01 | 30 Oct | Settings kit: v1, v2 (template too), fix (fixed-size array) | fixed |
| P-02 | 30 Oct | Manager's Start button turns the bots off on Wildcard | worked around |
| P-03 | 30 Oct | Realm list reset to 127.0.0.1 at every start | fixed |
| P-04 | 30 Oct | No Hero bots: the name list table was empty | fixed |
| P-05 | 30 Oct | Bots created in CoA classes: realm game mode was empty | fixed |
| P-06 | 30 Oct | Rebuild-WildcardBots: fix, honest, by guid | fixed |
| P-07 | 1 Nov | Manager update kept our patched world server | fixed (go by the auth server) |
| P-08 | 7 Nov | MySQL error 1046 | fixed |
| P-09 | 8 Nov | Countdown while the world was still loading | fixed |
| P-10 | 8 Nov | Weekly patch night plus nightly 4 am restart | superseded by P-17 |
| P-11 | 19 Nov | Wildcard started on the other realm's characters | fixed, with a guard that refuses to start |
| P-12 | 21 Nov | Patch night overwrote a settings line | fixed |
| P-13 | 22 Nov | 3 minutes of downtime applying settings | fixed |
| P-14 | 22 Nov | Config files grew to 22 MB (encoding) | fixed |
| P-15 | 22 Nov | Settings the server does not know; 49 new options on defaults | check live, refinement lost (U-05) |
| P-16 | 22 Nov | Staged patch night | adopted, no run recorded yet |
| P-17 | 23 Nov | Patch night every night, installing builds | adopted |

### Performance and bots (`references/performance-and-bots.md`)

| ID | Date | One line | Status |
|---|---|---|---|
| F-01 | 7 Nov | One busy core: map threads 1 to 4 | fixed for that symptom |
| F-02 | 7 Nov | 1,500 bots tried, 1,250 chosen | superseded |
| F-03 | 7 Nov | Only 5% of far bots awake | in force |
| F-04 | 8 Nov | 40-second character list: missing index | fixed, the only proven root cause |
| F-05 | 8 Nov | MySQL tuning by `SET PERSIST` | in force, effect not measured |
| F-06 | 8 Nov | View distance 75 yards | never merged, never measured |
| F-07 | 8 Nov | Wake radius alone froze bots; zone waking back on | worked around, cause not known |
| F-08 | 9 Nov | View distance 150 yards | backed out before it went live |
| F-09 | 9 Nov | Spikes with 3 players: bots 1,250 to 1,000 | superseded |
| F-10 | 20 Nov | Logging inside the world update | changed, no after-measurement, OPEN |
| F-11 | 21 Nov | Bots 750 while the spikes are worked through | worked around |
| F-12 | 21 Nov | Measure only: Timing.log, counters, slow queries | recording; first reading 22 Nov, nothing written back |

### Enchants and spells (`references/enchants-and-spells.md`)

| ID | Date | One line | Status |
|---|---|---|---|
| E-01 | 31 Oct | Missing and dud filters; C++-only enchants also left out ("about 70" by README, 36 by docs/enchant-restoration.md) | fixed, known limit |
| E-02 | 31 Oct | Twin links that never fired (22 dropped) | fixed |
| E-03 | 31 Oct | Batch 5 fix: triggered spells need `AttributesMask` 2 | fixed |
| E-04 | 31 Oct | Twin plus ours doubled the bonus (38) | fixed |
| E-05 | 30 Oct to 7 Nov | Addon: slot off by one, wrong description line, "Requires Level" rewritten | fixed |
| E-06 | 2 to 3 Nov | Namesake teaches taught a piece of the ability (24 removed) | fixed by removal |
| E-07 | 2 Nov | Arcane Charge: retarget, revert, two more tries, pass | worked around; target only |
| E-08 | 2 Nov | Fiery Charge never triggers; four sisters suspect | **open** |
| E-09 | 1 to 2 Nov | Rebuilt enchants held out of rolls until the client patch | fixed |
| E-10 | 15 Nov | Runaway Legendary procs | awaiting in-game test |
| E-11 | 15 Nov | Dead Legendary triggers | awaiting in-game test |
| E-12 | 15 to 16 Nov | Guessed numbers corrected by the tooltip review | corrected |
| E-13 | 17 to 18 Nov | The core already did it: effects doubled, then removed | fixed in repo, lists still open |
| E-14 | 17 Nov | Heal hook unit order | fixed |
| E-15 | 17 Nov | Flowing fix corrected the same day | fixed |
| E-16 | 17 Nov | Chain jump modifiers: a core bug | patched, awaiting test |
| E-17 | 11 to 18 Nov | Twelve other root causes in one table | see table |
| E-18 | 19 Nov | Worldforged enchants neither dropped nor worked | awaiting in-game test |
| E-19 | 19 Nov | Enchant gold prices: client and server could disagree | changed |
| E-20 | 23 Nov | Ten named-target IDs replaced stock SpellAffect rows | fixed, lint check added |
| E-21 | 23 Nov | Spell mask read word by word: two wrong conclusions | corrected |

### Client, launcher, site (`references/client-launcher-site.md`)

| ID | Date | One line | Status |
|---|---|---|---|
| C-01 | 2 to 7 Nov | Client patch crashed character creation (class family kept) | fixed |
| C-02 | 30 Oct | Client crash on a new character's first login | worked around, cause never confirmed |
| C-03 | 7 to 8 Nov | Windows launcher: realmlist, 43 GB check, date, maths, web.config | fixed (launcher 5) |
| C-04 | 8 to 15 Nov | Linux launcher: `DivxTac.dll` under Proton, Steam's `--` | fixed or worked around |
| C-05 | 8 to 21 Nov | Site: changelog JSON, CRLF, pets page column name | fixed |
| C-06 | 20 to 21 Nov | Runes counted only in the currency tab; addon freeze; combat log | fixed or worked around |

### Other game code and bots (`references/game-code-and-bots.md`)

| ID | Date | One line | Status |
|---|---|---|---|
| G-01 | 20 Nov | World server stopped on a channel message with no channel name | fixed |
| G-02 | 10 to 21 Nov | "The handler never ran": Case of Fortune, Manastorm caches, Wisdomball | fixed |
| G-03 | 8 to 14 Nov | Battleground resurrection, three fixes | fixed |
| G-04 | 14 to 21 Nov | Battleground bots whispering back, two fixes | fixed |
| G-05 | 21 Nov | Dungeon Finder dropped requests with more than 50 dungeons | fixed; Ragefire Chasm question open |
| G-06 | 20 Nov | Pet spells brought back the wrong pet, two fixes | fixed |
| G-07 | various | Smaller ones, and "the shield and stance bug of 22 Nov" | last one unknown |
| G-08 | 23 Nov | Wildcard alts taught a slice of every class | merged, unverified |
| G-09 | 24 Nov | Alt-bot log lines reached no file (root logs errors only) | changed |

### Unmerged, lost, reversed (`references/unmerged-and-abandoned.md`)

| ID | Branch | One line | Status |
|---|---|---|---|
| (family) | `for-083` and five `*-083` | old-core build branches; every change has a twin on `main` | abandoned on purpose |
| U-01 | `xp-kill-rate` | kill XP 15% lower | never merged, ask James |
| U-02 | `bot-group-xp` | bots take no share of group kill XP | never merged, partly superseded by PR #219 |
| U-03 | `manastorm-xp-75` | PR #218 merged, but the setting is not on `main` | **lost** |
| U-04 | `tauren-juggernaut` | Running with the Herd 18 yards, 3 sec hold | **lost** after PR #213 |
| U-05 | `faster-settings` | settings-check refinement; sign-up window | **lost** after PR #229 |
| U-06 | `site-redesign` | Top players shows Most prestige | **lost** after PR #212 |
| U-07 | `perf-visibility-react` | view distance 75 | never merged, never measured |
| U-08 | `export-v2` | spell export includes namesakes | never merged, ask James |
| U-09 | `docs/patch-night-build51` | build 51 install record | superseded |
| U-10 | `agents-stage-1` / `pr-232` | agents and `docs/agents/` | PR #232, merged 22 Nov 2026 (`0802d4f`) |

---
