## 9. Regression inventory: incidents as checks
<!-- checked: 2026-11-24 12cf7ac -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Proposed practice (not yet adopted by James): every incident becomes a row naming the cheapest check that would
have caught it. Top ten with status in `references/regression-inventory.md`. Two are already built: the Windows
macro name (`repo_lint.py` check `win-macro`, replayed against the pre-fix file) and the wrong-database start
(`OnActiveRealm` in PatchNight.ps1). The two most valuable unbuilt ones: a start that reaches world initialisation
before install (build 57), and a syntax-only compile of touched files at pull request time (three build failures).
