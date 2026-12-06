## Known operational risks and gaps (as of 2026-11-22)
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Risk or gap | Detail |
|---|---|
| Tasks need a signed-in session | Interactive logon. After a reboot or sign-out, nothing runs and the log has no lines. |
| Nothing in the repository starts the game server at boot | Only `Wildcard Sign-up` has an at-sign-in trigger. Whether the manager auto-starts is UNVERIFIED. |
| Single VM | No second server, no staging copy. Every restart and every install happens on the live realm. |
| The only post-restart check is `StartAndCheck` | Log line, revision, process alive after 60 s. Nothing else. See above. |
| "Checked at 4:37 am, rolled back if the check fails" | This phrase is in `docs/agents/context/change-risk.md:54` only. No script, task or workflow in any branch does a 4:37 check or an automatic rollback of a merged change. NOT BUILT YET. The only automatic rollback is the fall-back to the official server. |
| "Build and smoke test" on the LOW path | The build's only runtime check is `worldserver.exe --version`. No smoke test exists. NOT BUILT YET. |
| A failed SQL file does not fail the run | Logged as WARN. The outcome can still read OK. |
| No kept copy of the previous patched build | Only the official server is kept on disk. Older builds are on GitHub Releases. |
| No lock between a by-hand run and a task | Two copies could overlap. |
| A stopped server is started by the next task | No "stay down" switch. |
| OK is said by every mode | `last-run.txt` holds the last outcome of any mode, including `Start-Server.cmd`. A by-hand run and the 3:30 am task write the same `Patch night OK` wording. Tell them apart by the time. |
| VM snapshots | James has said Proxmox snapshots and Ansible exist and that no snapshot rollback has been needed. No procedure is in this repository. |

**Proposed practice (not yet adopted by James; register: `wildcard-change-control/references/proposed-practices.md`):** after every run, search the run's log for `failed` and `[WARN]`
as well as reading the outcome line. Purpose: an OK outcome does not cover SQL or settings problems. Motivating
case: `ApplyEnchantFixes` logs a failed file and carries on (`PatchNight.ps1:364`).

**Proposed practice (not yet adopted by James):** do not start `Run-PatchNight-Now.cmd` within an hour before a
scheduled task time. Purpose: the script has no lock. No incident on record. This comes from reading the code.
