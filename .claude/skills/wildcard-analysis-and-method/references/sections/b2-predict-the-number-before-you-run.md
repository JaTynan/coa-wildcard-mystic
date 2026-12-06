## B2. Predict the number before you run
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Proposed practice (not yet adopted by James).** *Purpose:* make every experiment able to fail. *Incident:*
the comment added with view distance 150 is the good pattern already in the repo: "watch the tick summary ...
if spikes get worse, try 125" (7001de0). The wake-radius change stated its theory ("each extra player costs a
circle, not a zone") but no expected figure, and no after-measurement was recorded for the 5%-awake change
(240d773) or the logging change (f9dc45a).

Write this in the PR description or case file **before** the change goes live (copy from
`references/templates.md`):

```
Prediction (written <date/time>, before the run)
Mechanism:      <one sentence>
Baseline:       <metric> = <value>, measured <when>, <how long>, <players on>, <bots>
If I am right:  <metric> will be <number or range> within <time window>
If I am wrong:  <metric> will stay about <value>  (this must be a possible outcome)
Will NOT change: <metrics that must stay put if the mechanism is the only cause>
Undo:           <setting back to X at next restart | revert and rebuild>
Result (written after): <value>, <when>; prediction held | failed; next step
```

A prediction that cannot fail is not a hypothesis. "Should help with lag" fails this test; "99th percentile
tick falls from 586 ms to under 150 ms while the 95% figure stays within 10 ms of 69" passes it.
