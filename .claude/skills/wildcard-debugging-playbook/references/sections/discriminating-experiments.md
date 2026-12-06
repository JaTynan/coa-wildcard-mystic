## Discriminating experiments
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Each one splits two explanations with a single check. Read-only checks come first. Where an experiment changes the
live server it says so: **classify with wildcard-change-control first**, and James decides.

### 1. Is it our patch, or CoA's own core?

- Read-only first: does any file under `patches/` touch the code involved?
  `grep -rln '<function or file name>' patches/` and the matching row in `CHANGES.md`. If nothing of ours touches it,
  it is CoA's (or SQUID's) and belongs in a report to them (wildcard-docs-and-publishing).
- Read-only second: most of our changes have a switch. Find the setting in `server-settings/server-settings.txt`
  and see whether the symptom is described in its comment.
- Live experiment (changes the server; rollback is a hard stop, James only): turn the patch's setting off for one
  restart, or put the official program back with `Restore-Official.cmd` (it refuses while the world server runs).
  **Before Restore-Official**, compare the saved copy's core with the auth server's: after a manager update the saved
  `worldserver.official.exe` can be from an older core (row P2), and an old program on new databases is a new fault.
  Remember what the official server lacks: no Mystic Enchants on Wildcard, and every setting our patches read is ignored.

### 2. Is it a setting, or the build?

Three facts decide it, all read-only:

1. `server-settings\settings-report.txt`: is the setting "unknown" or a "Bad value"? Then the server never used it.
2. The comment above the setting in `server-settings.txt`: which build does it need?
3. `Core\worldserver.patched-release.txt`: is that build installed?

Known name, good value, build installed, and still wrong: it is the code (or the value was reset; row C2).
Setting absent from `origin/main`: it was never merged (row C3).

### 3. Is the fix actually live?

Do not confuse "merged" with "live". When each layer goes live has one home: `wildcard-run-and-operate`, "When
does my merged change go live?". In short: settings, SQL, addons and scripts at the next restart; C++ only after a
build that contains it is installed; the client patch only when rebuilt and copied by hand. How to **prove** it:

| Kind of change | Proof that it is live |
|---|---|
| Settings, `sql/enchants/*.sql`, addons, patch-night scripts, site | `patch-night.log` after the merge time: "Downloaded the current server-settings", "Applied enchant fix NNN" |
| C++ (`patches/`) | The release notes of the installed tag contain "This repository: OWNER/REPO SHA". Then: `git merge-base --is-ancestor <fix-commit> <SHA> && echo in-build` (or `which_build.py` in `wildcard-build-and-env`) |
| Client patch (`patch-ZZW.MPQ`) | File date in the client's `Data` folder |

Since PR #241 the evening build picks up a merged C++ patch by itself (row B9), and the next 3:30 am patch night
installs it. A patch merged after the evening run started, or a failed build, means a day's wait. A by-hand rebuild
is James's call (`wildcard-build-and-env`, rule 2).

### 4. Is it the server, or the client (addon, client patch)?

- The server's truth for an aura is `.list auras` on the character. The tooltip is the client's opinion, possibly
  rewritten by the WildcardEnchants addon (rows A1, A2).
- Disable the suspect addon on **your own** client and reload. Fault gone: addon. Fault stays: server or client data.
- For a client crash, take `patch-ZZW.MPQ` out of the `Data` folder of a **test** client, not of `F:\CoAClient` on
  the VM: friends' launchers sync from that folder.
- Some rules are decided inside the client and the server cannot overrule them (row X2: the rune count).

### 5. Is it data (SQL), or code?

- Did the file run? Search the last start in `patch-night.log` for "Applied enchant fix NNN" or "failed:".
- Is the row there? A read-only `SELECT` with the same client and credentials file patch night uses
  (`PatchNight.ps1`, function `Sql`). **SELECT only**: it is an admin login.

```powershell
'SELECT * FROM acore_world_wildcard.spell_proc WHERE SpellId = 12345;' |
  & 'C:\Games\CoA Server\mysql\bin\mysql.exe' '--defaults-file=C:\Games\CoA Server\mysql\admin-client.ini' --batch
```

- Row present and behaviour still wrong: the code path does not read it (rows E6, E8) or a patched build is needed.

### 6. Bots only, or players too?

Reproduce with a real player character. Code written for players also runs for about 750 bots, and bots do things
players never do (answer commands in channels, revive themselves at a spirit guide): rows S2, X4, R2, R3.

### 7. Did a core update cause it, or did we?

Line 1 of `Server.log` gives the running core. Compare the date the symptom began with the manager release dates
(the release number in a tag such as `wcme-server-0.261119.114-build70` appears to carry the date, 26-11-19) and with
`git log origin/main --first-parent --merges --since=<date>`. A manager update can also silently reset settings
(row C2), change how the server is started (row S3) or add a module that clashes (row S1).

### 8. Will this patch script still fit, before spending a build on it?

Do not find out in the build. Apply the script to the pinned sources locally first: wildcard-patch-authoring holds
the pre-flight. Row B6 shows why the pre-flight must run the script's own text unchanged.
