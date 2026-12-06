## Quick start: before you open a pull request
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


```
# 1. Static checks (about 1 second, read-only)
python3 -I .claude/skills/wildcard-validation-and-qa/scripts/repo_lint.py --no-info

# 2. Compare with the dated baseline: six warnings were already there on 2026-11-22
#    (references/lint-baseline-2026-11-22.md). Anything else is from your change.

# 3. The other check scripts that match what you touched: section 11, "The pre-merge check set".

# 4. Then the layer-specific steps in references/how-to-test-each-layer.md, and say in the pull request which
#    rung of the ladder you reached, with what evidence (template at the end of this file).
```

Exit code 0 = no errors, 1 = at least one error, 2 = the tool could not run. `--json` gives the same result for
machines; `--strict` makes warnings fail; `--only sql,patches` runs some groups.
