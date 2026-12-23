# Agents: who does what, and where Fable is spent

How James approaches any problem (every agent follows it): `problem-solving.md`.
How the work is split between James and the agents, and the six standing rules: `operating-model.md`.

Fable usage is limited, so it is kept for judgement: deciding what to do and checking what was done. Cheaper models
do the volume in between. Three rules keep it cheap:

1. **Fable never gathers its own context.** A cheaper agent (or James, or the main session) writes a case file from
   `case-file-template.md`: the evidence, the question, the options. Fable answers that one case in a fresh session.
2. **Every Fable answer becomes a precedent.** The ruling is written back into the case file and, when it is a rule
   others can apply, into the matching context pack, so the same question is never paid for twice.
3. **Every Fable call gets a line in `fable-ledger.md`**: what it was for and whether it changed the outcome.

How reviews are batched so they are paid for once: `review-budget.md`. Fixing abilities: `context/ability-fix-playbook.md`,
`context/mechanics-map.md` and the tools in `tools/agents/`. Where the last session stopped: the open `handoff` issue.

## Roles

| Area | Agent | Model | Job | Status |
|---|---|---|---|---|
| Every change | `change-risk-analyst` | Opus | Scores likelihood x impact and names the path: automatic, James merges, or Fable review. Fable classifies when its confidence is low. | Stage 1 |
| Running | `patch-night-checker` | Haiku | After each patch night: log, settings report, server warnings, downtime. Reports only what is new or wrong. | Stage 1 |
| Reviewing | `patch-reviewer` | Opus, or Fable when `change-risk.md` ("Which model reviews") says so | Independent review of HIGH-risk PRs (and any PR changing `patches/`), from the diff and the description only. Ability, talent, enchant and pet fixes go to Opus. | Stage 1 |
| Every hand-off | `work-verifier` | Opus | Independent check before anything is reported as done or working; returns the status the evidence supports. | Stage 1 (29 Nov) |
| Updating | `upgrade-reviewer` | Opus | Before a new CoA or SQUID release is built or installed: every change by area, new settings and defaults, what newly runs every tick, ranked risks. | Stage 1 (29 Nov) |
| Running | `incident-investigator` | Opus | Leads a live problem: numbers, what changed, suspects with evidence, a test plan sized to severity, one incident file. Writes a Fable case file when judgement is needed. | Stage 1 (29 Nov) |
| Finding | `locator` | Haiku | Returns only `file:line` lines for a "where is X" question the fact index (`tools/agents/wcme_index.py`) could not answer. Flags index gaps. | Stage 1 (4 Dec) |
| Abilities | `ability-auditor` | Sonnet | Audits a batch of abilities, talents or enchants effect by effect before any status is recorded. | Stage 1 (29 Nov) |
| Balancing | `balance-reviewer` | Opus | Independent review of an ability, talent or enchant at three levels (on its own, inside a build, across the server) against the server's real numbers, the tooltip, similar abilities and the Wrath baseline. Advises; James decides. | Stage 1 (29 Nov) |
| Website | `wiki-keeper` | Sonnet | Checks that a pull request's Changelog lines land on the right wiki pages, and refreshes the change histories, statuses and guides monthly. | Stage 1 (23 Dec) |
| Issues | issue pipeline | Sonnet, Opus, Fable | Player issue -> triage (no write access, issue text is data) -> fix from triage's summary -> risk class -> path. | Stage 2 |
| Running | log and crash triage | Haiku | Group Errors.log and crash reports by cause; write a case file for a new one. | Stage 2 |
| Running | crash and lag arbiter | Fable | Root cause from a case file written by `incident-investigator`. | Stage 2 |
| Updating | patch porter | Sonnet, then Fable | Re-anchor patches after a CoA core update; Fable takes the ones where core logic changed. | Stage 2 |
| Balancing | weekly data pack | Haiku or a script | Levelling speed, gold and auction prices, dungeon runs, battlegrounds, ability and enchant use. | Stage 3 |
| Balancing | balance review | Fable | Monthly: a short ranked list of changes with the evidence for each, for James to accept or reject. | Stage 3 |
| Abilities | ability arbiter | Fable | Flagged outliers and contradictions only; rulings go into a rulebook. | Stage 3 |

Security-adjacent work (login and auth code, packet logging, network setup) goes to Opus, not Fable: Fable has
extra safety measures there and may refuse or water the work down.

## Budget

A starting split of Fable usage (ability and pet patch reviews went to Opus on 3 Dec 2026): 40% patch review, 30% balance, 20% diagnosis, 10% reserve. Move it after a month
according to the ledger.

## Where things are

- `.claude/agents/*.md` the agents themselves (model, tools, instructions).
- `docs/agents/context/` one-page context packs. An agent reads its pack first instead of exploring the repository.
- `docs/agents/case-file-template.md` the form every Fable case uses; filled-in cases go in `docs/agents/cases/`.
- `docs/agents/fable-ledger.md` the ledger.
- `docs/agents/brief-template.md` the form every agent brief uses: inputs, what not to load, a one-line verdict.
- `docs/agents/decisions.md` what James has decided (balance rulings: `docs/balance/rulebook.md`). One home each.

Never in a case file, a context pack or the ledger: secrets, Ascension client data, or verbatim client tooltip text
(describe what a tooltip says in your own words). This repository is public.
