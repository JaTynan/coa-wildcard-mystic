## 10. Enchant tooling
<!-- checked: 2026-11-24 d6cbd6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


These measure the Mystic Enchant data, not server speed. Home for using their output: `ascension-restoration`.

**Both DBC tools need the game client's data files, which are NOT in this repository and must never be added**
(public repo, no client data): a folder holding `Spell.dbc` (about 209 MB) and `MysticEnchant.dbc`, as extracted
for a server (the tools' own example path is `~/coa-test/env/dist/data/dbc`). Where that folder is on the VM was
not checked on 2026-11-22: search the server folder for `Spell.dbc`.

| Tool | Command (arguments are positional; there is no `--help`, running without arguments prints the usage text) | Reads | Writes |
|---|---|---|---|
| `enchants/enchant_audit.py` | `python enchant_audit.py <dbc folder> [output folder]` (output defaults to the current folder) | `Spell.dbc`, `MysticEnchant.dbc`; if a **test server's Docker database container** is running (it tries `ac-database`, `azerothcore-wotlk-ac-database-1`, `coa-test-ac-database-1`) also `spell_dbc` and `spell_script_names` | `summary.txt` (counts per category, per quality, per class) and `enchants.csv` (one row per enchant: spell, name, quality, classes, worldforged, this realm, status, effects, notes, description). Changes nothing |
| `enchants/export_spell_data.py` | `python export_spell_data.py <dbc folder> [output file]` (default `~/enchant-data.json.gz`) | `Spell.dbc`, `MysticEnchant.dbc` | One gzip JSON, a few MB: every field of each enchant spell and of the spells they teach, trigger or mention, plus a name index. Changes nothing |
| `scripts/legendary_history.py` | From the repo root: `python3 -I scripts/legendary_history.py [--quality Epic] [--ref HEAD] [--patch-night-log <path>]` | `enchants/tracker.csv`, `test-checklist.csv`, `<tier>-notes.csv`, git history, GitHub through the `gh` CLI (signed in), optionally `patch-night.log` for the date each build was installed | **Rewrites** `enchants/<tier>-history.csv` and `enchants/<tier>-notes.md` in the working tree |

Cautions:
- On the VM there is no Docker test server, so `enchant_audit.py` prints "database not reachable" and falls back
  to the DBC files alone: enchants defined only in `spell_dbc` then show as `missing`, and none as `scripted`.
  Its categories (`missing`, `unsupported`, `needs-code`, `scripted`, `standard`, plus `teaches-*` and
  `custom-db`) describe what the data can support, not whether an enchant has been seen working.
- `enchants.csv` and the export contain client description text. Keep both out of the repo and out of PRs
  (no verbatim tooltip text in a public repo).
- `legendary_history.py` writes into `enchants/`: run it on a branch, and its output goes through a PR.
- `patch_night_summary.py` and `legendary_history.py --patch-night-log` read the same file; the latter looks only
  for lines matching `installed wcme-server-...-buildN`.
