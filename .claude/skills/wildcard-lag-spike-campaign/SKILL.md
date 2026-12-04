---
name: wildcard-lag-spike-campaign
description: Decision-gated campaign for the Wildcard world server's lag spikes, the owner's first priority (long game-loop ticks of 0.3 to 5 seconds; root cause unknown as of 22 Nov 2026). Holds what the first day of instrument data showed (a 20-second beat in the world server's CPU only while a player is online; a separate bot-login ramp), the ranked hypotheses with one experiment and written prediction each, branches ruled out, wrong paths already tried, the proposed exit metric (its single home), the bot ladder, and spike_gates.py, which runs each gate on Timing.log and the Windows counter CSV. Load it FIRST when someone says "the server is lagging", "rubber-banding", "it stutters" or "it froze for a few seconds"; when asked "why does it lag", "can bots go back up" or "what next for performance"; and before changing any bot, map-thread, auction-bot, database or logging setting for performance reasons. It uses the log parsers in wildcard-diagnostics-and-tooling. Not for a crash or a server that will not start.
---


# Lag spike campaign

**State of knowledge, as of 2026-11-22.** The root cause is **UNKNOWN**. The diagnostics merged on 21 Nov
(#225, commit 9ba9f45) have produced **one day** of data (22 Nov, 08:56-16:32, **one** real player from 14:36).
That day shows a clear pattern, summarised below, and a leading hypothesis that has **not** been tested by any
experiment. Treat everything here as a plan to find the cause, not as the cause.

Status words used here: DOCTRINE (written in README, CHANGES.md or docs on `main`), DOCTRINE (PR #232, merged 22 Nov 2026), PRACTICE (what history shows), NOT BUILT YET, Proposed practice (not yet adopted by James), UNVERIFIED,
OPEN. The hard stops, the risk matrix and "standard changes" cited below come from
`docs/agents/context/change-risk.md`, which is **DOCTRINE (PR #232, merged 22 Nov 2026)**: the file
is not on `main` yet (read it with `git show origin/main:docs/agents/context/change-risk.md`).

## When NOT to use this skill
| You want | Use instead |
|---|---|
| How to read a log, what a file contains, the parser scripts | wildcard-diagnostics-and-tooling |
| A crash, a server that will not start, a failed patch night, a build failure | wildcard-debugging-playbook, wildcard-run-and-operate, wildcard-build-and-env |
| Risk class, who merges, hard stops | wildcard-change-control |
| What counts as proof in general, the evidence ladder, the other acceptance checks | wildcard-validation-and-qa (the lag pass/fail numbers themselves live here, Phase 1 step 5) |
| Adding or looking up a setting | wildcard-settings-and-flags |
| Writing or pre-flighting a patch | wildcard-patch-authoring |
| How the world update loop and bots work in general | azerothcore-coa-reference |
| The method behind "predict before running", evidence bars | wildcard-analysis-and-method |
| The story of past incidents | wildcard-failure-archaeology |
| A client that stutters (low frame rate) while the server's ticks are fine, or one slow addon window | wildcard-client-and-web |

## Start here
1. Read "What one day of data shows" below (two minutes). Do not propose a cause from memory.
2. Get the day's logs and run Phase 1 step 3 (four commands).
3. Walk Gates A to D in Phase 2 with the output.
4. The next experiment is in the Phase 3 table (E1 as of 2026-11-22). Write its prediction down first.
5. Any change at all: classify with wildcard-change-control first; James merges.

**Status on 2026-11-24.** Root cause still unknown; James: "we need to find the root cause first, collecting
evidence is first". The worst tick in the 23 Nov logs was 6,079 ms. E1 is prepared as draft PR #251
(`AiPlayerbot.RandomBotUpdateInterval = 30`): Tuesday 24 Nov is the baseline evening, James merges #251 after
that evening's play, Wednesday 25 Nov is the experiment evening (the 4 am patch night applies it), Thursday is
the comparison against the prediction in the Phase 3 table. Keep other merges that change bot or world behaviour
out of that window, or the comparison means nothing. E1 is a test of H1, not a fix.

Words used: a **tick** is one pass of the world server's game loop; players feel long ticks as freezes and
rubber-banding. A **record** is one five-line entry in `Timing.log`; its **window** is the last 500 ticks it
summarises. A **beat** is a repeating pattern in the counters. **Bots** are SQUID's Playerbots (750 configured).
The **login ramp** is the stretch after the first real player arrives while the bots log in (22 Nov: 14:36 to
about 15:00); the **steady state** is what follows. **H1 to H8** are the numbered hypotheses in
`references/hypotheses.md`: Tier 1 fits the whole 20-second pattern, Tier 2 part of it, Tier 3 was checked on
22 Nov and found quiet. **E1 to E3** are the experiments. **SmartScale** is SQUID's own throttle that puts
far-away bots to sleep after a long tick. Any other term:
`.claude/skills/azerothcore-coa-reference/references/glossary.md`.

## Sections (read only the one you need)

Each section is its own file. "Section N" in other skills means the file whose title starts with N. Paths written
in plain text inside a section (references/..., scripts/...) are relative to this skill folder.

| Section | What it holds |
|---|---|
| [What one day of data shows (22 Nov 2026, one player)](references/sections/what-one-day-of-data-shows-22-nov-2026-one-playe.md) | Full table, commands and caveats: references/evidence-2026-11-22.md. |
| [Phase 0: safety and scope](references/sections/phase-0-safety-and-scope.md) | Incident that motivates them: 21-22 Nov, when bot count, auction stock, the build, the |
| [Phase 1: establish the baseline](references/sections/phase-1-establish-the-baseline.md) | Do this at the start of every session, even if a baseline exists: one more evening may change the ranking. |
| [Phase 2: characterise (decision tree)](references/sections/phase-2-characterise-decision-tree.md) | Each gives the command, what 22 Nov showed, and where to go. |
| [Phase 3: hypotheses and experiments](references/sections/phase-3-hypotheses-and-experiments.md) | The menu, with mechanism (verified file and function), predictions, experiments, fix options and what must be |
| [Wrong paths already tried (do not repeat without new evidence)](references/sections/wrong-paths-already-tried-do-not-repeat-without.md) | Path What happened Source |
| [Phase 4: fix, validate, promote](references/sections/phase-4-fix-validate-promote.md) | Steps 1 and 3 are Proposed practice (not yet adopted by James). |
| [Phase 5: if nothing discriminates, add instruments](references/sections/phase-5-if-nothing-discriminates-add-instruments.md) | Each is a change: classify first. |
| [References](references/sections/references.md) | Authority for the lag exit metric; |
| [Provenance and maintenance](references/sections/provenance-and-maintenance.md) | Written 2026-11-22 from the repository checkout fcfee51 (PR #232's head: 62a26e4, the #230 merge, plus two |
