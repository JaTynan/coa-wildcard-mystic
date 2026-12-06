## 1. The evidence ladder
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Proposed practice (not yet adopted by James):** the ladder and its four rules. Purpose: make "tested" mean
something another person can check. Incident: build 57 passed `worldserver.exe --version` (rung 4) and stopped at
start-up (19 Nov, 01159e2).

Evidence is anything another person can check. "I am confident" is not evidence; a command and its output, a log
line, a dated in-game result are. Each rung proves more than the one before, and costs more.

| Rung | Name | What it proves | What it does NOT prove | How you get it here today |
|---|---|---|---|---|
| 1 | Static check | The files are well-formed and follow the repository's written rules | That anything works | `repo_lint.py`; `enchant_audit.py` verdicts; reading code or spell data ("works from its data") |
| 2 | Applies cleanly | The patch finds its anchors in the pinned sources; the SQL loads without error, **twice** | That it compiles; that the rows do the right thing | Patch pre-flight (wildcard-patch-authoring); scratch-database double run |
| 3 | Builds | It compiles and links on Windows with every other patch | That it starts | The GitHub build (about 3½ h, automatic the evening a patch is merged). A local Linux compile is a partial rung 3: three Windows-only failures are on record |
| 4 | Starts and reports its revision | The program loads and prints its version | That the world loads. Build 57 passed this and stopped at start-up | Workflow step `worldserver.exe --version`; the installer repeats it on the VM |
| 5 | World initialises, no new errors | The server loads all data and scripts on the real database, on the expected revision, and stays up a minute | That your feature works | `StartAndCheck` in PatchNight.ps1 (world initialised, revision, alive after 60 s). **"No new Errors.log lines" and "0 unknown settings" (see the note on that rule in section 3) are checked by nobody automatically**: read them yourself |
| 6 | In-game functional test by a GM | A person saw the change do what it should, once | Edge cases; bots; load; that it still works after the next change | GM commands; `enchants/test-checklist.csv`; record it (section 7) |
| 7 | Measured before and after | A number moved by the expected amount, with the method written down | That it holds on other days and loads | wildcard-diagnostics-and-tooling scripts; an in-game number (cast time 2.97 s to 2.524 s) |
| 8 | Soak with players | It survived real use for a stated period with nothing new in the crash folder or the error log | Nothing more to prove; but "nobody complained" without the log check is not this rung | Days live **plus** a recorded check of `Core\Crashes` and `Errors.log` |

Rules for using the ladder:

1. Claim the highest rung you have evidence for, and name it. "Compiles on Linux against c3f2fd4b" is an honest
   rung 3-partial. "Tested" with no detail is not a rung.
2. A higher rung does not replace a lower one that looks at something different. A GM test (6) of a C++ patch says
   nothing about tick time (7).
3. A desk check is rung 1 however careful. The history files' "works from its data (checked 2026-11-16)" is rung 1.
4. Evidence expires. `scripts/legendary_history.py` already marks an enchant "changed after its last test
   (date), retest needed" when a later commit touches it. Treat every layer the same way; a core update expires
   rung 2 and above for every patch.
