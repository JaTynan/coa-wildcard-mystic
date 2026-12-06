## 13. Proposal: make the pre-flight a required check on pull requests
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


**Proposed practice (not yet adopted by James).** Purpose: no pull request that touches `patches/` can be merged
while a patch does not apply. Motivation, stated exactly: the context pack's rule "test the script against the
pinned sources before pushing" (`docs/agents/context/patches.md`). The record holds five compile-step build
failures and one start-up failure, **none recorded as a pure anchor failure**. What the pre-flight is shown to
catch, on scratch copies with the old bugs put back: its text check flags the 21 Nov glued `#include` (`e0cc2f5`)
as an ERROR and the 16 Nov `SYNCHRONIZE` macro name (`a4048e7`) as a WARNING
(`references/reading-preflight-output.md`, part 5). It compiles nothing, so other compile, link and start-up
errors still need the build.

The ready-to-use workflow is `references/preflight-pr-check.workflow.yml` (`ubuntu-latest`, read-only token,
about two minutes). It is **not** under `.github/` and must not be put there by an agent: adding a workflow is
hard stop 5, so it waits for James, who would also have to mark the check as required in branch protection.
Status: written, never run on GitHub. Until then, also proposed and not adopted: paste the pre-flight's summary
lines into every patch PR.
