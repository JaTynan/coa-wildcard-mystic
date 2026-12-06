## 3. Proposed acceptance thresholds (not yet adopted by James)
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Everything in this section is a proposal. Purpose: make "is this proven enough?" a lookup instead of a judgement,
so that an automatic LOW path can exist at all. The risk classes are the ones in
`docs/agents/context/change-risk.md`; classify with wildcard-change-control first, then read the row for your layer.

Each cell is the **minimum rung with recorded evidence before the change goes live**, then what must follow.

| Layer | LOW | MEDIUM | HIGH |
|---|---|---|---|
| Settings (`server-settings.txt`) | Rung 1 (lint clean, value inside the comment's range). After the restart: rung 5 (no new unknown name, 0 bad value) | Rung 1 before; rung 5 and a rung 6 look at the effect within a day | As MEDIUM, plus rung 7 if it is on the performance list, and the old value written in the pull request for a one-line undo |
| SQL (`sql/enchants`) | Rung 2 (lint clean and the double run), for a fix that re-applies an existing recipe. After the restart: no `Enchant fix ... failed` line | Rung 2 before; rung 6 on at least one row per recipe within a day, recorded | Rung 2 before; rung 6 on every changed row before it is called done; files that change stock tables (lint `sql-outside-reset`) carry their reverse statement in the pull request |
| C++ patch (`patches/`) | Rare (section 4): only a patch with a tested off-switch setting and every impact score at 1. Then the MEDIUM evidence, with the switch tried both ways | Rung 2 (pre-flight) and partial rung 3 (compile check) before the build; rung 4 from the build; rung 5 at install; rung 6 within a day, with the setting off as well as on | As MEDIUM, plus rung 6 before players are told about it, a bot and a class-10 Hero tried, rung 7 if it runs per tick, per packet or for bots, and rung 8 = 7 days with the crash folder and error log checked |
| Addon (`addon/Wildcard*`) | Text only: rung 1 | Logic: rung 1, then rung 6 on one private client before the merge | As MEDIUM plus a look at the heaviest screen (rung 7 by eye: no freeze) |
| Client patch (`client-patch/`) | Not available: a bad client file reaches every player and has no automatic undo | Rung 6 on one private client, including the character-creation screen, before it is copied to the client folder | As MEDIUM on Windows and Linux clients |
| Patch night script, installer, workflow | Not available: hard stop 5, always HIGH | Not available | Parse check (`ps1-parse` on a machine with PowerShell), side-by-side run against copies where the change can be isolated, James present for the first live run |
| Launcher and site (`launcher/`) | Page text: rung 1 | Launcher logic: rung 1, version raised, rung 6 on one real client | As MEDIUM plus the manifest check after publishing |
| Sign-up and status (`signup/`) | Status and pets pages only: rung 1, then `/api/status` and `/api/pets` answer after the restart | As LOW plus a browser look | Anything touching account creation, invites or the settings file is hard stop 1 or 4: HIGH whatever the evidence, James tests the form himself |

Numbers proposed alongside the table (each **not yet adopted**; the motivating fact is in brackets):

| Threshold | Proposed value | Based on |
|---|---|---|
| Unknown settings after a start | **No NEW unknown names compared with the previous run's list** (Proposed practice). The doc's rule is "0 unknown": docs/agents/context/patch-night.md lists "Unknown settings, or any Bad value" under "What is wrong" (DOCTRINE) | Prediction from the code (wildcard-settings-and-flags): about 28 working settings can never pass "0 unknown" (names built at run time, read by prefix, or read only by the website), and the refinement `5978ee4` is not on `main`. UNVERIFIED on the VM: compare with a real `settings-report.txt` before adopting either rule |
| Bad values after a start | 0 | Same |
| Failed enchant SQL files | 0 | Today a failure is a WARN and the run still ends OK (PatchNight.ps1 ApplyEnchantFixes) |
| Downtime | Healthy about 2 minutes; over 5 minutes is reported (doctrine: patch-night.md). Proposed hard limit 30 minutes | James's stated tolerance: about 30 minutes of downtime, about 15 minutes of data loss |
| New kinds of line in `Errors.log` | 0 without an explanation | patch-night.md: "a new kind of line in Errors.log since the last start" is wrong |
| New crash files | 0 | patch-night.md |
| Tick time after a change | No number here: the single home for lag pass/fail numbers is the proposed exit metric in wildcard-lag-spike-campaign (Phase 1 step 5; tool `spike_gates.py metric`) | One day of readings exists (22 Nov, one player: wildcard-lag-spike-campaign `references/evidence-2026-11-22.md`); a multi-evening baseline does not |
| Soak before "done" for HIGH | 7 days | Seven daily patch-night runs and one full turn of the weekly event rotation |
| Enchant fix "verified" | One dated GM result that says what was seen, on the build that is live | docs/enchant-restoration.md: "A fix passes when it does what its tooltip says. Write the result and date in the tracker's tested column" (doctrine) |
