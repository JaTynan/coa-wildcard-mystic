## Words used in every file

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Word | Meaning |
|---|---|
| The manager | CF-Server-Manager, the program that installs and normally starts the CoA server |
| The core | CoA's server code (a fork of AzerothCore 3.3.5a) |
| Release `.NN` | last part of a manager release tag: `server-0.261119.114` is "release .114" |
| Build N | one of this repository's releases, tag `wcme-server-<release>-buildN`. A build takes about 3½ hours on GitHub Actions |
| Patch night | `patch-night/PatchNight.ps1` on the VM: one daily run from 3:30 am that applies settings and SQL and installs any new build (since 23 Nov; before that a weekly install plus a nightly restart; schedule: `wildcard-run-and-operate`) |
| Settings kit | `server-settings/server-settings.txt` and `Apply-ServerSettings.ps1`, which writes it into the config files at every start |
| SQUID | SQUID's Playerbots, the random bots |
| Tick | one pass of the world server's game loop. A long tick is a freeze |
| Any other term | `.claude/skills/azerothcore-coa-reference/references/glossary.md`. Status words (DOCTRINE, PRACTICE, OPEN ...): `wildcard-change-control`, section 1 |
| Twin | the same enchant under another spell id, made for another realm type |
| Proc | an effect fired by an event; `spell_proc` is the table that says when |
| Anchor | the exact text a patch script searches for in the core's source. It must be found exactly once or the build stops |
| PR #N | pull request N on GitHub. James merges all of them |

Status words: **fixed** (a commit says so; "tested" only where a test is recorded), **worked around** (the
symptom is avoided, the cause is not removed or not known), **open**, **abandoned**, **superseded** (a later
change replaced it), **changed, awaiting in-game test** (merged, compile-checked, nobody has recorded a test).

---
