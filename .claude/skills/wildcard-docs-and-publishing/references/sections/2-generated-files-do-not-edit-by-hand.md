## 2. Generated files: do not edit by hand
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Generated file | Written by | Edit these instead |
|---|---|---|
| `enchants/legendary-notes.md`, `enchants/legendary-history.csv` | `scripts/legendary_history.py` | `enchants/legendary-notes.csv`, `enchants/legendary-notes-header.md`, `enchants/tracker.csv` (`tested`), `enchants/test-checklist.csv` (`result`), SQL file headers, `//` comments in the enchant patch scripts |
| `enchants/epic-notes.md`, `enchants/epic-history.csv` | `scripts/legendary_history.py --quality Epic` | the same, with `epic-notes.csv` and `epic-notes-header.md` |
| Status lines in `enchants/legendary-reference.md` | the legendary run only (`update_reference()`); the rest of that file is hand-kept | the inputs above |
| `sql/enchants/150-custom-spells.sql` | `python3 client-patch/custom_spells.py > sql/enchants/150-custom-spells.sql` (the script's usage line names a `Spell.dbc` argument that the code does not read; **no client file is needed**, and on 2026-11-22 its output was identical to the committed file). Home: `wildcard-client-and-web`. | `client-patch/custom_spells.py` |
| `addon/WildcardEnchants/EnchantData.lua`, `TooltipData.lua` | Their first lines say "Generated". **The generator is not in the repository (UNVERIFIED which script).** Ask James before changing them by hand. | unknown |
| `changelog.json`, `manifest.json`, `launcher.json` on the website | `launcher/Publish-WildcardSite.ps1`, on the server PC. Not in the repository. | PR titles (section 4), `launcher/launcher-settings.json` |
| Release notes and `BUILD-INFO.txt` | the build workflow (`.github/workflows/build-worldserver.yml`, step "Package for the VM") | nothing. **Never edit a release's notes by hand:** patch night finds the build for the installed core by reading the `Core: <repository> <40-character commit>` line in them (`PatchNight.ps1` line 861) |

Regenerate the enchant notes (from the repository root, needs the `gh` command signed in, and a local branch named
`main` because the script reads `git rev-list --first-parent main`):

```
python3 -I scripts/legendary_history.py
python3 -I scripts/legendary_history.py --quality Epic
```

Optional: `--patch-night-log <path to patch-night.log>` fills the "installed on the server" dates (the log is on the
server PC at `C:\Games\CoA Server\patch-night\patch-night.log`); without it that column is left empty.
`--ref <branch>` reads another branch's history. It ends by printing e.g. `305 legendary copies, N with notes`.
Not run on 2026-11-22 (no signed-in `gh` there); the usage is from the script's own docstring and argument list.

**What the generator copies into the notes, so write these with care:** the `--` header of each SQL file, the `//`
comment blocks in the enchant patches that name a spell id, and **lines of pull request descriptions that mention the
enchant by name or id** (`pr_mentions()`). A PR description is therefore not throwaway: it lands in the repository.
