## 12. Scripts in this skill
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Script | What it does | Tested on 2026-11-22 |
|---|---|---|
| `scripts/repo_lint.py` | Static checks in nine groups; `--json`, `--only`, `--strict`, `--allow`, `--no-info`, `--root`. Exit 0 / 1 / 2 | Run against the repository at fcfee51: 0 errors, 6 warnings, 44 info, 1.2 s. The PowerShell parse step was skipped (no PowerShell there) and is untested |
| `scripts/repo_lint_selftest.py` | Builds a clean and a broken fake repository and checks the lint's verdict on each | 38 of 38 planted mistakes reported; SELF-TEST PASSED |
| `scripts/tested_inventory.py` | Counts the tracker by status and tested / untested, the checklist by test type, the history files by status, and searches commit messages for recorded patch tests; `--json`, `--list-tested`, `--ref` | Run against fcfee51; output is the source of section 5 |

All three are Python 3 standard library only, read-only, have `--help`, leave no `__pycache__`, and are safe to run anywhere, including on the VM
(`C:\Games\CoA Server\Runtime\python\python.exe`).
