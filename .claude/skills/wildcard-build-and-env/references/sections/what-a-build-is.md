## What a build is
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Inputs:

| Input | Where it comes from |
|---|---|
| Manager release tag | `latest`, or the tag typed into the Run workflow form |
| Pinned commits of the upstream repositories | `scripts/resolve_release.py` reads them from two public lists (see below) |
| Our patch files and patch scripts | `patches/` at the commit of this repository being built |
| mod-ollama-chat (bot AI chat) | Pinned in the workflow itself: `906eb2a45f5b3b815a281977005371193517eb32` (workflow line 175, repeated on line 303) |
| Installer and addon | `vm/*` and `addon/WildcardEnchants` |

Outputs, only when every step passes:

- A GitHub release tagged `wcme-<manager tag>-build<run number>`, for example
  `wcme-server-0.261119.114-build70`. The tag points at the commit of this repository that was
  built (`--target github.sha`, workflow line 320).
- One zip, `coa-wildcard-<manager tag>.zip`, containing `server/worldserver.exe`, any DLLs
  beside it, `server/core-revision.txt` (the 40 character core commit, no line break),
  `addon/WildcardEnchants/`, `Install.cmd`, `Restore-Official.cmd`,
  `Install-WildcardServer.ps1` and `BUILD-INFO.txt`.
- `BUILD-INFO.txt` lists the manager release, every pinned commit, the module patch checksums,
  our `*.patch` file names, this repository's commit and the UTC build time. The same text is
  the release's description. Patch night reads the `Core:` line from that description to match
  a build to the installed server, so do not edit release notes by hand.

Only the world server is built (`--target worldserver`). The auth server stays the manager's own.

### resolve_release.py

```bash
python3 -I scripts/resolve_release.py latest
python3 -I scripts/resolve_release.py server-0.261119.114
```

It reads `changelog/history.json` from `Corfirean/coa-server-build` first and the manager's
`src/data/server-history.json` second (the manager's copy can lag a release behind,
`scripts/resolve_release.py:17-19`). `latest` is the last entry when sorted by date, then tag.
It prints `key=value` lines and, inside a workflow, writes them to `$GITHUB_OUTPUT`.

Output on 2026-11-22: tag `server-0.261119.114`, `core_sha=c3f2fd4b2395...`,
`bots_sha=178a7fde...`, `scaling_sha=3c2febf6...`, `squid_sha=4ef5ed9e...` (`squid_tag=v3.0`),
`dungeon_sha=6efb59ea...`, `build_sha=355362dd...`, plus a patch path and SHA-256 for SQUID and
for Dungeon Clear.

| Key | Repository | Always present |
|---|---|---|
| `core_sha` | `Corfirean/azerothcore-wotlk-coa` | yes |
| `bots_sha` | `Corfirean/mod-coa-playerbots` (CoA's own bots) | yes |
| `scaling_sha` | `Corfirean/mod-coa-content-scaling` | yes |
| `squid_sha`, `squid_tag` | `Zyth45/mod-playerbots` (SQUID's Playerbots, the ~750 random bots) | yes |
| `dungeon_sha` | `Zyth45/mod-dungeon-clear` | only if the release lists it |
| `squid_patch`, `dungeon_patch` and their `_sha256` | files in `Corfirean/coa-server-build` | only if listed |
| `build_sha` | `Corfirean/coa-server-build` | only if a module patch is listed |

The script exits with a message when a release is unknown ("is not in the manager's list.
Recent ones: ..."), when a part is missing ("lists no core commit"), or when a part moved to a
different repository ("The build recipe needs checking"). The last one means upstream changed
how it builds, and the workflow needs a human look.

The lists are live upstream data. Commit `01159e2` says module patches are listed "since
server-0.261119.114", yet on 2026-11-22 the lookup for `server-0.261108.95` also returns
module patches. So a rebuild of an old release may not use the same recipe as its first build.
Run the script for the release you are about to build and read the output.
