## 7. The three things that ship with a patch
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


A patch PR that lacks any of these is not finished:

1. **A row in `CHANGES.md`**, table "Code patches": `` | `NN-name.ps1` | what players notice, in plain words | `Setting.Name` or `always on` or `—` | ``.
2. **A line in `server-settings/server-settings.txt`** for each setting, with the comment block the file uses:
   date, who asked, the patch file, what the values mean, and when the server reads it. Real example:
   ```
   # Starts by itself (21 Nov, James; patches/90-dungeon-clear-auto-start.ps1): once the party's tank bot is in a
   # dungeon with you, the run starts and a chat line says how to turn it off (dc off) and on (dc on). 0 = only by hand.
   modules\mod_dungeon_clear.conf | DungeonClear.AutoStart = 1
   ```
3. **The SQL companion, if the C++ does nothing without data.** A spell or aura script runs only when a row binds
   it. `55-talent-fixes.ps1` (the class `spell_wcme_backdraft`) is paired with `sql/enchants/140-talent-fixes.sql`;
   the racial scripts with `150-custom-spells.sql`, which is written by `client-patch/custom_spells.py`; 82 with
   `160-rune-currency.sql`; the enchant scripts with `017-enchant-scripts.sql` onward. Name the companion in the
   script's header comment. SQL is applied at every server start, the C++ only once a build with it is installed:
   say in the SQL file and the PR which build the rows need (the enchant notes do: "needs the build with this
   version of mystic-enchants-scripts.patch"). File conventions and the reset file: **ascension-restoration**.

House style for the row and the commit message: **wildcard-docs-and-publishing**. Public repository: no secrets,
no client data, no client tooltip text copied word for word.
