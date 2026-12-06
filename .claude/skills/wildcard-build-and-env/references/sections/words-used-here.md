## Words used here
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Word | Meaning |
|---|---|
| Manager | CF-Server-Manager, the Windows program that installs and updates the Conquest of Azeroth (CoA) server. |
| Manager release | One version of the official server, tagged like `server-0.261119.114`. People say ".114". |
| Core | The server's C++ source, `Corfirean/azerothcore-wotlk-coa`. Each manager release pins one core commit. |
| Pinned | Fixed to one exact commit id, so two builds of the same release use identical upstream code. |
| Patch file | `patches/*.patch`, a diff applied with `git apply`. Five exist. |
| Patch script | `patches/NN-name.ps1`, a PowerShell script that edits source by finding an exact piece of text (the anchor). 56 exist. |
| Anchor | The text a patch script searches for. It must be found exactly once or the script stops the build. |
| Runner | The temporary GitHub machine a job runs on. It starts empty every time. |
| Run number | GitHub's counter for this workflow. Every run gets one, including runs that build nothing. |
| CMake, Ninja, MSVC | The tool that writes the build files, the tool that runs the compile steps, and Microsoft's C++ compiler. |
| Sparse checkout | A git checkout that downloads only some folders. |
| Any other term | `.claude/skills/azerothcore-coa-reference/references/glossary.md` |
