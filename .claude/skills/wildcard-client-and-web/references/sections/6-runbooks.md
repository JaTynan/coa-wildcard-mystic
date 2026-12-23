## 6. Runbooks
<!-- checked: 2026-12-04 427c234 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Commands marked (VM) run in PowerShell on the VM. They were written from the scripts and **not executed on
2026-11-22**. Commands marked (repo) were run in a checkout that day.

### 6.1 Check the repo before any PR in this area (repo)

```
python3 .claude/skills/wildcard-client-and-web/scripts/check_client_web.py
```

It checks: both launcher version lines are readable by the publisher, `launcher-settings.json` keys, the realm
agrees across launchers and `server-settings.txt`, Python files compile, site pages match the menu, each `.toc`
lists files that exist, third-party pins are full commits, `150-custom-spells.sql` matches its generator, and no
client data, secrets file or token pattern is tracked. Result on 2026-11-22: 13 ok, 4 warnings (three committed
`__pycache__` files, and the share link in a public file), 0 failures. Both causes are gone since (PR #242 and
the `__pycache__` removal). It cannot parse PowerShell.

### 6.2 Publish the site now (VM)

Publishing happens by itself after every patch-night start. Doing it by hand rewrites the live download site that
every friend's launcher reads: **classify with wildcard-change-control first; [James] runs it or says go** (it is
part of what patch night does: hard stop 5). By hand (reads files, writes only `F:\wildcard-site`):

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Games\CoA Server\patch-night\launcher\Publish-WildcardSite.ps1"
```

(`Publish-WildcardSite.cmd` in the same folder does the same for a double-click, and ends with `pause`, so do not
call it from an unattended session.)

Expect one line: `Published <N> client files (<X> GB), launcher version <V>, <C> change(s) in the last 7 days, to
F:\wildcard-site.` The first run hashes the whole client (about 43 GB); later runs only re-read changed files. It
publishes the copy of `launcher\` already on the VM, which is whatever the last patch-night run downloaded. Verify
from any PC: `https://wildcard.jtlab.cc/launcher.json` shows the expected versions, and the Server page's "Client"
row shows today's date.

### 6.3 Ship a launcher update

Changes what runs on every friend's PC: **classify with wildcard-change-control first; James merges.**

1. Edit `launcher/WildcardLauncher.ps1` (Windows) or `.py` (Linux).
2. Raise the version by one, keeping the line exactly `$LauncherVersion = N` / `LAUNCHER_VERSION = N` at the start
   of a line. Without a higher number, installed launchers never fetch the new file.
3. Run 6.1. For the `.ps1`, also parse it on a Windows machine (patch night does NOT parse-check launcher files):
   ```
   $t = $null; $e = $null
   [void][System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path .\launcher\WildcardLauncher.ps1).Path, [ref]$t, [ref]$e); $e
   ```
   Empty output means it reads cleanly (the same test as `ParsesCleanly` in `PatchNight.ps1`). Then run it once from a test folder that has a `CoAClient`.
4. Merge. The next patch-night run copies it to the VM and the publish after the start puts it on the site.
5. Each friend's launcher replaces itself at its next start (Windows: only the `.ps1`; `Start Wildcard.cmd` and
   `launcher-site.txt` never self-update, so a change there needs friends to download the zip again).

Self-update is real and verified in code (`Update-Self`, `update_self`). Its danger: a published launcher that
does not run cannot update itself again; every friend would have to download the zip by hand.

### 6.4 Add a page to the site

Changes the public site: **classify with wildcard-change-control first; James merges.**

1. Create `launcher/site/<name>.html` with `<body data-page="<id>">`, `<link rel="stylesheet" href="style.css">`
   and `<script src="site.js"></script>` (copy `changes.html`, the smallest page).
2. Add `["<id>", "<name>.html", "<Menu text>"]` to `NAV` in `launcher/site/site.js`, inside the menu it belongs to
   (Server info, Wiki or Tools). Lists of abilities, enchants, races or pets go in the wiki, not on a new page.
3. Only for a page a newcomer needs before signing up: add the link to the sign-up page's own, shorter menu (the `<nav class="top">` line in `PAGE` in
   `signup/WildcardSignup.py`), which does not use `site.js`. **This file is hard stop 4** (it reads the secrets
   file and holds the account-creation and relay code): the PR is HIGH whatever its size, and waits for James.
4. Put server-provided text on the page with `el(...)` / `textContent`, never `innerHTML`.
5. Run 6.1 (it checks steps 1-3). The publisher copies the whole `site` folder, so nothing else needs listing.
6. If the page needs new data from the server, that is a change to the sign-up service: section 1 applies.

### 6.5 Rotate the invite code **[James]** (hard stop 4)

On the VM, edit `inviteCodes` in `C:\Games\CoA Server\patch-night\signup-settings.json` and save. It applies at
the next request with no restart; old codes stop working at once. Several codes may be listed. A value starting
with `CHANGE` closes sign-up ("Sign-up is not open yet"). An agent must not open this file; ask James. Confirm
from outside: the sign-up page still loads, and `signup.log` shows the next `Created account` or
`Refused ...: That invite code is not right.` line.

### 6.6 Diagnose "a friend cannot connect"

The website and the game use different roads (tunnel versus port forwards), so one can work while the other fails.

