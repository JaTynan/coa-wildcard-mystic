## What NOT to start yet (Proposed practice, not yet adopted by James)
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Do not start | Until | Why |
|---|---|---|
| Any automatic merge or automatic deploy (F3's LOW path, phase 2 of the paths table) | F2 step 3 has passed its drills and 20 triaged issues show zero false LOW | An automatic change with no failing check and no fallback is only luck |
| Automatic rollback (F2 step 3) | The health check has reported for 14 nights with no false alarm | A rollback triggered by a wrong check causes the outage it was meant to prevent |
| The full ~2,000-ability review (F7) | A 50-ability pilot has measured calls per ability and the outlier rate | James cannot afford about 10,000 agent calls; the cost template needs real numbers first |
| A balance change justified by numbers | 4 weekly packs exist and the lag budget is passing | A handful of players makes one week noise; lag changes how people play |
| The 120-enchant Death Knight set (roadmap item 4) | The two-enchant pilot in `docs/dk-enchant-proposal.md` ("What it takes", step 0) has worked end to end | New enchants need client data; the path is unproven |
| Level cap 70, new races, pick-one-of-three (roadmap 7, 9, 10) | F8's measures exist | Otherwise the choice is taste, and nobody can tell afterwards whether it helped |
| A compiler cache on the GitHub build | A measurement shows it helps with this build's precompiled headers | The build uses `USE_COREPCH=1` and `USE_SCRIPTPCH=1`; caches and precompiled headers often do not mix (UNVERIFIED here) |
| Per-cast usage telemetry in C++ | The lag budget passes and James OKs it | It runs for every cast by 750 bots (likelihood check L3 = 3) |
| A new GM or console test command (F5 option C) | James decides | Hard stop 1: GM and console commands always wait for James |
| Running builds on the game VM while friends play | The lag campaign is closed, or builds are limited to idle hours and a few cores | A build competes for the same CPU and would confuse the lag measurements |
| A patch porter agent (F11) | F1 step 1 exists | The porter's first tool is the same pre-flight |
| Changing patch night to fetch a pinned commit by default | F2 step 2 is reviewed by James | Hard stop 5: patch night and rollback |
