## Provenance and maintenance
<!-- checked: 2026-11-24 d0ae2bd -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Written 2026-11-22 from the repository at `fcfee51`, with upstream at the pins `resolve_release.py latest` printed
that day (release `server-0.261119.114`: core `c3f2fd4b23`, SQUID bots `4ef5ed9ebe`, Dungeon Clear `6efb59eae9`,
CoA bots `178a7fde6a`). Scripts were run on Linux with Python 3 on 2026-11-22; the PowerShell kit was read, not run. Nothing was
checked on the VM.

Re-verify with (repository root):

| Fact that drifts | One-liner |
|---|---|
| The catalogue is current | `settings_catalogue.py` with the four `--upstream` clones and `--check` (`references/regenerating-the-catalogue.md`) |
| Mismatch counts, file hygiene | `python3 -I .claude/skills/wildcard-settings-and-flags/scripts/settings_catalogue.py --lint` |
| Every option our patches read | `grep -rnoE 'GetOption<[^>]+>\([^,]+' patches/` (108 reads on 2026-11-22; in `.patch` files only `+` lines are ours) |
| Settings line count (279 + 3 on 24 Nov) | `grep -vc '^\s*\(#\|$\)' server-settings/server-settings.txt` |
| Lines per config file | `grep -v '^\s*#' server-settings/server-settings.txt \| grep '\|' \| sed 's/ *\|.*//' \| sort \| uniq -c \| sort -rn` |
| The file is still ASCII | `grep -nP '[^\x00-\x7F]' server-settings/server-settings.txt` (no output) |
| Where patch night applies settings | `grep -n 'Apply-ServerSettings\|ReportConfigWarnings\|RestoreRealmAddress' patch-night/PatchNight.ps1` |
| Backup count, report wording | `grep -n 'Skip 20\|report.Add' server-settings/Apply-ServerSettings.ps1` |
| Schedule | `grep -n "Day = \|Time = " patch-night/Register-PatchNight.ps1` |
| The standard-change wording | `grep -n 'Standard changes' -A3 docs/agents/context/change-risk.md` |
| History of one setting | `git log --date=short --format='%h %ad %s' -S'MapUpdate.Threads = ' -- server-settings/server-settings.txt` |
| What a branch changes | `python3 -I .claude/skills/wildcard-settings-and-flags/scripts/settings_change_report.py origin/main <branch>` |
| On the VM: the real report | open `C:\Games\CoA Server\server-settings\settings-report.txt`; compare its "Unknown" list with catalogue section 4g |

Open items a later session should close:

1. Compare a real `settings-report.txt` with the 28 predicted names (section 5); then either correct the "0 unknown"
   health rule in docs/agents/context/patch-night.md or teach the kit about run-time names. Both need James.
2. Confirm on the VM whether every run backs up `mod_ahbot.conf` because of the never-list line (section 3).
3. Verify whether SQUID's `AiPlayerbot.*` options take effect on `.reload config`.
4. The `CoA.RealmType` question in section 6.

Maintenance rule: the catalogue is regenerated **when this skill is maintained**, in a skill-maintenance PR of its
own (editing anything under `.claude/skills/` is hard stop 6: HIGH, James merges), with the four pinned clones.
A settings PR runs `--lint` only and never touches `.claude/skills/`; until the next regeneration read live values
from `server-settings.txt`, not from the catalogue. `settings_catalogue.py --lint` and `settings_change_report.py`
are the authority for settings checks; the full pre-merge check set is in `wildcard-validation-and-qa`. When the
kit changes, re-read sections 2, 3 and 5 against it line by line.
