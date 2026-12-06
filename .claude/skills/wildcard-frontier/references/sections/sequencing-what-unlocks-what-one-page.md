## Sequencing: what unlocks what (one page)
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


```
Lag campaign: measure-only step, then E1 (wildcard-lag-spike-campaign) ── first, before everything below

F4 step 1 (adopt the campaign's exit metric) ┐
                                             ├─> F2 step 1 (health check, report only)
F1 step 1 (anchor pre-flight on PRs) ───────┘          │
        │                                              v
        v                                   F2 step 2 (last-good pin) ─> F2 step 3 (automatic rollback, drilled)
F1 step 2 (incremental build on the VM)                │
        │                                              v
        v                                   F3 phase 1 (triage only, James merges everything)
F1 step 3 (dry-run start before install)               │   needs: 20 issues, zero false LOW
        │                                              v
        └──────────────> L4 can score 1 ─────> F3 LOW path live (one automatic change per night)

F5 (scripted enchant checks) ──> F6 testing throughput ──> F7 (balance needs working enchants to be worth tuning)
F7 step 1 (weekly numbers from the database) ──> F8 (retention measures come from the same weekly file)
F9 (launcher) is independent; its issue form feeds F3.
F10 needs F2 (rollback) and F4 (budget) to prove "no worse". F11 archive steps are independent and cheap.
```

Reading it:
1. **Nothing automatic is safe before F2.** A LOW change that deploys itself needs a check that can fail and a state
   to fall back to. Today neither exists for settings, SQL or addons.
2. **Nothing C++ is cheap before F1.** Every C++ mistake costs a build. F1 step 1 is the cheapest high-value step
   in this whole document.
3. **The lag number is needed by three others** (F2's health check, F10's "no worse" proof, F1's "do not build while
   players are on"), so get the campaign's proposed exit metric adopted or amended early (F4 step 1), even though
   the live spike hunt is still running.
4. **F6 is limited by testing, not by writing fixes.** F5 is the lever. Until it works, the limit is James's hours
   in game.
5. **F7 and F8 share one small data script.** Build it once.

### Suggested order of the first ten PRs (Proposed practice, not yet adopted by James)

Lag first, then pipeline, testing and validation, enchants last, as James ordered. Every row is classified with
`wildcard-change-control` first; James merges.

| Order | Step | Why now |
|---|---|---|
| 1 | Lag campaign, measure only: shorten `RecordUpdateTimeDiffInterval` (campaign Phase 1 step 4; an existing setting whose comment states no range, so scored) and record a new baseline evening | 22 Nov is not the baseline for what runs next (#229 to #231 were not live that day); full coverage of the minute is needed to judge any experiment |
| 2 | Lag campaign experiment **E1**: `AiPlayerbot.RandomBotUpdateInterval = 30` for one evening, prediction written first | The one experiment that separates the two leading hypotheses; root cause is UNKNOWN until it runs |
| 3 | F4 step 1: James adopts or amends the campaign's proposed exit metric; "Budget" section in `docs/performance.md` | One written test of "not laggy" that F2 and F10 can reuse |
| 4 | F1 step 1: promote the existing `preflight.py` and its workflow file from `wildcard-patch-authoring` into the repository (adding a workflow is hard stop 5: HIGH, James merges) | Cheap to catch before a 3½ hour build. No anchor failure is on record; the recorded losses are five compile-step failures and one start-up failure, of which the pre-flight's text checks catch the 21 Nov glued include and flag the 16 Nov macro. Touches nothing on the server, so it does not disturb the campaign's one-change-a-night rule |
| 5 | F2 step 1: health check after start, report only | First real "proof after go-live"; no behaviour change |
| 6 | F3 step 1: fix the relay's context split (the account number in the hidden marker stays: intended, PR #237); triage summary template | Small; closes real gaps before any agent reads issues (defects: `wildcard-client-and-web`) |
| 7 | F2 step 2: last-good pin and manual `-Ref` rollback | Gives James a one-command undo for a bad night |
| 8 | F1 step 2: incremental build tree on the VM (build only, no install) | Needs the host upgrade named in the roadmap; not while the lag campaign is measuring unless limited to idle hours |
| 9 | F7/F8 step 1: weekly numbers script (read-only SQL; expect HIGH, it uses the admin login) and F11 step 1: archive manifest | Start the clock on measures that need weeks of history; cheap insurance |
| 10 | F5 step 1: start-up count check and one scripted test type (enchants, priority 3) | Unblocks F6 throughput. F2 step 3 (automatic rollback, with three drills) follows only after 14 quiet nights of row 5's reports |
