## 7. How to record a test result
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


### Enchants (doctrine: "Write the result and date in the tracker's tested column")

Two places, both read by `scripts/legendary_history.py`:

1. `enchants/test-checklist.csv`, column `result`: free text, for the row whose commands you ran.
2. `enchants/tracker.csv`, column `tested`, and set `status` to `verified` only on a clean pass. A failed or
   partial test keeps or gets `broken` / `partly working` and still gets its result written down.

Formats in practice: the first four results (31 Oct) are `2026-10-31 pass: Ice Block resets Frost Nova` in
`tested`; the 45 later ones hold only the date (`2026-11-03`) in `tested` with the words in `notes`. Both work,
because the generator finds a date in either `YYYY-MM-DD` or `3 Nov` form and compares it with the enchant's last
change to decide "retest needed". **A result with no date cannot be compared and is as good as lost.**

Proposed format (not yet adopted by James; purpose: one cell that stands alone and survives the notes column being
reused): `YYYY-MM-DD pass|partly|fail: what was seen (build tag)`, for example
`2026-11-24 pass: Starfire grants the buff, stacks to 4, gone after relog (wcme-server-0.261119.114-build70)`.
The build tag is in `C:\Games\CoA Server\Core\worldserver.patched-release.txt`. The lint warns on a `tested` value
that does not start with a date (`tracker-tested-format`) and on `verified` with an empty `tested`.

Then: regenerate the history files if a legendary or epic changed
(`python3 -I scripts/legendary_history.py [--quality Epic]`, needs the GitHub CLI signed in), and send the results
as their own pull request, as #37 and #39 did. Results are documentation: a standard LOW change.

### Everything else (proposed, not yet adopted by James)

Nothing else has a tracker. Until one exists, put this block in the pull request description (the notes files
already quote pull request descriptions as the record of assumptions):

```
Evidence
- Rung reached before merge: <1-8 and its name>
- How: <command or steps> -> <result, with numbers>
- On: <core revision or build tag>, <date>
- Not tested: <bots / class 10 / setting off / load / Windows build / ...>
- After it is live I will check: <log line or in-game step>, by <date>
```

And when the after-live check is done, add a dated comment to the pull request with the result. "Not tested" is
the most valuable line: it tells the reviewer what L4 really is.
