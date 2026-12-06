## What is doctrine and what is proposed
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**DOCTRINE (written in README, CHANGES.md or docs on `main`, including the rows whose source is `docs/agents/*` or
`.claude/agents/*`, on `main` since PR #232 merged on 22 Nov 2026), as of 2026-11-22, status re-checked 24 Nov:**

| Rule | Where |
|---|---|
| Every change is classified before merge; L4 "proof before going live" and L5 "understanding" are scored 1 to 3 | `docs/agents/context/change-risk.md` |
| Every new code change gets a setting to turn it off where practical, and a line in `CHANGES.md` | `CHANGES.md`, "How changes are made" |
| "One PR per patch night" | `CHANGES.md`. Practice differs: 205 PRs merged in 24 days, 31 on 8 Nov alone. Both are true; this skill does not resolve it |
| The patch reviewer has not seen the author's reasoning and does not take the description's claims as checked; a finding it could not confirm is reported as a question | `.claude/agents/patch-reviewer.md` |
| Fable never gathers its own context; every answer becomes a precedent; every call gets a ledger line | `docs/agents/README.md` |
| A fix passes when it does what its tooltip says; write result and date in the tracker's `tested` column | `docs/enchant-restoration.md` |
| Assumptions, sources and decisions are recorded per enchant; compile checks and scratch-database loads do not replace in-game testing | `enchants/legendary-notes-header.md` |
| A failed anchor costs a whole build, so test the script against the pinned sources before pushing | `docs/agents/context/patches.md` |

**Everything else in Part B is "Proposed practice (not yet adopted by James)".** Each proposal states its
purpose and the incident behind it. `wildcard-change-control` keeps the register of proposals; add these there
rather than treating them as rules.
