## Provenance and maintenance
<!-- checked: 2026-12-03 a79a567 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from `README.md`, `CHANGES.md`, `docs/agents/**`, `.claude/agents/*.md`,
`patch-night/PatchNight.ps1`, `patch-night/Register-PatchNight.ps1`, `signup/`, `.github/workflows/` and git
history. Live VM state was not inspected. Re-verify before relying on anything volatile:

```bash
# PR #232 merged on 22 Nov 2026; this prints 0 (kept so a re-check is one line)
git merge-base --is-ancestor fcfee51 origin/main; echo $?
# Has the matrix changed since this skill copied it? (until #232 merges, the diff shows the files as absent from main)
git log -1 --format='%h %ad %s' --date=short origin/main -- docs/agents/context/change-risk.md
git diff fcfee51 origin/main -- docs/agents/context/change-risk.md docs/agents/README.md .claude/agents/
# Is anything automatic now? (new workflows or agents)
git ls-tree -r --name-only origin/main .github/workflows .claude/agents
grep -rn "4:37\|smoke" --include='*.ps1' --include='*.yml' --include='*.py' .
# Schedules the script registers
grep -n "Time = \|WarnMinutes = \|Daily\|Nightly Restart" patch-night/Register-PatchNight.ps1
grep -n "cron" .github/workflows/build-worldserver.yml
# Who merges, and how many a day
git log origin/main --first-parent --merges --format='%an' | sort | uniq -c
git log origin/main --first-parent --merges --format='%ad' --date=short | sort | uniq -c | sort -rn | head -5
# Branch counts (P6, P7)
git branch -r | grep -vc -- '->'; git branch -r --merged origin/main | grep -vc 'origin/main$'
git branch -r | grep -i '083'
# The CHANGES.md "one PR per patch night" sentence and the README branch rules still read the same
grep -n "one PR per patch night" CHANGES.md; grep -n -A7 "^## Branches" README.md
# The helper still runs
python3 -I .claude/skills/wildcard-change-control/scripts/change_facts.py facts --merge 0e40f47
```

Update rules: when James adopts a proposal, move it out of section 9 and cite the commit that wrote it into the
repo's docs. When a NOT BUILT YET item is built, cite the file and function in section 3. Never edit the copied
matrix here without the same change in `docs/agents/context/change-risk.md` (hard stop 6: that edit waits for
James).
