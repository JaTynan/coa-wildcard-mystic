## 2. What practice has been (so you can tell it from the proposals)
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Layer | What history shows people did | Source |
|---|---|---|
| Enchant SQL | "write the SQL, run it twice on a scratch database, open a pull request, merge, stop the server, run Start-Server.cmd, test in game, update the tracker" | docs/enchant-restoration.md (doctrine for enchant batches) |
| Enchant C++ batches | "compile-checked against the core release the build uses (also with the Windows header macros defined) and its SQL loaded twice into a scratch database. None of that replaces in-game testing" | enchants/epic-notes-header.md |
| Other C++ patches | Sometimes "compiles with -Wall -Wextra against core c3f2fd4b2395" or "syntax-checked" in the commit message (4 patches); usually nothing recorded | commits 5c2a489, 90ee10d, 273d36d |
| In-game tests | Three sessions, results committed as their own pull requests (`results-arcane-charge` #37, `results-3nov` #39); a failed test led to a same-day revert (d2ebbdb) | git history |
| Racials | James "auditioned in game" each racial's effect and sound on 20 Nov | commit 22fae33 |
| Settings script rewrites | Old and new run side by side on copies of the config files, outputs compared | commit d802f8c |
| Client patch | Tried on one private client first: `GetSpellInfo(911367)` | commit 34083eb |
| Going live | Merge to `main`; SQL, settings and addons arrive at the 4:00 am restart, builds at the next 3:30 am patch night after the evening build; players are the soak | PatchNight.ps1, Register-PatchNight.ps1 |
| **Testing policy (James, 23 Nov 2026)** | James no longer tests by hand: "either I wait for players to report issues or discrepancies or they have to be automated". So a merged fix stays **unverified** until a player report or an automated test says otherwise, and a PR or skill never calls it tested. Proof before merge comes from reading, independent review (`patch-reviewer`), pre-flight and scratch-database runs; proof after merge from player reports and automated checks. The automated in-game test rig is NOT BUILT YET | James in chat, 23 Nov 2026 (not yet written in the repository) |
| Merge cadence | CHANGES.md says "one PR per patch night". History shows up to 31 merged pull requests in a day (8 Nov) and 205 in 24 days. Both are facts; this skill does not resolve the difference (wildcard-change-control owns it) | CHANGES.md; `git log origin/main --merges --first-parent` |
