## 2. The map
<!-- checked: 2026-12-04 427c234 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


```
                       GitHub (public repo, main)
                          |  every patch-night run downloads main.zip (FetchRepo)
                          v
 VM  C:\Games\CoA Server\patch-night\   launcher\  signup\  enchants\  (+ secrets and logs, never in Git)
      |                         |
      | copies addon\* into     | after the world is up: Publish-WildcardSite.ps1
      v                         v
  F:\CoAClient  ------------> F:\wildcard-site   manifest.json, launcher.json, changelog.json, pages, launchers
  (master client, by hand:      |
   Data\patch-ZZW.MPQ)          |  IIS site "Wildcard", port 8088  (/ = site, /client/ = F:\CoAClient)
                                v
                     Cloudflare tunnel -> https://wildcard.jtlab.cc  -----> friend's launcher and browser
  "Wildcard Sign-up" task, port 8089 (sign-up, /api/status, /api/pets, bug-report relay)
                     Cloudflare tunnel -> https://join.jtlab.cc      -----> friend's browser, site pages
  Seedbox share link (CoAClient.tar, about 43 GB; link kept in launcher-local.json on the VM) -> first install only

  Game traffic (NOT the tunnel): friend -> wow.jtlab.cc (Cloudflare, DNS only) -> home gateway forwards
  TCP 3724 (login) and 8085 (world) -> the VM's LAN address.   At home: straight to that LAN address
  (the `realmlist | local` line in `server-settings.txt`).
```

| # | Component | Repo files | Runs on the VM as | Config | Log |
|---|---|---|---|---|---|
| 1 | Windows launcher (v5) | `launcher/WildcardLauncher.ps1`, `Start Wildcard.cmd` | - (friend's PC) | `launcher-site.txt` beside it | `launcher.log` beside it |
| 2 | Linux launcher (v6) | `launcher/WildcardLauncher.py` | - (friend's PC) | `launcher-linux.json` | `launcher.log` |
| 3 | Download site | `launcher/site/*`, `Setup-WildcardSite.ps1` | IIS website `Wildcard`, port 8088; firewall rule `Wildcard site` | IIS | IIS's own |
| 4 | Publisher | `launcher/Publish-WildcardSite.ps1`, `launcher-settings.json` | called by patch night after every good start; by hand `Publish-WildcardSite.cmd` | `launcher-settings.json` (public; `clientArchiveUrl` left empty) and `launcher-local.json` on the VM (the archive link, gitignored, PR #242) | one line in `patch-night.log` |
| 5 | Sign-up + status + pets + relay | `signup/*.py`, `Register-WildcardSignup.ps1` | scheduled task `Wildcard Sign-up` (at log-on), port 8089; firewall rule `Wildcard sign-up` | `signup-settings.json` (SECRET, gitignored) | `signup.log` |
| 6 | Addons | `addon/*`, `addon/third-party-addons.txt` | copied by patch night into `F:\CoAClient\Interface\AddOns` | the `.toc` files | `patch-night.log` |
| 7 | Client patch | `client-patch/*.py` | built by hand, copied by hand to `F:\CoAClient\Data\patch-ZZW.MPQ` | Python data in the builders | none |
| 8 | Realm address | `server-settings/server-settings.txt` lines 401-404 | `RestoreRealmAddress` after every patch-night start | the two `realmlist \|` lines | `patch-night.log` |

Read `references/components.md` when you need the step-by-step of any component: every launcher step and option,
the manifest and `launcher.json` formats, the IIS and task settings, every route of the sign-up service, every
field of the status API and the VM folder map.
