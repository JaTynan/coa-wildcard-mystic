# Ability fix playbook: triage, then fix in groups

How fix wave 2 works since 4 Dec 2026 (James asked for cheaper investigation without losing quality). Read with
`../review-budget.md` and `mechanics-map.md`.

## 1. Every entry has a triage call in the ledger

`docs/audits/ability-ledger.csv` columns `triage` and `triage_detail` hold what fix each entry needs. The calls were made
by a cheaper model from the audit notes and the spell data (4 Dec, 1,185 entries); about 3 in 4 data calls held when an
Opus fixer checked them. A fixer always confirms the call before writing anything; a wrong call is skipped with one line.

| Call | Means | Batch it how |
|---|---|---|
| DATA-PROC | a `spell_proc` row alone | data batches of about 25 |
| DATA-ACTION | `spell_proc` + action or rule row | data batches |
| DATA-LINK | an aura link or linked spell | data batches |
| DATA-MODIFIER | a `spell_dbc`, `spell_bonus_data`, `spell_threat` or `spell_custom_attr` change | data batches |
| CODE-IDS | an existing script or core rule already does it but lists only some copies | grouped by the script: one change fixes all |
| CODE-NEW | new C++ | small code PRs (about 10), chosen by what players use |
| BADREF | a spell or creature it needs does not exist | James decides: rebuild, or drop the clause |
| JAMES | tooltips conflict or the intent is unclear | one question at a time |
| ALREADY-OK | already works on main | needs an in-game check, not a fix |

Re-triage with `docs/agents/context/ability-fix-playbook.md` section 4 when the audit note and the call disagree.

## 2. A fix batch

- Pick rows: `python3 -I tools/agents/pick.py --call DATA-PROC,DATA-ACTION --count 25 --out /tmp/batch.csv`; give the
  agent that file only.
- Model: data batches on Sonnet with the index cards; code batches and every review on Opus; Fable only where
  `change-risk.md` says.
- The agent reads `mechanics-map.md`, one worked example file for its fault, and each entry's card
  (`wcme_index.py card <entry>`). It does not read whole files, the whole ledger or the whole of patch 55.
- Data only: one file per batch (`sql/enchants/NNN-...sql`), everything owned, `sqlcheck.py` PASS, no build. Code: its
  own section, preflight PASS and the syntax check (wildcard-patch-authoring).
- The PR table has one row per entry: entry, before, change, copies covered, needs build, test, "triage right?".
- Do not edit the ledger in the batch; the lead updates the rows after the merge.

## 3. Checks, scoped

- One combined review for code PRs (`patch-reviewer`); data-only PRs skip it and get the final check only.
- One `work-verifier` at the end, told to run `sqlcheck.py` on the PR's files only, not to replay everything.
- Wording, counts and notes after the check: the lead reads the diff; no second check.

## 4. Triage brief (for re-runs)

Classify each row into one call above, from the audit note plus the card. Before calling DATA-MODIFIER on a class mask
or a stack count, check it on the card (the audit misread several). Call CODE-NEW when a condition is a weapon
imbue, an amount to pass on, memory (stacks, "the last spell"), or a trigger the tables lack (aura removal, kill,
stance change). When unsure between two calls, pick the costlier one and say low confidence.

## Costs measured on 4 Dec (tokens)

| Approach | Per fix |
|---|---|
| Investigate each entry from scratch (batches 1-2) | 34-44k |
| Triage on Sonnet, then an Opus data batch | about 20k, before the index existed |
| Triage itself | about 1k per entry |
