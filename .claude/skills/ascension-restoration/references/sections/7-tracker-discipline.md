## 7. Tracker discipline
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


- `enchants/tracker.csv` is the per-enchant record: one row per enchant spell, 12 columns
  (`spell, name, quality, scroll item, audit, family, status, fix, twin, fix file, tested, notes`).
- `enchants/test-checklist.csv` lists what to type and what should happen for each fix.
- `enchants/legendary-notes.md`, `epic-notes.md`, `legendary-history.csv`, `epic-history.csv` are **generated** by
  `scripts/legendary_history.py` from the tracker, the checklist, `<tier>-notes.csv`, the SQL headers, the script
  comments, the commit history, the pull requests and the release tags. Edit the inputs, never the outputs.
  It needs the GitHub CLI signed in and a local branch named `main`.
- Eight `core-*.csv` and related review files each answer one question about overlap with the core.

Columns, every allowed value, how to regenerate, and what each review file answers:
[references/tracker-and-review-files.md](../tracker-and-review-files.md) (read it before you edit any of them).
