## 5. Branch, PR and merge rules
<!-- checked: 2026-12-03 a79a567 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Rule | Status | Source |
|---|---|---|
| `main` holds everything patch night reads and the patches for the newest core. | DOCTRINE | README "Branches" |
| `for-083` and `main` are **never** merged into each other. Close any PR between them. | DOCTRINE | README; `docs/agents/context/patches.md` |
| Any other branch is a single change with its own PR. Merging those is the normal workflow. | DOCTRINE | README |
| James merges PRs. | DOCTRINE (patches.md) and PRACTICE (205 of 205) | |
| Every new code change gets a setting to turn it off where practical, and a line in `CHANGES.md`. | DOCTRINE | CHANGES.md "How changes are made" |
| Every patch has a row in `CHANGES.md`; every setting it reads is listed in `server-settings.txt` with a comment saying which build it needs. | DOCTRINE | patches.md |
| Fixes that are really CoA bugs are worth reporting to the CoA team; when they fix one, our patch stops fitting, the build says so, and we delete it. | DOCTRINE | CHANGES.md |
| "Changes collect on one branch and go in as **one PR per patch night**, so each night is one merge, and one thing to roll back." | DOCTRINE as written, **contradicted by practice** | CHANGES.md |

**The contradiction, recorded and not resolved.** `CHANGES.md` says one PR per patch night. README "Branches" says
every other branch is a single change with its own PR. History follows the README: 205 PRs merged in 24 days, with
31 on 8 Nov, 25 on 7 Nov and 23 on 21 Nov, and only one branch that looks like a batch (`batch-2026-11-10`, #113).
The matrix adds a third number: one *automatic* change per night. Do not pick a winner. If a task depends on which
is right, ask James. Section 9 (P3) holds a proposal.
