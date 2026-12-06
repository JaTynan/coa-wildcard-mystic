## 8. The smoke-test gap and the proposal
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**NOT BUILT YET. Needs James's OK: patch night, the workflow, the installer and rollback are hard stop 5.**

Read `references/smoke-test-spec.md` before touching this area. Summary:

| Stage | When | What | Catches | State |
|---|---|---|---|---|
| 1 | Pull request, minutes, ubuntu | `repo_lint.py`, patch pre-flight, enchant SQL replay, later a syntax-only compile | Failed anchors, missing CHANGES rows, Windows-macro names, non-re-runnable SQL | The lint exists and is tested; the workflow that runs it does not |
| 2 | Build, after `--version` | Start the built server far enough to reach "World Initialized" (`worldserver --dry-run`, which exists in the core) | Start-up stops such as build 57's | Blocked on GitHub runners by the DBC data files (client data, cannot be public); options and unknowns are in the spec. Whether upstream publishes a database dump: unknown; the base SQL is in the core repository |
| 3 | After the restart on the VM, at +2 and +35 minutes | 17 read-only checks: world initialised, revision equals the tag, right databases, ports, console round trip, no crash file, no new unknown / 0 bad settings, SQL applied, no new `Errors.log` kinds, bot count, tick time against a baseline, config file sizes, status page; a real login probe is OPEN | The 19 Nov wrong-database start, the 22 MB config, crashes after start | Nothing exists beyond `StartAndCheck` |
| Rollback | When a HARD check fails | Undo exactly what the night changed; today only "back to the official program" exists, one step deep, and it does not help when a setting or SQL file is the cause | | NOT BUILT YET |