| What the friend sees | Most likely | Check |
|---|---|---|
| Between 3:30 and about 4:10 am Sydney (30-minute countdown, then the restart) | the restart | wait; the site's status pill says Restarting or Offline |
| Launcher: `Game server: not answering (wow.jtlab.cc)` and the site says Online | the road from outside to port 3724: DNS for `wow.jtlab.cc`, the gateway's forward, or the friend's own firewall | from outside the home network: `Test-NetConnection wow.jtlab.cc -Port 3724` and `-Port 8085`. Fixing it is hard stop 3: **[James]** |
| Launcher: not answering, and the site says Offline or Restarting | the server is down | wildcard-run-and-operate |
| Launcher says online, login works, the realm shows, then stuck on connecting to the realm | the realm list holds the wrong address (the home address or 127.0.0.1) or port 8085 is not forwarded | the status board's "Realm" rows (minimised `Wildcard server status` window on the VM), or `patch-night.log`: `Realm list points friends at wow.jtlab.cc again, from server-settings (realm ...)` |
| "Unable to connect" straight from the login screen, launcher not used | an old `realmlist.wtf` | start the game through the launcher (it rewrites the address every time) |
| Wrong password or unknown account | account problem | **[James]** (hard stop 1) |
| Linux/Steam: endless loading screen, then a disconnect | the client's `DivxTac.dll` under Proton | re-run `python3 WildcardLauncher.py --add-to-steam` with Steam closed (sets the override) |
| Linux/Steam: Play does nothing | launcher older than 6 | run `python3 WildcardLauncher.py` once so it updates itself |

Why the realm list goes wrong: every start through the manager resets it to `127.0.0.1`, and the manager then
writes back its own "Play with friends" address. Patch night's `RestoreRealmAddress` writes the address from
`server-settings.txt` (`wow.jtlab.cc`, plus the VM's LAN address and mask as the home address: the `realmlist | local` line) after each of ITS
starts. So a server started with the manager's own Start button may hold a different address: start it with
`patch-night\Start-Server.cmd` instead. Do not fix the realm list by hand with SQL (hard stop 3).

Read-only look at the realm list (VM; never print `admin-client.ini`):

```
& 'C:\Games\CoA Server\mysql\bin\mysql.exe' "--defaults-file=C:\Games\CoA Server\mysql\admin-client.ini" -e "SELECT id, name, address, localAddress, localSubnetMask, port, flag FROM acore_auth.realmlist;"
```

### 6.7 Diagnose "the launcher is stuck"

Ask for `launcher.log` (Windows: the Log button). Read the last run, from the line `---- launcher <N> started in`.

| Log or window text | Meaning | Action |
|---|---|---|
| `The first install needs about ... free` | less than about 91.5 GB free | friend frees space or moves the folder |
| `Downloading the game ...` for hours | 43 GB from the seedbox; resumable | wait; closing and restarting carries on (`Resuming ... at`) |
| `Unpacking the game failed (tar exit code N)` | damaged archive | delete `CoAClient.tar`, start again |
| `Checking your game files` crawling through GB | modified times did not match, so files are being hashed | wait once; if it happens every start, compare with the 8 Nov date bug (`4168ff5`) |
| `... does not have that file (HTTP 404); tell James` | the manifest lists a file IIS will not serve, or the file left the VM after publishing | republish (6.2); if it persists, the file name needs excluding like `web.config` (`c3b4125`) |
| `James's site is down right now (HTTP 5xx)` / `cannot find wildcard.jtlab.cc` | IIS, the tunnel or DNS | (VM) `Get-Website -Name Wildcard`; tunnel and DNS are **[James]** |
| `the secure connection ... failed (check the PC's date and time)` | the friend's clock | friend fixes the clock |
| `N file(s) could not be downloaded` | some files failed; Play still works | start the launcher again; if the same file fails, 404 row above |
| window never appears after `Updating the launcher to version N` | the published launcher is broken | **[James]**: fix, republish; friends re-download the zip |
| Log launcher number below 5 on Windows | very old copy | download the zip again |

Full failure history with commits: `references/failure-history.md`.

### 6.8 Diagnose "sign-up fails"

| Page says | Cause | Check or action |
|---|---|---|
| page does not load at all | task stopped, window closed, tunnel | (VM) `Get-ScheduledTask -TaskName 'Wildcard Sign-up' \| Select State`; restart with `Start-ScheduledTask -TaskName 'Wildcard Sign-up'` (restarting is safe; it changes no data) |
| `Sign-up is not open yet. Ask James.` | settings file incomplete, unreadable, or an invite code starting with `CHANGE` | **[James]** |
| `The human check did not pass` | Turnstile failed or its key is wrong | `signup.log`: `Turnstile check failed to run` means the VM could not reach Cloudflare; otherwise **[James]** checks the keys |
| `That invite code is not right.` | wrong code (case does not matter) | **[James]** confirms the code |
| `Too many failed attempts from your connection today` | 10 failures from that address in 24 h | wait, or **[James]** |
| `The account limit for today has been reached` | 3 per address or 20 in total in 24 h | wait, or **[James]** raises the limit |
| `That account name is taken.` | it exists | pick another |
| `The server is restarting. Try again in a few minutes.` / `The server did not answer.` | the manager's account command could not run (server down or starting) | wildcard-run-and-operate; `signup.log` line `create-account-once failed for ...` |
| `Something went wrong creating the account. Ask James.` | the manager command failed | `signup.log` has the last line of its error; **[James]** |

`signup.log` records every refusal with its reason and address, and never passwords. The limits state is
`signup-state.json` beside it; do not edit it.

### 6.9 Ship an addon change / rebuild the client patch

Addon: `references/addons.md` ("How an addon change reaches players", "Testing an addon change").
Client patch: `references/client-patch.md` ("How the patch reaches friends", "Test checklist").
Both change what players' clients do: **classify with wildcard-change-control first; James merges.**
