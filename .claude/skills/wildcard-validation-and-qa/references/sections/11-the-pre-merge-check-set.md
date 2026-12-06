## 11. The pre-merge check set
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


This is the library's one list of the check scripts and which is the **authority** for what. Where two scripts
look at the same thing, the one named as authority decides. Run the rows that match what the pull request
touches, from the repository root. Every command below was run on 2026-11-22 and exited 0 on the repository as
it stood. Exit codes for all of them: 0 pass, 1 a check failed, 2 the tool could not run. None runs automatically
(making one a required check means adding a workflow: hard stop 5, propose it to James).

| # | Script (owning skill) | Authority for | Not its job | Command |
|---|---|---|---|---|
| 1 | `repo_lint.py` (this skill) | General repository hygiene; CHANGES.md and settings coverage of patches; static SQL rules (idempotence markers, statements outside the reset) | The reset/ownership model of `sql/enchants` (row 2 wins); whether patches apply (row 3) | `python3 -I -B .claude/skills/wildcard-validation-and-qa/scripts/repo_lint.py --no-info` |
| 2 | `enchant_sql_lint.py` (ascension-restoration) | `sql/enchants`: what `000-reset.sql` removes and what each file owns (run twice against a model of the keys) | Does not replace the run-twice test on a scratch database | `python3 -I -B .claude/skills/ascension-restoration/scripts/enchant_sql_lint.py` |
| 3 | `preflight.py` (wildcard-patch-authoring) | "The patches apply": every `*.patch` and `NN-*.ps1` against the pinned sources, in the build's order | Compiling, linking, starting | `python3 -I -B .claude/skills/wildcard-patch-authoring/scripts/preflight.py latest` (needs PowerShell 7 and network; about 80 s) |
| 4 | `check_patch_files.py` (wildcard-build-and-env) | Fast check of the `*.patch` files and the official module patches only | The `.ps1` scripts (row 3) | `python3 -I -B .claude/skills/wildcard-build-and-env/scripts/check_patch_files.py --modules` |
| 5 | `settings_catalogue.py --lint` (wildcard-settings-and-flags) | Settings: every option a patch reads is listed, with its default | Whether a value change is a standard change (row 6) | `python3 -I -B .claude/skills/wildcard-settings-and-flags/scripts/settings_catalogue.py --lint` |
| 6 | `settings_change_report.py` (wildcard-settings-and-flags) | Settings: what a branch changes in `server-settings.txt` and whether it is a candidate standard change | The risk class (wildcard-change-control decides) | `python3 -I -B .claude/skills/wildcard-settings-and-flags/scripts/settings_change_report.py origin/main origin/BRANCH` |
| 7 | `public_repo_check.py` (wildcard-docs-and-publishing) | Public-repository rules: secrets, client data files, third-party addon code, large files | Tooltip sentences without format codes (it cannot see them) | `python3 -I -B .claude/skills/wildcard-docs-and-publishing/scripts/public_repo_check.py` |
| 8 | `check_client_web.py` (wildcard-client-and-web) | Launcher, site, sign-up, addon and generated-SQL drift (for example `150-custom-spells.sql` against its generator) | Anything on the VM or a player's PC | `python3 -I -B .claude/skills/wildcard-client-and-web/scripts/check_client_web.py` |
| 9 | `check_contract.py` (wildcard-architecture-contract) | The numbered architecture invariants. Exits non-zero when it prints FAIL; lines marked KNOWN are the listed known violations | Layer-level detail (rows 1 to 8) | `python3 -I -B .claude/skills/wildcard-architecture-contract/scripts/check_contract.py` |
| - | `change_facts.py` (wildcard-change-control) | Nothing: it is a **classification helper, not a check**. It lists files by layer and hard-stop hints and never passes or fails a change | | `python3 -I -B .claude/skills/wildcard-change-control/scripts/change_facts.py facts origin/main origin/BRANCH` |

Related, not checks of a pull request: `which_build.py COMMIT` (wildcard-build-and-env: is a commit in a published
build) and `spike_gates.py metric` (wildcard-lag-spike-campaign: the proposed lag exit metric, the only home for
lag pass/fail numbers).

Known gaps between these scripts and the truth: the list of SQL files the reset cannot undo has one home,
`ascension-restoration` section 5 item 3. `repo_lint.py` prints part of it (`sql-outside-reset`: 026, 100, 110,
120, 130, 160, 161; `sql-server-setting`: 090, 095) and cannot see the rest (core rows removed or replaced and
owned: 027, 140, and the replaced core `spell_proc` rows in 005, 018, 020, 027). Until 2026-11-22 it also
flagged 013, a false positive (013 updates `spell_proc` 282881, a row 007 registers in `wcme_owned`); that is
fixed and recorded in `stats.updates_of_owned_rows` of the `--json` output.
