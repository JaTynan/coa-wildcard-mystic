## How to add an entry

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Add an entry when an investigation closes, a fix is reverted, a test result is recorded, or an experiment ends
(either way). Editing these files is a documentation change: it still goes through a pull request (classify
with `wildcard-change-control` first; James merges).

1. Gather the evidence.
   ```bash
   git fetch --all --tags      # only if you are allowed to change the local clone; otherwise skip
   python3 -I .claude/skills/wildcard-failure-archaeology/scripts/chronicle_scan.py fixes --since 2026-11-22 --bodies
   python3 -I .claude/skills/wildcard-failure-archaeology/scripts/chronicle_scan.py branches
   git log --all --no-merges --format='%h %ad %s' --date=short --since=2026-11-22
   git log origin/main --first-parent --merges --format='%h %ad %s' --date=short --since=2026-11-22
   ```
2. Read the full commit body (`git show -s --format=%B <hash>`). Commit bodies in this repository are long and
   precise; the subject alone is not enough.
3. Pick the theme file and the next free ID in it (`B-17`, `P-17`, `F-13`, `E-20`, `C-07`, `G-08`, `U-11`).
4. Use this template. Every field is required; write "none recorded" or "not known" where history is silent.
   ```markdown
   ## X-NN · YYYY-MM-DD · Short title

   - **Symptom:** what someone saw, in their words where possible.
   - **Root cause:** as stated in the commit or file. If not stated: "not known".
   - **Evidence:** commit hash, PR number, file and line. Quote the key sentence.
   - **Tried and rejected:** each attempt and why it was dropped, or "none recorded".
   - **Status:** fixed / worked around / open / abandoned / superseded / changed, awaiting in-game test.
   - **Lesson:** one line.
   ```
5. Add the entry's row to the index in this file. If it settles or opens a question, update those two sections.
6. Rules for what may be written:
   - Only what the repository states. Quote, and cite. No causes of your own.
   - Measured numbers exactly as written, with their date and the player and bot counts given with them.
   - No verbatim client tooltip text (paraphrase), no secrets, no Ascension client data: the repository is public.
   - If two sources disagree, record both.
