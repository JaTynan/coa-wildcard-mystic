## The frontiers
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Each has its own file with the same eight parts: goal and owner, where it stands, why it falls short, the asset,
first three steps, a falsifiable milestone, wrong paths, dependencies.

| # | Frontier | Whose goal | One-line state today | "You have a result when ..." (short form) | Read this when |
|---|---|---|---|---|---|
| F4 | [A lag budget and regression gate](../f04-lag-budget-and-gate.md) | James, priority 1 | Measuring exists since 21 Nov; no pass/fail number, no check after a patch night | 14 evenings with players on each get an automatic PASS/FAIL against a written budget | planning anything after the live spike hunt, or defining "is it laggy" as a number |
| F1 | [Minutes-not-hours feedback for C++](../f01-fast-cpp-feedback.md) | Pipeline (James's biggest pain) | Nothing runs on a PR; anchors, compile and start-up are all found inside or after a 3½ h build | 10 patch PRs in a row get an anchor verdict in under 10 minutes; a one-file change builds on the VM in under 15 | a build failed late, or someone asks how to test a patch before pushing |
| F2 | [A self-proving overnight deploy](../f02-self-proving-deploy.md) | Pipeline | Start check is "world came up on the right core and lived 60 s"; fallback is the official server only | 3 of 3 drills with a deliberately broken change end on the last good state inside 30 minutes, no human | anyone says "LOW is automatic", "4:37 check" or "rollback" |
| F3 | [Player issue to overnight fix](../f03-issue-pipeline.md) | James, goal A | Relay built; triage, fix and automatic path NOT BUILT YET | 20 issues triaged with zero false LOW, and the first LOW fix goes live with no human touch | designing triage, the threat model, or the metrics for phase 2 |
| F5 | [Bots and the console as testers](../f05-bots-as-testers.md) | Pipeline, serves B | No automated functional test; console cannot run `.aura`, `.cast` or `.list auras` | 20 enchants of one type checked by script in under 10 minutes, agreeing with hand tests on at least 19 | someone proposes "let a bot test it" |
| F6 | [Complete the enchant restoration](../f06-enchant-restoration.md) | James, goal B (priority 3) | 1,565 enchants carry a fix; 45 of those have a test note (2.9%) | untested fixed rows fall from 1,520 to under 760 in 30 days, with zero rows changed without a note | choosing the next enchant batch or handler |
| F7 | [Re-balancing with data](../f07-rebalance-with-data.md) | James, goal C | No telemetry pack; pick data is in the database, use data is nowhere | 4 weekly packs in a row, and one balance change whose effect shows in the next pack | telemetry, the monthly balance review, the ~2,000-ability review budget |
| F8 | [Retention features chosen by evidence](../f08-retention.md) | James, goal D | Many features shipped; no measure of whether friends come back | 8 weekly lines of the same three numbers, and one roadmap choice justified by them | deciding what to build next from the roadmap |
| F9 | [The custom launcher](../f09-launcher.md) | James, goal E | Self-update and file sync built; news only on the website; issues only in game | every friend on the newest launcher within 7 days, and one issue filed from the launcher | launcher, website news, out-of-game issue reports |
| F10 | [Technical reviews with no behaviour change](../f10-technical-reviews.md) | Pipeline (change source 3) | One success by hand (the 40 s character list index); no method for proving "nothing changed" | 3 changes merged, each with a before/after equivalence proof a reviewer can re-run | DB optimisation, patch tidy-up, anchor robustness, dead settings |
| F11 | [Sustainability](../f11-sustainability.md) | James (the archaeology purpose), pipeline | Sources of truth are a private JSON on the VM, a Wayback capture and upstream repos | a restore drill rebuilds a working server from archived inputs alone | upstream risk, archiving, surviving a CoA core update |

For the **live** lag-spike hunt use `wildcard-lag-spike-campaign`. F4 is what comes after it: keeping lag fixed.
The lag pass/fail numbers have one home, the campaign's proposed exit metric; F4 states none of its own.
