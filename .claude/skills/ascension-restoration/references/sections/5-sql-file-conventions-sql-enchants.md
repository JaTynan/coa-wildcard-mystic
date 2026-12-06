## 5. SQL file conventions (`sql/enchants/`)
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Numbering, as the 64 files stand on 2026-11-22 (no written rule; this is the observed pattern):

| Range | What it is for |
|---|---|
| `000-reset.sql` | Runs first. Creates our tables, removes every row we own. |
| `001`-`013` | First wave, one file per recipe batch (010 was retired on 2 Nov). |
| `014`-`019` | Proc repairs (used-up buffs, runaway procs, dead triggers), bindings for scripted enchants, tooltip review. |
| `020`-`046` | Legendary batches. |
| `047`-`053` | Epic batches. |
| `054` | Base spells that reviewed enchants depend on. **Next free enchant number: 055.** |
| `090`, `095` | Not enchants: MySQL settings (`SET PERSIST`). They change the whole database server; the reset does not undo them. |
| `100`-`130`, `160`, `161` | Not enchants: world data riders (rune rates, caches, battleground rows, a currency row, a vendor). Their headers say what they are. The reset does not undo them (item 3 below). |
| `140` | Talent fixes (pairs with `patches/55-talent-fixes.ps1`). |
| `150` | **Generated** by `client-patch/custom_spells.py`. Never edit by hand; change the generator and regenerate. |

The contract:

1. **Marker and ownership.** A row we add to `spell_linked_spell` has a `comment` starting `WCME:`. A row we add to
   `spell_dbc`, `spell_proc` or `coa_mystic_enchant_aura_link` is registered in
   `wcme_owned (tbl, id)` with `tbl` = `spell_dbc`, `spell_proc` or `aura_link`. Our own tables are named `wcme_*`.
2. **`000-reset.sql` every start.** It deletes `WCME:` links, every owned row, every `spell_wcme_%` script binding,
   empties `wcme_enchant_teach`, `wcme_enchant_override`, `wcme_proc_target_cooldown`, `wcme_enchant_action`,
   `wcme_spellaffect_dbc`, and finally empties `wcme_owned`. The files after it put back exactly what the
   repository holds. So: delete a file and its fix is gone at the next start.
