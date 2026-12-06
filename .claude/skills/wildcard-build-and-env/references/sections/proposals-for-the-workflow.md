## Proposals for the workflow
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


All of these change hard stop 5 files. They are proposals for James, each **"Proposed practice
(not yet adopted by James)"**. Detail, expected saving and risk for each are in
[references/proposals.md](../proposals.md). Read it before suggesting any of them.

| Proposal | Saves | Main risk |
|---|---|---|
| A fast "patches apply" job on ubuntu for every pull request | Every step 4, 7 and 9 failure, found in minutes before merge | Needs `pwsh` on ubuntu and a job that publishes nothing |
| Compiler cache (ccache or sccache) | Unknown until measured. Most files do not change between rebuilds of one release | Cache size limits, wrong results with precompiled headers if set up carelessly |
| Incremental builds on the VM (roadmap item 1) | "A one-file change rebuilds in minutes" by the roadmap's estimate | Uses the live server's CPU and disk. NOT BUILT YET |
| Upload the patched source tree as an artifact | Lets anyone inspect or compile exactly what CI compiled | Storage, and it is CoA's source |
| Draft releases for test builds | Test builds from a branch that patch night will not install | Needs an input and a publish step change |
| Keep going after the first compile error (`ninja -k 0`) | Several errors from one run | Longer failing runs |
