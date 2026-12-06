## 10. Proposed practices (not yet adopted by James)
<!-- checked: 2026-12-04 427c234 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Each is a suggestion with its purpose and the incident behind it. None is an existing rule.

| Proposed practice (not yet adopted by James) | Purpose | Motivating incident |
|---|---|---|
| Run `check_client_web.py` before every PR that touches `launcher/`, `signup/`, `addon/` or `client-patch/` | catch a broken version line, `.toc`, pin or generated-file drift in seconds | five launcher fixes in two days (7-8 Nov, PRs #65-#74) |
| Parse-check `launcher/*.ps1` in `FetchRepo` the way `patch-night/*.ps1` already is, and keep the old copy if it fails | a broken launcher must not self-update onto every PC | weak point 1; patch night already does this for itself |
| Test a launcher change against a real folder with a `CoAClient` (46 GB totals, real file names) before merging | the overflow, the date bug and `web.config` only showed with the real client | `99f4fa7`, `4168ff5`, `c3b4125` |
| When a twin link changes in `sql/enchants/`, change `TooltipData.lua` in the same PR, and record how the two data files are generated | the generator is not in the repo | `references/addons.md` |
| Build client patches in a scratch folder outside the repository | the builders write `Spell.dbc` into the current folder | client data must never be committed |
| Write PR titles (or a `Changelog:` line) for players | they are shown on the website verbatim | flow D |
| Add a `.gitattributes` to fix line endings per file type | stop whole-file diffs | weak point 7 |

Adopting any of these that touches patch night, secrets or the network is itself a hard-stop change.
