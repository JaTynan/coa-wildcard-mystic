## 3. The five data flows
<!-- checked: 2026-12-04 b655cbf -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**A. Install, update, play.** A friend downloads `WildcardLauncher.zip` from the site and runs
`Start Wildcard.cmd`. The launcher (1) reads `launcher.json` from the site; (2) replaces itself if the site has a
higher launcher version; (3) on first run downloads `CoAClient.tar` from the seedbox share link (resumable; needs
about 91.5 GB free: twice the archive plus 5 GB) and unpacks it; (4) writes the realm address into
`WTF\Config.wtf` and into `realmlist.wtf` in every `Data\<locale>` folder; (5) compares every file with
`manifest.json` (size and modified time first, MD5 otherwise) and downloads the ones that differ from
`/client/`; (6) checks the login port (3724) and enables Play. If the site is unreachable, Play still works with
what is installed. Client patch and addon updates ride step 5.

**B. Sign-up.** `https://join.jtlab.cc`: account name, password, invite code, Cloudflare's human check (Turnstile).
Limits per 24 hours (defaults): 3 accounts per internet address, 20 in total, 10 failed attempts per address. The
account is created by the manager's own `create-account-once` command; the service never writes account rows
itself. This is hard stop 1 and 4 territory end to end.

**C. Status, leaderboards, pets.** Site pages call `https://join.jtlab.cc/api/status` (every 60 s; server-side
cache 30 s) and `/api/pets` (built at start, cached 6 h). Both read the live server: ports, the world console's
`server info`, config files, the databases (read only), DBC and map files.

**D. Recent changes.** The publisher asks GitHub for merged pull requests of the last 7 days and writes
`changelog.json` by day, then by area (New, Abilities and talents by class, Mystic Enchants, Items, Dungeons, World,
Bots, Interface, Website, Server, Known issues), one dot point per change (`launcher/Changelog.ps1`). Typed
`Changelog: <type>: [<class or area>] <subject> | <what changed>` lines in the PR body set the entries (templates: the
docs-and-publishing skill, `references/templates.md`); without one the title is used and its type guessed.
`launcher/changelog-notes.txt` replaces a merged PR's lines.
`Changelog: skip` hides the PR; `internal` entries are only counted.

**E. Report Bug.** The in-game window sends the report to the world server (a CoA core feature), which writes a
file into `C:\Games\CoA Server\BugReports`; a thread in the sign-up service turns each file into a public GitHub
issue labelled `player report`. Details and limits: section 7.
