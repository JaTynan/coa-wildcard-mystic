## 2. The system on one page
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


```
 UPSTREAM (not ours, pinned per manager release)        GITHUB: JaTynan/coa-wildcard-mystic (PUBLIC)
 Corfirean: core, CoA bots, content scaling,            main branch = what the VM runs tonight
            coa-server-build (module patches)                |                     |
 Zyth45:    mod-playerbots (SQUID), mod-dungeon-clear        | patches/            | everything else
 DustinHendrickson: mod-ollama-chat (pinned by us)           v                     |
        \____________________________________    Actions: "Build patched worldserver"
                                             \-> (windows-latest, ~3.5 h, daily when patches/ changed, or by hand)
                                                  resolve_release.py -> *.patch -> modules -> *.ps1
                                                  -> cmake/ninja -> worldserver.exe --version
                                                         |                         |
                                              Release wcme-<release>-build<N>      | main.zip
                                              (zip: worldserver.exe, Install.cmd)  | (downloaded whole)
                                                         |                         |
 ==================== WINDOWS 11 VM  C:\Games\CoA Server   F:\CoAClient ============================
  Scheduled tasks (run as James, only while he is signed in):
    "CoA Patch Night"      daily 3:30 am, restart 4:00 am   PatchNight.ps1 -Unattended   (installs builds)
    (one task since 23 Nov 2026; the old "CoA Nightly Restart" -NoInstall task is removed by the register script)
  PatchNight.ps1
    FetchRepo        main.zip -> settings kit, addons, pinned third-party addons, SQL, launcher+site,
                     ollama-chat files, sign-up service, and the patch-night scripts themselves
    Install-WildcardServer.ps1   (when a new build exists) swaps Core\worldserver.exe, keeps worldserver.official.exe
    Apply-ServerSettings.ps1     server-settings.txt -> Core\configs\*.conf (+ Settings\*.template)
    launcher_bridge.py           -> the manager's Scripts\manage.py: start-mysql, start-all, stop-all, ra-once
    mysql.exe                    sql/enchants/*.sql -> world DB (every start); AI chat tables -> characters DB (once)
    Publish-WildcardSite.ps1     -> F:\wildcard-site: manifest.json, launcher.json, changelog.json, pages
  MySQL:  acore_auth (accounts, realm list) | acore_world_wildcard | acore_characters_wildcard
  authserver.exe (always the manager's own)     worldserver.exe (ours) --HTTP--> Ollama on another machine
  IIS :8088  site at /, F:\CoAClient at /client/          WildcardSignup.py :8089 (task "Wildcard Sign-up"):
                                                           join page, /api/status, /api/pets, bug report relay
 =====================================|=============================================================
                   Cloudflare tunnel: wildcard.jtlab.cc (site), join.jtlab.cc (sign-up)
                                      v
  FRIENDS' PCs:  WildcardLauncher.ps1 (Windows) / .py (Linux) -> syncs client folder from manifest.json,
                 sets the realm address -> game client -> login server -> Wildcard realm (+ ~750 bots)
```

Component list with the file that defines each one:

| Component | Where it is defined | Ours? |
|---|---|---|
| Build | `.github/workflows/build-worldserver.yml`, `scripts/resolve_release.py` | Ours |
| Code patches | `patches/*.patch` (5), `patches/NN-name.ps1` (56) | Ours |
| Installer and restore | `vm/Install-WildcardServer.ps1`, `vm/Install.cmd`, `vm/Restore-Official.cmd` | Ours |
| Patch night | `patch-night/PatchNight.ps1`, `Register-PatchNight.ps1`, `Start-Server.cmd`, `Run-PatchNight-Now.cmd`, `Rebuild-WildcardBots.cmd` | Ours |
| Bridge to the manager | `patch-night/launcher_bridge.py` | The manager's file (AGPL-3.0) plus one marked Wildcard addition |
| Settings kit | `server-settings/server-settings.txt` (273 lines: 270 settings plus the `realm` and two `realmlist` lines), `Apply-ServerSettings.ps1` | Ours |
| SQL fixes | `sql/enchants/*.sql` (64 files, `000-reset.sql` first) | Ours |
| Addons | `addon/Wildcard*` (3 of ours), `addon/third-party-addons.txt` (11 pinned, code not kept here) | Mixed |
| Client patch | `client-patch/*.py` builds `patch-ZZW.MPQ` from the client's own files; the result is never committed | Builder ours, data not |
| Launcher, site, manifest | `launcher/` | Ours |
| Sign-up, status, pets, bug report relay | `signup/` | Ours |
| AI chat for bots | `ollama-chat/` (config template and tables of the pinned commit), `patches/10-mod-ollama-chat-fit.ps1` | Module not ours |
| The three databases | Auth is shared (`acore_auth`); world and characters are per realm (`acore_world_wildcard`, `acore_characters_wildcard`; the CoA realm's are `acore_world`, `acore_characters`) | The manager creates them |

Realm ids in the realm list are coa 1, wildcard 2, reborn 3 (`PatchNight.ps1:647`).
