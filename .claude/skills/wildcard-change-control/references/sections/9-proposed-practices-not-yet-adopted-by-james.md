## 9. Proposed practices (not yet adopted by James)
<!-- checked: 2026-12-03 a79a567 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**None of these is a rule.** Each is a suggestion with a purpose, the incident behind it, and its cost. Adopt one
only when James says so; then move it to section 5 or 6 and into the repo's own docs. Full text and reasoning:
`references/proposed-practices.md`. That file also holds the **index of every proposal made in the other skills**
(id, one line, home skill), so James can accept or reject them in one place.

| # | Proposed practice | Purpose | Motivating incident | Cost |
|---|---|---|---|---|
| P1 | Pre-flight gate: no PR touching `patches/` is merged until every script has been applied to the pinned sources and the output is pasted in the PR. | Catch a failed anchor or broken insert in minutes, not 3½ hours in. | `e0cc2f5`, `0220a49`, `a4048e7`. | Minutes per PR once the pinned sources are cloned. |
| P2 | PR description template with the risk block. | James sees the same eight things every time; requirement "show the reasoning" is met by default. | 205 PRs with no classification; the matrix is new. | One file (`.github/pull_request_template.md`), hard stop 5/6 to add. |
| P3 | One behaviour change per PR, batched per night: at most one MEDIUM-or-above player-visible change goes live per restart. | Makes "what broke last night?" answerable. Offers a way to settle the CHANGES.md contradiction. | 31 merges on 8 Nov; 23 on 21 Nov, the day lag spikes were being chased. | Slower delivery on busy days. |
| P4 | Experiment-setting lifecycle: an experimental value gets a comment with date, hypothesis, expected number and a review date; at review it is adopted, reverted or retired with the result written down. | Stops experiments becoming permanent by neglect. | Bot count 1,500 (#53), 1,250 (#57), 1,000 (9 Nov), 750 (#217); the "temporary" slow-query log added (`cc145e5`), removed (`ea01588`), added again (`9ba9f45`). | A few comment lines per experiment. |
| P5 | Rollback note in every MEDIUM-and-above PR. | The person on the spot at 4 am, or the next session, does not have to work it out. | `d5412a9` (19 Nov). | Two lines per PR. |
| P6 | Branch hygiene: delete a branch when its PR merges. | 229 remote branches on 2026-11-22, 202 already merged into `main`. Stale branches invite the wrong base. | `3a64277` (a merge between long-lived branches). | One GitHub setting; a one-off clean-up James must approve. |
| P7 | Retire `for-083` and its five feature branches. | README says it "goes away once the server moves to a newer release". Release tags show builds for .95, .112 and .114 since. | `ebc3c3d`. | James confirms no .83 server remains; delete six branches; edit README. |
| P8 | Snapshot the VM before a HIGH change goes live. | Makes I3 = 3 changes undoable within the 15-minute data-loss tolerance. | `d5412a9`. | A Proxmox snapshot and disk space; James's hands (hard stop 5). |
| P9 | State a range in the comment of every setting meant to be tuned. | The standard-change rule depends on "the range its comment states"; on 2026-11-22 the comments in `server-settings.txt` mostly record the reason and the old value, and few state an allowed range (the two bot-count lines changed by #217 state none). | Section 2, standard changes. | One pass over about 270 setting lines (count: `wildcard-settings-and-flags`). |
| P10 | Say which reading of "within one point of a band edge" is meant. | The confidence rule can be read as totals 8, 9, 12, 13 only (used here) or as 7 to 10 and 11 to 14. | Found while scoring #217. | One sentence in `change-risk.md` (hard stop 6). |
| P11 | No session starts, stops, installs, restores or hand-edits anything on the game VM, starts a `rebuild` run, or deletes or drafts a release, without James's say-so. | A merge is a deployment and there is no staging server; a finished build is a release patch night will install. | `d5412a9` (19 Nov: patch night brought the realm up on the wrong characters database). | Waiting for James on urgent fixes. |
