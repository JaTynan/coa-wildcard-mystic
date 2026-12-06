## 2. Before you write a patch
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


1. **Does it need C++ at all?** A setting is applied at every server start and SQL at every start too; a patch
   needs a 3½ hour build and scores highest for risk. Use the layer table in sibling skill
   **wildcard-architecture-contract** to choose; settings are in **wildcard-settings-and-flags**, enchant and
   spell data in **ascension-restoration**, C++ background (hooks, spell scripts, config API) in
   **azerothcore-coa-reference**.
2. **Classify with wildcard-change-control first.** A patch scores **L1 = 3** ("Server C++ (a patch)",
   `docs/agents/context/change-risk.md`, step 3). Check the hard stops there before anything else: a patch that
   gives gold, items, currency or XP outside normal play (hard stop 2), touches accounts, GM or console commands
   (1), or network setup (3) is HIGH and waits for James whatever it scores.
3. **Know who reviews and merges.** `docs/agents/README.md` sends any pull request that changes `patches/` to the
   `patch-reviewer` agent (Fable; `.claude/agents/patch-reviewer.md`; give it only the PR number). **James
   merges.** Do not merge your own patch PR.
4. **Branch.** One branch per change with its own pull request (README.md, "Branches"). `for-083` and `main` are
   never merged into each other. CHANGES.md also says changes go in as "one PR per patch night"; history shows
   many merged PRs on a single day. Both statements are true of the repository; wildcard-change-control is the
   home of that question.
