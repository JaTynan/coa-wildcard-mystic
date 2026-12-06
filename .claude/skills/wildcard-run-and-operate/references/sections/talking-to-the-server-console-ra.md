## Talking to the server console (RA)
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


`PatchNight.ps1` never opens a network connection to the console itself. It runs the manager's own launcher:

```
Runtime\python\python.exe -B patch-night\launcher_bridge.py Scripts\manage.py <verb>
```

with the working folder `C:\Games\CoA Server` and any input on standard input (`Launcher`, `PatchNight.ps1:117`).
`launcher_bridge.py` is copied from CF-Server-Manager (AGPL-3.0) with one Wildcard addition: after the launcher
prepares the configs, it points `worldserver.conf` back at `acore_world_wildcard` and `acore_characters_wildcard`
when Wildcard is the active realm (commit `d5412a9`, after the 19 Nov start on the wrong realm's characters).

| Verb the scripts use | Used by | Effect |
|---|---|---|
| `ra-once` | `Ra` | Sends the one console command read from standard input and prints the reply. |
| `start-mysql` | `StartAndCheck` | Starts the database only. |
| `start-all` | `StartAndCheck`, rebuild | Starts database, auth and world. The bridge allows the world 25 minutes to load. |
| `stop-all` | `StopServer` | Stops everything. If the console is unreachable, the bridge ends the world process only after checking it is this server's own. |

Console commands the script sends:

| Command | Where | Read-only |
|---|---|---|
| `server info` | Before the countdown, to read `Connected players: N` | Yes |
| `announce Nightly restart: ...` | Countdown and call-off | No, players see it |
| `server shutdown 1s 0` | `StopWorld` | No |
| `character erase <guid>` | Rebuild bots only | No, deletes a character |

Safe read-only check by hand (written from the `Ra` function, not executed on the VM on 2026-11-22):

```powershell
Set-Location 'C:\Games\CoA Server'
'server info' | & '.\Runtime\python\python.exe' -B '.\patch-night\launcher_bridge.py' '.\Scripts\manage.py' ra-once
```

`server info` is the only console command this repository proves safe. Other console and GM commands are hard stop 1
territory. See `azerothcore-coa-reference` for the command set.

Read-only SQL uses the same client the script uses (`Sql`, `PatchNight.ps1:344`). Only run `SELECT`:

```powershell
'SELECT id, name, address FROM acore_auth.realmlist;' |
  & 'C:\Games\CoA Server\mysql\bin\mysql.exe' '--defaults-file=C:\Games\CoA Server\mysql\admin-client.ini' --batch
```
