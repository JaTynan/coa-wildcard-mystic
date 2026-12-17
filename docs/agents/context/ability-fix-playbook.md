# Ability fix playbook: triage, then fix in groups

How fix wave 2 works since 4 Dec 2026 (James asked for cheaper investigation without losing quality). Read with
`../review-budget.md` and `mechanics-map.md`.

## 1. Every entry has a triage call in the ledger

`docs/audits/ability-ledger.csv` columns `triage` and `triage_detail` hold what fix each entry needs. The calls were made
by a cheaper model from the audit notes and the spell data (4 Dec, 1,185 entries); about 3 in 4 data calls held when an
Opus fixer checked them. A fixer always confirms the call before writing anything; a wrong data call goes to the paired code PR with one line.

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
| HELD | unfinished in its batch | nothing shipped; `triage_detail` names the blocker |

Re-triage with `docs/agents/context/ability-fix-playbook.md` section 4 when the audit note and the call disagree.

## 2. A fix batch

- Pick rows: `python3 -I tools/agents/pick.py --call DATA-PROC,DATA-ACTION --count 25 --out /tmp/batch.csv`; give the
  agent that file only.
- Model: see section 5.
- The agent reads `mechanics-map.md`, one worked example file for its fault, and each entry's card
  (`wcme_index.py card <entry>`). It does not read whole files, the whole ledger or the whole of patch 55.
- Data only: one file per batch (`sql/enchants/NNN-...sql`), everything owned, `sqlcheck.py` PASS, no build. Code: its
  own section, preflight PASS and the syntax check (wildcard-patch-authoring).
- The PR table has one row per entry: entry, before, change, copies covered, needs build, test, "triage right?".
- Do not edit the ledger in the batch; the lead updates the rows after the merge.
- Patch notes: one `Changelog:` line per changed entry, tagged with its ledger class, in plain player words
  (`fix: [Warlock] Backdraft | now also shortens Beam of Hatred`). Code PRs add `[With the next server build]`.
  Format in `docs/website-guidelines.md`; no summary line.
- Paired code PR (James, 9 Dec): the entries the data batch finds need C++ go into a code PR opened with it (about
  10, its own patch 55 section), not back to the ledger as skipped. The data author writes each one's hook and design
  in its report so the code author starts from it. The data PR may merge first; the code PR follows with the build.

## 3. Checks, scoped

- One combined review for code PRs (`patch-reviewer`); data-only PRs skip it and get the final check only.
- One `work-verifier` at the end, told to run `sqlcheck.py` on the PR's files only, not to replay everything.
- Complete-fix gate (17 Dec): clause map per entry; nothing half-fixed ships: `complete-fix-gate.md`.
- Wording, counts and notes after the check: the lead reads the diff; no second check.

## 4. Triage brief (for re-runs)

Classify each row into one call above, from the audit note plus the card. Before calling DATA-MODIFIER on a class mask
or a stack count, check it on the card (the audit misread several). Call CODE-NEW when a condition is a weapon
imbue, an amount to pass on, memory (stacks, "the last spell"), or a trigger the tables lack (aura removal, kill,
stance change). When unsure between two calls, pick the costlier one and say low confidence.

## 5. Which model does what (cheapest that holds, escalate on failure)

| Work | Model | Escalate to |
|---|---|---|
| Finding a location the index did not answer (`locator` agent) | Haiku | Sonnet only if two locator runs come back NOT FOUND |
| Reading logs, patch-night checks (`patch-night-checker`) | Haiku | Opus `incident-investigator` if it reports PROBLEM |
| Triage of ledger rows | Sonnet | - |
| Data fix batches, with index cards | Sonnet | Opus for any entry the batch skips as "not data after all" |
| Code fixes, every review, `work-verifier` | Opus | Fable only where `change-risk.md` says |

A review that fails twice on the same point goes up one model; nothing starts on a higher model "to be safe".

## 6. Lookups: index first, locator second, full search last

Order for any "where is it / what is it" question:

1. `wcme_index.py card` (an entry), `related` (what it triggers, what triggers it, linking rows, scripts, what
   changes it by class mask), `similar` (spells built the same way, with their triage: "broken the same way"),
   `symbol` (a C++ function, class or spell script: defined, bound, used).
2. If the index cannot answer, the `locator` agent (Haiku): it returns at most 12 `file:line` lines.
3. A free search by the working agent itself only when the locator says NOT FOUND.

Cost rules, so the index never costs more than the search it replaces:

- Every index command prints at most 40 lines (cards 120) and says what it left out; raise `--limit` or `--each`
  only for the one item that needs it. A card is about 2k tokens; one unguided search of the core is 10-30k.
- Build once per session (about 90 s), after a pull run `refresh` (about 1 s). Agents never rebuild; the lead does.
- Every lookup is logged. `wcme_index.py stats` shows lookups, hit rate, average lines and how often output was cut.

Keeping it worth it (the lead, at the end of each work block, with the handoff update):

- A locator reply with `INDEX GAP: yes` goes on the handoff issue's "Index gaps" line. The same gap twice means it
  joins the index in the next tools PR; once is noise.
- In `stats`, a command with under 50% hits or over 60 average lines after 20 lookups is fixed or removed.
- Things that change every week stay out of the index (logs, timings, PR state): the index holds only facts that
  are stable between builds.
- Known blind spot: references are found by spell ids of 4 or more digits, so the oldest spells (ids under 1000,
  such as Power Word: Shield 17) show no `where` lines. Their script bindings, triggers and class masks still show
  in `related`; search for them by name.

## Costs measured on 4 Dec (tokens)

| Approach | Per fix |
|---|---|
| From scratch (batches 1-2) | 34-44k |
| Sonnet triage, Opus data batch | ~20k (pre-index) |
| Triage alone | ~1k per entry |
