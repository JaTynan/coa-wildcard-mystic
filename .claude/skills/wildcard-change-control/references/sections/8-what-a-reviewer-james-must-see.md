## 8. What a reviewer (James) must see
<!-- checked: 2026-12-03 a79a567 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


In the PR description, in plain English, in this order:

1. **What changes for players**, in one or two sentences. "Nothing" is a valid answer and must be true.
2. **Why**: who asked, or the issue number, or the measurement.
3. **The analyst block**, complete. For MEDIUM and HIGH the Evidence lines are the reasoning James asked to see.
4. **Hard stop**: "none", or which one and why it cannot be avoided.
5. **When it goes live**, and whether a build is needed.
6. **How it was checked**, with dates, and what could not be checked.
7. **How to undo it** and how long that takes.
8. **Assumptions and sources** for any restored Ascension behaviour (paraphrased, never the tooltip's words).
9. For `patches/`: the `patch-reviewer` verdict and its "Not checked" list.

A fill-in template for this (Proposed practice, not yet adopted by James) has one home:
`wildcard-docs-and-publishing/references/templates.md`, template C.
