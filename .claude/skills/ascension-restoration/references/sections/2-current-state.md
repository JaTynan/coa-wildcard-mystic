## 2. Current state
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| As of | Source | What it says |
|---|---|---|
| Audit, Oct 2026 | `docs/enchant-restoration.md` | 6,440 enchants offered on the realm: 4,331 should work, 903 need code (882 placeholders, 21 unsupported effects), 1,206 had no spell in the game data. |
| 2026-10-31 | same doc, progress table | 164 restored live; 4 tested; 399 broken left (+113 partly working); 1,206 missing. |
| 2026-11-01 | same doc, progress table (its last row) | 1,195 missing enchants rebuilt; 4 tested; 398 broken left (+112 partly working); 11 missing. |
| 2026-11-15 to 18 | commits and `enchants/*-history.csv` | Legendary and Epic batches (pull requests #164-#178), then a review against the core that removed doubled fixes. |
| **2026-11-22** | `enchants/tracker.csv`, counted by `scripts/tracker_summary.py` | 4,331 working (audit) / 27 verified / 653 live / 875 live (after restart) / 119 partly working / **424 broken** / 11 missing. 49 rows have a test entry (dates 31 Oct to 3 Nov). |
| **2026-11-22** | `enchants/test-checklist.csv` | 561 rows: 19 pass, 2 fail, 14 other (partial or notes), **526 with no result**. So "tested" means two different things: 49 tracker rows with a non-empty `tested` column; 35 of 561 checklist rows with a result. |
| **2026-11-22** | `enchants/legendary-history.csv` (305 copies) | 209 changed and awaiting an in-game test: 180 labelled so (177 plain + 3 worded variants) plus 29 labelled "unmerged", which is stale; 81 never changed, 5 tested, 1 needs a retest, 9 checked and left. |
| **2026-11-22** | `enchants/epic-history.csv` (1,710 copies) | 443 changed and awaiting a test (280 labelled so, plus 163 labelled "unmerged", stale), 1,141 never changed and "working (audit)", 80 still broken and untouched, 17 partly working and untouched, 28 tested, 1 needs a retest. |

Mismatches found on 2026-11-22 (state them; do not paper over them):

- The doc's last progress row (1 Nov) says 398 broken and 112 partly working; the tracker says 424 and 119. The doc
  row was never updated. Part of the gap is the 24 namesake teaches taken back out on 2-3 Nov (`767ca36`, `57c8c67`).
- The tracker itself lags: the 15-18 Nov batches mostly did not update its `status` and `fix file`. 33 Legendary
  rows still read `broken` there although the history file shows 31 of them changed since.
- The doc's recipe table still mentions file `010` (deleted 2 Nov, `34083eb`) and counts from 31 Oct.
- The honest headline: **most fixes are merged and untested.** "Restored" in this project means "a fix is live",
  not "confirmed in game".

Full numbers: [references/state-2026-11-22.md](../state-2026-11-22.md) (read it when you need a count the
table above does not give).
