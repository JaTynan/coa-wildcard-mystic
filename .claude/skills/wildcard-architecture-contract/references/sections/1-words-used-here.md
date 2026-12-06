## 1. Words used here
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Word | Meaning |
|---|---|
| CoA | Conquest of Azeroth, a fork of AzerothCore (an open-source World of Warcraft 3.3.5a server). Not ours. |
| The manager | CF-Server-Manager, a Windows app by Corfirean that installs and updates a CoA server, its MySQL and its configs. Not ours. |
| Manager release | One version of the server the manager installs, named like `server-0.261119.114`. It fixes the exact commit of every part. |
| Core | The server's C++ source at one commit. "Core c3f2fd4b" means that commit of `Corfirean/azerothcore-wotlk-coa`. |
| Official server | The `worldserver.exe` the manager installed. Kept on the VM as `Core\worldserver.official.exe`. |
| Patched server | Our build of the same core with `patches/` applied. It replaces `Core\worldserver.exe`. |
| Realm | One game world with its own databases. This server runs the Wildcard realm (realm id 2). |
| Patch night | `patch-night/PatchNight.ps1`: the one script that updates, configures, starts and checks the server on the VM. |
| Anchor | The exact piece of upstream source text a patch script looks for before it edits. |
| WCME | Our ownership prefix ("Wildcard Mystic Enchants") on database rows, tables and script names. |

Any other term: `.claude/skills/azerothcore-coa-reference/references/glossary.md`.
