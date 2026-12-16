# Fable ledger

One line per Fable call. "Changed the outcome" means the decision, fix or review finding differed from what the
cheaper agent or the author had before the call.

| Date | Role | Case or PR | What it was for | Changed the outcome? |
|---|---|---|---|---|
| 2026-12-09 | patch-reviewer (Fable, hard stop 10) | #490 | Bot build pool: cheap rebuilds and Rebuilds.log | Yes: merge after fixes (roll scoring, starter fit, pool fill rule, role kept in combat); all applied |
| 2026-12-10 | Reviewer (HIGH, hard stop 5) | #487 | Patch night's bot performance table copy wait | Yes: merge verdict; its finding that a still log is no end marker changed the wait to the table's last row |
| 2026-12-10 | patch-reviewer (Fable, hard stop 10) | #520 | Pooled bot gear: rebuilds copy a gear set instead of searching | Yes: merge after fixes (realm self-found guard; kept pieces filtered out of the pool; fallback searches counted in the log); all applied |
| 2026-12-11 | patch-reviewer (Fable, hard stop 10) | #525 | Party bots react faster (no stagger, 50 ms steps, MoveFollow) and Dungeon Clear trash-rest bars | Yes: merge after fixes (follow cleared in combat, sitting and casting; no water/flying follow; no duplicate follow; raid by map check); all applied |
| 2026-12-11 | patch-reviewer (Fable, hard stop 10) | #531 | SQUID crash fix and bot timer upsert with a one-time start-up key, after the Opus fix round | Yes: merge; its run-once guard (the reload commands call Init again) applied |
| 2026-12-11 | patch-reviewer (Fable, hard stop 6) | #533 | upgrade-reviewer instructions: lessons from the 11 Dec practice run | Yes: merge after fixes (open-PR scripts from forks never run; one run per PR; main from a fresh clone, not a worktree; config files redacted before staging); all applied |
| 2026-12-11 | patch-reviewer (Fable, hard stop 10) | #534 | Step timing for bot rebuilds in Rebuilds.log | Yes: merge; its advice to split the Reset and Talents steps and mark pet removal was applied, with the save and thread CPU time added at James's ask |
| 2026-12-11 | patch-reviewer (Fable, hard stops 9 and 10) | #543 | Pet owners' rolls lean toward pet talents (patch B5, Wildcard.Synergy.PetWeight), after the Opus fix round | Yes: merge after fixes (Master of Ghouls only with Raise Dead, timed Water Elemental out, pet pull counted once, pet check skipped for other candidates); all applied. Companion talents left for a follow-up |
| 2026-12-11 | patch-reviewer (Fable, hard stops 9 and 10) | #549 | B8 Wildcard reroll memory and synergy share cap | Yes: merge after fixes (memory not saved under a wcme. key, not cleared on prestige, rapid rolling left out, trace total wrong under the cap); all applied |
| 2026-12-11 | change-risk classification (Fable, low-confidence score) | #553 | Remove 15 word-matched Wildcard tooltip links (file 311) | Yes: MEDIUM, not HIGH (L4 2: gate is unit-tested, a DB query proves the rows gone); James merges as he asked for it |
| 2026-12-13 | change-risk-analyst (Fable, hard stop 10) | #572 | AiPlayerbot.CoaLive.TrainerDedup = 1 to cut rebuild spell learning | No: merge; simulated 210,600 rebuilds on the pinned world data with no difference in spells taught; suggested `.bot trainercheck` as the live check |
| 2026-12-16 | patch-reviewer (Fable, hard stop 10) | branch claude/rebuild-smoothing (B9) | B9 rebuild smoothing: LFG rebuild cap, no-rebuild-first recruits, background build pool prefill | Yes: merge after fixes (prefill thread raced a config reload through two unlocked GetOption reads in RollLevelEntry; join the thread at exit; capped asks told the player no bot exists); all applied, plus fits-before-map ranking |
