## 8. A new batch, end to end
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


- [ ] **Pick.** `python3 -I .claude/skills/ascension-restoration/scripts/tracker_summary.py`; choose one group
      from section 10 or one recipe's worth of rows. Small batches: one recipe, one file.
- [ ] **Research.** For each enchant: client tooltip, exported data, builder, core. Run the decision tree.
      Write down source and assumptions as you go. Outliers to James before you write anything.
- [ ] **Check the core** (`enchants/core-overlap-review.csv`, then the core's tables and C++).
- [ ] **Classify with wildcard-change-control.** State the class and why in the pull request.
- [ ] **Write** `sql/enchants/055-<name>.sql` (next free number) with a plain-English header; no tooltip text,
      in comments **or in data columns** (leave description columns empty or use your own words: recipes R2, R8).
- [ ] **Lint**, then **run twice on a scratch database** (section 5).
- [ ] **Records in the same branch:** tracker rows (`fix`, `twin`, `fix file`, `status`), a checklist row per
      enchant, notes rows for Legendary and Epic, the `Database` section of `CHANGES.md`, `TooltipData.lua` if a
      twin's text differs. Regenerate notes and history if you can run the generator.
- [ ] **Pull request.** The repository's written rule is one pull request per patch night (`CHANGES.md`); in
      practice each enchant batch has been its own pull request, several a day. Follow what James asks for this
      batch. List per enchant: what it does now, source, assumptions, what it needs (build, client patch).
- [ ] **James merges.** SQL applies at the next start; anything needing C++ waits for the build to be installed.
- [ ] **After the restart:** in `patch-night.log`, find `Applied enchant fix 055-...` and no `failed` line.
- [ ] **Test in game** (section 4). Record result and date in the checklist and the tracker; set `verified` only
      on a pass.
- [ ] **Follow up** failures as their own change; do not leave a row saying `live` when the test failed.
