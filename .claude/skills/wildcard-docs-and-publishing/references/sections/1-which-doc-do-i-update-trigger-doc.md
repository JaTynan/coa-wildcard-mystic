## 1. Which doc do I update? (trigger -> doc)
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Do the doc update **in the same pull request as the change** (PRACTICE: most history does this; CHANGES.md asks for
the `CHANGES.md` line but states no "same PR" rule). A change without its doc line is half done.

| You did this | Update this, in the same PR | Source of the rule |
|---|---|---|
| Added or changed a code patch (`patches/NN-name.ps1` or `*.patch`) | A row in `CHANGES.md` "Code patches" (template A) | CHANGES.md "How changes are made": every new code change gets "a line in this file" |
| The patch reads a setting | The setting line in `server-settings/server-settings.txt` with a comment above it: what it does, the date, and "needs the build with ..." if it needs a new build | `docs/agents/context/patches.md`; pattern at `server-settings.txt` lines 34-53 |
| Changed a setting's value | The comment above that line: new value, date, who asked, the measured reason. Add to "Settings (summary)" in `CHANGES.md` only if it is a new group | `server-settings.txt` lines 505-506 show the pattern |
| Added an SQL file in `sql/enchants/` | A plain-English `--` header at the top of the SQL file (the notes generator copies it), and a sentence in `CHANGES.md` "Database" | `scripts/legendary_history.py`, `sql_notes()` |
| Fixed, reviewed or tested a Mystic Enchant | `enchants/tracker.csv` (status, fix, fix file, `tested`), `enchants/<tier>-notes.csv` (assumptions, sources, decisions), then **regenerate** the notes and history (section 2) | `enchants/legendary-notes-header.md` |
| Tested an enchant in game | `result` in `enchants/test-checklist.csv`, then copy to the tracker's `tested` column with the date | `docs/enchant-restoration.md`, "Testing a batch" |
| New enchant recipe or lesson | `docs/enchant-restoration.md` ("Proven recipes", "Lessons") | that file |
| Measured server speed | A row in `docs/performance.md` (template E) | that file |
| The plan changed (new goal, order changed, item finished) | `docs/roadmap.md` | README links it as "Server plan" |
| A design was settled or replaced | Its design doc (`docs/race-kits.md`, `docs/dk-enchant-proposal.md`) with the date and what it replaces | `docs/race-kits.md` opening lines |
| Anything about how the install, build or patch night works for a stranger | `README.md` | README is the front page |
| Launcher, site or sign-up behaviour | `launcher/README.md` or `signup/README.md` | those files |
| Added a third-party addon | One pinned line in `addon/third-party-addons.txt` (section 6) | header of that file |
| Text players read on the website | `launcher/site/*.html` | published by `launcher/Publish-WildcardSite.ps1` |
| A rule agents should follow, or a Fable ruling others can apply | The matching pack in `docs/agents/context/`. **Hard stop 6: waits for James.** | `docs/agents/README.md` rule 2; `change-risk.md` Step 1 |
| A Fable call was made | One line in `docs/agents/fable-ledger.md` | `docs/agents/README.md` rule 3 |
| A question needs Fable | A case file from `docs/agents/case-file-template.md` (template F) | `docs/agents/README.md` rule 1 |
| A skill is wrong or out of date | The skill, as its own PR. **Hard stop 6: waits for James** (section 9) | `change-risk.md` Step 1, item 6 |

The full list of every doc and data file, who reads it and whether a script writes it:
**read `references/docs-of-record.md` when** you are not sure where a fact belongs, or before editing any file under
`enchants/`.
