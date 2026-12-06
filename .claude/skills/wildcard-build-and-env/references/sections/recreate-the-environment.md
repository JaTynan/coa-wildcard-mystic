## Recreate the environment
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


### (a) The GitHub side

Nothing to install. The workflow file is the whole build machine. What it needs:

- The workflow asks for `contents: write` so its own token can create the release.
- Every upstream repository it checks out is public, so it uses no secrets.
- To start a run you need write access to `JaTynan/coa-wildcard-mystic`. Agents normally do
  not have it; either way the run is James's to start or approve (rule 2).
- A fork can run the same workflow and will publish releases in the fork.

### (b) A local Windows build (roadmap item 1)

Status: **NOT BUILT YET.** `docs/roadmap.md` item 1 (added 1 Nov, commit `331bfee`) plans a
kept build folder on the Windows VM so only changed files recompile. On 2026-11-22 the
repository holds no script, document or commit that implements it. The only sources are the
roadmap paragraph and the workflow.

A recipe derived from the workflow, with the exact toolchain and the CMake flags word for word,
is in [references/local-windows-build.md](../local-windows-build.md). It is labelled
"derived from the workflow; written but not executed on 2026-11-22". Read it when James asks to
start roadmap item 1. Building on the live VM changes how the server gets its program, so
classify with `wildcard-change-control` first.

### (c) Installing a built zip on the VM

The short version, from `vm/Install-WildcardServer.ps1`. `wildcard-run-and-operate` owns the
full procedure and rollback.

1. Stop the server in the manager. The installer refuses while `worldserver` is running.
2. Extract the whole zip, double-click `Install.cmd`.
3. Start the server in the manager.

What the installer does, in order:

- Saves the live program as `Core\worldserver.official.exe`, unless the live one is already
  one of ours (it compares a hash stored in `Core\worldserver.patched.txt`).
- Reads the official program's revision with `--version` and compares it with
  `server\core-revision.txt`. On a mismatch it refuses: "This build is for core X, but the
  manager installed core Y. The manager has probably updated. Run the GitHub build again for
  the new release." `-Force` skips this. Patch night passes `-Force` only when it has worked
  out that the saved official copy is stale.
- Copies the new program in and runs `--version`. If that fails it puts the official one back:
  "The patched world server would not start here, so the official one was put back."
- Sets `CoA.MysticEnchants.AllowWildcard = 1` in `Core\configs\modules\coa.conf`.
- Copies the addon folders from the zip into `F:\CoAClient\Interface\AddOns`.

`Restore-Official.cmd` copies `worldserver.official.exe` back and removes the marker. Defaults
are `C:\Games\CoA Server` and `F:\CoAClient` (`-Server`, `-Client`).

A hand install does not write `Core\worldserver.patched-release.txt` (only patch night does,
`PatchNight.ps1:964`). Reading the code, the next patch night will therefore install the same
build again. That is harmless but explains a surprise "Installing ..." line in the log.
