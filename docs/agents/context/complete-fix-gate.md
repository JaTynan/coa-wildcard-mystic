# Complete-fix gate: no ability ships half working

James, 17 Dec 2026 (decision in `../decisions.md`): "I would rather hold things back than half do them." Batches 15-16
shipped entries that reviews had flagged as partly fixed, and two follow-up PRs (#606, #607) were needed to finish
them. This gate stops that. It applies to every ability, talent, racial and Mystic Enchant fix PR.

## 1. Clause map in every PR (author)

For each entry, list every clause of its tooltip (the whole card, `@ext` lines included, paraphrased) and where each
one is handled:

| Entry | Clause (paraphrased) | Handled by | Copies covered |
|---|---|---|---|
| Example Talent | +8% damage per bleed, up to 40% | patch 55 `WcmeBloodthirstBleedPct` | stock, CoA twin, 6 thirst copies |
| Example Talent | heals on the next 3 hits | already live: core script `spell_warr_bloodthirst` | same |

- "Handled by" is a file and symbol, a SQL row, or "already live: <where>". Never "later", "follow-up" or "not done".
- "Copies covered" names every copy a Hero can get: talent ranks, Mystic Enchant copies (including enchants that
  teach the spell), Epic and Legendary twins, and same-name copies (`wcme_index.py name "<name>"`).
- A clause the entry depends on that lives in another ability (a buff it needs, a capstone that grants a state,
  a rank that never procs) is fixed in the same batch. Elemental Conviction needed Improved Judgements' Unsealed; it
  was only complete once that was fixed too.
- Numbers the tooltip leaves open get a sensible call, written in the map ("assumed: 10% per rank").

## 2. Unmapped clause blocks the PR (lead)

Before opening the PR, the lead reads every review, the auditor and the verifier for anything marked partly fixed,
missing, gap, or follow-up, and runs that list to zero. An entry that cannot be finished in the batch is **held**:

- its changes come out of the PR (no half fix ships, not even a harmless one);
- the ledger row gets triage `HELD` and `triage_detail` says what blocks it and what it needs;
- the PR's held list says why, in one line each.

Only a real design fork goes to James. Balance calls are never made on an ability that is still partly broken.

## 3. Verifier re-checks the map on the result (work-verifier)

The verifier is given the clause map and checks each row against the final head (or merged main), Mystic Enchant
and Epic copies included. Any row it cannot confirm in code or data is `incomplete`, and the PR waits. "Checked"
for an entry means every row of its map holds; anything less is reported per clause.

## 4. Ledger status

`IN-PR` means every clause is mapped and verified on paper. `HELD` means nothing of it shipped. There is no
partly-fixed state for a merged entry.
