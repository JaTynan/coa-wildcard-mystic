## Words used here
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Word | Meaning |
|---|---|
| VM | The Windows 11 machine that runs the server. Server folder `C:\Games\CoA Server`, client folder `F:\CoAClient` (the script defaults, `PatchNight.ps1:22-24`). |
| Manager | CF-Server-Manager, the desktop app that installed the server and can start, stop and update it. |
| Official server | The `worldserver.exe` the manager installed. The installer keeps a copy as `Core\worldserver.official.exe`. |
| Patched build | Our `worldserver.exe` with `patches/` applied, published by the GitHub build as a release named `wcme-<manager release>-build<N>`. |
| World server, auth server | `worldserver.exe` runs the game world. `authserver.exe` handles logins. MySQL holds the data. |
| RA | Remote Administration, the world server's console. Scripts send it one command at a time through `launcher_bridge.py`. |
| Core revision | The git commit the server was built from. `worldserver.exe --version` and line 1 of `Core\Logs\Server.log` both print it as `rev. <hex>`. |

Any other term: `.claude/skills/azerothcore-coa-reference/references/glossary.md`.
