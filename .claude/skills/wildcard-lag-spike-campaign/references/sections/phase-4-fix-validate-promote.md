## Phase 4: fix, validate, promote
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Steps 1 and 3 are **Proposed practice (not yet adopted by James)**. Purpose: one good evening has been taken
for a result before (every row of the timeline is a single glance); the ladder stops the bot count being raised
on a hunch. Incident: 1,500 and 1,250 bots both had to come back down (7 and 9 Nov).

1. **Before/after protocol** (card in `references/templates.md`): the same number of evenings before and after
   (at least 3 each for a settings fix), same bot count, same build unless the build is the change, at least 30
   records with players on per evening. Accept only if **every** after-evening beats **every** before-evening on
   the number the prediction named. One good evening is not a result.
2. **Promotion.** Settings fix: PR with the campaign log entries in the description -> classify with
   wildcard-change-control -> James merges -> live at the next restart. Patch: wildcard-patch-authoring
   pre-flight, HIGH path, patch-reviewer, 3½ hour build (automatic the evening after the merge, since PR #241),
   installed at the next 3:30 am patch night. A patch merge and a settings experiment on the same night break
   the one-change rule. When each kind of change
   goes live: wildcard-run-and-operate, "When does my merged change go live?".
3. **Bot ladder.** Only after 7 passing evenings at the current count: 750 -> 1,000 -> 1,250, one step at a
   time, **each step classified with wildcard-change-control** (a bot-count change is not a standard change;
   James merges), each needing 7 passing evenings before the next. A step that fails two evenings in a row goes
   back down. 1,250 is where `docs/performance.md` settled on 7 Nov; nothing says the VM can carry more.
4. **Document.** A new dated table in `docs/performance.md` (proposed row shape: wildcard-docs-and-publishing,
   `references/templates.md`, template E; this campaign's extra columns are listed in `references/templates.md`
   here; the file is out of date in four places, listed there); a line in `CHANGES.md` for any new setting or
   patch; the settings comment carries the date and the measured numbers, as the existing ones do. If a C++
   root cause needs judgement, write a case file by hand (skeleton in `references/templates.md`): the "crash
   and lag investigator" agent is Stage 2 and NOT BUILT YET.
