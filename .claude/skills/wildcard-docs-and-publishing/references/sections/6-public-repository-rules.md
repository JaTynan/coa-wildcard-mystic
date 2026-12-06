## 6. Public-repository rules
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Each rule, where it is written, and why. The first four are doctrine (`docs/agents/README.md` last paragraph;
`docs/agents/context/patches.md`, "Rules for anything in this repository").

| Rule | Why | In practice |
|---|---|---|
| **No secrets** | A pushed secret is public for good, even after deletion (history keeps it). Hard stop 4 covers "secrets, tokens, `signup-settings.json`, or anything that reads or logs them". | Secrets live only on the server PC: `signup-settings.json` (Turnstile keys, invite codes, the GitHub token for bug reports) and `signup-state.json` are in `.gitignore`. An optional `launcher-secret.json` is described in `launcher/README.md`. Placeholders in code look like `PASTE-SECRET-KEY` and `CHANGE-ME`. Never paste config file contents or log lines holding keys into a commit, PR, issue or case file. |
| **No Ascension client data** (MPQ archives, DBC tables, BLP textures, models, maps) | The files belong to the game's makers, not to this project. | The client patch `patch-ZZW.MPQ` is **built locally from your own client files and never published** (`docs/enchant-restoration.md`, "Client patch"; `client-patch/build_client_patch.py` docstring). The scripts that build it are ours and are in the repository; their output is not. |
| **No verbatim client tooltip text** | The text is Ascension's (`enchants/legendary-notes-header.md`, "Sources"). | Describe what a tooltip says **in your own words**. The archived text is kept privately on the server PC, not here. This covers docs, SQL comments, commit messages, PR text, issues and case files. **In new SQL too: description and name text is not copied from the client or the archived page into a `spell_dbc` row; write a paraphrase or leave the description column empty.** Existing files `009` and `011` (about 1,200 rebuilt description sentences) and four rows in `012`/`013` are an OPEN question for James's ruling (`wildcard-architecture-contract` V7): add no more until he rules. Spell ids, names and numbers are used freely throughout the repository; sentences are what must not be copied. |
| **No third-party addon code** | Other people's work, under their own terms; and a pinned download is easier to review and update. | One line per addon in `addon/third-party-addons.txt`: `owner/repository \| commit \| folders`. The commit must be the **full 40 characters** (patch night skips the line otherwise: `PatchNight.ps1` line 260). A branch name is not allowed because it "would take untested changes". Before adding one, check it is for game version 3.3.5 and contains nothing but Lua, XML and art, and say so in a comment with the date, as the file does. Patch night downloads it into the client folder; the code never enters this repository. Only `addon/Wildcard*` folders are ours. |
| **Keep provenance and licence notes with copied files** | So anyone can see what came from where, and under what terms. | `patch-night/launcher_bridge.py` is copied from CF-Server-Manager and says so in its first lines (AGPL-3.0, with the one Wildcard addition marked). `ollama-chat/` holds unchanged copies from mod-ollama-chat (AGPL-3.0, author Dustin Hendrickson, commit `906eb2a`) with its `LICENSE`. New C++ files written by the patches carry AzerothCore's AGPL header. If you copy a file in, add: source repository, path, **commit**, licence, and what you changed. |
| **Keep the credits list current** | Credit is the minimum owed to the projects this stands on. | README "Credits" names Conquest of Azeroth, the CF-Server-Manager builds (Corfirean), SQUID's Playerbots (Zyth45) and AzerothCore. A new upstream part (as mod-ollama-chat and mod-dungeon-clear were) gets a mention where it is described; propose adding it to Credits too. |
| **Player reports are public** | The in-game Report Bug relay files reports as GitHub issues labelled `player report` (`signup/README.md`). | The relay leaves out the account name and the character, and its hidden marker carries the account **number** on purpose so James can go back to the player (PR #237); the server-written context carries class, level, map and position (relay details: `wildcard-client-and-web`, `references/bug-report-relay.md`). Do not add any more: no account names, character names, IP addresses or e-mail addresses in replies, PRs and docs. |

### Before every push

```
python3 -I .claude/skills/wildcard-docs-and-publishing/scripts/public_repo_check.py
git diff --stat origin/main...HEAD
git diff origin/main...HEAD | less
```

The script (Python 3, standard library, read-only, tested on this repository on 2026-11-22) looks at tracked files
for: client data files, secret files, secret-looking strings, addon folders that are not ours, addon pins without a
full commit, files `.gitignore` lists but git still tracks, spell text carrying client format codes, share links, and
files over 1 MB. `FAIL` means stop. `WARN` means look. A clean run is not proof: it cannot tell a paraphrase from a
copy. **Read `references/public-repo-checks.md` when** you want the checklist, the same checks as one-line `git`
commands, or the list of what the script found on 2026-11-22.

If a secret was pushed: tell James at once, treat the secret as burnt, and have it replaced (new Turnstile secret, new
invite code, new GitHub token). Removing the line is not enough. Rewriting history is his decision (hard stop 4).
