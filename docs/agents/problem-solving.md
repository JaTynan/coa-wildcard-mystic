# How James solves problems

James's method, in his words (19 Dec 2026). Every agent follows it, for any problem: bugs, lag, design, balance.

1. What do we know about the problem, context, environment, what is the actual problem not just the ask. What does
   success look like if we solve it.
2. What today works well that is similar or solves a similar problem.
3. What are some ideas we rule out quickly, fast tests that rule out the most possible solutions.
4. Refine.

## Step 2 for design and balance work

Do these before proposing anything new:

- List every existing ability, talent and Mystic Enchant that already touches the mechanic. For example, before
  designing a ward, find what already modifies Mana Shield: Empowered Mana Shield 102226, Arcane Shielding 10605,
  Power Surge 828576. Use `tools/agents/wcme_index.py` (related, similar) and `docs/agents/context/mechanics-map.md`.
- Check the builds we already have: `docs/build-guides/`, `docs/bot-builds/`, `launcher/site/builds.json`.
- Reread James's playtest notes and rulings: `docs/balance/rulebook.md`, `docs/agents/decisions.md`, the handoff
  issue and the thread where he reported the test.
- Propose reuse first: a talent, enchant or build that already exists, or a small change to one. Offer something
  new only when reuse can't reach the goal from step 1, and say why.

Why: on 19 Dec agents spent hours on Phaseblade ward designs. James found the existing Mana Shield talents in five
minutes of play and set the balance himself.
