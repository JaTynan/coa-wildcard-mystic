## Provenance and maintenance
<!-- checked: 2026-12-04 eb6ea6b -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from: `.github/workflows/build-worldserver.yml`, all 56 `patches/*.ps1` and 5 `*.patch`,
`CHANGES.md`, `README.md`, `docs/agents/*`, commit history, and the upstream sources at the commits of
server-0.261119.114. The pre-flight was run on 2026-11-22 against releases .114, .112, .95 and .83 and against six
deliberately broken scratch copies of `patches/`.

Re-verify what drifts (run from the repository root):

| Fact | Command |
|---|---|
| The baseline still passes | `python3 -I .claude/skills/wildcard-patch-authoring/scripts/preflight.py latest` |
| The workflow steps the pre-flight mirrors | the pre-flight prints a WARNING when the step names of job `build` differ from its list; then re-read `build-worldserver.yml` against `MIRRORED_STEPS` in `preflight.py` |
| Step line numbers in section 1 | `grep -n "name: \(Apply our\|Core at\|Place the\)" .github/workflows/build-worldserver.yml` |
| Script count and next free number | `ls patches/*.ps1 \| wc -l; ls patches \| grep -o '^[0-9]*' \| sort -n \| tail -1` |
| Numbers used on other branches | `for b in $(git branch -r \| grep -v HEAD); do git ls-tree --name-only $b patches/; done \| sort -u` |
| Which scripts define which helper | `grep -n "^function " patches/*.ps1` |
| Error texts | `grep -ho "throw [\"'][A-Za-z' -]* changed" patches/*.ps1 \| sort \| uniq -c` (six texts with the Battleground Spoils one: `grep -n "part missing or core changed" patches/*.ps1`) |
| `.Contains` checks left | `grep -c "Contains(" patches/*.ps1 \| awk -F: '{s+=$2} END {print s}'` |
| Scripts stored with LF | `git ls-files --eol patches \| awk '{print $1,$2}' \| sort \| uniq -c` |
| docs/agents on main yet | `git log origin/main --oneline -- docs/agents \| head -1` |
| Class ids, bot guards (upstream) | keep a workspace (`--keep`) and `grep -n "CLASS_HERO\|IsAscensionClass" core/src/server/shared/SharedDefines.h; grep -n "bool IsBot" core/src/server/game/Server/WorldSession.h; grep -n "IsRealPlayer\|HasGameClientMaster" core/modules/mod-playerbots/src/Bot/PlayerbotAI.h` |
| PowerShell release used above | any 7.x works; v7.4.6 was the one used on 2026-11-22 |
| The shield and stance bug of 22 Nov | `git log --all -i --grep='shield\|stance' --since=2026-11-22` |