3. **Limits of that promise: the files the reset cannot undo.** This list is the one home for the whole skill
   library (verified by reading all 64 files on 2026-11-22; detail per file in
   [references/reset-limits.md](../reset-limits.md), read it before deleting or reverting any of these):
   - **(a) Outside the reset's tables (8 files):** `090`, `095` (MySQL `SET PERSIST`, server-wide), `100`, `110`,
     `120`, `130`, `160`, `161`. Deleting the file leaves its change in place.
   - **(b) Core rows changed in place (2 files):** `026` (ORs a bit into the core's `spell_proc` row -44445) and
     `221` (five columns of core rows: Flash Heal and Serpent Sting coefficients in `spell_bonus_data`, Shadow
     Trance's family mask, and the proc flags of Nightfall -18094 and its Reborn copy -1118094). Their core values
     are in `enchants/core-proc-row-replacements.csv`; removing 221 needs a revert file setting them back.
   - **(c) Core rows removed, or replaced by a row we own, so deleting the file does not bring the stock row
     back:** `027` (deletes the core's script binding `aura_wildcard_nether_portal`; also owns 1181360), `140`
     (owns the stock Backdraft row -47258), the replaced core `spell_proc` rows in `005` (55441), `018`
     (1570700), `020` (1181400), and `218` (core `spell_proc` -44404 and 53651, Black Arrow's `spell_bonus_data`).
   - **Not on the list:** `013` (its `UPDATE spell_proc` hits row 282881, which `007` inserts and owns).
   To undo one of these, write the reverse statement in a new file. One-off copies of the original tables are
   kept as `wcme_backup_spell_linked_spell` and `wcme_backup_spell_proc`. Prefer inserts you own; where a core row
   must change, say so in the file header.
4. **Idempotent.** Every file must give the same database when run twice. Patterns that achieve it: register in
   `wcme_owned` then `DELETE ... WHERE id IN (...)` then `INSERT`; `INSERT IGNORE`; `REPLACE INTO` for a core row
   restored as shipped; "Safe to run again" stated in the header of non-enchant files.
5. **A later file wins.** When a later file takes over an enchant, it deletes the earlier file's rows for it
   (`DELETE FROM wcme_enchant_action WHERE enchant_spell = ...`) or, better, the earlier file is edited.

How the files reach the database (`patch-night/PatchNight.ps1`, functions `FetchRepo` and `ApplyEnchantFixes`):

- Every run (the daily 3:30 am patch night, a by-hand run, `Start-Server.cmd`) downloads the **`main` branch** as a zip
  and copies `sql/enchants/*.sql` to `patch-night\enchants`. An unmerged branch is never applied.
- After MySQL is up and before the world server starts, each file is piped, in name order, to `mysql.exe` against
  the world database named in `worldserver.conf` (`WorldDatabaseInfo`), using `mysql\admin-client.ini`.
- Log lines in `patch-night\patch-night.log`: `Applied enchant fix <file> to <db>.` or
  `Enchant fix <file> failed: <error>` at level WARN.
- **A failed file does not stop the start.** MySQL stops that file at its first error (the rest of the file is not
  run), patch night logs the WARN and goes on to the next file, and the server comes up with half a fix. Read the
  log after every restart that carries new SQL.
- Tooltip id pairs ship in the WildcardEnchants addon, which the same run copies into the VM's client folder.

**Sequencing warning.** SQL goes live at the next restart; C++ goes live only when a new build is installed (the
automatic evening build, then the next 3:30 am patch night). Times and the full table: `wildcard-run-and-operate`, "When does my merged
change go live?". A file that binds a `spell_wcme_*` script, or removes an old rule in favour of one, takes effect before the
build that contains the script: "unknown script names are only logged" (`017` header), so the enchant does nothing
in between. Say in the file header which build it needs, and tell James in the pull request.

Pre-flight before opening a pull request:

```
python3 -I .claude/skills/ascension-restoration/scripts/enchant_sql_lint.py
```

`enchant_sql_lint.py` is the **authority for reset and ownership modelling of `sql/enchants`**; the full
pre-merge check set, and which script wins for which check, is in `wildcard-validation-and-qa`. It replays all
files twice against a model of the keys we add and reports duplicate keys, inserts the reset would not clear, links without the `WCME:` marker, and statements it cannot model. Tested 2026-11-22: 64 files, 0 errors;
a deliberately broken file was caught on all four counts. It knows nothing about rows the core ships, so it does
**not** replace the scratch-database run.

Scratch-database run ("run it twice on a scratch database", `docs/enchant-restoration.md`). The repo does not
write down how; this is a *proposed procedure (not yet adopted by James; written but not executed on 2026-11-22)*:

1. Use a test server's database if there is one (the audit script expects Docker containers named `ac-database`
   and similar). On the VM, ask James first: it is the live MySQL server.
2. Create a database `wcme_scratch`. For each of `spell_dbc`, `spell_proc`, `spell_linked_spell`,
   `spell_script_names`, `coa_mystic_enchant_aura_link` and every existing `wcme_%` table:
   `CREATE TABLE wcme_scratch.t LIKE <world>.t; INSERT INTO wcme_scratch.t SELECT * FROM <world>.t;`
3. Run `000` to `054` plus your new file, in name order, with `--database=wcme_scratch`. **Leave out 090 and 095**
   (they set server-wide MySQL options) and the 100+ riders (they need tables you did not copy).
4. Record `CHECKSUM TABLE` for the copied tables. Run the same files again. Every file must exit 0 and every
   checksum must match the first run.
5. Drop `wcme_scratch`.
