## 3. What of this is NOT BUILT YET (verified 2026-11-22)
<!-- checked: 2026-12-03 a79a567 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Do not tell anyone a step ran unless it exists.

| The documents say | What exists in the repo | Status |
|---|---|---|
| LOW changes are merged automatically | No workflow, bot or script merges anything. `.github/workflows/` holds only `build-worldserver.yml`. | NOT BUILT YET. **Today every class ends with James merging.** |
| "Build and smoke test" | The build exists. A smoke test (start the server, log in, cast something) does not. The workflow only runs the built program for its version. | Smoke test NOT BUILT YET |
| "Checked at 4:37 am" | Nothing in the repo runs at 4:37 am. The string appears only in `change-risk.md`. | NOT BUILT YET |
| "Rolled back if the check fails" | `PatchNight.ps1` `StartAndCheck` waits up to 30 minutes for "World Initialized In" in `Server.log`, checks the core revision, and checks the world server is still running 60 seconds later. If the patched server fails that, patch night copies the manager's official program back and starts it. | BUILT, but it only swaps the **program**. It does not undo a setting, an SQL file or an addon. A failed SQL file is logged as `[WARN]` and the server starts anyway (`ApplyEnchantFixes`). Per-change rollback is NOT BUILT YET. |
| "One automatic change per night" | No counter or limiter. | NOT BUILT YET |
| Issue pipeline: triage, fix, risk class, path | The in-game Report Bug relay exists (section 4.2). No triage or fix agent exists: `.claude/agents/` holds three agents only, and `docs/agents/README.md` marks the issue pipeline "Stage 2". | Relay BUILT; the rest NOT BUILT YET |
| Phase 2, staged rollout | Nothing. | NOT BUILT YET |
| Fable ledger, case files | Template and empty ledger exist (`docs/agents/`). No cases written. | Forms exist, unused |

Scoring consequence: with no test or smoke test, L4 = 1 needs an automatic check that really exists for that
layer. The proposed reading, layer by layer, has one home: `wildcard-validation-and-qa`, the section on L4 in the
risk matrix (Proposed practice, not yet adopted by James). When in doubt between two scores take the higher, as the
analyst's own rules say.
