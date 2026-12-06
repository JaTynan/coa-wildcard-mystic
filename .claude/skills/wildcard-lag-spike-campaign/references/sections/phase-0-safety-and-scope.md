## Phase 0: safety and scope
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


| Action | Rule |
|---|---|
| Reading logs, running the scripts on copies, reading sources | Free. Do it. |
| Any change to a setting, SQL, patch, addon or script | **Classify with wildcard-change-control first.** James merges. |
| A value change to a setting already in `server-settings.txt`, **inside the range its comment states** | Pre-approved "standard change" (LOW) per `change-risk.md`. |
| Bot count (`AiPlayerbot.MinRandomBots` / `MaxRandomBots`), `RecordUpdateTimeDiffInterval`, and any other setting whose comment states **no range** | **Not** a standard change. The bot-count comment (`server-settings.txt:505-506`) records history, not a range, as of 2026-11-22. Score it with wildcard-change-control; James merges. |
| A setting line that is **not yet** in `server-settings.txt` (most experiments here) | Not pre-approved. Score it. It acts on all 750 bots and can only be seen working live, so do not assume LOW. |
| C++ (a patch) | Scores high on "kind of change" and usually on "every tick"; expect HIGH with a patch-reviewer (Fable) review. A build takes about 3½ hours. |
| Patch night, the installer, `Restore-Official.cmd`, rollback, console/GM commands | **Hard stops** (1 and 5). James does these himself. Never from an agent session on its own. |
| Editing config files on the VM by hand | Never. `CHANGES.md` (DOCTRINE): "Nothing is edited on the running server by hand". Settings go in the repository and apply at the next start (go-live table: wildcard-run-and-operate). |

**Proposed practice (not yet adopted by James): the rules of the campaign.** Purpose: to be able to say which
change did what. Incident that motivates them: 21-22 Nov, when bot count, auction stock, the build, the
diagnostics and four core options all changed within a day and no clean "before" exists
(`references/timeline.md` section 3).

- **One change per night.** The 4 am patch night applies it; the next evening tests it. If anything else merged
  that day changes load, the night is void: say so in the campaign log.
- **Write the prediction before the run** (template in `references/templates.md`). An experiment without a
  written prediction is a look, not a test.
- **The campaign log** is the PR description of each experiment (template: `references/templates.md` section 1).
  To read earlier entries: `gh pr list -R JaTynan/coa-wildcard-mystic --state all --search "lag campaign"`.
  (Also proposed: one running file `docs/lag-campaign-log.md`, so the record is in the repository. It does not
  exist as of 2026-11-22.)

Two things that are not proposals:

- **Do not copy log files into the repository** (it is public). Quote a few lines at most.
- CHANGES.md says changes go in as one PR per patch night (DOCTRINE); in practice many PRs merge per day
  (PRACTICE). For this campaign that matters: check `git log origin/main --since=yesterday` before trusting any
  evening as "one change".
