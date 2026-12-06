## The step sequence
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Phase tells you how deep into the run a failure in that step appears. It is derived from the
order of steps. The repository records no per-step timings, so there are no minute counts here.
"Early" means before any compiling. Full error texts and fixes are in
[references/failure-catalogue.md](../failure-catalogue.md).

`check` job (ubuntu):

| Step | Does | Fails with |
|---|---|---|
| Look up the release's exact commits | Runs `resolve_release.py` | "is not in the manager's list", "lists no ... commit", "The build recipe needs checking", "No release list could be read." |
| Build a release with no build yet, or whose patches changed since its newest build | The decision above | Fails red only if GitHub cannot be asked. Otherwise prints "has no build yet", "Changed since ..." or "already built and the patches have not changed since; nothing to do." |

`build` job (windows-latest, 340 minute limit):

| # | Step name in the log | Does | Phase | Typical failure text |
|---|---|---|---|---|
| 1 | Keep line endings as they are | `git config --global core.autocrlf false` | early | none seen |
| 2 | This repository | Checks this repository out into `_mine` | early | none seen |
| 3 | Core at the release commit | Core at `core_sha`, depth 1, into `core` | early | checkout error if the commit is gone |
| 4 | **Apply our patches** | Each `patches/*.patch` in name order: `git apply --check`, then apply | early | "`<name>` no longer fits release `<tag>`. The patch needs refreshing for this core." |
| 5 | CoA bots module, Content Scaling module, SQUID's Playerbots, Dungeon Clear module | Four checkouts at pinned commits | early | checkout error |
| 6 | The official build's module patches | Sparse checkout of `patches` from `coa-server-build` | early | checkout error |
| 7 | Apply the official build's module patches | Verifies each patch's SHA-256, then applies it to its module | early | "checksum ... differs from the release's ...", "does not apply to ...", "is listed but ... was not checked out." |
| 8 | AI chat for bots | mod-ollama-chat at the pinned commit | early | checkout error |
| 9 | **Apply our patch scripts** | Runs every `patches/*.ps1` in name order from the workspace root. Prints `== NN-name.ps1` before each | early | "Core changed: ... was not found exactly once in ...", "CoA changed: ...", "SQUID changed: ...", "SQUID's bots changed: ...", "mod-ollama-chat changed: ...", "A racial patch did not run before this one" (full list of anchor texts: `wildcard-patch-authoring`), then "`<script>` failed." |
| 10 | Place the modules where the core expects them | Copies the CoA bots and Content Scaling modules into `core/modules` | early | "copying ... failed (N)" |
| 11 | Cache Boost and MySQL | Restores two folders | early | a miss is not a failure |
| 12 | Install Boost 1.87 and the MySQL 8.4 client | Downloads on a cache miss, finds OpenSSL on the runner | early | "Boost download attempt N failed", "got an HTML page instead of the installer", "MySQL download looks wrong.", "No OpenSSL development install found on the runner." |
| 13 | MSVC environment | Sets up the Microsoft C++ compiler for x64 | early | action error |
| 14 | Configure | CMake generates the Ninja build files | early | "CMake configure failed." |
| 15 | **Build worldserver** | `cmake --build build --target worldserver -j 4`. Nearly all of the 3½ hours | middle to late | "Build failed." Above it: `error C....` from the compiler, `LNK....` from the linker, or `ninja: fatal:` |
| 16 | Check it starts and reports its revision | `worldserver.exe --version` | late | "worldserver --version exited with N" |
| 17 | Package for the VM | Builds the zip and `BUILD-INFO.txt` | late | copy errors |
| 18 | Publish as a release | `gh release create` | late | "Publishing the release failed." |

Three things that table implies:

- Steps 4, 7 and 9 stop at the first problem. One run reports one broken patch. If three
  anchors moved, that is three runs unless you check them all beforehand.
- The compiler also stops at the first failing file (Ninja's default). One run, one compile
  error.
- Step 16 is the only test of the finished program, and it only proves the program loads.
  Build 57 passed it and then stopped while starting the world on the VM. Start-up failures
  appear after the build, at install time.
