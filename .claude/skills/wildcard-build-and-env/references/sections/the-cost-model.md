## The cost model
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


- Every run starts on an empty machine and compiles everything. The workflow caches only the
  Boost and MySQL folders (key `winbuild-deps:boost-1.87.0:mysql-8.4.9`). There is no compiler
  cache and no kept build folder, so a one line change costs the same as the first build ever.
- Everything before step 15 is cheap. Step 15 is the whole cost.
- `docs/agents/context/patches.md` says "a failed anchor costs a whole build". By step order,
  the anchor steps (4 and 9) run before compiling, so that run itself ends early. What you
  lose is the build you were waiting for: nothing is published, nobody is told, and each
  retry is another full dispatch that then spends the full 3½ hours if it gets further.
- A mistake inside inserted C++ is the expensive kind. The anchor matches, the patch applies,
  and the error appears during step 15.
- A start-up failure costs the most: a full build, an install, and a server that fell back to
  the official program without Mystic Enchants.
- Undoing a bad C++ change is "revert and rebuild" in the risk matrix (the matrix says 2-3 h; about 3½ h now) (impact check
  I3, score 2).
