## Recipe 3. A number by analogy
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Use when** no record of a number survives. James's stated rule for intended behaviour: the client tooltip
wins, then designer intent, then copy similar abilities (damage against damage, area against area, heal against
heal), then an educated guess; outliers go to James. The repo names this "the conflict rule"
(`docs/agents/README.md`) without spelling it out as of 2026-11-22; `ascension-restoration` is its home.

**Steps**
1. Confirm the number really is missing: tooltip (paraphrased), client spell data, the core's class version of
   the same ability (`enchants/legendary-notes-header.md`, source 3).
2. Pick the analogue by type, and say why it is the right one in one line.
3. Do the sanity sum: what does this number do per minute or per fight next to the analogue (Recipe 1 or 11)?
4. Record it where the next person will look: the SQL row comment or script comment, and the `assumptions`,
   `sources` and `decisions` columns of `enchants/legendary-notes.csv` or `enchants/epic-notes.csv`. Mark the
   word "assumed" in the commit and in `CHANGES.md` where the number is listed.
5. If James then decides the number, record it as his decision with the date and his reason.

**Worked example.** Blood Drinker (965389): the data has no amount and the text describes a small, attack-power
based heal, so it was set to 3% of maximum health plus 25% of attack power, by analogy with Bloodthirst's own
small percentage heal; the decisions column carries "2026-11-17 James: assumptions and new features are fine;
base missing numbers on similar existing spells" (`enchants/epic-notes.csv`). Consecrated Strikes: 20%
"assumed" (bbb213c), then 35% as James's call the same day (730ecea), his reason kept in
`enchants/legendary-notes.md`; `CHANGES.md` still prints "35% assumed". Contrast: Abiding Fel Energy's
87 + 20% AP + 30% SP came from the archived builder tooltip (b570a98): sourced, not assumed.
