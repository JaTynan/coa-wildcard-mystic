# Brief: <agent>, <one job in five words>

Copy this for every agent run and fill it in; send nothing else. Keep it under one screen. The agent reads what is
listed under Inputs and no more. Rules behind it: `docs/agents/review-budget.md`, rules 4 and 5.

## Job
One sentence: the single thing this run does, and the question it answers.

## Inputs
- Working (this run): `<branch, PR number, or file>` lines `<from>-<to>`
- Working (this run): `<extract the lead prepared, e.g. /tmp/batch.csv or the ledger rows by id>`
- Reference (every run): `docs/agents/context/<pack>.md`
- Reference (only if needed): `<one skill section or worked example>`

Do NOT load: <what an eager agent would wrongly pull in. Usually: the whole ledger, the whole of patch 55, other
skills' front pages, earlier reviews of this pull request, files outside the list above>.

## Limits
- Searches: use `tools/agents/wcme_index.py` first; at most <n> searches after that.
- Stop and report instead of widening scope when an input is missing or the job turns out to be a different one.

## Output
- Where: `<a file path, or "the reply only">`
- Shape: `<the reply shape in the agent's file, or the table columns wanted>`
- Length: at most <n> lines.

## Verdict
The lead acts on one line and reads the rest only when that line is not a clean pass.

- An agent whose file fixes a reply shape keeps it; its verdict line is the one read (`work-verifier` Verdict,
  `security-reviewer` Verdict, the first line from `locator` and `patch-night-checker`).
- Any other run starts its reply with `pass` or `fail: <why, in under 20 words>` and nothing else on that line.
- A run that writes a report file puts the same line first in the file.
