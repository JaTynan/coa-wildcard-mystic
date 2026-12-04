## Patterns that repeat across themes

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


These are observations from the entries, not rules. Rules written in the repository are cited as such.

| Pattern | Seen in | What the record suggests |
|---|---|---|
| Changed without an after-measurement | F-03, F-05, F-07, F-09, F-10, F-11 | Only F-01, F-02 and F-04 have before and after numbers, and F-04 is the only proven cause |
| An experiment setting with no recorded result stays | C-02 (`SkipCinematics`), F-07 (zone waking "until understood") | The setting outlives the question |
| "Tried" in a commit title, never live | F-06, F-08 | Check whether it reached `main` *and* the server before calling it tested |
| The first fix watched the wrong path | G-02, E-07, E-15 | Find how the thing actually fires before hooking it |
| Fixing one reply exposed the next | G-03, G-04, C-04 | Bots and addons reach paths players do not |
| Our change duplicated the core | E-04, E-13, E-15, B-11 | Written rule: search the core first (`enchants/epic-notes-header.md`) |
| A core release changed a default or a script | B-07, B-13, B-15, P-11 | Written rule: a failed anchor stops the build on purpose (`docs/agents/context/patches.md`); defaults and scripts have no such alarm |
| Windows PowerShell 5.1 surprises | P-01, P-14, C-03, C-05 | Seven are listed at the end of the patch night file |
| Numbers that disagree inside the repository | E-01 (70 / 36), E-10 (29 / 33), E-11 (22 / 33), E-13 list sizes, VM cores (8 / 10) | Quote both; do not pick one |

**Proposed practice (not yet adopted by James):** record an after-measurement in the same place as the change
(the settings comment or the commit message) whenever a change is made for performance. Purpose: so the next
person can tell a cause from a guess. Motivating incidents: F-10 and F-11, where a cause was named on 20 Nov and
2 to 5 second ticks were reported on 21 Nov with no way to tell whether the first change had helped.

**Proposed practice (not yet adopted by James):** when a setting is added as an experiment, write the question
and the date beside it, and come back to write the answer. Purpose: so experiments end. Motivating incidents:
C-02 and F-07.

A third proposal (check for commits pushed after a merge) is in `references/unmerged-and-abandoned.md`,
section 2, with its motivating incidents.

---
