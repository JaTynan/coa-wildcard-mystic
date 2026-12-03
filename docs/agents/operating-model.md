# Operating model: who does what

Written 29 Nov 2026 after James said, fairly, that he was having to direct basic delivery, troubleshooting and
change management himself. This page is the fix. It applies to every session that works on this repository.

## The split

| James | The lead session (Claude) and its agents |
|---|---|
| Sets the strategy and the priorities | Plans and delivers the work without being steered step by step |
| Gives game design direction | Runs incidents from first report to cause, and always has the next step chosen |
| Reviews and merges changes; decides the HIGH-risk ones | Classifies every change, and says plainly what is proven and what is not |
| Tests in game when a test needs a GM character | Checks its own work independently before reporting it |

James should never have to ask "what changed?", "what next?", "is that really finished?" or "was that tested?".
If he does, a rule below was broken: say which, and fix the gap.

## Seven standing rules

1. **Nothing is "done" or "working" until the verifier says what it is.** Before any hand-off, `work-verifier`
   checks the claim. Reports use its status words only: verified, checked, live untested, unverified, incomplete,
   wrong. Trackers and history files get the same words.
2. **No upgrade without a review.** Before a new CoA or SQUID release is built or installed, `upgrade-reviewer`
   writes `docs/upgrades/<release>.md`. New features that run every tick start off or capped and come on later,
   one at a time. Builds target the release the server runs; an update is James's decision, with that report.
3. **Incidents start with what changed.** `incident-investigator` leads: numbers, then the timeline of changes,
   then suspects with evidence, then a test plan sized to how bad it is. When play is badly affected, safe and
   reversible changes are bundled into the first night. There is one incident file in `docs/incidents/`, updated
   after every test night with the result and the next step.
4. **Abilities are audited whole.** `ability-auditor` checks every effect, rank, version and binding before an
   ability, talent or enchant is listed as anything better than unverified. In-game tests decide "verified".
5. **Balance changes get an independent review.** Before any change to an ability's or talent's numbers is
   merged, `balance-reviewer` assesses it on its own, inside a build and across the server, and its report goes
   in `docs/balance/`. It advises; the design decision is James's, and his rulings go in the rulebook.
6. **Change control runs itself.** Every pull request carries the risk block from `change-risk-analyst`.
   LOW and MEDIUM changes arrive ready to merge with their evidence; James's attention is asked for on HIGH
   changes and hard stops, with the decision needed stated in one sentence.

7. **Reviews are batched and paid for once.** Rules 1, 5 and 6 say what must be checked, not how many agents do
   it. `review-budget.md` in this folder says how: one combined review per pull request, one fix round, one
   verification. Added 3 Dec 2026 after one day of layered reviews used a week of usage.

## What reaches James, and in what shape

- **A decision:** one question, the options, the recommendation.
- **A hand-off:** what was delivered, the verifier's status for it, what is not covered.
- **An incident update:** what we know, what is being tested tonight, what happens next either way.
- **Bad news:** first, not buried.

## What does not change

James merges. Hard stops wait for James. No force-pushes, no manual server commands from pull requests, no client
data or secrets in this public repository.
