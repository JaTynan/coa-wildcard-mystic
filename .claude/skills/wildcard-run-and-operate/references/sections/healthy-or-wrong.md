## Healthy or wrong
<!-- checked: 2026-11-24 3ea4d6a -->

<!-- Moved verbatim from SKILL.md on 2026-12-04 (skill slimming). -->


From `docs/agents/context/patch-night.md` (DOCTRINE: PR #232, merged 22 Nov 2026), with additions from the script marked "added".

**Healthy**

- Ends with `[OK] Patch night OK: ...` and `server up on core <revision>`.
- A `Downtime: N s` line of about 2 minutes since the staged change of 22 Nov. Over 5 minutes is worth a mention.
- Settings: no `Bad value`, and "0 unknown" by the context pack's rule. That rule is DOCTRINE and may be
  unreachable: `wildcard-settings-and-flags` predicts from the code that about 28 working settings are always
  listed as unknown, and the refinement `5978ee4` is not on `main` (UNVERIFIED on the VM). **Proposed practice (not
  yet adopted by James):** compare the unknown list with the previous run's and flag only NEW names. Settings on
  defaults are normal. Only a change in their number matters.
- Normal lines that look alarming: `No patched build found for this core, but the installed patched server matches it already.` is a WARN and fine.
- Added: `Databases: world acore_world_wildcard, characters acore_characters_wildcard.` on the Wildcard realm.

**Wrong**

- `[FAIL]`, `Patch night FAILED`, `official server is running instead`, `did not come up`, `installer refused`.
- No run at the scheduled time. No log lines at 3:30 am means the task did not run.
- The newest release on GitHub was published before 3:30 am Sydney time and is still not the installed build tag
  after that night's run. A run was missed or the install refused.
- `Nightly restart: the new build is left for the weekly patch night.`: the old `-NoInstall` task is still
  registered (see "What Register-PatchNight.ps1 registers").
- A crash file newer than the last report, or a new kind of line in `Errors.log` since the last start.
- New unknown settings (see the note under Healthy), or any `Bad value`.
- Added: any `Enchant fix ... failed`, `Applying the settings reported a problem.`, or
  `... not starting the server. Start it from the manager.` Those can sit under an OK outcome or explain a FAILED one.

### The patch-night-checker report

`.claude/agents/patch-night-checker.md` (Haiku, read-only) replies in this shape, at most 12 lines:

```
**Patch night <date and time>: OK | PROBLEM | DID NOT RUN**
- Build: <installed tag>, core <revision>. <New build installed, or unchanged.>
- Downtime: <N s> (last run <M s>).
- Settings: <changed / unknown / bad values / on defaults, with the change since last run>.
- New since last run: <warnings, errors or crashes that were not there before, or "nothing">.
- Needs James: <one line, or "nothing">.
```

It compares with the previous run in the same log. It does not diagnose. When something needs judgement it says what
it saw and that a case file (`docs/agents/case-file-template.md`) is the next step.
