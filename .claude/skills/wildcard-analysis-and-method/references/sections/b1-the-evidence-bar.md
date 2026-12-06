## B1. The evidence bar
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Proposed practice (not yet adopted by James).** *Purpose:* stop a fix being accepted because it is plausible.
*Incident:* on 8 Nov a database-connections change shipped for the slow character list on a reasonable
theory, and the wait stayed until the slow-query log found the real statement eight hours later; the 20 Nov
logging change (f9dc45a; no after-measurement, status OPEN) was followed by 2 to 5 s spikes on 21 Nov.

A cause is accepted when all four hold:

1. **One mechanism.** A single chain of cause and effect, specific enough to be wrong.
2. **It explains every observation, including the negatives.** List what did not change. For the lag spikes
   the record so far gives: the median stays near 36 ms; they happen with only 2 players on (and, on 22 Nov, with
   one); with nobody on there are none; worst ticks were 1.3 s (3 players, read around the cut from 1,250 to 1,000 on 9 Nov) and 2 to 5 s (2 players, read around the cut from 1,000 to 750 on 21 Nov); the record does not say which side of each cut the reading was taken on, so no conclusion about bot count follows. A mechanism that needs a second story for any of these is not the cause.
3. **It predicted a number before the run** (B2) and the number came in.
4. **It survived an assigned attempt to break it** (B3).

Until then, describe the cause as "candidate" in commits, comments and docs. This maps onto L5 of the risk
matrix: "a guess" scores 3, "plausible from the code" 2, "cause reproduced with evidence" 1.
