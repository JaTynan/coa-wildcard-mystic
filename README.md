# Wildcard Mystic Enchants for CF-Server-Manager servers

A personal build: the world server the CF-Server-Manager installs (Conquest of Azeroth, with
SQUID's Playerbots and the CoA bots), plus one change: **Mystic Enchants work on Wildcard
realms**. Shared as-is. **Not supported, use at your own risk**, and keep backups.

## What it changes

- New option `CoA.MysticEnchants.AllowWildcard` (in `coa.conf`, default `0`). At `1`, Wildcard
  characters can use Mystic Enchants: altars, scrolls, the collection, applying and saving
  enchants. The usual rarity limits still apply (epic 3, legendary 1). The essence investment
  rules are skipped for Wildcard, since Wildcard builds come from rolls, not talent trees.
- The **WildcardEnchants** client addon (`addon/`), needed because the game client hides the
  Mystic Enchant tab and blocks its own checks for Wildcard characters. Every player needs it.

`patches/mystic-enchants-skip-missing.patch` adds `CoA.MysticEnchants.SkipMissingSpells` (default on):
enchants whose spell the server does not have are left out of scroll rolls, so every roll gives an enchant
that exists. It is **checked against the server's spells at every startup, not kept as a list**: when a
missing enchant's spell is added (Spell.dbc or the `spell_dbc` table), that enchant rolls again after the
next restart, with nothing else to update. The same patch adds `CoA.MysticEnchants.SkipDudSpells` (default on): enchants whose spell exists but
does nothing on this server (only placeholder effects, and no spell script, `spell_linked_spell`,
`coa_mystic_enchant_proc` or `coa_mystic_enchant_aura_link` row giving it behaviour) are left out too, and
come back the same way once given behaviour. Known limit: about 70 enchants that work only through
hard-coded checks in the C++ look identical and are left out as well.
Owned and collected enchants are not touched. (The
WildcardEnchants addon's EnchantData.lua lists every enchant for browsing and does not need updating
either.)

A second patch adds `Wildcard.AbilityPool` (in `wildcard.conf`): `all` (default, as the client data
defines Wildcard), `classic` (the original classes' abilities) or `coa` (the Conquest of Azeroth classes'),
for starting abilities, level rolls and rerolls alike, bots included.

Nothing else changes: the build uses the exact commits of the manager's release and the same
build settings.

## Building (GitHub Actions)

1. It runs by itself daily. To run it by hand: Actions tab → **Build patched worldserver** → **Run workflow**.
2. Enter the manager's server release, for example `server-0.261028.83` (or leave `latest`).
   The world server's log shows the core revision in its first line if you're unsure.
3. About 1.5–3 hours later the build appears under **Releases** as a zip.

If the patch no longer fits a new release, the build stops at **Apply our patches** and nothing
is published.

## Installing on the server PC

1. Stop the server in the manager.
2. Download the release zip, extract it, double-click **Install.cmd**.
3. Start the server in the manager.

The installer keeps the manager's program as `Core\worldserver.official.exe`, refuses to install
a build made for a different core than the one installed, sets the config option and copies the
addon into the client folder (`F:\CoAClient` by default). **Restore-Official.cmd** puts the
manager's own world server back.

After a manager update the official server comes back on its own. Build again for the new
release and reinstall.

## Patch night (every night)

The build runs by itself every evening on GitHub. It builds the manager's newest release when it has no build yet,
or when `patches/` changed since its newest build, so a merged patch is built the same night. On the server PC, `patch-night\Register-PatchNight.cmd` creates one scheduled
task, patch night, every night (countdown from 3:30 am, restart at 4 am), so merged fixes and settings go live the
next morning and a new build is installed the first night it exists. Until 23 November 2026 builds were only
installed on Tuesday nights. Patch night:

1. reads which release the manager has installed;
2. downloads the patched build of that release, if there is one, and the current
   `server-settings` from this repository (edit them here on GitHub and they apply on the night);
3. counts down in game chat for 30 minutes (30, 15, 10, 5 and 1 minute warnings), stops the server, installs the build if it is new,
   applies the settings and the SQL fixes, runs the gameplay tests (scheduled run only, see below), starts the server
   and checks it came up on the right build;
4. if the patched server does not come up, puts the official one back and starts that.

Results go to `patch-night\patch-night.log` and `patch-night\last-run.txt`. The manager's own
**Update** button stays manual: click it any time before patch night and the new release is
picked up. `Run-PatchNight-Now.cmd` runs it straight away, with the window open.

**Gameplay tests:** on the scheduled run, before the live world starts,
`patch-night\Run-GameplayTests.ps1` runs the scenarios in `tests/gameplay/scenarios`, and a
short check of every ability, talent and Mystic Enchant (`tests/gameplay/nightly`), in a separate test world server,
with the CoA core's own test harness: the new build, tonight's SQL, and throwaway copies of the databases
(`coa_test_*`, dropped afterwards), with bots off. The tests stop after 40 minutes or at 04:50, whichever is first,
and patch night stops everything at 45 minutes, so the live start is delayed by 45 minutes at most (no players are
expected between 3:30 and 5:30 am); the Downtime line leaves the test minutes out and names them. It never stops
the start: results are only written down, as lines in `patch-night.log`, in `gameplay-tests\latest.txt` and in
`gameplay-tests\results\<date_time>` (the newest 14 kept), and what broke or changed on the GitHub issue "Nightly ability
checks". A by-hand run and `Start-Server.cmd` skip it.

**SQUID's bots on Wildcard:** the manager switches both bot systems off on Wildcard whenever its
own Start button is used. `server-settings` turns SQUID's bots on, and `patch-night\Start-Server.cmd`
applies the settings and starts the server without that step (patch night does the same). This is
not something the manager supports; keep a backup.

`patch-night\launcher_bridge.py` comes from CF-Server-Manager (AGPL-3.0); patch night starts and
stops the server through it, the same way the manager does.

## Credits

Conquest of Azeroth (jealous-sound/azerothcore-wotlk-coa), the CF-Server-Manager builds
(Corfirean), SQUID's Playerbots (Zyth45), AzerothCore. This repository only adds the patch,
the addon and the scripts.

## Mystic Enchant fixes (SQL)

`sql/enchants/*.sql` holds fixes for broken Mystic Enchants. Patch night (and Start-Server.cmd) downloads them
and runs them, in name order, against the active realm's world database just before the world server starts.
`000-reset.sql` removes every row this repo added (marked `WCME:`) first, so the database always matches the
repo: delete a file here and its fix is gone after the next start. Results are in `patch-night.log`.

The WildcardEnchants addon (1.8) shows the twin's tooltip for enchants restored through a twin whose text
differs (`addon/WildcardEnchants/TooltipData.lua`), so what an enchant says matches what it does.

Server plan: [docs/roadmap.md](docs/roadmap.md). Enchant plan, method and progress: [docs/enchant-restoration.md](docs/enchant-restoration.md); per-enchant status:
[enchants/tracker.csv](enchants/tracker.csv).

## Branches

- `main`: everything patch night reads (SQL fixes, addon, scripts, settings) and the patches for the newest core.
- `for-083`: the build branch for the server's current core (release .83). Its patches differ from `main`'s on
  purpose. **Never merge it into `main` or `main` into it**; close any pull request between the two. It goes away
  once the server moves to a newer release.
- Any other branch is a single change with its own pull request; merging those is the normal workflow.
