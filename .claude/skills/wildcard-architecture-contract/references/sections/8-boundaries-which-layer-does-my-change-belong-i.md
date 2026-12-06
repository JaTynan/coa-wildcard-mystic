## 8. Boundaries: which layer does my change belong in?
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Pick the first row that fits. Lower rows cost more: a setting is live tomorrow and undone tomorrow; a patch needs the
evening build (about 3½ hours) and the next 3:30 am patch night, and a mistake costs another build to undo. **Whatever the row: classify with `wildcard-change-control` first; James
merges.** "Next restart" below means the daily 3:30 am patch night (times: `wildcard-run-and-operate`).

| I want to... | It is a... | Lives in | Live when | How-to |
|---|---|---|---|---|
| Change a number or switch the server already reads (rates, bot counts, a feature flag) | Setting | `server-settings/server-settings.txt` | Next restart | `wildcard-settings-and-flags` |
| Fix an enchant, proc, linked spell or teach rule using data the server already understands | SQL | `sql/enchants/NNN-*.sql`, with ownership markers | Next restart | `ascension-restoration` |
| Change world data that is not an enchant (a vendor, a loot rate, an item flag) | SQL "ride-along" | `sql/enchants/1NN-*.sql`; say in the header that the reset does not undo it (V3) | Next restart | `ascension-restoration` for file conventions; `azerothcore-coa-reference` for the tables |
| Make the server do something no data can express (a new rule, hook, command, bot behaviour) | Patch | `patches/NN-name.ps1`, plus a `CHANGES.md` row, plus a setting to turn it off where practical | Evening build, then the next 3:30 am patch night | `wildcard-patch-authoring`, then `wildcard-build-and-env` |
| Change what the client *shows* or *allows* using its Lua interface (a tab, a tooltip, a window) | Addon | `addon/Wildcard*/` | Next restart, then each friend's next launcher run | `wildcard-client-and-web` |
| Add someone else's addon for everyone | Pinned line | `addon/third-party-addons.txt` (full commit hash; never copy the code) | As above | `wildcard-client-and-web` |
| Make the client know a spell, icon, name or cooldown it lacks | Client patch | `client-patch/*.py`; output built and copied by hand, never committed | When someone rebuilds and copies it, then the next start and launcher run | `wildcard-client-and-web` |
| Add a spell of our own that both sides must know | Client patch **and** SQL | `client-patch/custom_spells.py` generates `sql/enchants/150-custom-spells.sql` | Both of the above | `wildcard-client-and-web`, `ascension-restoration` |
| Change how the server is updated, started, checked or rolled back | Script (hard stop) | `patch-night/`, `vm/`, `.github/workflows/` | Next run (it updates itself) | `wildcard-run-and-operate`; `wildcard-change-control` first |
| Change the website, the launcher, sign-up or the status page | Script / page | `launcher/`, `signup/` (`signup/` is hard stop 4, it reads the secrets file, and often 1: HIGH) | Next restart (launcher: raise its version) | `wildcard-client-and-web`; `wildcard-change-control` first |
| Change something on the VM that is not in any of the above (a firewall rule, a scheduled task, IIS) | One-time setup script | `launcher/Setup-WildcardSite.ps1`, `signup/Register-WildcardSignup.ps1`, `patch-night/Register-PatchNight.ps1` | When James runs it | `wildcard-run-and-operate` |

Rules of thumb that follow from the contract:

- **Never fix it on the VM by hand.** A hand edit to a config is overwritten at the next start if the list sets it,
  and silently kept if it does not; either way the repo no longer describes the server (D1).
- **Prefer the cheapest layer that is a real fix.** James prefers permanent code fixes over database stopgaps for
  enchants, so "cheapest" does not mean "SQL at any price"; it means do not write C++ for what a setting already does.
- **Proposed practice (not yet adopted by James):** a change that spans layers ships in dependency order: SQL and
  settings that the old build ignores first, the patch second, the client side last; state the order in the PR.
  Purpose: no half-live fix. Motivating case: SQL that binds a `spell_wcme_*` script goes live a restart before the
  build that contains the script, and the enchant does nothing in between (`017` header; `ascension-restoration`).
- **New code gets a setting to turn it off where practical, and a `CHANGES.md` row** (`CHANGES.md`, "How changes are
  made"). The setting goes in `server-settings.txt` with a comment naming the build it needs (I4).
- `check_contract.py` is the authority for the architecture invariants only; the full pre-merge check set, and
  which script is the authority for which check, is in `wildcard-validation-and-qa`.
- **Proposed practice (not yet adopted by James):** run the static check before opening any PR that touches
  `patches/`, `sql/` or `server-settings/`. Purpose: catch contract breaks in seconds instead of at 4 am. Motivating
  incidents: V2 and V8 sat unnoticed; a settings file once grew from 240 KB to 22 MB over 16 writes before a check
  existed (`Apply-ServerSettings.ps1:82-86`).
