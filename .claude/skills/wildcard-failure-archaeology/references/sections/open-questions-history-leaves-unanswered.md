## Open questions history leaves unanswered

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Each is something a reader will want to know and the repository does not say. Answering one is a contribution:
write the answer into the place named, then update this list.

### Lag spikes (the top priority)

1. **What causes the multi-second ticks?** Not known. Every commit that touches them says so or names a cause
   without an after-measurement (F-09 to F-11).
2. **What did `Timing.log`, the `Logs\perf` CSVs, `mysql-slow.log` and `console-history.txt` show?** Recording
   began on 21 Nov (F-12). No reading is in the repository proper as of 2026-11-22. A first reading from the VM
   (22 Nov, one day, one player) is in `wildcard-lag-spike-campaign` (`wildcard-lag-spike-campaign/references/evidence-2026-11-22.md`) and
   `wildcard-diagnostics-and-tooling` (`wildcard-diagnostics-and-tooling/references/reference-run-2026-11-22.md`); it is an observation, not a cause.
3. **Did update times change with the 19 Nov core update (release .114, SQUID 3.0, mod-dungeon-clear)?**
   `PatchNight.ps1:173` extracts the console history "to compare update times before and after". No comparison is
   written down.
4. **Did moving logging off the world update help?** OPEN. `f9dc45a` shipped 20 Nov; no after-measurement.
   `world-console.log` was 2.99 GB on 22 Nov, and the 22 Nov server start (08:53) predates the merges of #229 to
   #231, so the console-log clear and rotation had not run yet (F-10).
5. **Why did bots near players freeze with zone waking off?** `c02ba12`: zone waking is back "until that is
   understood". It has not been explained since.
6. **Why does the worst tick grow while the 95% figure stays between 39 and 74 ms?** Worst tick on record: 58 ms at
   1,000 bots (7 Nov), 2 to 5 s at 750 bots (21 Nov). No cause is stated.
7. **How many vCPUs does the VM have?** Settled: the 22 Nov perf CSV shows 10 logical processors, so the
   `MapUpdate.Threads` comment (10 from 8 Nov) is right and `docs/performance.md` (8 vCPUs) is stale.
8. **Was any change of 8 to 21 Nov that adds bot activity measured?** No (table "Things that add load and were
   never measured" in the performance file).

### Enchants

9. **Do the fixes work in game?** The newest recorded in-game test is 3 Nov 2026. 180 legendary copies (177 plus
   3 worded variants) and 280 epic-file copies are "changed, awaiting in-game test" (rule and full counts:
   `ascension-restoration/references/state-2026-11-22.md`).
10. **Why does Fiery Charge never trigger, and do its four sisters work?** Open since 2 Nov (E-08).
11. **How many enchants does the dud filter wrongly leave out: about 70 or 36?** Both numbers are in the
    repository (E-01). No list of them, and no record of which have been given an override row.
12. **The review lists:** `core-rule-gaps.csv` (9 rows, 7 to review), `core-refresh-aura-review.csv` (100 rows,
    21 to review; commit `209d729` says 13 reached by enchants), `core-rule-version-gaps.csv` (263 rows, 261 to
    review), `taught-spell-doubles.csv`, `swap-own-effects.csv` (19) all say "still need a look" (E-13).
13. **Cauterize, Frost Shot, Hammerstorm:** give both a twin's effect and their own spell; "queued: their own
    spells need code first".
14. **Open items in `enchants/legendary-notes-header.md`:** Astral Storm needs a retest; Hand of Gul'dan's Wild
    Imps are untested; Aspect of the Fox may be blocked by the client itself; epic copies in issues #148 and #149
    are not covered.

### Builds, patch night, client

15. **Were the builds for releases .85, .90, .92, .94, .110 and .112 ever installed?** Tags exist; no install is
    recorded in the repository. The answer is in `patch-night.log` on the VM.
16. **Did `SkipCinematics = 2` stop the first-login client crash?** Set on 30 Oct "to test whether"; no result
    (C-02).
17. **Was Ragefire Chasm's refusal of a group of alts-as-bots the 50-dungeon limit, or something else?** (G-05)
18. **What was "the shield and stance bug of 22 Nov"?** Named in `docs/agents/context/patches.md`; no commit or
    issue describes it (G-07).
19. **Has the staged patch night (22 Nov) run, and what was its downtime?** (P-16)
20. **Why must the site page and status service keep CRLF line endings?** Fixed twice, reason never written
    (C-05).

### Branches and process

21. **Should the four lost changes go to `main`?** Manastorm XP 75%, Running with the Herd, Most prestige,
    settings-check refinement (U-03 to U-06).
22. **Are `xp-kill-rate`, `bot-group-xp`, `perf-visibility-react` and `export-v2` dropped or parked?**
23. **What are pull request numbers 78, 137, 152, 154, 155, 179 and 194 to 198?** Nothing in git names them.
24. **`CHANGES.md` says changes go in as "one PR per patch night".** Practice is different: 31 pull requests
    merged on 8 Nov, 25 on 7 Nov, 23 on 21 Nov (`git log origin/main --first-parent --merges`). Both facts
    stand; which one James wants is his call. See `wildcard-change-control`.

---
