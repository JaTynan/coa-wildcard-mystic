## Provenance and maintenance
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the repository at `origin/main` `d3e030f` (and PR #232's head `fcfee51`
for `docs/agents/*`), all branches and tags, and live
runs of `resolve_release.py`. Not verified: anything from the Actions run list (durations,
which runs failed, log text beyond what commit messages quote), the `gh` commands, the local
Windows recipe, and behaviour on the VM.

Re-check anything that may have drifted:

```bash
# Workflow changed? (triggers, steps, flags, pinned mod-ollama-chat)
git log --format='%h %ad %s' --date=short -- .github scripts/resolve_release.py vm
grep -n "cron\|timeout-minutes\|ref: 906eb2a\|key: winbuild\|-j 4" .github/workflows/build-worldserver.yml
# Current pinned commits
python3 -I scripts/resolve_release.py latest
# Counts quoted here: 5 patch files, 56 patch scripts, 40 builds from 70 runs
ls patches/*.patch | wc -l; ls patches/*.ps1 | wc -l
python3 -I .claude/skills/wildcard-build-and-env/scripts/which_build.py | tail -15
# Do the patch files still fit?
python3 -I .claude/skills/wildcard-build-and-env/scripts/check_patch_files.py --modules
# Anything on main that changes the program but is in no build?
git diff --stat "$(git tag -l 'wcme-*' | awk -F-build '{print $2" "$0}' | sort -n | tail -1 | cut -d' ' -f2)" origin/main -- patches
# Has roadmap item 1 been started? (expect only the workflow and the roadmap until it is)
git grep -il 'ninja\|cmake' -- . ':!patches/*.patch'
# for-083 still there?
git branch -r | grep -i '083'
# Real run history, needs GitHub access
gh run list --repo JaTynan/coa-wildcard-mystic --workflow build-worldserver.yml --limit 100
```

When a build fails in a new way, add a row to `references/failure-catalogue.md` with the error
text, the cause, the fixing commit and the check that would have caught it.
