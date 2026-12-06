## Provenance and maintenance
<!-- checked: 2026-11-24 95df351 -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Facts checked against the repository at `fcfee51` (PR #232's head: `62a26e4`, the #230 merge, plus two commits adding
`.claude/agents/` and `docs/agents/`; `origin/main` is `d3e030f`, #231, not in that checkout) on
2026-11-22. PR descriptions and the live website could not be read that day; items depending on them are marked
UNVERIFIED above. Re-check anything that may have drifted:

```
# Changelog rule (title, Changelog:, skip, 7 days, base main); home page shows 5 lines of the newest day
grep -n -i "changelog" launcher/Publish-WildcardSite.ps1
grep -n "slice(0, 5)" launcher/site/index.html
# Patch night publishes the site
grep -n "Publish-WildcardSite" patch-night/PatchNight.ps1
# What the notes generator reads and writes
sed -n 1,16p scripts/legendary_history.py; grep -nE "write_text|open\(ROOT" scripts/legendary_history.py
# Commit style numbers (all, "Area: ..." shape, over 72 characters)
git log origin/main --no-merges --format=%s | awk '{n++; if(index($0,": ")>0 && index($0,": ")<32) c++; if(length($0)>72) o++} END{print n, c, o}'
# PR titles
git log origin/main --first-parent --merges --format='%ad %s %b' --date=short | head -40
# "One PR per patch night" and the upstream-report rule still in CHANGES.md
grep -n "one PR per patch night" CHANGES.md; grep -n "worth reporting" CHANGES.md
# Hard stop 6 wording and the public-repo rule wording
git show origin/main:docs/agents/context/change-risk.md | grep -n "^6\."
git show origin/main:docs/agents/context/patches.md | grep -n -i "public"
# Is docs/agents/ on main yet (empty = no)
git ls-tree --name-only origin/main docs/agents/
# Ignored secret files; addon pin format and the 40-character check
cat .gitignore
sed -n 1,8p addon/third-party-addons.txt; grep -n "0-9a-f\]{40}" patch-night/PatchNight.ps1
# Bridge and chat-module provenance; credits; no repository licence file (no output = none)
sed -n 1,5p patch-night/launcher_bridge.py; grep -n "AGPL" ollama-chat/README.md README.md
grep -n -A4 "^## Credits" README.md
git ls-files | grep -iE "^(licen[cs]e|copying)"
# custom_spells.py needs no client file and still reproduces file 150 (no output = identical)
python3 -I client-patch/custom_spells.py | diff -q - sql/enchants/150-custom-spells.sql
# Release notes contents
grep -n -A14 '"Manager release' .github/workflows/build-worldserver.yml
# Tracker counts for public claims
python3 -I -B .claude/skills/ascension-restoration/scripts/tracker_summary.py | head -20
# Public-repo findings
python3 -I -B .claude/skills/wildcard-docs-and-publishing/scripts/public_repo_check.py
```

Update this skill when: the changelog code in `Publish-WildcardSite.ps1` changes; a doc of record is added, moved or
retired; James adopts or rejects one of the proposed practices (then relabel it); an upstream report is first sent
(section 8 says none has been); a licence file is added. Each such edit is hard stop 6: its own skill-maintenance PR.
