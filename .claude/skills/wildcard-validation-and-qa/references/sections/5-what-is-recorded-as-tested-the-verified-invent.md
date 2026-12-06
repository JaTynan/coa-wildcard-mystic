## 5. What is recorded as tested (the verified inventory)
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Full tables, dated 2026-11-22: `references/tested-inventory-2026-11-22.md`. Regenerate with:

```
python3 -I .claude/skills/wildcard-validation-and-qa/scripts/tested_inventory.py
```

| Area | Recorded as tested | Not tested |
|---|---|---|
| Mystic Enchants, `enchants/tracker.csv` | 49 rows with a non-empty `tested` column (the meaning of "tested" for the tracker): 27 `verified`, 14 failed or partial (still `broken` / `partly working`), 8 on `live` rows of which 3 are clean passes | 6,391 rows. All 4,331 `working (audit)` rows rest on a static audit; 1,520 of the 1,528 `live` rows have no result |
| `enchants/test-checklist.csv` | 35 of 561 checklist rows have a result (19 pass, 2 fail, 14 other: partial or notes). This is a different count from the tracker's 49 | 526 rows, including every one of the 126 that depend on C++ |
| Legendary and epic history | 5 + 28 "tested (see test notes)" | 180 legendary and 280 epic copies "changed, awaiting in-game test"; 2 need a retest |
| C++ patches (61 files) | 9 racial patches "auditioned in game" (effects and sounds, one commit); 4 compile-checked; 1 data-checked | 47 with nothing recorded |
| Client patch | Two one-off checks on a private client (2 Nov, 7 Nov) | Everything since |
| Settings script | Two side-by-side comparisons on 22 Nov | No repeatable test |
| Performance | One table from 7 Nov (docs/performance.md), four figures in commit messages, and one day of readings with one player (22 Nov; in wildcard-diagnostics-and-tooling's reference run and the lag campaign's evidence file, not yet in docs/performance.md) | A multi-evening baseline for the live configuration (750 bots, core c3f2fd4b) |
| Launcher, site, sign-up | Nothing recorded | Everything |

Read "recorded" literally. Much of this code is live and used daily, so much of it has been seen working; but an
unrecorded observation cannot be told apart from "nobody has hit the bug yet", and three live patches (81, 82, 94)
exist because players found the failure first.
