## 12. After the pre-flight passes
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


1. Open the pull request: what and why in plain words, the checklist answers, the pre-flight line, the
   risk class from **wildcard-change-control**. The patch reviewer reads it; James merges.
2. The evening build picks up the merged patch by itself (since PR #241) and the next 3:30 am patch night installs
   it (how to trigger and watch it, and the catalogue of build failures by step: **wildcard-build-and-env**). A
   build is about 3½ hours by design.
3. A built patch is still untested. What counts as tested, how to test in game, and how to record it:
   **wildcard-validation-and-qa**. Installing and rolling back: **wildcard-run-and-operate**.
