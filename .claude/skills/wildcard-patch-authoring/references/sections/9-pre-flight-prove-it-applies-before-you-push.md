## 9. Pre-flight: prove it applies before you push
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


`scripts/preflight.py` lays the sources out exactly as build steps 2 to 9 do (section 1), at the release's pinned
commits, and applies every `*.patch` and every script in the build's order. It compiles nothing and runs no
upstream code. It never writes to the repository: it works on a copy of `patches/` in a scratch folder.

`preflight.py` is the **authority for "the patches apply"** (the fast `*.patch`-only check is `check_patch_files.py`
in wildcard-build-and-env; the full pre-merge check set is in wildcard-validation-and-qa).

**Verified baseline, 2026-11-22:** all 5 `*.patch` and all 56 scripts apply to server-0.261119.114; the text
check finds nothing; 47 to 93 seconds on a 2-CPU Linux machine.

```bash
cd <repo>
python3 -I .claude/skills/wildcard-patch-authoring/scripts/preflight.py            # newest release
python3 -I .claude/skills/wildcard-patch-authoring/scripts/preflight.py server-0.261119.114
python3 -I .claude/skills/wildcard-patch-authoring/scripts/preflight.py latest --keep --workspace /tmp/wc
python3 -I .claude/skills/wildcard-patch-authoring/scripts/preflight.py latest --stop-after 55
python3 -I .claude/skills/wildcard-patch-authoring/scripts/preflight.py latest --fail-fast
```

| Option | Use |
|---|---|
| `--keep` (with `--workspace DIR`, outside the repository, empty) | keep the patched sources to read: your inserted code in place, and the upstream code you need for the next anchor |
| `--stop-after NN` | run scripts up to and including NN. There is no "only NN": a script cannot run without the ones before it |
| `--fail-fast` | stop at the first failing script, as the build does. Default: carry on and list every failure |
| `--no-scripts` | stop after the `*.patch` files (section 11) |
| `--patches DIR` | test a scratch copy of `patches/` instead of the repository's |
| `--json FILE` | results as JSON (outside the repository) |
| `--no-cache` / `--cache DIR` | fetched commits are kept in `~/.cache/wildcard-preflight` (about 500 MB after four releases) |

Needs `python3`, `git` and **PowerShell 7** (`pwsh`), the shell the build uses. Windows PowerShell 5.1 is refused.
Without `pwsh` on a Linux machine, no root needed (this is how it was run on 2026-11-22):

```bash
mkdir -p ~/tools/pwsh && cd ~/tools
curl -sSL -o pwsh.tar.gz https://github.com/PowerShell/PowerShell/releases/download/v7.4.6/powershell-7.4.6-linux-x64.tar.gz
tar -xzf pwsh.tar.gz -C pwsh && chmod +x pwsh/pwsh
export PREFLIGHT_PWSH=~/tools/pwsh/pwsh
```

On the Windows VM: UNVERIFIED as of 2026-11-22 (the script was written to be portable but has only been run on
Linux). Check `pwsh -v`, `python --version` and `git --version` there first.

**Reading the result.** Exit code 0 = PASS, 1 = something would fail the build, 2 = the pre-flight could not run
(that is "not tested", never a pass). Per script you get `OK name (N file(s))` or `FAIL name at file:line` and
the script's own error text, the same text the build log would show. Then the text check, then
`git diff --stat` per source tree, then a summary. Annotated real outputs, including how to tell a root failure
from a knock-on: `references/reading-preflight-output.md`. Read it the first time you see FAIL.

The **text check** is a few pattern checks on the C++ files that were touched, not a compiler. It reports:
text glued to an `#include` line and unbalanced brackets (ERROR, fails the run), mixed line endings and
Windows macro names used as identifiers (WARNING). It catches the 16 and 21 November build failures when they
are put back in a scratch copy. A `*.patch` whose `@@` count is stale is a FAIL (section 11).

**What PASS means:** every edit lands. **What it does not mean:** that the code compiles, links, starts or
behaves. Say exactly that in the PR: "Pre-flight PASS against server-0.261119.114 (5/5 patches, 57/57 scripts);
not compiled."

A real compile check without the full build is a **candidate, not built**: `g++ -fsyntax-only` on one patched
file stopped here at the first missing dependency (`boost/container/flat_map.hpp`), and it would need Boost,
MySQL and OpenSSL headers plus a CMake configure, and would still not be MSVC. Two commit messages claim a local
syntax check (273d36d, e0cc2f5) without recording how it was done.

**PRACTICE since 3 Dec 2026 (fix wave 1):** a syntax-only check that does work on the kept pre-flight workspace:
`g++ -std=gnu++20 -fsyntax-only -w -include src/common/Logging/Log.h <-I for every dir under src and deps> <file>`,
run in `core/`, leaving out `src/tools` (its mmaps `Config.h` shadows the real one) and `deps/jemalloc` (its MSVC
headers break a non-Windows compile). Plain `-std=c++20` stops in `Errors.h`. It catches typos, wrong names and
wrong signatures; it is still not MSVC, not a link and not a build. Delete the kept workspace afterwards by its
exact path (disk is tight, and other sessions may have their own `/tmp/wildcard-preflight-*` running).

**Lesson from fix wave 1 (Shockwave, Dragon Roar, Steward of Eternity):** a script that blocks a trigger-spell effect
(`SPELL_EFFECT_TRIGGER_SPELL`, `..._WITH_VALUE`) must hook `OnEffectLaunch`, and also `OnEffectLaunchTarget` when the
effect has a unit target. `Spell::EffectTriggerSpell` runs only in those two modes; when the triggered spell is an
area or cone spell (`NeedsToBeTriggeredByCaster` false) it is cast in the plain launch step, before any per-target
step, so a hit-step or launch-target-only gate never blocks anything. Load-time `SpellInfo` corrections can use a
`GlobalScript` with `GLOBALHOOK_ON_LOAD_SPELL_CUSTOM_ATTR` in patch 55, as the core's Shadow Crash does.

The loop while writing:

1. `preflight.py latest --keep --workspace /tmp/wc` once. Read the upstream code under `/tmp/wc/core`.
2. Pick the anchor; `grep -c -F '<anchor line>' /tmp/wc/core/<file>` must print 1. That workspace holds the
   sources after every existing script has run, which is what a new highest-numbered script will see.
3. Write the script. Run `preflight.py latest --stop-after NN` (your number) until it is OK, then a full run.
4. Read your code in place in a kept workspace, in its surroundings: indentation, scope, the line before and
   after. Then the checklists of section 8.
