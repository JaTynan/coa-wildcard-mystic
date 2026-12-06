## B8. How this plugs into change control and the Fable budget
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Doing this | Moves this score | From to |
|---|---|---|
| Mechanism reproduced with a log line or a test (B1) | L5 Understanding | 3 or 2 to 1 |
| An automatic check or a recorded test proves it (B2 result) | L4 Proof before going live | 3 to 2, or 1 when automatic |
| Experiment as a setting, not C++ (B4) | L1 Kind, I3 Undo | 3 to 1; 2 to 1 |
| Reusing a pattern that went in cleanly (B6) | L6 Precedent | 3 to 1 or 2 |
| Gate in front of the expensive work (Recipe 10) | L3 Where it runs | stays 3 if per tick: say so honestly |

Likelihood totals 6 to 8 are low, 9 to 12 medium, 13 to 18 high. Two points off L4 and L5 is often the
difference between bands, and so between "James merges" and "Fable review, then James merges". Do not score
your own change: the `change-risk-analyst` does, "from evidence in the diff and the code it touches". Your job
is to put the evidence where it can find it: in the PR description.

Note on L4: "an automatic check proves it" needs a check that exists. As of 2026-11-22 the only CI is the build
workflow and no automated tests exist, so most changes cannot honestly score L4 = 1 yet; see
`wildcard-validation-and-qa`.

**Fable budget.** A case file prepared with this method is short because the work is done: the question is one
sentence, every fact has a source, the unknowns say what would close them. That is what "Fable never gathers
its own context" needs. If you cannot fill "What we know" with sourced facts, you are not ready to spend a call.
