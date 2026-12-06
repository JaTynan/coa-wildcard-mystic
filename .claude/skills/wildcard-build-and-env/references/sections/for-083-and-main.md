## for-083 and main
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


`for-083` was a second branch holding `.83` versions of the patches while `main` had moved to the `.90` core. It
and `main` are **never merged into each other** (README.md; the 5 Nov accident is commits `3a64277` and
`ebc3c3d`). The branch still exists (last commit 9 Nov) although the server has moved on; deleting it and fixing
the README are James's decisions. The full story, and the four-step procedure for "the server lags behind main's
core again" (usually: no branch, just a `rebuild` run from `main` with that release typed in), are in
[references/for-083-and-old-cores.md](../for-083-and-old-cores.md). Read it before proposing a build
branch.
