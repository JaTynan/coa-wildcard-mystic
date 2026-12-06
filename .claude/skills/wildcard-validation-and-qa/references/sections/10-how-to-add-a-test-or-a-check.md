## 10. How to add a test or a check
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Decide where it belongs by what it needs:

| The check needs | Put it in | Runs |
|---|---|---|
| Only files in the repository | `scripts/repo_lint.py` | Seconds, every pull request |
| The pinned upstream sources | The pre-flight in wildcard-patch-authoring | Minutes |
| A database | The scratch-database run (manual today) | Minutes |
| The running server | The stage 3 table in references/smoke-test-spec.md (NOT BUILT YET) | After each restart |
| A person in the game | `enchants/test-checklist.csv` (enchants) or the layer checklist in references/how-to-test-each-layer.md | By hand |

Adding a static check to `repo_lint.py`:

1. Pick the group function (`check_patches`, `check_settings`, `check_sql`, `check_files`, `check_lineends`,
   `check_parse`, `check_addon`, `check_secrets`, `check_enchants`) or add one and register it in `CHECKS` and
   `GROUPS`.
2. Report with `report.error(check_id, path, message, line)`, `.warning(...)` or `.info(...)`. The id is
   lower-case-with-hyphens and never reused. Error only for a written rule or a near-certain run-time failure;
   when unsure, warning. The message says what is wrong **and what happens because of it**, in plain English.
3. Plant the mistake in `bad()` in `scripts/repo_lint_selftest.py`, add the id to `EXPECT_BAD`, and make sure the
   clean fixture in `base()` does not trip it.
4. Run both:
   ```
   python3 -I .claude/skills/wildcard-validation-and-qa/scripts/repo_lint_selftest.py   # SELF-TEST PASSED
   python3 -I .claude/skills/wildcard-validation-and-qa/scripts/repo_lint.py --no-info  # the real repository
   ```
5. If the real repository now shows new findings, do not silence them: list them in a new dated baseline file
   beside the old one and tell James. If the check came from an incident, replay it on the pre-fix file
   (`git show <fix>^:<path>` into a scratch folder, then `--root`) to prove it would have fired.
6. Document the id in `references/repo-lint-checks.md`.

Checks deliberately left out, and why: "the version was raised when the addon changed" and "CHANGES.md changed
when `patches/` changed" need a comparison with `main`, which a file-only lint cannot do; they belong in the
stage 1 workflow as `git diff --name-only origin/main...` rules. Lua syntax needs a Lua interpreter. YAML needs a
parser the standard library lacks.

Making the lint run on every pull request means adding a workflow, which is hard stop 5: propose it, do not add it.
