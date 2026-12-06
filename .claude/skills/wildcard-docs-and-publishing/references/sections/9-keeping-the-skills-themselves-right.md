## 9. Keeping the skills themselves right
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


- Skills live in `.claude/skills/<skill-name>/SKILL.md`, with long lists in `references/` and scripts in `scripts/`.
  Agents live in `.claude/agents/`; their one-page context packs in `docs/agents/context/`.
- Every skill ends with **"Provenance and maintenance"**: the date its facts were checked and one-line commands to
  check them again. Before relying on a number or a line reference in a skill, run its command.
- **One home per fact.** If a fact belongs to a sibling skill, link to that skill by name; do not copy it.
- **Editing a skill, an agent file or a context pack is a change to the agents' instructions: hard stop 6**
  (DOCTRINE). It is HIGH, never automatic, and waits for James. Open it as its own skill-maintenance PR,
  say which fact was wrong and how you checked the new one, and add `Changelog: skip`.
- **Generated reference files inside a skill follow the same rule.** The settings catalogue
  (`wildcard-settings-and-flags/references/settings-catalogue.md`) is regenerated when that skill is maintained,
  in a skill-maintenance PR (hard stop 6), **not** in every settings PR. A settings PR does not touch
  `.claude/skills/`; it runs `settings_catalogue.py --lint` only. So a one-line value change can still be a
  standard change.
- A skill must never contradict `README.md`, `CHANGES.md` or `docs/agents/context/change-risk.md`. If it does, the
  skill is wrong; fix the skill. If the doc is the one that is out of date, fix the doc first (it is the doc of
  record), then the skill.
- Label anything that is good practice but not written in the repository as
  **"Proposed practice (not yet adopted by James)"** with its purpose. Do not present a proposal as a rule.
- The same public-repository rules apply to skills: no secrets, no client data, no verbatim tooltip text.

A known disagreement, stated, not resolved: CHANGES.md says changes "go in as **one PR per patch night**". History
shows many small PRs merged per day (31 on 8 Nov 2026, 23 on 21 Nov). The README's "Branches" section describes the
practice: "Any other branch is a single change with its own pull request". Which one is the rule is James's call;
sibling `wildcard-change-control` is the home for that question.
