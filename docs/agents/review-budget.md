# Review budget: how reviews are batched

Written 3 Dec 2026 (James asked for it). Fix wave 1 put four pull requests through about 30 agent runs in one
afternoon: three separate reviewers per pull request, a check after every small fix, and author agents restarted
five or six times each. It used roughly a week of usage. The reviews found real faults, so the checks stay. What
changes is how many agents run them and how much each one reads.

## The rules

1. **One combined review per pull request.** For an ability, talent, enchant, pet or item pull request,
   `patch-reviewer` does the code review, the ballpark balance view and the risk block in one pass and one report.
   Run `balance-reviewer` separately only when a number change is the point of the pull request or the combined
   review asks for it in writing. Run `change-risk-analyst` separately only when the reviewer says its own block
   has low confidence.
2. **One fix round.** Wait for every review of a pull request, put all findings and any decision from James into
   one numbered list, and send it once. A late finding goes on a follow-up list, not into a new round, unless it
   is a crash, lost functionality or a hard stop.
3. **One verification, at the end.** `work-verifier` runs once per pull request, after the fix round, on the
   whole pull request. No re-check after a wording, comment, count or description fix: the lead session reads
   that diff itself. A second verification only when the first returned `wrong` or `incomplete` on code or SQL,
   and then on the changed lines only (give it the two commit ids).
4. **Fresh agents, short briefs.** Do not resume an author agent more than once: each resume carries its whole
   history and costs more than the last. Start a new agent with the numbered list, the branch, the files and the
   rules. A brief is a copy of `brief-template.md`: the files and line ranges to read, what not to load, and a
   one-line verdict first.
5. **Nobody reads the whole ledger or the whole of patch 55.** Give an agent its own ledger rows (grep by id) and
   its own section of a patch. The lead session prepares that extract; it is cheaper than every agent finding it.
6. **Small pull requests.** At most about 10 abilities or about 300 added lines of C++ each. Wave 1 groups had 20
   to 28 abilities and each needed three rounds; smaller ones finish in one.
7. **Fable only where the rule requires it** (`context/change-risk.md`, "Which model reviews"), once per pull
   request, on the final head, from a case file or a named list of questions. Not for a recheck of a fix round.
8. **The lead session does small work itself.** A one-file edit, a description fix, a grep or a count does not
   need an agent.
9. **At most four agents running at once,** and none started while the usage limit is close: an agent that
   dies half way still cost its tokens.

## What a pull request costs under these rules

| Step | Agents |
|---|---|
| Author (one group, small) | 1 |
| Combined review | 1 (plus Fable only if the rule requires it) |
| Fix round | 1 fresh agent, or the lead session if small |
| Verification | 1 |

Three or four runs for a pull request, against seven to ten in wave 1.

## Keeping what agents load small (4 Dec 2026)

Skills used to load whole (25-44 KB each). Each `SKILL.md` is now a front page (routing, start here, an index of
sections with a line on what each holds), and each section is its own file in `references/sections/`, read only
when needed. Front pages went from about 97,000 words in total to about 16,000, with no text removed.

- A pull request that edits `CLAUDE.md`, a skill, an agent file or a context pack runs
  `python3 -I tools/agents/budget_check.py` and stays within budget (front page 1,300 words, section 2,500, other
  reference file 6,000, agent file 1,500, context pack 1,200, other docs/agents file 1,000, CLAUDE.md 400).
- New material goes into the section file it belongs to; the front page only gains an index row. A section that
  passes its budget is split in two along its `###` headings.
- Correct, don't append: when a dated fact changes ("as of 2026-11-22"), replace the line and its date. A
  correction added under an old line doubles the cost of reading both.
- Descriptions count too (6 Dec 2026): every session loads the description of every skill and agent, used or not.
  Each is at most 250 characters: what it is for and when to load it. Detail belongs on the front page.
- The same pull request runs `path_check.py` (every path named exists), `skills_index.py --check` (the skills table
  is generated from the descriptions) and `stale_check.py --unstamped` (every skill page has its `checked:` line).
- Before trusting an old page, run `stale_check.py --skill <name>`: it lists the files that changed since the page
  was last read against the repository. Move a stamp only after that re-read. The first stamps (6 Dec) are each
  page's last edit, not a re-read.
- One home per fact: James's decisions live in `decisions.md` and `docs/balance/rulebook.md`; link, never copy.
- A budget is raised only with a reason in `budget_check.py`'s exception list and James's OK in the pull request.

## What does not change

Every pull request still gets a code review, a risk block and a verifier status before James is told it is
ready. Number changes still get a balance view. Hard stops still wait for James. If these rules would let a
fault through, say so and spend the extra run: the budget is a default, not a reason to skip a check.
