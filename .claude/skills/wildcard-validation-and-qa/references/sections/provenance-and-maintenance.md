## Provenance and maintenance
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 against the checkout `fcfee51` (PR #232's head: `62a26e4`, the #230 merge, plus two commits adding
`.claude/agents/` and `docs/agents/`; `origin/main` is `d3e030f`, #231, which is not in that checkout). VM access was
not available: every statement about what a log on the VM contains comes from the scripts, docs and commit
messages in the repository, not from the VM. Upstream facts (the `--dry-run` option, where the command table
loads, the base SQL) were read from `Corfirean/azerothcore-wotlk-coa` at c3f2fd4b and
`Corfirean/coa-server-build` at e2d7efe.

Re-verify what drifts:

```
# The lint result and baseline; the lint still catches its planted mistakes; tested / untested counts
python3 -I -B .claude/skills/wildcard-validation-and-qa/scripts/repo_lint.py --no-info
python3 -I -B .claude/skills/wildcard-validation-and-qa/scripts/repo_lint_selftest.py
python3 -I -B .claude/skills/wildcard-validation-and-qa/scripts/tested_inventory.py
# The only runtime check in CI is still --version
grep -n -A8 "Check it starts" .github/workflows/build-worldserver.yml
# No other workflow or test has appeared (expect one workflow and no test files)
ls .github/workflows; git ls-files | grep -iE "(^|/)tests?/|_test\.|/test_"
# What StartAndCheck checks, and the fall-back
grep -n -A44 "^function StartAndCheck" patch-night/PatchNight.ps1; tail -n 12 patch-night/PatchNight.ps1
# A failed SQL file is still only a WARN
grep -n "Enchant fix" patch-night/PatchNight.ps1
# The LOW path still names the smoke test, 4:37 and rollback; L4 wording
git show origin/main:docs/agents/context/change-risk.md | grep -nE "smoke|4:37|L4"
# Nothing implements the 4:37 check (expect no output)
grep -rn "4:37" --exclude-dir=.claude --include="*.ps1" --include="*.py" --include="*.yml" --include="*.cmd" .
# What 000-reset.sql removes (see stats.reset_rules), and UPDATEs of owned rows
python3 -I -B .claude/skills/wildcard-validation-and-qa/scripts/repo_lint.py --only sql --json
# Bots are logged out with nobody on (why a 4:35 am check sees an empty world)
grep -n "DisabledWithoutRealPlayer" server-settings/server-settings.txt
# The enchant test doctrine and GM commands
grep -n -A14 "Testing in game" docs/enchant-restoration.md
# Performance bands and the 7 Nov table
sed -n 1,20p docs/performance.md
# The scratch-database evidence
grep -n -A8 "def db_set" enchants/enchant_audit.py
# Schedules as the script registers them (what the VM has registered is UNVERIFIED: wildcard-run-and-operate)
sed -n 1,16p patch-night/Register-PatchNight.ps1
# Merge cadence
git log origin/main --merges --first-parent --format=%ad --date=short | sort | uniq -c | sort -rn | head -3
```

In a clone of the core, that upstream still has `--dry-run`: `grep -n "dry-run" src/server/apps/worldserver/Main.cpp`.

When the lint gains or loses findings on `main`, add a new `references/lint-baseline-YYYY-MM-DD.md`; keep the old
one. When a stage of the smoke test is built, change its "NOT BUILT YET" label here and in the spec in the same pull
request, and revisit the L4 table in section 4. When James adopts or rejects a proposal, move it to doctrine (with
where it is now written) or delete it; the register of proposals is kept by wildcard-change-control.
