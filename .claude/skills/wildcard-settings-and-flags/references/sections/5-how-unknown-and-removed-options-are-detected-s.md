## 5. How unknown and removed options are detected (`settings-report.txt`)
<!-- checked: 2026-11-24 d0ae2bd -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


Location on the VM: `C:\Games\CoA Server\server-settings\settings-report.txt`. Rewritten by every Apply run,
then appended to by patch night once the world is up. Introduced 22 Nov in `ba59783`.

| Part of the report | Written by | Meaning |
|---|---|---|
| `Known to the server: N (M of them read by our patched server only, not in the official .dist).` | kit line 289 | A setting is known when the installed `<file>.dist` lists it (commented-out examples count), or when its whole name appears as text inside `Core\worldserver.exe`. |
| `Unknown, in neither the .dist nor the server program (...): N` then the names | kit line 290-291 | Probably renamed or removed by an update, or a typo. The server ignores these lines. |
| `Read by our patched server only:` | kit line 292 | Our own options, found in the program but not in a `.dist`. |
| `No .dist to check against (our own module configs): ...` | kit line 293 | Files with no template on the VM; their settings were not checked at all. |
| `Options the .dist lists that our config files do not set (...)` | kit line 294-304 | New options a core update brought, running on defaults. 49 of these were reviewed on 22 Nov and four set on purpose (commit `6223bc8`, PR #230; last section of the file). |
| `The world server's own warnings at this start`: "Settings it uses but no config file sets" | `ReportConfigWarnings`, PatchNight.ps1:668 | Each `> Config: Missing property <name> in config file ...` line of this start's `Server.log`: the server read an option that no file sets and used the default in code. |
| "Values it could not use" | same | Each `> Config: Bad value defined for name '<name>', going to use '<default>' instead`: the value is the wrong type (text where a number is wanted). **A setting of ours is not working.** Patch night logs this run as WARN. |

Reading it:

- "Missing property" is normal in bulk; only a change in the count matters (docs/agents/context/patch-night.md).
  A patch can silence its own option by passing `false` as third argument of `GetOption` ("Quiet" in the catalogue).
- Any "Bad value" is a fault to fix the same day.
- **The "0 unknown" rule (this section is its home).** docs/agents/context/patch-night.md (DOCTRINE) says
  a healthy run shows "0 unknown". **Prediction from the code, UNVERIFIED on the VM:** about 28 working settings
  can never pass the kit's test, because their names are assembled when the server runs
  (`"WeekendBonus." + theme + "." + name`, `prefix + "CasePercent"`), are read by prefix (`Appender.*`,
  `Logger.*`), or are read only by the website's status service (`Leaderboards.HiddenCharacters`). The catalogue
  lists them (section 4g). The refinement that would teach the kit about them (`5978ee4`) is not on `main`.
  **Proposed practice (not yet adopted by James):** a check compares the "Unknown" list with the previous run's
  and alarms on a NEW name, not on a non-zero count. Purpose: a rule that every healthy night fails is no rule.
  Incident: none yet (found by reading the code). Tell James if a real report disagrees with the 4g list.
