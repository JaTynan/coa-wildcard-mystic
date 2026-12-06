## Recipes 10 and 11. Reading a diff for hot-path cost; rate and economy sums
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Full text, with the worked examples, at the end of `references/worked-examples.md` ("Recipe 10", "Recipe 11").
Recipe 10: for a patch that adds a hook, count how often the hook runs (per tick, per player, per bot) and what
it does before its first early return. Recipe 11: for a drop rate, XP rate or price, write the sum per hour of
play before choosing the value.

---

# Part B: the method
