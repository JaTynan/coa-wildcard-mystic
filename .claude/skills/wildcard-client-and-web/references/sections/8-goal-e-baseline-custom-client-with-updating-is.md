## 8. Goal E baseline: custom client with updating, issue submission, news synced with the website
<!-- checked: 2026-12-04 427c234 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Facts only. The forward plan lives in wildcard-frontier.

| Capability | Exists today | Missing for E |
|---|---|---|
| A launcher | Yes: Windows (PowerShell + WinForms, v5), Linux (Python terminal, v6, Steam/Proton support) | It is a script behind a `.cmd`, unsigned (Windows asks "Run anyway" the first time); no installer |
| Self-update of the launcher | Yes, both, by version number from `launcher.json` | No integrity check of the downloaded launcher beyond HTTPS; no fallback if the new one does not run; Windows updates the `.ps1` only |
| Game file updating | Yes: manifest of every client file with size, MD5 and modified time; resumable downloads; removals list | No delta or compression; a changed 1 GB archive is downloaded whole; no "repair" button, and a file damaged without its size or modified time changing is not noticed (the size-and-time shortcut) |
| First install | Yes: one 43 GB archive from a seedbox share link | Depends on one external link; a new archive is made by hand after a big client update |
| Realm address handling | Yes: rewritten at every launcher start | - |
| Server status in the launcher | Partly: one TCP check of the login port | No player count, event or restart warning in the launcher (the website has them) |
| News | Website only: `changelog.json` from merged PR titles, plus the weekly event from `/api/status` | Nothing in either launcher reads `changelog.json` or shows news; no hand-written news; only the first 100 recently updated PRs are scanned |
| Issue submission | In game only: Report Bug -> GitHub issue | No submission from the launcher or the website; no log upload (friends send `launcher.log` to James by hand); no status back to the player |
| Sign-up | Website only (`join.jtlab.cc`) | Not reachable from the launcher |
| Addon management | Automatic through the client sync | No per-player choice; removal needs the `remove` list |
| Tests | `scripts/check_client_web.py` in this skill (static) | No automated test of either launcher, the publisher or the services exists in the repository or CI |
