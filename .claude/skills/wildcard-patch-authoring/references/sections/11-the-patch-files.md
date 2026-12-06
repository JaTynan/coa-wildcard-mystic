## 11. The `*.patch` files
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Five ordinary `git diff` files against the core; no two touch the same file. `mystic-enchants-scripts.patch` is a
single new file, `src/server/coa/WcmeEnchantScripts.cpp`, kept only as this patch. **Regenerate, never hand-edit:**
a stale `@@` line count makes `git apply` silently drop the file's last line (the pre-flight fails such a patch).
The regenerate commands and the reason: [references/patch-files.md](../patch-files.md); read it before
changing any `*.patch` file.
