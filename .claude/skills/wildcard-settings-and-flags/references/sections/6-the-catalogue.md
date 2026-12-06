## 6. The catalogue
<!-- checked: 2026-11-24 d0ae2bd -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Read `references/settings-catalogue.md` when you need a specific option: its type, default in code, live value,
the patch line that reads it, the first build that has it, why an upstream option was set and by which commit, or
the mismatch lists. It is generated; never edit it by hand.

```
# from any folder; python 3, standard library only. What a settings PR runs; writes nothing:
python3 -I .claude/skills/wildcard-settings-and-flags/scripts/settings_catalogue.py --lint
```

`--lint` exits 1 on a hard problem (a line that is neither comment nor setting, a setting listed twice, a
CHANGES.md setting name nothing reads, a `GetOption` whose name it cannot work out). Without `--upstream` three of
its counts are weak (119 / 25 / 8 instead of 0 / 28 / 7 on 2026-11-22); the first count and "Hard problems" were
the same either way. Regenerating the catalogue needs the
four upstream clones at the pinned commits and is skill maintenance, not part of a settings PR: read
`references/regenerating-the-catalogue.md` when you have to do it. A bare run refuses to overwrite the shipped
file, and the script refuses upstream folders that look patched.

What the catalogue holds (numbers as of 2026-11-22):

| Section | Content |
|---|---|
| 1 | The 106 option names our patches read (24 Nov): type, default in code, value in the file, config file, patch and line, first build, status, what it does |
| 2 | Every other line of the file (upstream options set on purpose), grouped by the file's own sections, with the upstream default, the commit and PR that first set it and that set today's value, and the reason from the comment |
| 3 | Performance-relevant settings with full value history; 3b lists option reads inside per-tick hooks |
| 4 | Mismatches (below) |
| 5 | Not on main: commented-out candidates, and settings or option reads that exist only on unmerged branches |

Where the task's usual groups sit in section 2: bots = "SQUID's bots on Wildcard", "SQUID's bots: world PvP",
"SQUID's bots: lower load"; performance, threads and logging = "SQUID's bots: lower load", "Logging (lag, 20 Nov)",
"Performance diagnosis (21 Nov)"; rates, XP and rested = "Experience", "Rested XP", "Professions and drops";
PvP = "PvP rewards"; auction house = "Auction House bot"; dungeon finder = "New core options, set on purpose";
level cap = "Experience" (`MaxPlayerLevel`); chat and Ollama = "AI chat for bots"; realm = "Wildcard realm" and
"Play with friends".

### Production or experimental

| Status | Means | Where to see it |
|---|---|---|
| production | The patch is on `main` and `server-settings.txt` on `main` has a line for the option | catalogue section 1 |
| on code default | The patch is on `main`; the file has no line, so the default in code applies | section 4a |
| needs a newer build | The line is on `main` but no release tag contains the patch yet ("NOT IN A BUILD YET") | section 1, "First build" |
| experimental | Only on an unmerged branch, or commented out in the file | section 5 |

### Mismatches found on 2026-11-22 (catalogue section 4)

| Finding | Detail | What to do |
|---|---|---|
| Read by a patch, no line in the file: 1 | `WeekendBonus.<theme>.XPRate` (45-weekend-bonus.ps1:156): a general XP multiplier per theme that no theme sets. Default 1, quiet. | Harmless. Add a comment line naming it if a theme should ever use it. |
| In the file, read by nothing: 0 | With the upstream templates and sources at the pinned commits, every line has a reader. | Nothing. |
| CHANGES.md setting names nothing reads: 0 | | Nothing. |
| Options CHANGES.md never names: 7 | `CoA.MysticEnchants.AllowWildcard`, `.SkipMissingSpells`, `.SkipDudSpells` (the row says "always on"), `Wildcard.EnchantPrimaryStat`, and three of the four `AiPlayerbot.WildcardGroup*Pct` ("and the shares after it"). | A documentation gap against CHANGES.md's own rule. Fix in a docs PR (see wildcard-docs-and-publishing). |
| Settings the VM check cannot see: 28 (prediction) | Section 5 above. | Verify against a real `settings-report.txt`. |
| File comment against code | `Wildcard.RestingManaRate` "Read at server start" (section 4). | Correct the comment in the next settings PR. |
| File comment against docs | `MapUpdate.Threads` comment: "6 from 8 Nov, with the VM at 10 cores"; docs/performance.md says 8 vCPUs. | Settled: the 22 Nov perf CSV shows 10 logical processors, so the settings comment is right and docs/performance.md (8 vCPUs) is stale. |
| docs/performance.md is stale on one value | It says `AiPlayerbot.BotActiveAlone` is "now 15"; the file has had 5 since `240d773` (7 Nov, PR #59). | Trust the file. |
| Possible upstream drift, candidate only | Upstream's `wildcard.conf.dist` at the pinned core (file last changed 11 Nov) lists `CoA.RealmType = "league"` for a Wildcard realm and says a live or seasonal realm hides Wildcard-only entries in the client. Our file has `"live seasonal"` since 30 Oct (`42290ca`), copied from what the manager set then. | Player-visible; do not change on this evidence. Raise with James; check what the manager writes for a new Wildcard realm today. |
