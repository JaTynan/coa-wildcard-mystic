# Work board

The lead session keeps this current. One line per stream: where it is, what happens next, and what (if anything)
is waiting on James. Order is priority order. Last updated 29 Nov 2026.

| # | Stream | State | Next step (lead session) | Waiting on James |
|---|---|---|---|---|
| 1 | Lag since the 19 Nov update | Baseline with the refresh cap went live 29 Nov 1:15 pm (patch night run by hand; settings confirmed in the log). The monitor table was lost at the restart (#320 fixes that). Incident file: `docs/incidents/2026-11-19-lag-after-update.md` | Mon 7 am: baseline result against both predictions, next night's change proposed as a ready PR | Play as normal tonight; merge the nightly PR |
| 2 | Agents and standing rules | PR #316 open, not yet run | After merge: first runs of `work-verifier` and `ability-auditor`, fix what they show in the agents themselves | Merge #316 |
| 3 | Builds target the running release | PR #313 open | Pre-flight against the running release once merged | Merge #313 after the baseline result |
| 4 | Ability and talent review | Earlier passes recorded statuses without a full check | `ability-auditor` over the example builds' core abilities first, then class by class; tracker statuses corrected to the verifier's words | In-game tests when a batch is ready |
| 5 | Balance pass | Reviewer defined (35% band; solo, group PvE, PvP; example and Wrath builds). Starts after stream 4 has audited the same abilities | Stand-alone check of the example builds' core abilities, then the outlier list for James | Decisions on outliers |
| 6 | Website | Build tools merged (#312), not independently checked | `work-verifier` on #312; fix gaps it finds | Nothing |

Rules for this board: lag keeps first call on any night's test slot. Balance never runs ahead of the audit: a
number is not tuned before it is known to work. One decision at a time goes to James, the most blocking first.
