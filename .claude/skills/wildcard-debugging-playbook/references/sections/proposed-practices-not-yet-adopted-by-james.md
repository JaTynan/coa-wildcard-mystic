## Proposed practices (not yet adopted by James)
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


These are suggestions, not existing rules. Each names its purpose and the incident behind it. They are indexed
with every other skill's proposals in `wildcard-change-control/references/proposed-practices.md`.

| Proposed practice (not yet adopted by James) | Purpose | Motivating incident |
|---|---|---|
| When a run ends "Patch night OK", still search it for "failed:" and `[WARN]` (the same proposal is worded in `wildcard-run-and-operate`; one entry in the register) | A failed enchant SQL file is only a warning and the run still reports OK | `PatchNight.ps1` `ApplyEnchantFixes` (row P9) |
| After merging `main` into a branch, run `git diff origin/main -- server-settings/server-settings.txt CHANGES.md` and confirm your lines are present | Catch a silently dropped line | d9aa1b0 (row C3) |
| When a debugging session ends, add a row to `references/symptom-table.md` with the commit | Keep the lookup current | 90 rows exist only because commit messages were precise |
| Before any `Restore-Official.cmd`, compare the saved official copy's revision with the auth server's | Avoid running an old program on new databases | f83171d (row P2) |
