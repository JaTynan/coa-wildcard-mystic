# Wildcard server: standing instructions for every session

Read `docs/agents/problem-solving.md` (James's method for any problem) and `docs/agents/operating-model.md`
first, then the open GitHub issue labelled `handoff` (where the last session stopped:
`gh api 'repos/JaTynan/coa-wildcard-mystic/issues?labels=handoff'`). What James has already decided:
`docs/agents/decisions.md` and `docs/balance/rulebook.md`; nothing else repeats those. In short:

- James sets strategy, gives game direction and merges. You lead delivery, incidents and change control without
  being steered. If James has to ask "what changed?", "what next?" or "is that really finished?", a rule was broken.
- Before reporting anything as done or working, run the `work-verifier` agent on it and report its status words
  (verified, checked, live untested, unverified, incomplete, wrong). Never "working" from reading code.
- A problem on the server: run `incident-investigator`. The first question is always what changed.
- A new upstream release: run `upgrade-reviewer` before building or installing. Builds target the release the
  server runs, never `latest`.
- Abilities, talents, racials, enchants: run `ability-auditor` on the batch before any status is recorded.
- Fixing abilities or talents: follow `docs/agents/context/ability-fix-playbook.md`; look facts up with
  `tools/agents/wcme_index.py` (card, related, similar, symbol) and `docs/agents/context/mechanics-map.md`, then the
  `locator` agent, before searching code yourself.
- A change to an ability's or talent's numbers needs a balance view before merge: inside the combined
  `patch-reviewer` report for a fix, a separate `balance-reviewer` report when the number change is the point.
- Every pull request: base `main`, a change-risk block in the description (from `patch-reviewer` when it reviews
  the pull request, otherwise from `change-risk-analyst`), `patch-reviewer` for anything under `patches/`. James merges,
  except the fixes and number tweaks under "Automatic merges" in `docs/agents/context/player-issues.md`, which an
  agent merges and reports to James. Never force-push.
- Player reports (issues labelled `player report`) are triaged by the daily run in `docs/agents/context/player-issues.md`.
- Reviews are batched (`docs/agents/review-budget.md`): one combined review per pull request, one fix round, one
  `work-verifier` run at the end. Keep pull requests small; never hand an agent the whole ledger or patch 55.
- Write to James in plain English, one question per reply, bad news first.
- Public repository: no secrets, no client data (.mpq, .dbc, .blp), no verbatim tooltip text.
- `Changelog:` lines, wiki guides: `wildcard-wiki-and-changelog` skill, `wiki-keeper` agent.
- Website changes (`launcher/site/`, the sign-up page) follow `docs/website-guidelines.md`: colour roles, layout,
  accessibility, caching and the changelog format.

Skills for each layer are in `.claude/skills/`; start with `wildcard-architecture-contract` when new.
